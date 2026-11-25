import Combine
import SwiftUI
import UserNotifications
import WidgetKit

@main
struct SakinaApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var store = Store.shared
    @StateObject private var router = AppRouter.shared

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .environmentObject(router)
        }
        .onChange(of: scenePhase) { _, phase in
            // Each time the app comes to the front: count unanswered reminders and plan the next ones.
            if phase == .active { Task { await Notifier.shared.refresh() } }
            // Leaving the app: the widgets get what was just done, before iOS puts the app to sleep.
            if phase == .background { WidgetCenter.shared.reloadAllTimelines() }
        }
    }
}

/// Things that must be set up before the app finishes launching: the notification delegate (so answers given
/// while the app was closed arrive) and the background refresh.
final class AppDelegate: NSObject, UIApplicationDelegate {
    private var widgetRefresh: AnyCancellable?

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        applyLaunchOptions()
        UNUserNotificationCenter.current().delegate = Notifier.shared
        Notifier.shared.registerCategories()
        Notifier.shared.registerBackgroundRefresh()
        // The widgets are redrawn a moment after anything saved changes (a count, a setting, the next reminder).
        widgetRefresh = Store.shared.objectWillChange
            .debounce(for: .milliseconds(400), scheduler: RunLoop.main)
            .sink { WidgetCenter.shared.reloadAllTimelines() }
        return true
    }

    /// Launch arguments for trying the app in the Simulator (see LaunchOptions).
    private func applyLaunchOptions() {
        if let tab = LaunchOptions.startTab { AppRouter.shared.tab = tab }
        if let language = LaunchOptions.language { Store.shared.language = language }
        if let theme = LaunchOptions.theme { Store.shared.appTheme = theme }
        if let set = LaunchOptions.adhkarSet {
            AppRouter.shared.adhkarSet = set
            AppRouter.shared.tab = .adhkar
        }
        #if DEBUG
        if LaunchOptions.demoData { DemoData.fill(Store.shared) }
        // `-remindNow YES`: press Remind me now two seconds after start, to see the banner in a screenshot.
        if UserDefaults.standard.bool(forKey: "remindNow") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) { ReminderActions.remindNow() }
        }
        // `-waiting 5`: as if 5 reminders came while the app was closed, to see Today's card in a screenshot.
        let waiting = UserDefaults.standard.integer(forKey: "waiting")
        if waiting > 0 {
            Store.shared.skipWaiting()
            for i in 0..<waiting {
                let zikr = ZikrLibrary.builtIn[i % ZikrLibrary.builtIn.count]
                Store.shared.addWaiting(WaitingReminder(id: "sample-\(i)", time: Date().addingTimeInterval(Double(i - waiting) * 900), zikr: zikr.id))
            }
        }
        #endif
    }
}
