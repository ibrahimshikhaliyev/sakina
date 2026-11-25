import BackgroundTasks
import Foundation
import UIKit
import UserNotifications
import WidgetKit

/// Schedules the notification plan with iOS and handles the answers (the Android app's Notifier and
/// ReminderReceiver together).
///
/// The plan is made again whenever the app has a moment to run: when it opens, when a notification is answered,
/// and in the background refresh iOS grants now and then. Reminders that came meanwhile wait for Today's
/// "Did you say them?" (see WaitingReminders.swift).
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

    /// Collects the reminders that came, then replaces every scheduled notification with a fresh plan.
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
        // Reminders whose time has passed came while you were away: they wait for Today's "Did you say them?".
        let allowed = await isAllowed()
        store.notificationsAllowed = allowed // the widgets can't ask iOS themselves
        store.collectDelivered(now: now, delivered: allowed)
        if UIApplication.shared.applicationState == .active {
            // The app is open and Today asks about them, so they needn't sit in Notification Center as well.
            let shown = await center.deliveredNotifications()
                .filter { ($0.request.content.userInfo["kind"] as? String) == PlannedNotification.Kind.reminder.rawValue }
            center.removeDeliveredNotifications(withIdentifiers: shown.map(\.request.identifier))
        }
        let plan = NotificationPlan.make(store: store, now: now)
        let reminders = plan.filter { $0.kind == .reminder }
        store.nextDue = reminders.first?.date
        store.plannedReminders = reminders.map { WaitingReminder(id: $0.id, time: $0.date, zikr: $0.info["zikr"] ?? "") }
        center.removeAllPendingNotificationRequests()
        for item in plan {
            try? await center.add(request(for: item))
        }
        scheduleBackgroundRefresh()
        // Now, not a moment later: after answering a notification the app may be put to sleep at once.
        WidgetCenter.shared.reloadAllTimelines()
    }

    private func isAllowed() async -> Bool {
        switch await authorizationStatus() {
        case .authorized, .provisional, .ephemeral: return true
        default: return false
        }
    }

    /// Shows a notification right away, as a banner from the top (Remind me now). False if notifications aren't
    /// allowed, so the caller can show the reminder inside the app instead.
    @MainActor
    func showNow(_ item: PlannedNotification) async -> Bool {
        guard await isAllowed() else { return false }
        let planned = request(for: item)
        let id = "now-\(item.id)"
        do {
            try await center.add(UNNotificationRequest(identifier: id, content: planned.content, trigger: nil))
        } catch { return false }
        store.addWaiting(WaitingReminder(id: id, time: item.date, zikr: item.info["zikr"] ?? ""))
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

    /// Done or Skip (press and hold a reminder), or a tap on a notification.
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        let id = response.notification.request.identifier
        let info = response.notification.request.content.userInfo
        let action = response.actionIdentifier
        let kind = (info["kind"] as? String).flatMap(PlannedNotification.Kind.init(rawValue:))
        let isReminder = kind == .reminder
        Task { @MainActor in
            if isReminder {
                // This one, and any before it, came: they wait for Today unless answered here.
                store.collectDelivered(delivered: true)
                switch action {
                case Action.done:
                    store.removeWaiting(id: id)
                    store.recordDone()
                    store.resetFatigue()
                case Action.skip:
                    store.removeWaiting(id: id) // it already counted as unanswered when it was collected
                case UNNotificationDefaultActionIdentifier where store.mindfulDone:
                    // Mindful Done: the card opens, where Done works after 2 seconds.
                    store.removeWaiting(id: id)
                    router.open(kind: kind, info: info)
                case UNNotificationDefaultActionIdentifier:
                    // A tap opens the app (iPhone's rule); it counts nothing by itself. Today asks about every
                    // reminder that came, this one included.
                    router.tab = .today
                default:
                    break // cleared from Notification Center: it still waits for Today
                }
            } else if action == UNNotificationDefaultActionIdentifier {
                router.open(kind: kind, info: info)
            }
            center.removeDeliveredNotifications(withIdentifiers: [id])
            await refresh()
            completionHandler()
        }
    }
}
