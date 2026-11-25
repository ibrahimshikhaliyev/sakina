import Foundation

#if DEBUG
/// Launch arguments for screenshots of the Adhkar tab in states that otherwise need taps (Debug builds only),
/// applied once, to the list opened at start:
/// `-adhkarMode list` (or `one`): as a list or one by one (saved, like the switch on the page);
/// `-adhkarIndex 3`: start on that dhikr; `-adhkarFinish YES`: the list said completely.
enum AdhkarDebug {
    private static var applied = false

    static func apply(_ store: Store, set: AdhkarSet, index: inout Int) {
        guard !applied else { return }
        applied = true
        let arguments = UserDefaults.standard
        if let mode = arguments.string(forKey: "adhkarMode") { store.adhkarFlow = mode != "list" }
        if arguments.bool(forKey: "adhkarFinish") {
            store.saveProgress(set, Dictionary(set.list().map { ($0.id, $0.repeatCount) }, uniquingKeysWith: max))
        }
        if arguments.object(forKey: "adhkarIndex") != nil {
            index = min(max(arguments.integer(forKey: "adhkarIndex"), 0), set.list().count - 1)
        }
    }
}
#endif
