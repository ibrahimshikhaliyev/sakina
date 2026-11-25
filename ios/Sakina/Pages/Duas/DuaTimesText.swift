import Foundation

/// The times for dua as words, as the Android app writes them (DuaTimes.clock, format and name in Duas.kt).
extension DuaTimes {
    /// Whether the phone shows times on a 24-hour clock (Android's DateFormat.is24HourFormat).
    static var phoneUses24Hour: Bool {
        !(DateFormatter.dateFormat(fromTemplate: "j", options: 0, locale: .current) ?? "").contains("a")
    }

    /// "5:40" (or "5:40 AM"), as the phone shows times, in the app's language.
    static func clock(_ date: Date, _ language: TranslationLanguage, twentyFourHour: Bool = phoneUses24Hour,
                      timeZone: TimeZone = .current) -> String {
        formatter(twentyFourHour ? "H:mm" : "h:mm a", language, timeZone).string(from: date)
    }

    /// "3:12 – 5:40" (or from the start only, with `startOnly`), with the short weekday in front when the start is
    /// 20 hours away or more: "Fri, 16:05 – 17:05".
    static func format(_ w: DuaWindow, _ language: TranslationLanguage, now: Date = Date(), startOnly: Bool = false,
                       twentyFourHour: Bool = phoneUses24Hour, timeZone: TimeZone = .current) -> String {
        let start = clock(w.start, language, twentyFourHour: twentyFourHour, timeZone: timeZone)
        let range = startOnly ? start : "\(start) – \(clock(w.end, language, twentyFourHour: twentyFourHour, timeZone: timeZone))"
        if w.start.timeIntervalSince(now) < 20 * 60 * 60 { return range }
        let weekday = formatter("EEE", language, timeZone).string(from: w.start)
        let capitalized = weekday.prefix(1).uppercased(with: language.locale) + weekday.dropFirst()
        return "\(capitalized), \(range)"
    }

    /// The time's name; for an adhan, with its prayer: "Between the adhan and the iqamah · Maghrib".
    static func name(_ s: Strings, _ w: DuaWindow) -> String {
        guard w.time == .adhan, s.prayerNames.indices.contains(w.prayer) else { return s.duaTimeName(w.time) }
        return "\(s.duaTimeName(w.time)) · \(s.prayerNames[w.prayer])"
    }

    private static func formatter(_ pattern: String, _ language: TranslationLanguage, _ timeZone: TimeZone) -> DateFormatter {
        let f = DateFormatter()
        f.locale = language.locale
        f.timeZone = timeZone
        f.dateFormat = pattern
        return f
    }
}

extension Store {
    /// Every time for dua around `now` (see DuaTimes.windows), from the saved location and prayer settings.
    func duaListWindows(now: Date = Date()) -> [DuaWindow] {
        DuaTimes.windows(latitude: prayerLatitude, longitude: prayerLongitude, method: prayerMethod,
                         hanafi: asrHanafi, now: now)
    }

    /// The next time of each kind, or the current one, for the list of times.
    func duaListUpcoming(now: Date = Date()) -> [DuaTime: DuaWindow] {
        DuaTimes.upcomingByKind(latitude: prayerLatitude, longitude: prayerLongitude, method: prayerMethod,
                                hanafi: asrHanafi, now: now)
    }

    /// Whether the reminder for `time` is on (Settings → Times for dua).
    func duaReminderOn(_ time: DuaTime) -> Bool {
        time.enabled(lastThird: duaLastThird, friday: duaFriday, adhan: duaAdhan)
    }
}
