import XCTest
@testable import Sakina

/// The Adhkar tab's rules, as on Android (AdhkarPage.kt): what's finished, where to go next, what a count does.
final class AdhkarTests: XCTestCase {
    private var suite = ""
    private var store: Store!

    override func setUp() {
        suite = "AdhkarTests-\(UUID().uuidString)"
        store = Store(defaults: UserDefaults(suiteName: suite)!)
        store.language = .english
    }

    override func tearDown() {
        UserDefaults().removePersistentDomain(forName: suite)
    }

    private func dhikr(_ id: String, _ repeatCount: Int) -> Dhikr {
        Dhikr(id, "", "", "", "", "", "", repeat: repeatCount)
    }

    private func round(_ said: [String: Int]) -> AdhkarRound {
        AdhkarRound(set: .morning, list: [dhikr("a", 1), dhikr("b", 3), dhikr("c", 10), dhikr("d", 1)], said: said)
    }

    // MARK: Going through a list

    func testFirstUnfinishedStartsAtTheGivenDhikr() {
        let r = round(["a": 1])
        XCTAssertEqual(r.firstUnfinished(from: 0), 1)
        XCTAssertEqual(r.firstUnfinished(from: 2), 2)
    }

    func testFirstUnfinishedWrapsRound() {
        let r = round(["a": 0, "b": 3, "c": 10, "d": 1])
        XCTAssertEqual(r.firstUnfinished(from: 1), 0)
    }

    func testFirstUnfinishedStaysWhenAllAreDone() {
        let r = round(["a": 1, "b": 3, "c": 10, "d": 1])
        XCTAssertTrue(r.isComplete)
        XCTAssertEqual(r.firstUnfinished(from: 2), 2)
    }

    func testDoneAndFill() {
        let r = round(["a": 1, "b": 2, "c": 12])
        XCTAssertEqual(r.doneCount, 2)
        XCTAssertFalse(r.isComplete)
        XCTAssertEqual(r.fill(dhikr("b", 3)), 2.0 / 3.0, accuracy: 0.0001)
        XCTAssertEqual(r.fill(dhikr("c", 10)), 1)
        XCTAssertEqual(r.fill(dhikr("d", 1)), 0)
    }

    func testAListOfOneIsAlwaysOneByOne() {
        let one = AdhkarRound(set: .moment, list: [dhikr("a", 1)], said: [:])
        XCTAssertTrue(one.oneByOne(flow: false))
        XCTAssertFalse(round([:]).oneByOne(flow: false))
        XCTAssertTrue(round([:]).oneByOne(flow: true))
    }

    // MARK: The lists

    func testAMomentShowsOnlyItsOwnDhikr() {
        XCTAssertEqual(AdhkarRound.list(.moment, momentID: Moments.comingHome.id).map(\.id), [Moments.comingHome.id])
        XCTAssertEqual(AdhkarRound.list(.moment, momentID: nil).map(\.id), [Moments.leavingHome.id])
        XCTAssertEqual(AdhkarRound.list(.moment, momentID: "unknown").map(\.id), [Moments.leavingHome.id])
        XCTAssertEqual(AdhkarRound.list(.evening, momentID: nil), AdhkarSet.evening.list())
    }

    func testNamesAndCompletion() {
        let s = TranslationLanguage.english.s
        XCTAssertEqual(AdhkarRound(set: .wird, store: store).name(s), s.wird)
        XCTAssertEqual(AdhkarRound(set: .wird, store: store).completeText(s), s.wirdComplete)
        XCTAssertEqual(AdhkarRound(set: .sleep, store: store).completeText(s), s.adhkarComplete)
        XCTAssertEqual(AdhkarRound(set: .evening, store: store).title(s), s.tabAdhkar)
        XCTAssertEqual(AdhkarRound(set: .moment, momentID: Moments.riding.id, store: store).title(s), s.momentRidingTitle)
    }

    func testArabicSizeCountsVowelMarksLikeAndroid() {
        // 61 letters with a vowel mark each: 122 UTF-16 units (Android's length), 61 characters in Swift.
        let marked = String(repeating: "بَ", count: 61)
        XCTAssertEqual(AdhkarRound.arabicSize(marked), 27)
        XCTAssertEqual(AdhkarRound.arabicSize(String(repeating: "ب", count: 60)), 34)
        XCTAssertEqual(AdhkarRound.arabicSize(String(repeating: "ب", count: 161)), 23)
        XCTAssertEqual(AdhkarRound.arabicSize(String(repeating: "ب", count: 401)), 21)
    }

    // MARK: Counting

    func testCountingKeepsProgressAndAddsToTodaysZikr() {
        let first = Adhkar.list(evening: false)[1]
        store.countAdhkar(first, in: .morning)
        store.countAdhkar(first, in: .morning)
        XCTAssertEqual(store.progress(.morning)[first.id], 2)
        XCTAssertEqual(store.progress(.evening)[first.id], nil)
        XCTAssertEqual(store.todayCount, 2)
        XCTAssertEqual(AdhkarRound(set: .morning, store: store).count(first), 2)
    }

    func testTheWirdCountsWhatWasSaidInTheMorningAndEvening() {
        let tasbih = Wird.list.first { $0.id == "subhanallahi-wa-bihamdihi" }!
        let morning = Adhkar.list(evening: false).first { $0.id == tasbih.id }!
        for _ in 0..<60 { store.countAdhkar(morning, in: .morning) }
        for _ in 0..<30 { store.countAdhkar(tasbih, in: .wird) }
        let wird = AdhkarRound(set: .wird, store: store)
        XCTAssertEqual(wird.count(tasbih), 90)
        for _ in 0..<20 { store.countAdhkar(tasbih, in: .wird) }
        XCTAssertEqual(AdhkarRound(set: .wird, store: store).count(tasbih), 100) // at most its target
        XCTAssertTrue(AdhkarRound(set: .wird, store: store).isDone(tasbih))
    }
}
