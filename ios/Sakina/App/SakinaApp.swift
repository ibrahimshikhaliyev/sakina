import SwiftUI
import UserNotifications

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
        }
    }
}

/// Things that must be set up before the app finishes launching: the notification delegate (so answers given
/// while the app was closed arrive) and the background refresh.
final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        UNUserNotificationCenter.current().delegate = Notifier.shared
        Notifier.shared.registerCategories()
        Notifier.shared.registerBackgroundRefresh()
        return true
    }
}

/// A first screen while the real tabs are being built: the night sky, the name and a zikr.
struct RootView: View {
    @EnvironmentObject private var store: Store
    private let zikr = ZikrLibrary.builtIn[0]

    var body: some View {
        let c = store.appTheme.colors(dark: true)
        ZStack {
            LinearGradient(colors: [Color(hex: "22325F"), c.page], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            VStack(spacing: 16) {
                Text("Sakina")
                    .font(.system(size: 34, weight: .semibold, design: .serif))
                Text(zikr.arabic)
                    .font(.custom("Amiri", size: 44))
                Text(zikr.transliteration)
                    .font(.headline)
                Text(zikr.meaning(store.language))
                    .foregroundStyle(c.secondary)
                Text(Hijri.format(Hijri.today(offsetDays: store.hijriOffset), store.language))
                    .foregroundStyle(c.secondary)
                    .padding(.top, 24)
            }
            .foregroundStyle(c.gold)
            .multilineTextAlignment(.center)
            .padding()
        }
        .preferredColorScheme(.dark)
        .task { await Notifier.shared.requestPermission() }
    }
}
