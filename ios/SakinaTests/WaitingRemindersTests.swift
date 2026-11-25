import XCTest
@testable import Sakina

/// Reminders that came while you were away wait for "Did you say them?".
final class WaitingRemindersTests: XCTestCase {
    private var store: Store!
    private var suite: String!
    private let calendar = Calendar.current

    override func setUp() {
        suite = "WaitingRemindersTests-\(UUID().uuidString)"
        store = Store(defaults: UserDefaults(suiteName: suite)!)
    }

    override func tearDown() {
        UserDefaults.standard.removePersistentDomain(forName: suite)
    }

    private let noon = Calendar.current.date(bySettingHour: 12, minute: 0, second: 0, of: Date())!

    private func planned(_ id: String, minutes: Int) -> WaitingReminder {
        WaitingReminder(id: id, time: noon.addingTimeInterval(Double(minutes) * 60), zikr: "builtin.subhanallah")
    }

    func testPassedRemindersWaitAndFutureOnesStayPlanned() {
        store.plannedReminders = [planned("a", minutes: -30), planned("b", minutes: -10), planned("c", minutes: 20)]
        store.collectDelivered(now: noon, delivered: true)
        XCTAssertEqual(store.waitingReminders.map(\.id), ["a", "b"])
        XCTAssertEqual(store.plannedReminders.map(\.id), ["c"])
        store.collectDelivered(now: noon, delivered: true) // again: nothing is counted twice
        XCTAssertEqual(store.waitingReminders.count, 2)
        XCTAssertEqual(store.unansweredToday, 2)
    }

    func testNothingWaitsWhenNotificationsAreOff() {
        store.plannedReminders = [planned("a", minutes: -30)]
        store.collectDelivered(now: noon, delivered: false)
        XCTAssertTrue(store.waitingReminders.isEmpty)
        XCTAssertTrue(store.plannedReminders.isEmpty)
    }

    func testYesCountsThemAndBringsTheNormalPaceBack() {
        store.plannedReminders = (1...4).map { planned("r\($0)", minutes: -$0 * 10) }
        store.collectDelivered(now: noon, delivered: true)
        XCTAssertEqual(store.fatigueLevel, 1)
        XCTAssertEqual(store.confirmWaiting(count: 4, now: noon), 4)
        XCTAssertEqual(store.todayCount, 4)
        XCTAssertEqual(store.totalCount, 4)
        XCTAssertTrue(store.waitingReminders.isEmpty)
        XCTAssertEqual(store.fatigueLevel, 0)
    }

    func testOnlySomeCountsThatManyAndLetsTheRestGo() {
        store.plannedReminders = (1...5).map { planned("r\($0)", minutes: -$0 * 10) }
        store.collectDelivered(now: noon, delivered: true)
        store.confirmWaiting(count: 2, now: noon)
        XCTAssertEqual(store.todayCount, 2)
        XCTAssertTrue(store.waitingReminders.isEmpty)
    }

    func testSkipCountsNothing() {
        store.plannedReminders = [planned("a", minutes: -30)]
        store.collectDelivered(now: noon, delivered: true)
        store.skipWaiting()
        XCTAssertEqual(store.todayCount, 0)
        XCTAssertTrue(store.waitingReminders.isEmpty)
    }

    func testYesterdaysRemindersCountForYesterday() {
        let yesterdayEvening = calendar.date(byAdding: .hour, value: -15, to: noon)! // 21:00 yesterday
        store.plannedReminders = [WaitingReminder(id: "y", time: yesterdayEvening, zikr: "builtin.salawat"),
                                  planned("t", minutes: -10)]
        store.collectDelivered(now: noon, delivered: true)
        store.confirmWaiting(count: 2, now: noon)
        XCTAssertEqual(store.todayCount, 1)
        XCTAssertEqual(store.historyMap()[Days.key(yesterdayEvening)], 1)
        XCTAssertEqual(store.totalCount, 2)
    }

    func testOlderThanYesterdayIsLetGo() {
        let old = calendar.date(byAdding: .day, value: -3, to: noon)!
        store.plannedReminders = [WaitingReminder(id: "old", time: old, zikr: "builtin.salawat")]
        store.collectDelivered(now: noon, delivered: true)
        XCTAssertTrue(store.waitingReminders.isEmpty)
    }

    func testAnsweringOneOnItsNotificationRemovesOnlyThatOne() {
        store.plannedReminders = [planned("a", minutes: -30), planned("b", minutes: -10)]
        store.collectDelivered(now: noon, delivered: true)
        store.removeWaiting(id: "b")
        XCTAssertEqual(store.waitingReminders.map(\.id), ["a"])
    }
}
