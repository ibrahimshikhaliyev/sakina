import Foundation

/// The direction and distance to the Kaaba along the great circle (the shortest way over the Earth).
enum Qibla {
    static let kaabaLatitude = 21.422487
    static let kaabaLongitude = 39.826206

    // Degrees ↔ radians with the same constants as Java's Math.toRadians / Math.toDegrees.
    private static let radiansPerDegree = Double.pi / 180
    private static let degreesPerRadian = 180 / Double.pi

    /// Degrees clockwise from true north.
    static func bearing(latitude lat: Double, longitude lon: Double) -> Double {
        let p1 = lat * radiansPerDegree
        let p2 = kaabaLatitude * radiansPerDegree
        let dl = (kaabaLongitude - lon) * radiansPerDegree
        let y = sin(dl) * cos(p2)
        let x = cos(p1) * sin(p2) - sin(p1) * cos(p2) * cos(dl)
        return (atan2(y, x) * degreesPerRadian + 360).truncatingRemainder(dividingBy: 360)
    }

    static func distanceKm(latitude lat: Double, longitude lon: Double) -> Double {
        let p1 = lat * radiansPerDegree
        let p2 = kaabaLatitude * radiansPerDegree
        let dp = p2 - p1
        let dl = (kaabaLongitude - lon) * radiansPerDegree
        let a = sin(dp / 2) * sin(dp / 2) + cos(p1) * cos(p2) * sin(dl / 2) * sin(dl / 2)
        return 2 * 6371.0088 * asin(sqrt(a))
    }
}
