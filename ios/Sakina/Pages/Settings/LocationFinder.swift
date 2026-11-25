import CoreLocation

/// "Use my location": asks for permission while the app is in use (the first time), gets one location, and names
/// the place in the app's language. The location is only used for prayer times and the Qibla and stays on the phone.
@MainActor
final class LocationFinder: NSObject, ObservableObject {
    enum Failure: Error {
        /// Location is off for the app (or for the whole phone): only iPhone Settings can turn it on.
        case denied
        /// No location came (no signal, or it took too long).
        case unavailable
    }

    @Published private(set) var busy = false

    private let manager = CLLocationManager()
    private var permissionWaiter: CheckedContinuation<Void, Never>?
    private var locationWaiter: CheckedContinuation<CLLocation?, Never>?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer // a city is enough for prayer times
    }

    /// One location, asking for permission first if it was never asked.
    func locate() async -> Result<CLLocation, Failure> {
        guard !busy else { return .failure(.unavailable) }
        busy = true
        defer { busy = false }
        if manager.authorizationStatus == .notDetermined {
            await withCheckedContinuation { continuation in
                permissionWaiter = continuation
                manager.requestWhenInUseAuthorization()
            }
        }
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways: break
        default: return .failure(.denied)
        }
        let location = await withCheckedContinuation { continuation in
            locationWaiter = continuation
            manager.requestLocation()
        }
        return location.map { .success($0) } ?? .failure(.unavailable)
    }

    /// The town or city at `location` ("Baku"), in `language`, or nil when the phone can't say (offline).
    static func placeName(_ location: CLLocation, language: TranslationLanguage) async -> String? {
        let placemarks = try? await CLGeocoder().reverseGeocodeLocation(location, preferredLocale: language.locale)
        guard let place = placemarks?.first else { return nil }
        let name = place.locality ?? place.subAdministrativeArea ?? place.administrativeArea
        return name?.isEmpty == false ? name : nil
    }

    private func finish(_ location: CLLocation?) {
        locationWaiter?.resume(returning: location)
        locationWaiter = nil
    }
}

extension LocationFinder: CLLocationManagerDelegate {
    // The manager was made on the main thread, so it calls back there.

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        MainActor.assumeIsolated {
            guard status != .notDetermined else { return } // the first call, before the question is answered
            permissionWaiter?.resume()
            permissionWaiter = nil
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        let last = locations.last
        MainActor.assumeIsolated { finish(last) }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        MainActor.assumeIsolated { finish(nil) }
    }
}
