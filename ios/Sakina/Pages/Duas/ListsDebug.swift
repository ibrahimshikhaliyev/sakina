import Foundation

/// Launch arguments for trying the Zikr list and My duas in the Simulator and taking screenshots (Debug builds
/// only; with `-open zikrList` or `-open myDuas`):
///
/// - `-listsSample YES`: a few zikr of your own (and one built-in turned off), and duas: two open (one from the
///   suggestions) and one answered.
/// - `-listsEdit new|first|answered`: the form open: a new one, your first zikr or open dua, your first answered dua.
/// - `-listsFormError YES`: the form with its error showing.
/// - `-listsNow 2026-11-27T16:30`: the time My duas uses (local time), to show a time for dua as now.
/// - `-listsNoLocation YES`: My duas as without a location.
/// - `-listsToast YES`: the message after importing a file, on the Zikr list.
enum ListsDebug {
    #if DEBUG
    private static var defaults: UserDefaults { .standard }

    /// A form opened by a launch argument (no keyboard then, so the whole form shows).
    static var active: Bool { editTarget != nil }

    static var editTarget: String? { defaults.string(forKey: "listsEdit") }

    static var formError: Bool { defaults.bool(forKey: "listsFormError") }

    static var noLocation: Bool { defaults.bool(forKey: "listsNoLocation") }

    static var toast: Bool { defaults.bool(forKey: "listsToast") }

    /// How long a message stays: long enough for a screenshot with `-listsToast`.
    static var toastSeconds: Double { toast ? 60 : 3.2 }

    static var now: Date? {
        guard let text = defaults.string(forKey: "listsNow") else { return nil }
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd'T'HH:mm"
        return f.date(from: text)
    }

    private static var prepared = false

    /// Writes the sample zikr and duas once per launch (fixed ids, so running again replaces them).
    static func prepare(_ store: Store) {
        guard !prepared, defaults.bool(forKey: "listsSample") else { return }
        prepared = true
        store.saveZikr(Zikr(id: "sample.hayy", arabic: "يَا حَيُّ يَا قَيُّومُ", transliteration: "Ya Hayyu ya Qayyum",
                            english: "O Ever-Living, O Sustainer of all", russian: "О Живой, о Вседержитель",
                            azerbaijani: "Ey Həmişəyaşar, ey Qəyyum", turkish: "Ey Hayy, ey Kayyum"))
        store.saveZikr(Zikr(id: "sample.sayyid", arabic: "رَضِيتُ بِاللَّهِ رَبًّا",
                            transliteration: "Raditu billahi Rabba", english: "I am pleased with Allah as my Lord",
                            russian: "", azerbaijani: "", turkish: ""))
        store.setEnabled(ZikrLibrary.builtIn[6], false)
        let language = store.language
        let day: TimeInterval = 24 * 60 * 60
        let suggested = SuggestedDuas.list.first { $0.id == "dua-20-114" }!
        store.saveDua(Dua(id: "sample.mother",
                          text: language.pick("Health and a long, good life for my mother",
                                              "Здоровья и долгой благой жизни моей маме",
                                              "Anama sağlıq və uzun, xeyirli ömür",
                                              "Anneme sağlık ve uzun, hayırlı bir ömür"),
                          createdAt: Date().addingTimeInterval(-20 * day)))
        store.saveDua(Dua(id: "sample.knowledge", text: suggested.meaning(language), arabic: suggested.arabic,
                          from: suggested.id, createdAt: Date().addingTimeInterval(-9 * day)))
        store.saveDua(Dua(id: "sample.work",
                          text: language.pick("A good job close to home", "Хорошую работу рядом с домом",
                                              "Evə yaxın xeyirli bir iş", "Eve yakın hayırlı bir iş"),
                          createdAt: Date().addingTimeInterval(-40 * day),
                          answeredAt: Date().addingTimeInterval(-12 * day)))
    }

    /// The dua form a launch argument asks for.
    static func duaEditing(_ store: Store) -> DuaEditing? {
        switch editTarget {
        case "new": return .new
        case "first": return store.duas.first { !$0.answered }.map { .edit($0) }
        case "answered": return store.duas.first(where: \.answered).map { .edit($0) }
        default: return nil
        }
    }

    /// The zikr form a launch argument asks for.
    static func zikrEditing(_ store: Store) -> ZikrListEditing? {
        switch editTarget {
        case "new": return .new
        case "first": return store.customZikrs.first.map { .edit($0) }
        default: return nil
        }
    }
    #else
    static let toastSeconds = 3.2
    static let active = false
    static let formError = false
    static let noLocation = false
    static let now: Date? = nil
    #endif
}
