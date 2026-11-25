import XCTest
@testable import Sakina

/// Settings' summaries and choices (SettingsLogic), with the same rules as Android's SettingsPage.kt.
final class SettingsTests: XCTestCase {
    private let en = TranslationLanguage.english.s
    private let ru = TranslationLanguage.russian.s

    private func hhmm(_ minute: Int) -> String { String(format: "%02d:%02d", minute / 60, minute % 60) }

    // MARK: Quiet hours

    func testDescribesTheDefaultPeriods() {
        XCTAssertEqual(SettingsLogic.describe(.defaultWork, en, time: hhmm), "Mon–Fri · 08:00–17:00")
        XCTAssertEqual(SettingsLogic.describe(.defaultSleep, en, time: hhmm), "Every day · 23:00–06:00")
        XCTAssertEqual(SettingsLogic.describe(.defaultSleep, ru, time: hhmm), "Каждый день · 23:00–06:00")
    }

    func testDescribesOtherDaysByName() {
        let period = QuietPeriod(enabled: true, days: 0b1000101, start: 9 * 60, end: 12 * 60) // Mon, Wed, Sun
        XCTAssertEqual(SettingsLogic.days(period, en), "Mon, Wed, Sun")
        XCTAssertEqual(SettingsLogic.days(QuietPeriod(enabled: true, days: 0, start: 0, end: 0), en), "")
    }

    func testTogglingADay() {
        let work = QuietPeriod.defaultWork
        let withSaturday = SettingsLogic.toggling(5, in: work)
        XCTAssertTrue(withSaturday.isDayOn(5))
        XCTAssertEqual(withSaturday.days, 0b0111111)
        let withoutMonday = SettingsLogic.toggling(0, in: work)
        XCTAssertFalse(withoutMonday.isDayOn(0))
        XCTAssertEqual(SettingsLogic.toggling(0, in: withoutMonday), work)
    }

    // MARK: Choices

    func testKeepsASavedValueThatIsNotAChoice() {
        XCTAssertEqual(SettingsLogic.including(100, in: SettingsLogic.goals), SettingsLogic.goals)
        XCTAssertEqual(SettingsLogic.including(70, in: SettingsLogic.goals), [33, 50, 70, 100, 200, 300, 500, 1000])
    }

    // MARK: Previews

    func testZikrPreviewPutsYourOwnFirstAndCutsAtThree() {
        let mine = Zikr(id: "mine", arabic: "سُبْحَانَ اللّٰهِ", transliteration: "", english: "", russian: "",
                        azerbaijani: "", turkish: "")
        let builtIn = Array(ZikrLibrary.builtIn.prefix(4))
        let preview = SettingsLogic.zikrPreview(custom: [mine], builtIn: builtIn) { $0.id != builtIn[1].id }
        let expected = [mine.arabic, builtIn[0].transliteration, builtIn[2].transliteration].joined(separator: " · ") + " …"
        XCTAssertEqual(preview, expected)
        XCTAssertEqual(SettingsLogic.zikrPreview(custom: [], builtIn: [builtIn[0]]) { _ in true }, builtIn[0].transliteration)
    }

    func testDuaPreviewIsOneShortLine() {
        XCTAssertNil(SettingsLogic.duaPreview([]))
        let short = Dua(id: "1", text: "  For my parents,\n\nforgiveness  ")
        XCTAssertEqual(SettingsLogic.duaPreview([short]), "For my parents, forgiveness")
        let long = Dua(id: "2", text: String(repeating: "word ", count: 20))
        let preview = SettingsLogic.duaPreview([long]) ?? ""
        XCTAssertTrue(preview.hasSuffix(" …"))
        XCTAssertLessThanOrEqual(preview.count, 44)
        let arabicOnly = Dua(id: "3", text: "", arabic: "رَبِّ زِدْنِي عِلْمًا")
        XCTAssertEqual(SettingsLogic.duaPreview([arabicOnly]), "رَبِّ زِدْنِي عِلْمًا")
    }

    // MARK: Coordinates

    func testReadsTypedCoordinates() {
        let baku = SettingsLogic.coordinates("40.4093", " 49,8671 ")
        XCTAssertEqual(baku?.latitude, 40.4093)
        XCTAssertEqual(baku?.longitude, 49.8671)
        XCTAssertEqual(SettingsLogic.coordinates("−33.9", "18.4")?.latitude, -33.9)
        XCTAssertNil(SettingsLogic.coordinates("91", "0"))
        XCTAssertNil(SettingsLogic.coordinates("0", "-181"))
        XCTAssertNil(SettingsLogic.coordinates("Baku", "49.8"))
        XCTAssertNil(SettingsLogic.coordinates("", ""))
    }

    func testNamesAPlaceByItsCoordinatesAsAndroidDoes() {
        XCTAssertEqual(SettingsLogic.coordinateName(40.4093, 49.8671), "40.409, 49.867")
        XCTAssertEqual(SettingsLogic.coordinateName(-33.9249, 18.4241), "-33.925, 18.424")
    }

    func testCoordinateForTheTextField() {
        XCTAssertEqual(SettingsLogic.coordinateText(nil), "")
        XCTAssertEqual(SettingsLogic.coordinateText(40.4093), "40.4093")
        XCTAssertEqual(SettingsLogic.coordinateText(55.75), "55.75")
        XCTAssertEqual(SettingsLogic.coordinateText(-12), "-12")
    }

    // MARK: New texts

    func testNewTextsExistInEveryLanguage() {
        for language in TranslationLanguage.allCases {
            XCTAssertFalse(language.notificationsTitle.isEmpty)
            XCTAssertFalse(language.openIphoneSettings.isEmpty)
            XCTAssertTrue(language.persistentBannerTip.contains("Sakina"))
            XCTAssertTrue(language.bedtimeAtHint("21:30").contains("21:30"))
            XCTAssertFalse(language.adhkarShowAs.isEmpty)
        }
        XCTAssertNotEqual(TranslationLanguage.russian.notificationsAllowed, TranslationLanguage.english.notificationsAllowed)
    }
}
