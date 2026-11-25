import XCTest
@testable import Sakina

/// The reminder plan follows the Android app's rules (Scheduler.kt), made ahead of time.
final class ReminderPlannerTests: XCTestCase {
    private var calendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Asia/Baku")!
        return c
    }()

    private func at(_ d: Int, _ h: Int, _ m: Int) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 11, day: d, hour: h, minute: m))!
    }

    private func settings(interval: Int = 30, lessWhenBusy: Bool = false, unanswered: Int = 0,
                          pausedUntil: Date? = nil, quiet: [QuietPeriod] = [],
                          prayers: [DateInterval] = []) -> ReminderPlanner.Settings {
        let calendar = self.calendar
        return ReminderPlanner.Settings(
            intervalMinutes: interval, lessWhenBusy: lessWhenBusy, unansweredToday: unanswered,
            pausedUntil: pausedUntil,
            quietEnd: { date in quiet.compactMap { $0.endIfInside(date, calendar: calendar) }.max() },
            prayerPauses: prayers)
    }

    private func plan(_ s: ReminderPlanner.Settings, from now: Date, limit: Int = 5) -> [Date] {
        ReminderPlanner.times(from: now, settings: s, limit: limit, calendar: calendar)
    }

    func testEveryInterval() {
        XCTAssertEqual(plan(settings(), from: at(25, 10, 0), limit: 3), [at(25, 10, 30), at(25, 11, 0), at(25, 11, 30)])
    }

    func testRemindLessWhenUnanswered() {
        let times = plan(settings(lessWhenBusy: true), from: at(25, 10, 0), limit: 8)
        let gaps = zip([at(25, 10, 0)] + times, times).map { Int($1.timeIntervalSince($0) / 60) }
        XCTAssertEqual(gaps, [30, 30, 30, 60, 60, 60, 90, 90]) // ×2 after 3 unanswered, ×3 after 3 more
    }

    func testStartsFromTodaysUnanswered() {
        let first = plan(settings(lessWhenBusy: true, unanswered: 4), from: at(25, 10, 0), limit: 1)
        XCTAssertEqual(first, [at(25, 11, 0)])
    }

    func testQuietHoursMoveToOneIntervalAfterThem() {
        let times = plan(settings(quiet: [.defaultSleep]), from: at(25, 22, 45), limit: 2)
        XCTAssertEqual(times, [at(26, 6, 30), at(26, 7, 0)])
    }

    func testNewDayStartsAtTheNormalPace() {
        // Level 2 (×3) in the evening; after the night the first gap is the normal 30 minutes again.
        let times = plan(settings(lessWhenBusy: true, unanswered: 6, quiet: [.defaultSleep]), from: at(25, 22, 0), limit: 2)
        XCTAssertEqual(times, [at(26, 6, 30), at(26, 7, 0)])
    }

    func testPrayerPausesAndRestartsOneIntervalLater() {
        let dhuhr = DateInterval(start: at(25, 13, 0), duration: 20 * 60)
        XCTAssertEqual(plan(settings(prayers: [dhuhr]), from: at(25, 12, 45), limit: 2), [at(25, 13, 50), at(25, 14, 20)])
    }

    func testStartingInsideAPrayerPause() {
        let dhuhr = DateInterval(start: at(25, 13, 0), duration: 20 * 60)
        XCTAssertEqual(plan(settings(prayers: [dhuhr]), from: at(25, 13, 5), limit: 1), [at(25, 13, 50)])
    }

    func testTimedPauseAndPauseUntilResumed() {
        XCTAssertEqual(plan(settings(pausedUntil: at(25, 12, 0)), from: at(25, 10, 0), limit: 1), [at(25, 12, 30)])
        XCTAssertEqual(plan(settings(pausedUntil: .distantFuture), from: at(25, 10, 0)), [])
    }

    func testStopsAtTheHorizon() {
        let times = ReminderPlanner.times(from: at(25, 10, 0), settings: settings(interval: 60), limit: 100,
                                          horizon: 3 * 3600, calendar: calendar)
        XCTAssertEqual(times, [at(25, 11, 0), at(25, 12, 0), at(25, 13, 0)])
    }
}
