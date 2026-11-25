import Foundation

/// Day keys and day arithmetic, in the same format as the Android and Mac apps.
enum Days {
    /// The key for a day, e.g. "2026-11-20" or "2026-1-5" (not zero-padded).
    static func key(_ date: Date = Date(), calendar: Calendar = .current) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return "\(c.year ?? 0)-\(c.month ?? 0)-\(c.day ?? 0)"
    }

    /// The key of the day `daysAgo` days before today.
    static func key(daysAgo: Int, now: Date = Date(), calendar: Calendar = .current) -> String {
        key(calendar.date(byAdding: .day, value: -daysAgo, to: now) ?? now, calendar: calendar)
    }

    /// The start of the day a day key stands for, or nil if it isn't a valid day key.
    static func date(fromKey key: String, calendar: Calendar = .current) -> Date? {
        let parts = key.split(separator: "-", omittingEmptySubsequences: false)
        guard parts.count == 3,
              let year = Int(parts[0]), let month = Int(parts[1]), let day = Int(parts[2]),
              (1...9999).contains(year), (1...12).contains(month), (1...31).contains(day)
        else { return nil }
        let components = DateComponents(year: year, month: month, day: day)
        guard components.isValidDate(in: calendar) else { return nil }
        return calendar.date(from: components)
    }

    /// 0 = Monday … 6 = Sunday.
    static func mondayIndex(_ date: Date, calendar: Calendar = .current) -> Int {
        (calendar.component(.weekday, from: date) + 5) % 7
    }

    /// Local time `daysAhead` days after the day of `date`, at `minute` after midnight.
    static func at(_ date: Date, daysAhead: Int, minute: Int, calendar: Calendar = .current) -> Date {
        let day = calendar.date(byAdding: .day, value: daysAhead, to: calendar.startOfDay(for: date)) ?? date
        return calendar.date(byAdding: .minute, value: minute, to: day) ?? day
    }

    /// `history` without days older than `keepDays` (and without anything that isn't a day key).
    static func pruned(_ history: [String: Int], keepDays: Int, now: Date, calendar: Calendar = .current) -> [String: Int] {
        guard let oldest = calendar.date(byAdding: .day, value: -(keepDays - 1), to: calendar.startOfDay(for: now))
        else { return history }
        return history.filter { key, _ in
            guard let day = date(fromKey: key, calendar: calendar) else { return false }
            return day >= oldest
        }
    }

    /// `activeDays`: days of `today`'s month, up to and including today, with a count above 0.
    /// Today's count is `todayCount`; earlier days come from `history`. `daysSoFar`: today's day of the month.
    /// A missed day never resets anything (the app has no streaks on purpose).
    static func monthConsistency(in history: [String: Int], todayCount: Int, today: Date = Date(),
                                 calendar: Calendar = .current) -> (activeDays: Int, daysSoFar: Int) {
        let daysSoFar = calendar.component(.day, from: today)
        let start = calendar.startOfDay(for: today)
        var activeDays = todayCount > 0 ? 1 : 0
        for back in stride(from: 1, to: daysSoFar, by: 1) {
            guard let day = calendar.date(byAdding: .day, value: -back, to: start) else { continue }
            if (history[key(day, calendar: calendar)] ?? 0) > 0 { activeDays += 1 }
        }
        return (activeDays, daysSoFar)
    }
}

/// A quiet period (work or sleep) when no reminders come.
/// `days` is a bit mask, Monday = bit 0 … Sunday = bit 6. `start`/`end` are minutes after midnight;
/// if end < start the period runs overnight and belongs to the day it starts.
/// Saved in the same "enabled,days,start,end" text as the Android app.
struct QuietPeriod: Equatable {
    var enabled: Bool
    var days: Int
    var start: Int
    var end: Int

    static let defaultWork = QuietPeriod(enabled: true, days: 0b0011111, start: 8 * 60, end: 17 * 60) // Mon–Fri 08:00–17:00
    static let defaultSleep = QuietPeriod(enabled: true, days: 0b1111111, start: 23 * 60, end: 6 * 60) // every night 23:00–06:00

    func isDayOn(_ mondayIndex: Int) -> Bool {
        days & (1 << ((mondayIndex + 7) % 7)) != 0
    }

    func encode() -> String {
        "\(enabled ? 1 : 0),\(days),\(start),\(end)"
    }

    static func decode(_ text: String?, fallback: QuietPeriod) -> QuietPeriod {
        guard let text else { return fallback }
        let parts = text.split(separator: ",").compactMap { Int($0) }
        guard parts.count == 4 else { return fallback }
        return QuietPeriod(enabled: parts[0] == 1, days: parts[1], start: parts[2], end: parts[3])
    }

    /// If `date` is inside this period, the moment it ends; otherwise nil.
    func endIfInside(_ date: Date, calendar: Calendar = .current) -> Date? {
        guard enabled, days != 0, start != end else { return nil }
        let c = calendar.dateComponents([.hour, .minute], from: date)
        let minute = (c.hour ?? 0) * 60 + (c.minute ?? 0)
        let today = Days.mondayIndex(date, calendar: calendar)
        if start < end {
            return isDayOn(today) && minute >= start && minute < end
                ? Days.at(date, daysAhead: 0, minute: end, calendar: calendar) : nil
        }
        if isDayOn(today) && minute >= start { return Days.at(date, daysAhead: 1, minute: end, calendar: calendar) }
        if isDayOn(today - 1) && minute < end { return Days.at(date, daysAhead: 0, minute: end, calendar: calendar) }
        return nil
    }
}
