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
        case .fast, .dua, .none:
            tab = .today
        }
    }
}
