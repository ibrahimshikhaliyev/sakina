import Foundation

/// The app's tabs, and where a tapped notification takes you.
final class AppRouter: ObservableObject {
    static let shared = AppRouter()

    enum Tab: Hashable, CaseIterable {
        case today, adhkar, tasbih, progress, settings
    }

    /// A reminder opened from its notification: the card with its zikr and virtue, Done and Skip.
    struct OpenReminder: Identifiable, Equatable {
        let zikrID: String
        let virtueKey: String?
        var id: String { zikrID + (virtueKey ?? "") }
    }

    @Published var tab: Tab = .today
    @Published var reminder: OpenReminder?
    /// The adhkar list to open on the Adhkar tab.
    @Published var adhkarSet: AdhkarSet?
    /// A time for dua whose notification was tapped: My duas opens on the Today tab with it on top.
    @Published var duaTime: DuaTime?
    /// The Settings section to scroll to (SettingsPage.Section's name, e.g. "prayer").
    @Published var settingsSection: String?

    /// Today's count just after a reminder was tapped (which counts it): shown briefly as "✓ Done · 13 / 100".
    @Published var doneCount: Int?

    /// Opens Settings at one of its sections.
    func openSettings(section: String) {
        tab = .settings
        settingsSection = section
    }

    func open(kind: PlannedNotification.Kind?, info: [AnyHashable: Any]) {
        switch kind {
        case .reminder:
            if let zikr = info["zikr"] as? String {
                reminder = OpenReminder(zikrID: zikr, virtueKey: info["virtue"] as? String)
            }
            tab = .today
        case .morning, .evening, .wird, .bedtime:
            adhkarSet = (info["set"] as? String).flatMap(AdhkarSet.init(rawValue:))
            tab = .adhkar
        case .tasbih:
            tab = .tasbih
        case .dua:
            duaTime = (info["dua"] as? String).flatMap(DuaTime.init(rawValue:))
            tab = .today
        case .fast, .none:
            tab = .today
        }
    }
}
