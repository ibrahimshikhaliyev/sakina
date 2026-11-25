import XCTest
@testable import Sakina

/// The base model: day keys, quiet periods, zikr files and choosing the next zikr, with the same rules as Android.
final class ModelTests: XCTestCase {
    private var calendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Asia/Baku")!
        return c
    }()

    private func date(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 12, _ min: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: y, month: m, day: d, hour: h, minute: min))!
    }

    // MARK: Days

    func testDayKeyIsNotZeroPadded() {
        XCTAssertEqual(Days.key(date(2026, 1, 5), calendar: calendar), "2026-1-5")
        XCTAssertEqual(Days.key(date(2026, 11, 25), calendar: calendar), "2026-11-25")
    }

    func testDayKeyRoundTrips() {
        let day = Days.date(fromKey: "2026-2-28", calendar: calendar)
        XCTAssertEqual(day, calendar.startOfDay(for: date(2026, 2, 28)))
        XCTAssertNil(Days.date(fromKey: "2026-2-30", calendar: calendar))
        XCTAssertNil(Days.date(fromKey: "garbage", calendar: calendar))
    }

    func testMondayIndex() {
        XCTAssertEqual(Days.mondayIndex(date(2026, 11, 23), calendar: calendar), 0) // Monday
        XCTAssertEqual(Days.mondayIndex(date(2026, 11, 29), calendar: calendar), 6) // Sunday
    }

    func testMonthConsistencyCountsDaysWithZikr() {
        let history = ["2026-11-1": 3, "2026-11-2": 0, "2026-11-10": 12, "2026-10-31": 5]
        let result = Days.monthConsistency(in: history, todayCount: 4, today: date(2026, 11, 25), calendar: calendar)
        XCTAssertEqual(result.activeDays, 3) // the 1st, the 10th and today
        XCTAssertEqual(result.daysSoFar, 25)
    }

    func testPrunedDropsOldDaysAndJunk() {
        let history = ["2026-11-25": 1, "2025-1-1": 9, "nope": 2]
        XCTAssertEqual(Days.pruned(history, keepDays: 400, now: date(2026, 11, 25), calendar: calendar), ["2026-11-25": 1])
    }

    // MARK: Quiet periods

    func testQuietPeriodSameDay() {
        let work = QuietPeriod.defaultWork // Mon–Fri 08:00–17:00
        XCTAssertEqual(work.endIfInside(date(2026, 11, 25, 9, 30), calendar: calendar), date(2026, 11, 25, 17, 0))
        XCTAssertNil(work.endIfInside(date(2026, 11, 25, 17, 0), calendar: calendar))
        XCTAssertNil(work.endIfInside(date(2026, 11, 29, 10, 0), calendar: calendar)) // Sunday
    }

    func testQuietPeriodOvernight() {
        let sleep = QuietPeriod.defaultSleep // every night 23:00–06:00
        XCTAssertEqual(sleep.endIfInside(date(2026, 11, 25, 23, 30), calendar: calendar), date(2026, 11, 26, 6, 0))
        XCTAssertEqual(sleep.endIfInside(date(2026, 11, 26, 2, 0), calendar: calendar), date(2026, 11, 26, 6, 0))
        XCTAssertNil(sleep.endIfInside(date(2026, 11, 26, 6, 0), calendar: calendar))
    }

    func testQuietPeriodTextMatchesAndroid() {
        XCTAssertEqual(QuietPeriod.defaultWork.encode(), "1,31,480,1020")
        XCTAssertEqual(QuietPeriod.decode("0,127,1380,360", fallback: .defaultWork),
                       QuietPeriod(enabled: false, days: 127, start: 1380, end: 360))
        XCTAssertEqual(QuietPeriod.decode("bad", fallback: .defaultWork), .defaultWork)
    }

    // MARK: Zikr

    func testMeaningFallsBackToTheClosestLanguage() {
        let zikr = Zikr(arabic: "x", transliteration: "x", english: "", russian: "", azerbaijani: "", turkish: "Türkçe")
        XCTAssertEqual(zikr.meaning(.azerbaijani), "Türkçe")
        XCTAssertEqual(zikr.languages, [.turkish])
    }

    func testZikrFileReadsMacFilesAndFixesIDs() throws {
        let json = #"[{"id":"builtin.other","arabic":"ا","english":"E"},{"arabic":"","transliteration":""},5]"#
        let contents = try XCTUnwrap(ZikrFile.parse(Data(json.utf8)))
        XCTAssertEqual(contents.zikrs.count, 1)
        XCTAssertEqual(contents.zikrs[0].id, "imported.builtin.other")
        XCTAssertEqual(contents.zikrs[0].turkish, "")
        XCTAssertEqual(contents.unusable, 2)
    }

    func testZikrJSONKeepsAllLanguages() throws {
        let zikr = ZikrLibrary.builtIn[0]
        let decoded = try JSONDecoder().decode([Zikr].self, from: ZikrFile.export([zikr]))
        XCTAssertEqual(decoded, [zikr])
    }

    func testPickNeverRepeatsSalawatTwice() {
        let pool = ZikrLibrary.builtIn
        let friday = date(2026, 11, 27)
        let next = ZikrLibrary.pick(from: pool, lastID: ZikrLibrary.salawatID, fridaySalawat: true, special: nil,
                                    date: friday, calendar: calendar, coinFlip: { true })
        XCTAssertNotEqual(next.id, ZikrLibrary.salawatID)
        let first = ZikrLibrary.pick(from: pool, lastID: nil, fridaySalawat: true, special: nil,
                                     date: friday, calendar: calendar, coinFlip: { true })
        XCTAssertEqual(first.id, ZikrLibrary.salawatID)
    }

    // MARK: Remind less when busy

    func testFatigueStepsBackAndResets() {
        var guardState = FatigueGuard.none
        for _ in 0..<3 { guardState = guardState.recordingUnanswered(today: "2026-11-25") }
        XCTAssertEqual(guardState.level(today: "2026-11-25"), 1)
        XCTAssertEqual(guardState.level(today: "2026-11-26"), 0)
        XCTAssertEqual(FatigueGuard.reset(today: "2026-11-25").level(today: "2026-11-25"), 0)
    }
}
