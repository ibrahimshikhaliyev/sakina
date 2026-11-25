import XCTest
@testable import Sakina

/// What the widgets show at a given moment, when they change by themselves, and what their buttons do.
final class WidgetTests: XCTestCase {
    private var store: Store!
    private var suite: String!
    private let calendar = Calendar.current

    override func setUp() {
        suite = "WidgetTests-\(UUID().uuidString)"
        store = Store(defaults: UserDefaults(suiteName: suite)!)
        store.quietWork = QuietPeriod(enabled: false, days: 0, start: 0, end: 0)
        store.quietSleep = QuietPeriod(enabled: false, days: 0, start: 0, end: 0)
    }

    override func tearDown() {
        UserDefaults.standard.removePersistentDomain(forName: suite)
    }

    private let noon = Calendar.current.date(bySettingHour: 12, minute: 0, second: 0, of: Date())!

    private func at(_ hour: Int, _ minute: Int = 0) -> Date {
        calendar.date(bySettingHour: hour, minute: minute, second: 0, of: noon)!
    }

    private func reminder(_ id: String, minutes: Int, zikr: String = "builtin.alhamdulillah") -> WaitingReminder {
        WaitingReminder(id: id, time: noon.addingTimeInterval(Double(minutes) * 60), zikr: zikr)
    }

    private func setBaku() {
        store.prayerLatitude = 40.4093
        store.prayerLongitude = 49.8671
        store.placeName = "Baku"
    }

    // MARK: Counts

    func testTodayCountIsZeroAfterMidnight() {
        store.recordDone(now: noon)
        store.recordDone(now: noon)
        XCTAssertEqual(WidgetSnapshot(store: store, now: noon).todayCount, 2)
        let tomorrow = noon.addingTimeInterval(24 * 3600)
        let next = WidgetSnapshot(store: store, now: tomorrow)
        XCTAssertEqual(next.todayCount, 0)
        XCTAssertEqual(next.week, [0, 0, 0, 0, 0, 2, 0]) // yesterday keeps its 2
    }

    func testAdhkarProgressStartsAgainOnANewDay() {
        let list = Adhkar.list(evening: false)
        store.saveProgress(.morning, [list[0].id: list[0].repeatCount])
        XCTAssertEqual(store.doneOf(.morning).done, 1)
        XCTAssertEqual(store.doneOf(.morning, now: Date().addingTimeInterval(24 * 3600)).done, 0)
    }

    // MARK: Reminders

    func testStatusPausedQuietNextAndNone() {
        XCTAssertEqual(WidgetSnapshot.status(store, noon), .none)
        store.plannedReminders = [reminder("a", minutes: 30), reminder("b", minutes: 60)]
        XCTAssertEqual(WidgetSnapshot.status(store, noon), .nextAt(noon.addingTimeInterval(30 * 60)))
        // Drawn ahead for after the first reminder: the next one is the second.
        XCTAssertEqual(WidgetSnapshot.status(store, noon.addingTimeInterval(31 * 60)), .nextAt(noon.addingTimeInterval(60 * 60)))
        store.quietWork = QuietPeriod(enabled: true, days: 0b1111111, start: 11 * 60, end: 13 * 60)
        XCTAssertEqual(WidgetSnapshot.status(store, noon), .quietUntil(at(13)))
        let until = Date().addingTimeInterval(3 * 3600)
        store.pausedUntil = until
        XCTAssertEqual(WidgetSnapshot.status(store, Date()), .pausedUntil(until))
        XCTAssertTrue(WidgetSnapshot.status(store, Date()).isPaused)
        XCTAssertFalse(WidgetSnapshot.status(store, until.addingTimeInterval(1)).isPaused) // drawn ahead: the pause is over
        store.pausedUntil = .distantFuture
        XCTAssertEqual(WidgetSnapshot.status(store, Date()), .paused)
    }

    func testAReminderIsPendingOnlyIfNotificationsAreAllowed() {
        store.plannedReminders = [reminder("a", minutes: -10)]
        XCTAssertFalse(WidgetSnapshot(store: store, now: noon).reminderPending)
        store.notificationsAllowed = true
        let data = WidgetSnapshot(store: store, now: noon)
        XCTAssertTrue(data.reminderPending)
        XCTAssertEqual(data.zikr.id, "builtin.alhamdulillah") // the zikr of the reminder that came
        XCTAssertFalse(WidgetSnapshot(store: store, now: noon.addingTimeInterval(-20 * 60)).reminderPending)
    }

    func testDoneAnswersTheLatestReminderAndCountsOne() {
        store.notificationsAllowed = true
        store.addWaiting(reminder("old", minutes: -60))
        store.plannedReminders = [reminder("a", minutes: -10, zikr: "builtin.allahu-akbar"), reminder("b", minutes: 20)]
        store.noteUnanswered()
        XCTAssertEqual(WidgetActions.done(store: store, now: noon), 1)
        XCTAssertEqual(store.plannedReminders.map(\.id), ["b"]) // "a" was answered: Today won't ask about it
        XCTAssertEqual(store.waitingReminders.map(\.id), ["old"])
        XCTAssertEqual(store.lastZikrID, "builtin.allahu-akbar")
        XCTAssertEqual(store.unansweredToday, 0)
        XCTAssertEqual(WidgetActions.done(store: store, now: noon), 2) // answers "old"
        XCTAssertTrue(store.waitingReminders.isEmpty)
        XCTAssertEqual(WidgetActions.done(store: store, now: noon), 3) // nothing waiting: just counts
        XCTAssertEqual(store.plannedReminders.map(\.id), ["b"])
    }

    // MARK: Prayer times

    func testNextAndCurrentPrayerThroughTheDay() throws {
        setBaku()
        let times = try XCTUnwrap(store.prayerTimes(on: noon))
        func prayer(_ date: Date) -> WidgetSnapshot.Prayer? { WidgetSnapshot.prayer(store, date, calendar) }

        let beforeFajr = try XCTUnwrap(prayer(times[PrayerTimes.fajr].addingTimeInterval(-60)))
        XCTAssertEqual(beforeFajr.next, PrayerTimes.fajr)
        XCTAssertEqual(beforeFajr.current, PrayerTimes.isha)

        let afterFajr = try XCTUnwrap(prayer(times[PrayerTimes.fajr].addingTimeInterval(60)))
        XCTAssertEqual(afterFajr.next, PrayerTimes.dhuhr)
        XCTAssertEqual(afterFajr.current, PrayerTimes.fajr)

        let afterSunrise = try XCTUnwrap(prayer(times[PrayerTimes.sunrise].addingTimeInterval(60)))
        XCTAssertEqual(afterSunrise.next, PrayerTimes.dhuhr)
        XCTAssertNil(afterSunrise.current)

        let afterAsr = try XCTUnwrap(prayer(times[PrayerTimes.asr].addingTimeInterval(60)))
        XCTAssertEqual(afterAsr.next, PrayerTimes.maghrib)
        XCTAssertEqual(afterAsr.current, PrayerTimes.asr)

        // After Isha: tomorrow's times, and Fajr is next.
        let afterIsha = try XCTUnwrap(prayer(times[PrayerTimes.isha].addingTimeInterval(60)))
        XCTAssertEqual(afterIsha.next, PrayerTimes.fajr)
        XCTAssertEqual(afterIsha.current, PrayerTimes.isha)
        XCTAssertGreaterThan(afterIsha.times[PrayerTimes.fajr], times[PrayerTimes.isha])
        XCTAssertEqual(afterIsha.place, "Baku")
    }

    func testNoPrayerWithoutALocation() {
        XCTAssertNil(WidgetSnapshot(store: store, now: noon).prayer)
        XCTAssertEqual(WidgetKind.prayer.link(WidgetSnapshot(store: store, now: noon)), WidgetLink.prayerSettings)
    }

    // MARK: When the widgets change by themselves

    func testChangeDatesAreComingSortedAndIncludeTheMoments() throws {
        setBaku()
        store.plannedReminders = [reminder("a", minutes: 30)]
        let dates = WidgetSnapshot.changeDates(store: store, now: noon, calendar: calendar)
        XCTAssertFalse(dates.isEmpty)
        XCTAssertEqual(dates, dates.sorted())
        XCTAssertEqual(Set(dates).count, dates.count)
        XCTAssertTrue(dates.allSatisfy { $0 > noon })
        let times = try XCTUnwrap(store.prayerTimes(on: noon))
        func has(_ date: Date) -> Bool { dates.contains(date.addingTimeInterval(1)) }
        XCTAssertTrue(has(times[PrayerTimes.maghrib]))
        XCTAssertTrue(has(times[PrayerTimes.isha]))
        XCTAssertTrue(has(calendar.startOfDay(for: noon.addingTimeInterval(24 * 3600)))) // midnight
        XCTAssertTrue(has(noon.addingTimeInterval(30 * 60))) // the planned reminder
        // At each of them the next prayer has already changed.
        let afterMaghrib = try XCTUnwrap(WidgetSnapshot.prayer(store, times[PrayerTimes.maghrib].addingTimeInterval(1), calendar))
        XCTAssertEqual(afterMaghrib.next, PrayerTimes.isha)
    }

    // MARK: The Tasbih widget

    func testTasbihWidgetRunsThroughThePartsAndCountsTowardsToday() {
        for _ in 0..<32 { WidgetActions.tasbihTap(store: store, now: noon) }
        var t = WidgetSnapshot.tasbih(store, noon)
        XCTAssertEqual([t.step, t.count, t.target], [0, 32, 33])
        XCTAssertEqual(t.zikr?.id, "builtin.subhanallah")
        WidgetActions.tasbihTap(store: store, now: noon)
        t = WidgetSnapshot.tasbih(store, noon)
        XCTAssertEqual([t.step, t.count, t.target], [1, 0, 33])
        XCTAssertEqual(t.zikr?.id, "builtin.alhamdulillah")
        for _ in 0..<67 { WidgetActions.tasbihTap(store: store, now: noon) }
        t = WidgetSnapshot.tasbih(store, noon)
        XCTAssertTrue(t.finished)
        XCTAssertEqual(t.count, 100)
        XCTAssertEqual(t.fraction, 1)
        XCTAssertEqual(store.todayCount(now: noon), 100)
        // A tap after finishing starts a new round and counts nothing.
        WidgetActions.tasbihTap(store: store, now: noon)
        t = WidgetSnapshot.tasbih(store, noon)
        XCTAssertFalse(t.finished)
        XCTAssertEqual([t.step, t.count], [0, 0])
        XCTAssertEqual(store.todayCount(now: noon), 100)
    }

    func testTasbihWidgetStartsAgainAfterHalfAnHourAndOnReset() {
        for _ in 0..<5 { WidgetActions.tasbihTap(store: store, now: noon) }
        XCTAssertEqual(WidgetSnapshot.tasbih(store, noon.addingTimeInterval(29 * 60)).count, 5)
        XCTAssertEqual(WidgetSnapshot.tasbih(store, noon.addingTimeInterval(31 * 60)).count, 0)
        // The widget is redrawn when the round starts again.
        XCTAssertTrue(WidgetSnapshot.changeDates(store: store, now: noon).contains(noon.addingTimeInterval(30 * 60 + 1)))
        WidgetActions.tasbihTap(store: store, now: noon.addingTimeInterval(31 * 60))
        XCTAssertEqual(WidgetSnapshot.tasbih(store, noon.addingTimeInterval(31 * 60)).count, 1)
        WidgetActions.tasbihReset(store: store, now: noon.addingTimeInterval(32 * 60))
        XCTAssertEqual(WidgetSnapshot.tasbih(store, noon.addingTimeInterval(32 * 60)).count, 0)
    }

    func testTasbihWidgetFollowsTheChosenOrder() {
        store.tasbihAkbarFirst = true
        let t = WidgetSnapshot.tasbih(store, noon)
        XCTAssertEqual(t.zikr?.id, "builtin.allahu-akbar")
        XCTAssertEqual(t.target, 34)
    }

    // MARK: The list of widgets and their links

    func testEveryWidgetHasANameADescriptionAndSizesInEveryLanguage() {
        for language in TranslationLanguage.allCases {
            XCTAssertEqual(language.s.widgets.count, WidgetKind.allCases.count)
            for kind in WidgetKind.allCases {
                XCTAssertFalse(kind.name(language).isEmpty)
                XCTAssertFalse(kind.about(language).isEmpty)
                XCTAssertFalse(language.widgetSizes(kind).isEmpty)
                XCTAssertFalse(kind.families.isEmpty)
            }
        }
        XCTAssertEqual(WidgetKind.zikr.name(.english), "Current zikr")
        XCTAssertEqual(WidgetKind.status.name(.english), "Reminders")
    }

    func testWidgetLinksOpenTheRightPlace() {
        let router = AppRouter()
        router.open(url: WidgetLink.tasbih)
        XCTAssertEqual(router.tab, .tasbih)
        router.open(url: WidgetLink.adhkar(.evening))
        XCTAssertEqual(router.tab, .adhkar)
        XCTAssertEqual(router.adhkarSet, .evening)
        router.open(url: WidgetLink.prayerSettings)
        XCTAssertEqual(router.tab, .settings)
        XCTAssertEqual(router.settingsSection, "prayer")
        router.open(url: WidgetLink.progress)
        XCTAssertEqual(router.tab, .progress)
        router.open(url: WidgetLink.reminders)
        XCTAssertEqual(router.tab, .today)
        XCTAssertTrue(router.pauseAsked) // Today shows the choice once the app is in front
        router.tab = .settings
        router.open(url: URL(string: "https://example.com/tasbih")!) // not ours: nothing happens
        XCTAssertEqual(router.tab, .settings)
    }
}
