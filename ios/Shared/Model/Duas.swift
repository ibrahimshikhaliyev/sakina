import Foundation

// My duas: the duas you want to make, kept on the phone, and the times when dua is answered (the last third of
// the night, the last hour of Friday, between the adhan and the iqamah), worked out from the prayer times.
// A gentle notification can come at each time (Settings → Times for dua); it opens the list of duas.

/// One of your duas. `answeredAt` is set once you've marked it answered. `from` is a suggested dua's id.
/// Saved as the same JSON object as the Android app: id, text, arabic, from, createdAt and answeredAt, the two times
/// in epoch milliseconds (answeredAt 0 while it isn't answered).
struct Dua: Equatable, Hashable, Identifiable {
    let id: String
    var text: String
    var arabic: String
    var from: String
    var createdAt: Date
    var answeredAt: Date?

    init(id: String, text: String, arabic: String = "", from: String = "", createdAt: Date = Date(), answeredAt: Date? = nil) {
        self.id = id
        self.text = text
        self.arabic = arabic
        self.from = from
        self.createdAt = createdAt
        self.answeredAt = answeredAt
    }

    var answered: Bool { (answeredAt?.timeIntervalSince1970 ?? 0) > 0 }

    func toJSON() -> [String: Any] {
        ["id": id, "text": text, "arabic": arabic, "from": from,
         "createdAt": Self.millis(createdAt), "answeredAt": answeredAt.map(Self.millis) ?? 0]
    }

    /// The dua in a JSON object, or nil without an id. Missing fields are empty (times 0), as on Android.
    static func fromJSON(_ object: [String: Any]) -> Dua? {
        let id = string(object["id"])
        if id.isEmpty { return nil }
        let answeredAt = long(object["answeredAt"])
        return Dua(id: id, text: string(object["text"]), arabic: string(object["arabic"]), from: string(object["from"]),
                   createdAt: date(long(object["createdAt"])), answeredAt: answeredAt > 0 ? date(answeredAt) : nil)
    }

    private static func millis(_ date: Date) -> Int64 {
        Int64((date.timeIntervalSince1970 * 1000).rounded())
    }

    private static func date(_ millis: Int64) -> Date {
        Date(timeIntervalSince1970: Double(millis) / 1000)
    }

    /// Like `JSONObject.optString`: a string, a number as text, otherwise "".
    private static func string(_ value: Any?) -> String {
        if let text = value as? String { return text }
        if let number = value as? NSNumber { return number.stringValue }
        return ""
    }

    /// Like `JSONObject.optLong`: a number, or a string holding one, otherwise 0.
    private static func long(_ value: Any?) -> Int64 {
        if let text = value as? String, let number = Double(text), number.isFinite { return Int64(exactly: number.rounded(.towardZero)) ?? 0 }
        if let number = value as? NSNumber { return number.int64Value }
        return 0
    }
}

/// A kind of time for dua. The raw value is its name in the Android app.
enum DuaTime: String, CaseIterable, Identifiable {
    case lastThird = "LAST_THIRD"
    case friday = "FRIDAY"
    case adhan = "ADHAN"

    var id: String { rawValue }

    var virtue: Virtue {
        switch self {
        case .lastThird: return DuaTimeTexts.lastThird
        case .friday: return DuaTimeTexts.friday
        case .adhan: return DuaTimeTexts.adhan
        }
    }

    /// Its SF Symbol.
    var symbol: String {
        switch self {
        case .lastThird: return "moon.stars"
        case .friday: return "sunset"
        case .adhan: return "bell"
        }
    }

    /// Whether its reminder is on, from the three settings (Android's `duaLastThird`, `duaFriday`, `duaAdhan`).
    func enabled(lastThird: Bool, friday: Bool, adhan: Bool) -> Bool {
        switch self {
        case .lastThird: return lastThird
        case .friday: return friday
        case .adhan: return adhan
        }
    }
}

/// A time for dua from `start` to `end`. `prayer` is the prayer of an adhan (`PrayerTimes.fajr`…), otherwise -1.
struct DuaWindow: Equatable, Hashable {
    let time: DuaTime
    let start: Date
    let end: Date
    let prayer: Int

    init(time: DuaTime, start: Date, end: Date, prayer: Int = -1) {
        self.time = time
        self.start = start
        self.end = end
        self.prayer = prayer
    }

    func contains(_ now: Date) -> Bool { now >= start && now < end }
}

enum DuaTimes {
    private static let minute: TimeInterval = 60
    /// The adhan's notification waits a few minutes, so it doesn't come on top of the azan.
    static let afterAdhan: TimeInterval = 4 * minute
    /// Iqamah times differ by mosque; this is how long "now" lasts after an adhan.
    private static let untilIqamah: TimeInterval = 20 * minute

    /// Every time for dua from the start of yesterday to the end of tomorrow, and the Friday hour up to a week ahead,
    /// by start time. The night is from Maghrib to Fajr; its last third ends at Fajr. Empty without a location
    /// (`latitude` or `longitude` nil or NaN). A day whose prayer times can't be worked out (polar day or night) is left out.
    static func windows(latitude: Double?, longitude: Double?, method: PrayerMethod, hanafi: Bool,
                        now: Date = Date(), calendar: Calendar = .current) -> [DuaWindow] {
        guard let latitude, let longitude, !latitude.isNaN, !longitude.isNaN else { return [] }
        func times(_ dayStart: Date) -> [Date]? {
            PrayerTimes.forDay(latitude: latitude, longitude: longitude, day: dayStart + 12 * 60 * minute,
                               method: method, hanafi: hanafi, calendar: calendar)
        }
        var list: [DuaWindow] = []
        for day in -1...7 {
            let dayStart = Days.at(now, daysAhead: day, minute: 0, calendar: calendar)
            let friday = Days.mondayIndex(dayStart, calendar: calendar) == 4
            if day > 1 && !friday { continue }
            guard let t = times(dayStart) else { continue }
            if friday { list.append(DuaWindow(time: .friday, start: t[PrayerTimes.maghrib] - 60 * minute, end: t[PrayerTimes.maghrib])) }
            if day > 1 { continue }
            if let next = times(Days.at(now, daysAhead: day + 1, minute: 0, calendar: calendar)) {
                let night = next[PrayerTimes.fajr].timeIntervalSince(t[PrayerTimes.maghrib])
                if night > 0 { list.append(DuaWindow(time: .lastThird, start: next[PrayerTimes.fajr] - night / 3, end: next[PrayerTimes.fajr])) }
            }
            for p in PrayerTimes.prayers { list.append(DuaWindow(time: .adhan, start: t[p], end: t[p] + untilIqamah, prayer: p)) }
        }
        // By start time, keeping the order above for equal starts (Kotlin's sortedBy is stable).
        return list.enumerated()
            .sorted { ($0.element.start, $0.offset) < ($1.element.start, $1.offset) }
            .map(\.element)
    }

    /// What Today and My duas show: the time for dua now, or else the next one. The adhan only counts when its
    /// reminder is on (`adhan`; otherwise it would always be the next one).
    static func nowOrNext(latitude: Double?, longitude: Double?, method: PrayerMethod, hanafi: Bool, adhan: Bool,
                          now: Date = Date(), calendar: Calendar = .current) -> DuaWindow? {
        let list = windows(latitude: latitude, longitude: longitude, method: method, hanafi: hanafi, now: now, calendar: calendar)
            .filter { $0.time != .adhan || adhan }
        return list.first { $0.contains(now) } ?? list.first { $0.start > now }
    }

    /// The next window of each kind (or the current one), for the list of times.
    static func upcomingByKind(latitude: Double?, longitude: Double?, method: PrayerMethod, hanafi: Bool,
                               now: Date = Date(), calendar: Calendar = .current) -> [DuaTime: DuaWindow] {
        let list = windows(latitude: latitude, longitude: longitude, method: method, hanafi: hanafi, now: now, calendar: calendar)
        var byKind: [DuaTime: DuaWindow] = [:]
        for kind in DuaTime.allCases {
            if let window = list.first(where: { $0.time == kind && $0.end > now }) { byKind[kind] = window }
        }
        return byKind
    }
}

/// True if `text` has Arabic letters (then it's shown in Amiri, right to left): a UTF-16 unit in
/// U+0600–U+06FF, U+0750–U+077F, U+FB50–U+FDFF or U+FE70–U+FEFF, the same ranges as the Android app.
func hasArabic(_ text: String) -> Bool {
    text.utf16.contains { (0x0600...0x06FF).contains($0) || (0x0750...0x077F).contains($0)
        || (0xFB50...0xFDFF).contains($0) || (0xFE70...0xFEFF).contains($0) }
}
