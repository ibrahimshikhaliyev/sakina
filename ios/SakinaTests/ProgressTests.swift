import XCTest
@testable import Sakina

/// The Progress tab's arithmetic: the month garden's layout and leaves, the history's labels and average.
final class ProgressTests: XCTestCase {
    private var calendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Asia/Baku")!
        return c
    }()

    private func date(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 12) -> Date {
        calendar.date(from: DateComponents(year: y, month: m, day: d, hour: h))!
    }

    private let weekdays = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]

    // MARK: The month garden

    func testNovember2026StartsOnSundayAndTakesSixRows() {
        let now = date(2026, 11, 25)
        XCTAssertEqual(ProgressMath.firstWeekday(of: now, calendar: calendar), 6)
        XCTAssertEqual(ProgressMath.daysInMonth(of: now, calendar: calendar), 30)
        XCTAssertEqual(ProgressMath.gardenRows(firstWeekday: 6, daysInMonth: 30), 6)
    }

    func testFebruaryStartingOnMondayFillsExactlyFourRows() {
        let now = date(2027, 2, 10) // 1 February 2027 is a Monday
        XCTAssertEqual(ProgressMath.firstWeekday(of: now, calendar: calendar), 0)
        XCTAssertEqual(ProgressMath.daysInMonth(of: now, calendar: calendar), 28)
        XCTAssertEqual(ProgressMath.gardenRows(firstWeekday: 0, daysInMonth: 28), 4)
    }

    func testDaysFallInTheirWeekdayColumns() {
        // November 2026: the 1st is a Sunday, the 2nd the next Monday, the 25th a Wednesday.
        XCTAssertTrue(ProgressMath.gardenCell(day: 1, firstWeekday: 6) == (column: 6, row: 0))
        XCTAssertTrue(ProgressMath.gardenCell(day: 2, firstWeekday: 6) == (column: 0, row: 1))
        XCTAssertTrue(ProgressMath.gardenCell(day: 25, firstWeekday: 6) == (column: 2, row: 4))
        XCTAssertTrue(ProgressMath.gardenCell(day: 30, firstWeekday: 6) == (column: 0, row: 5))
    }

    func testLeavesGrowWithTheCountUpToTheGoal() {
        XCTAssertEqual(ProgressMath.leafScale(count: 1, goal: 100), 0.505, accuracy: 1e-9)
        XCTAssertEqual(ProgressMath.leafScale(count: 50, goal: 100), 0.75, accuracy: 1e-9)
        XCTAssertEqual(ProgressMath.leafScale(count: 100, goal: 100), 1)
        XCTAssertEqual(ProgressMath.leafScale(count: 400, goal: 100), 1)
    }

    func testLeavesComeUpInTheOrderOfTheDays() {
        XCTAssertEqual(ProgressMath.leafGrowth(day: 1, daysInMonth: 30, grow: 0), 0)
        XCTAssertEqual(ProgressMath.leafGrowth(day: 30, daysInMonth: 30, grow: 0.5), 0) // not started yet
        XCTAssertGreaterThan(ProgressMath.leafGrowth(day: 1, daysInMonth: 30, grow: 0.15), 0)
        // Every leaf is fully grown at the end, after a slight overshoot on the way.
        for day in 1...30 { XCTAssertEqual(ProgressMath.leafGrowth(day: day, daysInMonth: 30, grow: 1), 1, accuracy: 1e-9) }
        let peak = stride(from: 0.0, through: 0.3, by: 0.01).map { ProgressMath.leafGrowth(day: 1, daysInMonth: 30, grow: $0) }.max()!
        XCTAssertGreaterThan(peak, 1)
        XCTAssertLessThan(peak, 1.2)
    }

    func testTallyCountsAMissedDayAsJustOneDay() {
        let t = ProgressMath.tally([120, 0, 40, 100, 0, 7], goal: 100)
        XCTAssertEqual(t.goal, 2)
        XCTAssertEqual(t.some, 2)
        XCTAssertEqual(t.missed, 2)
    }

    // MARK: History

    func testWeekLabelsAreTwoLetterWeekdaysEndingToday() {
        let labels = ProgressMath.historyLabels(days: 7, weekdaysShort: weekdays, now: date(2026, 11, 25), calendar: calendar)
        XCTAssertEqual(labels, ["Th", "Fr", "Sa", "Su", "Mo", "Tu", "We"])
    }

    func testMonthLabelsShowEveryFifthDayCountingBackFromToday() {
        let labels = ProgressMath.historyLabels(days: 30, weekdaysShort: weekdays, now: date(2026, 11, 25), calendar: calendar)
        XCTAssertEqual(labels.count, 30)
        XCTAssertEqual(labels.last, "25")
        XCTAssertEqual(labels[labels.count - 6], "20")
        XCTAssertEqual(labels[4], "31") // 31 October
        XCTAssertEqual(labels.filter { !$0.isEmpty }, ["31", "5", "10", "15", "20", "25"])
    }

    func testAverageIsRoundedDownAndChartTopIsTheGoalOrMore() {
        XCTAssertEqual(ProgressMath.average([100, 0, 33, 0, 0, 0, 0]), 19)
        XCTAssertEqual(ProgressMath.average([]), 0)
        XCTAssertEqual(ProgressMath.chartTop([10, 40], goal: 100), 100)
        XCTAssertEqual(ProgressMath.chartTop([10, 140], goal: 100), 140)
        XCTAssertEqual(ProgressMath.chartTop([0, 0], goal: 0), 1)
    }

    func testMonthNameIsATitleInTheLanguage() {
        let now = date(2026, 11, 25)
        XCTAssertEqual(ProgressMath.monthName(now, .english), "November")
        XCTAssertEqual(ProgressMath.monthName(now, .russian), "Ноябрь")
        XCTAssertEqual(ProgressMath.monthName(now, .turkish), "Kasım")
    }
}
