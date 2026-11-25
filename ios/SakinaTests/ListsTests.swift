import XCTest
@testable import Sakina

/// The Zikr list and My duas: the times for dua in words (Android's DuaTimes.clock, format and name) and the
/// forms' titles.
final class ListsTests: XCTestCase {
    private let baku = TimeZone(identifier: "Asia/Baku")!

    private func date(_ y: Int, _ m: Int, _ d: Int, _ h: Int, _ min: Int) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = baku
        return calendar.date(from: DateComponents(year: y, month: m, day: d, hour: h, minute: min))!
    }

    func testClockFollowsThePhonesHourStyle() {
        let time = date(2026, 11, 26, 5, 40)
        XCTAssertEqual(DuaTimes.clock(time, .english, twentyFourHour: true, timeZone: baku), "5:40")
        XCTAssertEqual(DuaTimes.clock(date(2026, 11, 26, 17, 5), .russian, twentyFourHour: true, timeZone: baku), "17:05")
        XCTAssertEqual(DuaTimes.clock(time, .english, twentyFourHour: false, timeZone: baku), "5:40 AM")
    }

    func testFormatIsARangeWhenSoon() {
        let w = DuaWindow(time: .lastThird, start: date(2026, 11, 26, 3, 12), end: date(2026, 11, 26, 5, 40))
        let now = date(2026, 11, 25, 22, 0)
        XCTAssertEqual(DuaTimes.format(w, .english, now: now, twentyFourHour: true, timeZone: baku), "3:12 – 5:40")
        XCTAssertEqual(DuaTimes.format(w, .english, now: now, startOnly: true, twentyFourHour: true, timeZone: baku), "3:12")
        // Already begun: still no weekday.
        XCTAssertEqual(DuaTimes.format(w, .english, now: date(2026, 11, 26, 4, 0), twentyFourHour: true, timeZone: baku),
                       "3:12 – 5:40")
    }

    func testFormatPutsTheWeekdayInFrontFrom20HoursAway() {
        let w = DuaWindow(time: .friday, start: date(2026, 11, 27, 16, 5), end: date(2026, 11, 27, 17, 5))
        let now = date(2026, 11, 25, 12, 0)
        XCTAssertEqual(DuaTimes.format(w, .english, now: now, twentyFourHour: true, timeZone: baku), "Fri, 16:05 – 17:05")
        XCTAssertEqual(DuaTimes.format(w, .russian, now: now, twentyFourHour: true, timeZone: baku), "Пт, 16:05 – 17:05")
        XCTAssertEqual(DuaTimes.format(w, .english, now: now, startOnly: true, twentyFourHour: true, timeZone: baku), "Fri, 16:05")
        // Exactly 20 hours away counts as far; a minute less as soon.
        let twenty = w.start.addingTimeInterval(-20 * 60 * 60)
        XCTAssertEqual(DuaTimes.format(w, .english, now: twenty, twentyFourHour: true, timeZone: baku), "Fri, 16:05 – 17:05")
        XCTAssertEqual(DuaTimes.format(w, .english, now: twenty.addingTimeInterval(60), twentyFourHour: true, timeZone: baku),
                       "16:05 – 17:05")
    }

    func testNameShowsTheAdhansPrayer() {
        let s = TranslationLanguage.english.s
        let start = date(2026, 11, 26, 17, 5)
        let adhan = DuaWindow(time: .adhan, start: start, end: start.addingTimeInterval(20 * 60), prayer: PrayerTimes.maghrib)
        XCTAssertEqual(DuaTimes.name(s, adhan), "\(s.duaTimeName(.adhan)) · Maghrib")
        XCTAssertEqual(DuaTimes.name(s, DuaWindow(time: .adhan, start: start, end: start)), s.duaTimeName(.adhan))
        XCTAssertEqual(DuaTimes.name(s, DuaWindow(time: .friday, start: start, end: start)), s.duaTimeName(.friday))
    }

    func testFormTitlesDropThePlus() {
        XCTAssertEqual(TranslationLanguage.english.s.addZikr.withoutPlus, "Add zikr")
        XCTAssertEqual(TranslationLanguage.english.s.addDua.withoutPlus, "Add dua")
        XCTAssertEqual("Dua".withoutPlus, "Dua")
    }
}
