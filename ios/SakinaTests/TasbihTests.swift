import XCTest
@testable import Sakina

/// The tasbih counter: the 33 · 33 · 34 parts, free count with and without a target, −1, the bead ring, and
/// saving, with the same rules as Android's TasbihPage.
final class TasbihTests: XCTestCase {
    private let afterNamaz = TasbihStep.afterNamaz(akbarFirst: false)

    private func tapped(_ n: Int, _ steps: [TasbihStep], free: Bool = false) -> (TasbihCounter, [TasbihCounter.Tap]) {
        var counter = TasbihCounter(free: free)
        let taps = (0..<n).map { _ in counter.tap(steps) }
        return (counter, taps)
    }

    func testAfterNamazOrder() {
        XCTAssertEqual(afterNamaz.map(\.target), [33, 33, 34])
        XCTAssertEqual(afterNamaz.map { $0.zikr?.id }, ["builtin.subhanallah", "builtin.alhamdulillah", "builtin.allahu-akbar"])
        let akbarFirst = TasbihStep.afterNamaz(akbarFirst: true)
        XCTAssertEqual(akbarFirst.map(\.target), [34, 33, 33])
        XCTAssertEqual(akbarFirst.map { $0.zikr?.id }, ["builtin.allahu-akbar", "builtin.alhamdulillah", "builtin.subhanallah"])
    }

    func testAfterNamazRunsThroughThePartsAndFinishesAt100() {
        let (counter, taps) = tapped(100, afterNamaz)
        XCTAssertTrue(counter.finished)
        XCTAssertEqual(counter.step, 2)
        XCTAssertEqual(counter.count, 34)
        XCTAssertEqual(counter.beads, 100)
        XCTAssertEqual(taps.filter { $0 == .counted }.count, 97)
        XCTAssertEqual(taps[32], .stepDone)
        XCTAssertEqual(taps[65], .stepDone)
        XCTAssertEqual(taps[99], .finished)
        XCTAssertFalse(taps.contains(.round)) // the stronger buzz is for the end of each part here
    }

    func testPartsMoveOnWithACountOfZero() {
        let (counter, _) = tapped(33, afterNamaz)
        XCTAssertEqual(counter.step, 1)
        XCTAssertEqual(counter.count, 0)
        XCTAssertEqual(counter.lit, 0)
        XCTAssertEqual(counter.glow(afterNamaz), 0)
    }

    func testTapAfterFinishingStartsAgainWithoutCounting() {
        var (counter, _) = tapped(100, afterNamaz)
        XCTAssertEqual(counter.tap(afterNamaz), .restarted)
        XCTAssertEqual(counter, TasbihCounter())
    }

    func testUndoGoesBackIntoThePartBefore() {
        var (counter, _) = tapped(33, afterNamaz)
        XCTAssertTrue(counter.undo(afterNamaz))
        XCTAssertEqual(counter.step, 0)
        XCTAssertEqual(counter.count, 32)
        XCTAssertEqual(counter.beads, 32)
    }

    func testUndoAfterFinishingReopensTheLastPart() {
        var (counter, _) = tapped(100, afterNamaz)
        XCTAssertTrue(counter.undo(afterNamaz))
        XCTAssertFalse(counter.finished)
        XCTAssertEqual(counter.step, 2)
        XCTAssertEqual(counter.count, 33)
        XCTAssertEqual(counter.beads, 99)
    }

    func testUndoWithNothingCountedTakesNothingBack() {
        var counter = TasbihCounter()
        XCTAssertFalse(counter.undo(afterNamaz))
        XCTAssertEqual(counter, TasbihCounter())
    }

    func testFreeCountWithATargetFinishesAtIt() {
        let steps = TasbihStep.free(target: 99)
        let (counter, taps) = tapped(99, steps, free: true)
        XCTAssertTrue(counter.finished)
        XCTAssertEqual(taps[32], .round)
        XCTAssertEqual(taps[65], .round)
        XCTAssertEqual(taps[98], .finished)
        XCTAssertEqual(counter.lit, 33)
    }

    func testFreeCountWithoutATargetGoesRoundAndRound() {
        let steps = TasbihStep.free(target: 0)
        let (start, taps) = tapped(34, steps, free: true)
        var counter = start
        XCTAssertFalse(counter.finished)
        XCTAssertEqual(taps[32], .round)
        XCTAssertEqual(counter.count, 34)
        XCTAssertEqual(counter.lit, 1) // the second round has begun
        XCTAssertEqual(counter.glow(steps), 1.0 / 33, accuracy: 0.0001)
        for _ in 0..<2000 { _ = counter.tap(steps) }
        XCTAssertFalse(counter.finished)
        XCTAssertEqual(counter.count, 2034)
    }

    func testGlowFollowsThePart() {
        let (counter, _) = tapped(40, afterNamaz)
        XCTAssertEqual(counter.lit, 7)
        XCTAssertEqual(counter.glow(afterNamaz), 7.0 / 33, accuracy: 0.0001)
    }

    func testSavedStateReadsBack() {
        let (counter, _) = tapped(54, afterNamaz)
        XCTAssertEqual(counter.rawValue, "0;1;21;0;54")
        XCTAssertEqual(TasbihCounter(rawValue: counter.rawValue), counter)
        let finished = tapped(33, TasbihStep.free(target: 33), free: true).0
        XCTAssertEqual(TasbihCounter(rawValue: finished.rawValue), finished)
        XCTAssertNil(TasbihCounter(rawValue: "garbage"))
        XCTAssertNil(TasbihCounter(rawValue: "0;-1;0;0;0"))
    }
}
