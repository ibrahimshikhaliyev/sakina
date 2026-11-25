import Foundation

/// The choices and summaries Settings shows, as on Android (SettingsPage.kt), kept apart from the views so they
/// can be tested.
enum SettingsLogic {
    /// Daily goal choices.
    static let goals = [33, 50, 100, 200, 300, 500, 1000]
    /// Minutes of the reminder pause from the start of each prayer; 0 = off.
    static let namazPauses = [0, 10, 15, 20, 30, 45]
    /// Minutes after Fajr (morning adhkar) or Asr (evening adhkar).
    static let afterPrayer = [0, 15, 30, 45, 60, 90]
    static let hijriOffsets = [-2, -1, 0, 1, 2]

    /// `choices`, with `current` added in order if it isn't one of them (a value saved by an older version).
    static func including(_ current: Int, in choices: [Int]) -> [Int] {
        choices.contains(current) ? choices : (choices + [current]).sorted()
    }

    /// "Mon–Fri · 08:00–17:00", "Every day · 23:00–06:00" or "Mon, Wed · 09:00–12:00".
    static func describe(_ period: QuietPeriod, _ s: Strings, time: (Int) -> String) -> String {
        "\(days(period, s)) · \(time(period.start))–\(time(period.end))"
    }

    static func days(_ period: QuietPeriod, _ s: Strings) -> String {
        switch period.days {
        case 0b1111111: return s.everyDay
        case 0b0011111: return s.weekdays
        default: return (0..<7).filter { period.isDayOn($0) }.map { s.weekdaysShort[$0] }.joined(separator: ", ")
        }
    }

    /// The period with one weekday (0 = Monday) turned on or off.
    static func toggling(_ day: Int, in period: QuietPeriod) -> QuietPeriod {
        var p = period
        p.days ^= 1 << day
        return p
    }

    /// The ticked zikr by name, your own first: "Alhamdulillah · Allahu Akbar · La ilaha illallah …".
    static func zikrPreview(custom: [Zikr], builtIn: [Zikr], isEnabled: (Zikr) -> Bool) -> String {
        let names = (custom + builtIn).filter(isEnabled).map { $0.transliteration.isEmpty ? $0.arabic : $0.transliteration }
        return names.prefix(3).joined(separator: " · ") + (names.count > 3 ? " …" : "")
    }

    /// The first open dua, on one line and cut to about 44 letters, or nil when there's none.
    static func duaPreview(_ open: [Dua]) -> String? {
        guard let first = open.first else { return nil }
        let words = (first.text.isEmpty ? first.arabic : first.text)
            .split(whereSeparator: \.isWhitespace).joined(separator: " ")
        guard words.count > 44 else { return words }
        let cut = String(words.prefix(42))
        return cut.trimmingCharacters(in: .whitespaces) + " …"
    }

    /// Latitude and longitude typed in by hand ("40,41" works too), or nil if they aren't on the globe.
    static func coordinates(_ latitude: String, _ longitude: String) -> (latitude: Double, longitude: Double)? {
        func number(_ text: String) -> Double? {
            Double(text.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: ".")
                .replacingOccurrences(of: "−", with: "-"))
        }
        guard let lat = number(latitude), let lon = number(longitude),
              (-90...90).contains(lat), (-180...180).contains(lon) else { return nil }
        return (lat, lon)
    }

    /// The place name saved until the phone names the place: "40.409, 49.867", as on Android.
    static func coordinateName(_ latitude: Double, _ longitude: Double) -> String {
        String(format: "%.3f, %.3f", locale: Locale(identifier: "en_US_POSIX"), latitude, longitude)
    }

    /// A coordinate for the text field: "40.4093" (no trailing zeros), or "" when not set.
    static func coordinateText(_ value: Double?) -> String {
        guard let value else { return "" }
        var text = String(format: "%.4f", locale: Locale(identifier: "en_US_POSIX"), value)
        while text.hasSuffix("0") { text.removeLast() }
        if text.hasSuffix(".") { text.removeLast() }
        return text
    }
}
