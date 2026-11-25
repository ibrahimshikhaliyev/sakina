import Foundation

/// What the buttons do: Remind me now, Pause, Resume, Done and Skip on the reminder card, Remind as usual.
/// Each one changes the store and makes a new notification plan (Android's ReminderActions).
enum ReminderActions {
    private static var store: Store { .shared }

    /// Shows a reminder now, as a banner from the top like every other reminder (as on Android), and plans the
    /// next ones from now. Without permission to notify, the reminder card opens inside the app instead.
    static func remindNow() {
        store.pausedUntil = nil
        let next = nextReminder()
        // The plan made below continues after this zikr, so the next reminder is a different one.
        store.lastZikrID = next.zikr.id
        if let virtue = next.virtue { store.lastVirtueKey = Virtues.key(virtue) }
        let item = NotificationPlan.reminder(zikr: next.zikr, virtue: next.virtue, at: Date(), language: store.language)
        Task { @MainActor in
            await Notifier.shared.refresh() // first: it replaces everything scheduled
            if await !Notifier.shared.showNow(item) {
                AppRouter.shared.reminder = AppRouter.OpenReminder(zikrID: next.zikr.id,
                                                                   virtueKey: next.virtue.map(Virtues.key))
            }
        }
    }

    /// The zikr (and virtue) a reminder would show now, with the same rules as the notifications.
    static func nextReminder(now: Date = Date()) -> (zikr: Zikr, virtue: Virtue?) {
        let special = store.specialZikr ? IslamicCalendarDays.specialZikr(offsetDays: store.hijriOffset, now: now)?.zikr : nil
        let zikr = ZikrLibrary.pick(from: store.activeZikrs, lastID: store.lastZikrID,
                                    fridaySalawat: store.fridaySalawat, special: special, date: now)
        let virtue = store.showVirtues ? Virtues.forReminder(zikr, lastKey: store.lastVirtueKey) : nil
        return (zikr, virtue)
    }

    /// `until` nil = until resumed.
    static func pause(until: Date?) {
        store.pausedUntil = until ?? .distantFuture
        refresh()
    }

    static func resume() {
        store.pausedUntil = nil
        refresh()
    }

    /// Done on the reminder card: counts it and brings the normal pace back.
    static func done(_ reminder: AppRouter.OpenReminder) {
        store.lastZikrID = reminder.zikrID
        store.lastVirtueKey = reminder.virtueKey ?? store.lastVirtueKey
        store.recordDone()
        store.resetFatigue()
        refresh()
    }

    /// Skip on the reminder card: like an unanswered reminder.
    static func skip(_ reminder: AppRouter.OpenReminder) {
        store.lastZikrID = reminder.zikrID
        store.lastVirtueKey = reminder.virtueKey ?? store.lastVirtueKey
        store.noteUnanswered()
        refresh()
    }

    /// "Remind as usual": ends "remind less when busy" for today.
    static func remindAsUsual() {
        store.resetFatigue()
        refresh()
    }

    /// Makes a new plan after any change that affects reminders (settings included).
    static func refresh() {
        Task { await Notifier.shared.refresh() }
    }
}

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

    /// (said completely, all) for an adhkar list today.
    func doneOf(_ set: AdhkarSet) -> (done: Int, total: Int) {
        if set == .wird { return (wirdDone, Wird.list.count) }
        let list = set.list()
        let progress = progress(set)
        return (list.filter { (progress[$0.id] ?? 0) >= $0.repeatCount }.count, list.count)
    }
}
