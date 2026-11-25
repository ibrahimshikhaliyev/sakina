import Foundation

/// One adhkar list as it stands today: its adhkar and how many times each is said. The rules of going through it
/// (what's finished, where to go next) are the Android app's (AdhkarPage.kt), kept apart from the screen.
struct AdhkarRound: Equatable {
    let set: AdhkarSet
    let list: [Dhikr]
    /// Times said today, by dhikr id. For the wird, what was said in the morning and evening adhkar counts too.
    let said: [String: Int]

    init(set: AdhkarSet, list: [Dhikr], said: [String: Int]) {
        self.set = set
        self.list = list
        self.said = said
    }

    /// Today's state of `set` (for a sunnah moment, the one with `momentID`).
    init(set: AdhkarSet, momentID: String? = nil, store: Store) {
        let list = Self.list(set, momentID: momentID)
        let progress = set == .wird ? [:] : store.progress(set)
        let said = Dictionary(list.map { ($0.id, set == .wird ? store.wirdSaid($0) : progress[$0.id] ?? 0) },
                              uniquingKeysWith: { a, _ in a })
        self.init(set: set, list: list, said: said)
    }

    /// The adhkar of `set`. A sunnah moment shows only its own dhikr (the first one if `momentID` isn't known).
    static func list(_ set: AdhkarSet, momentID: String?) -> [Dhikr] {
        let all = set.list()
        guard set == .moment else { return all }
        let match = all.filter { $0.id == momentID }
        return match.isEmpty ? Array(all.prefix(1)) : match
    }

    /// The same list re-read from the store (after counting).
    func refreshed(_ store: Store) -> AdhkarRound {
        AdhkarRound(set: set, momentID: set == .moment ? list.first?.id : nil, store: store)
    }

    func count(_ dhikr: Dhikr) -> Int { said[dhikr.id] ?? 0 }
    func isDone(_ dhikr: Dhikr) -> Bool { count(dhikr) >= dhikr.repeatCount }
    /// How far along a dhikr is, 0…1.
    func fill(_ dhikr: Dhikr) -> Double { min(Double(count(dhikr)) / Double(max(dhikr.repeatCount, 1)), 1) }

    var doneCount: Int { list.filter(isDone).count }
    var isComplete: Bool { doneCount == list.count }

    /// The first dhikr from `from` onwards (wrapping round) that isn't finished; `from` if all are.
    func firstUnfinished(from: Int) -> Int {
        let n = list.count
        guard n > 0 else { return 0 }
        return (0..<n).map { (from + $0) % n }.first { !isDone(list[$0]) } ?? min(max(from, 0), n - 1)
    }

    /// One by one shows one dhikr at a time; a list of one is always shown that way.
    func oneByOne(flow: Bool) -> Bool { flow || list.count == 1 }

    /// The size of the Arabic on the one-by-one card: smaller for longer texts. Measured like Android's
    /// `String.length` (UTF-16 units, every vowel mark counted), so the same text gets the same size.
    static func arabicSize(_ arabic: String) -> Double {
        let length = arabic.utf16.count
        if length > 400 { return 21 }
        if length > 160 { return 23 }
        if length > 60 { return 27 }
        return 34
    }
}

extension Store {
    /// Counts one repetition of `dhikr` in `set` today. As on Android, each repetition is also one zikr in
    /// today's count (Today, Progress).
    func countAdhkar(_ dhikr: Dhikr, in set: AdhkarSet) {
        var progress = self.progress(set)
        progress[dhikr.id, default: 0] += 1
        saveProgress(set, progress)
        recordDone()
    }
}

extension AdhkarRound {
    /// The page's title: Adhkar, or the sunnah moment's name.
    func title(_ s: Strings) -> String {
        guard set == .moment else { return s.tabAdhkar }
        switch list.first?.id {
        case Moments.leavingHome.id: return s.momentLeavingTitle
        case Moments.comingHome.id: return s.momentComingTitle
        default: return s.momentRidingTitle
        }
    }

    /// The list's name, over each card.
    func name(_ s: Strings) -> String {
        switch set {
        case .morning: return s.morningAdhkar
        case .evening: return s.eveningAdhkar
        case .wird: return s.wird
        case .sleep: return s.sleepAdhkar
        case .moment: return title(s)
        }
    }

    /// Shown when everything in the list is said.
    func completeText(_ s: Strings) -> String { set == .wird ? s.wirdComplete : s.adhkarComplete }
}
