import BackgroundTasks
import Foundation
import UserNotifications

/// Schedules the notification plan with iOS and handles the answers (the Android app's Notifier and
/// ReminderReceiver together).
///
/// The plan is made again whenever the app has a moment to run: when it opens, when a notification is answered
/// (Done, Skip, or swiped away), and in the background refresh iOS grants now and then. Reminders still sitting
/// in Notification Center by then were never answered: they count for "remind less when busy" and are cleared,
/// so there's only ever the latest reminder, like on Android.
final class Notifier: NSObject, UNUserNotificationCenterDelegate {
    static let shared = Notifier()

    private let center = UNUserNotificationCenter.current()
    private var store: Store { .shared }

    /// Where a tapped notification should take you; the app's views watch it.
    let router = AppRouter.shared

    enum Action {
        static let done = "done"
        static let skip = "skip"
    }

    enum Category {
        /// A zikr reminder with Done and Skip.
        static let reminder = "reminder"
        /// Mindful Done: no Done button on the notification, the card in the app has it (after 2 seconds).
        static let mindfulReminder = "reminder.mindful"
        static let event = "event"
    }

    static let refreshTaskID = "app.zikrreminder.refresh"

    // MARK: Setting up

    /// Asks for permission to notify (once; later calls return the answer given).
    @discardableResult
    func requestPermission() async -> Bool {
        (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    func authorizationStatus() async -> UNAuthorizationStatus {
        await center.notificationSettings().authorizationStatus
    }

    /// The buttons on notifications, in the app's language. Called at start and when the language changes.
    func registerCategories() {
        let s = store.language.s
        let done = UNNotificationAction(identifier: Action.done, title: s.done, options: [])
        let skip = UNNotificationAction(identifier: Action.skip, title: s.skip, options: [])
        center.setNotificationCategories([
            UNNotificationCategory(identifier: Category.reminder, actions: [done, skip], intentIdentifiers: [],
                                   options: [.customDismissAction]),
            UNNotificationCategory(identifier: Category.mindfulReminder, actions: [skip], intentIdentifiers: [],
                                   options: [.customDismissAction]),
            UNNotificationCategory(identifier: Category.event, actions: [], intentIdentifiers: [], options: []),
        ])
    }

    // MARK: Scheduling

    /// Counts reminders left unanswered, then replaces every scheduled notification with a fresh plan.
    /// One at a time: a second refresh waits for the first, so their clearing and adding can't interleave.
    @MainActor
    func refresh(now: Date = Date()) async {
        let previous = refreshing
        let task = Task { @MainActor in
            await previous?.value
            await self.replan(now: now)
        }
        refreshing = task
        await task.value
    }

    @MainActor private var refreshing: Task<Void, Never>?

    @MainActor
    private func replan(now: Date) async {
        await countUnanswered(now: now)
        let plan = NotificationPlan.make(store: store, now: now)
        store.nextDue = plan.first { $0.kind == .reminder }?.date
        center.removeAllPendingNotificationRequests()
        for item in plan {
            try? await center.add(request(for: item))
        }
        scheduleBackgroundRefresh()
    }

    /// Shows a notification right away, as a banner from the top (Remind me now). False if notifications aren't
    /// allowed, so the caller can show the reminder inside the app instead.
    @MainActor
    func showNow(_ item: PlannedNotification) async -> Bool {
        switch await authorizationStatus() {
        case .authorized, .provisional, .ephemeral: break
        default: return false
        }
        let planned = request(for: item)
        let now = UNNotificationRequest(identifier: "now-\(item.id)", content: planned.content, trigger: nil)
        do { try await center.add(now) } catch { return false }
        return true
    }

    private func request(for item: PlannedNotification) -> UNNotificationRequest {
        let content = UNMutableNotificationContent()
        content.title = item.title
        content.subtitle = item.subtitle
        content.body = item.body
        content.userInfo = item.info.merging(["kind": item.kind.rawValue]) { a, _ in a }
        content.threadIdentifier = item.kind == .reminder ? "reminders" : item.kind.rawValue
        if item.kind == .reminder {
            content.categoryIdentifier = store.mindfulDone ? Category.mindfulReminder : Category.reminder
        } else {
            content.categoryIdentifier = Category.event
        }
        if item.quiet {
            content.interruptionLevel = .passive
        } else if store.soundEnabled {
            content.sound = .default
        }
        let parts = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: item.date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
        return UNNotificationRequest(identifier: item.id, content: content, trigger: trigger)
    }

    /// Reminders delivered today and still in Notification Center weren't answered: like a skipped reminder on
    /// Android they count for "remind less when busy", and the newest one's zikr becomes the last one shown.
    private func countUnanswered(now: Date) async {
        let delivered = await center.deliveredNotifications()
            .filter { ($0.request.content.userInfo["kind"] as? String) == PlannedNotification.Kind.reminder.rawValue }
            .sorted { $0.date < $1.date }
        guard !delivered.isEmpty else { return }
        let today = Days.key(now)
        for notification in delivered where Days.key(notification.date) == today {
            store.noteUnanswered()
        }
        if let last = delivered.last?.request.content.userInfo {
            store.lastZikrID = last["zikr"] as? String ?? store.lastZikrID
            store.lastVirtueKey = last["virtue"] as? String ?? store.lastVirtueKey
        }
        center.removeDeliveredNotifications(withIdentifiers: delivered.map(\.request.identifier))
    }

    // MARK: Background refresh

    /// Registers the background refresh. Must run before the app finishes launching.
    func registerBackgroundRefresh() {
        BGTaskScheduler.shared.register(forTaskWithIdentifier: Self.refreshTaskID, using: nil) { task in
            let work = Task {
                await self.refresh()
                task.setTaskCompleted(success: true)
            }
            task.expirationHandler = { work.cancel() }
        }
    }

    /// Asks iOS for a chance to refresh the plan in a few hours, in case the app isn't opened meanwhile.
    func scheduleBackgroundRefresh() {
        let request = BGAppRefreshTaskRequest(identifier: Self.refreshTaskID)
        request.earliestBeginDate = Date().addingTimeInterval(4 * 3600)
        try? BGTaskScheduler.shared.submit(request)
    }

    // MARK: Answers

    /// A notification arrived while the app is open: show it as a banner anyway (with its sound).
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound])
    }

    /// Done, Skip, swiped away, or tapped.
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        let info = response.notification.request.content.userInfo
        let kind = (info["kind"] as? String).flatMap(PlannedNotification.Kind.init(rawValue:))
        let zikr = info["zikr"] as? String
        let virtue = info["virtue"] as? String
        let isReminder = kind == .reminder
        if isReminder {
            store.lastZikrID = zikr ?? store.lastZikrID
            store.lastVirtueKey = virtue ?? store.lastVirtueKey
        }

        switch response.actionIdentifier {
        case Action.done where isReminder:
            store.recordDone()
            store.resetFatigue()
        case Action.skip where isReminder, UNNotificationDismissActionIdentifier where isReminder:
            store.noteUnanswered()
        case UNNotificationDefaultActionIdentifier:
            DispatchQueue.main.async { self.router.open(kind: kind, info: info) }
        default:
            break
        }
        // This notification is answered: it doesn't count as unanswered when the plan is made again.
        center.removeDeliveredNotifications(withIdentifiers: [response.notification.request.identifier])
        Task {
            await refresh()
            completionHandler()
        }
    }
}
