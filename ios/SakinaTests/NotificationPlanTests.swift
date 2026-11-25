import XCTest
@testable import Sakina

/// The whole notification plan: reminders and events together, within iPhone's limit, with Android's rules.
final class NotificationPlanTests: XCTestCase {
    private var calendar: Calendar = .current
    private var store: Store!
    private var suite: String!

    override func setUp() {
        suite = "NotificationPlanTests-\(UUID().uuidString)"
        store = Store(defaults: UserDefaults(suiteName: suite)!)
        store.language = .english
    }

    override func tearDown() {
        UserDefaults.standard.removePersistentDomain(forName: suite)
    }

    private func at(_ d: Int, _ h: Int, _ m: Int) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 11, day: d, hour: h, minute: m))!
    }

    func testStaysWithinTheLimitAndInOrder() {
        store.intervalMinutes = 15
        store.lessWhenBusy = false // otherwise the planned gaps grow and fewer fit in the three days planned
        let plan = NotificationPlan.make(store: store, now: at(25, 9, 0), calendar: calendar)
        XCTAssertEqual(plan.count, NotificationPlan.limit)
        XCTAssertEqual(plan.map(\.date), plan.map(\.date).sorted())
        XCTAssertTrue(plan.allSatisfy { $0.date > at(25, 9, 0) })
        XCTAssertEqual(Set(plan.map(\.id)).count, plan.count, "ids must be unique")
    }

    func testNoRemindersInQuietHours() {
        let plan = NotificationPlan.make(store: store, now: at(25, 7, 0), calendar: calendar)
        let reminders = plan.filter { $0.kind == .reminder }
        XCTAssertFalse(reminders.isEmpty)
        for r in reminders { XCTAssertNil(store.quietEnd(r.date), "reminder at \(r.date) is in quiet hours") }
    }

    func testRemindersCarryTheirZikrAndNeverRepeatOneTwice() {
        store.quietWork = QuietPeriod(enabled: false, days: 0, start: 0, end: 0)
        let reminders = NotificationPlan.make(store: store, now: at(25, 9, 0), calendar: calendar).filter { $0.kind == .reminder }
        let ids = reminders.compactMap { $0.info["zikr"] }
        XCTAssertEqual(ids.count, reminders.count)
        for (a, b) in zip(ids, ids.dropFirst()) { XCTAssertNotEqual(a, b) }
        let first = reminders[0]
        let zikr = store.findZikr(first.info["zikr"])!
        XCTAssertEqual(first.title, zikr.arabic)
        XCTAssertEqual(first.subtitle, zikr.transliteration)
        XCTAssertTrue(first.body.hasPrefix(zikr.meaning(.english)))
    }

    func testPausedUntilResumedHasNoReminders() {
        store.pausedUntil = .distantFuture
        let plan = NotificationPlan.make(store: store, now: at(25, 9, 0), calendar: calendar)
        XCTAssertTrue(plan.allSatisfy { $0.kind != .reminder })
    }

    func testAdhkarAtFixedTimesWithoutALocation() {
        store.quietWork = QuietPeriod(enabled: false, days: 0, start: 0, end: 0)
        store.intervalMinutes = 120
        let plan = NotificationPlan.make(store: store, now: at(25, 5, 0), calendar: calendar)
        let morning = plan.first { $0.kind == .morning }
        let evening = plan.first { $0.kind == .evening }
        XCTAssertEqual(morning?.date, at(25, 7, 0))
        XCTAssertEqual(evening?.date, at(25, 17, 30))
        XCTAssertEqual(morning?.info["set"], AdhkarSet.morning.rawValue)
        XCTAssertFalse(plan.contains { $0.kind == .tasbih }, "no tasbih after prayer without prayer times")
    }

    func testEveningAdhkarInWorkHoursMovesToTheirEnd() {
        store.eveningMinute = 16 * 60 // inside the default work hours (Mon–Fri 08:00–17:00); the 25th is a Wednesday
        store.intervalMinutes = 120
        let evening = NotificationPlan.make(store: store, now: at(25, 5, 0), calendar: calendar).first { $0.kind == .evening }
        XCTAssertEqual(evening?.date, at(25, 17, 0))
    }

    func testPrayerEventsWithALocation() {
        store.prayerLatitude = 40.4093 // Baku
        store.prayerLongitude = 49.8671
        store.intervalMinutes = 120
        let plan = NotificationPlan.make(store: store, now: at(25, 5, 0), calendar: calendar)
        let tasbih = plan.filter { $0.kind == .tasbih }
        XCTAssertFalse(tasbih.isEmpty)
        // Each comes the namaz pause (20 minutes) after its prayer, outside quiet hours.
        let times = store.prayerTimes(on: at(25, 12, 0))!
        let starts = Set(PrayerTimes.prayers.map { times[$0].addingTimeInterval(20 * 60) })
        for t in tasbih where calendar.isDate(t.date, inSameDayAs: at(25, 12, 0)) {
            XCTAssertTrue(starts.contains(t.date))
            XCTAssertNil(store.quietEnd(t.date))
        }
        // Reminders pause for 20 minutes from each prayer.
        let reminders = plan.filter { $0.kind == .reminder }
        for p in PrayerTimes.prayers {
            let pause = DateInterval(start: times[p], duration: 20 * 60)
            XCTAssertFalse(reminders.contains { pause.contains($0.date) && $0.date != pause.end })
        }
    }

    func testWirdReminderOnlyWhileUnfinished() {
        store.intervalMinutes = 120
        func wirdToday() -> Bool {
            NotificationPlan.make(store: store, now: at(25, 5, 0), calendar: calendar)
                .contains { $0.kind == .wird && calendar.isDate($0.date, inSameDayAs: at(25, 12, 0)) }
        }
        XCTAssertTrue(wirdToday())
        store.saveProgress(.wird, Dictionary(uniqueKeysWithValues: Wird.list.map { ($0.id, $0.repeatCount) }))
        XCTAssertFalse(wirdToday())
    }
}
