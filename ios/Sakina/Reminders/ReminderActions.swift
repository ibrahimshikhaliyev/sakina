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
