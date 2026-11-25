import Foundation

extension Store {
    /// Today's prayer times in minutes after midnight, and the minutes of today's morning and evening adhkar
    /// reminders (Android's Events.todayMinutes).
    private func adhkarMinutes(now: Date, calendar: Calendar) -> (morning: Int, evening: Int, fajr: Int?, asr: Int?) {
        let dayStart = calendar.startOfDay(for: now)
        func minute(_ date: Date) -> Int { Int(date.timeIntervalSince(dayStart) / 60) }
        let times = prayerTimes(on: Days.at(now, daysAhead: 0, minute: 12 * 60, calendar: calendar))
        if adhkarAfterPrayer, let times {
            return (minute(times[PrayerTimes.fajr]) + morningAfterFajr, minute(times[PrayerTimes.asr]) + eveningAfterAsr,
                    minute(times[PrayerTimes.fajr]), minute(times[PrayerTimes.asr]))
        }
        return (morningMinute, eveningMinute, nil, nil)
    }

    /// True in the evening half of the day, for opening the right adhkar list: from Asr when the adhkar follow the
    /// prayer times (otherwise halfway between the two reminders) until Fajr (otherwise 2 hours before the morning
    /// reminder).
    func isEvening(now: Date = Date(), calendar: Calendar = .current) -> Bool {
        let m = adhkarMinutes(now: now, calendar: calendar)
        let morningStart = m.fajr ?? (m.morning - 120)
        let eveningStart = m.asr ?? ((m.morning + m.evening) / 2)
        let c = calendar.dateComponents([.hour, .minute], from: now)
        let minute = (c.hour ?? 0) * 60 + (c.minute ?? 0)
        return minute >= eveningStart || minute < morningStart
    }

    /// When the adhkar change over on the day of `now`: the morning list begins, and the evening one (see
    /// `isEvening`). The widgets redraw then.
    func adhkarSwitches(now: Date = Date(), calendar: Calendar = .current) -> [Date] {
        let m = adhkarMinutes(now: now, calendar: calendar)
        return [m.fajr ?? (m.morning - 120), m.asr ?? ((m.morning + m.evening) / 2)]
            .map { Days.at(now, daysAhead: 0, minute: $0, calendar: calendar) }
    }

    /// (said completely, all) for an adhkar list today.
    func doneOf(_ set: AdhkarSet, now: Date = Date()) -> (done: Int, total: Int) {
        if set == .wird { return (wirdDone, Wird.list.count) }
        let list = set.list()
        let progress = progress(set, now: now)
        return (list.filter { (progress[$0.id] ?? 0) >= $0.repeatCount }.count, list.count)
    }
}
