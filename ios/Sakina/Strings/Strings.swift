import Foundation

/**
 * Every word the app shows, in English (StringsEn.swift), Russian (StringsRu.swift), Azerbaijani (StringsAz.swift)
 * and Turkish (StringsTr.swift). The interface follows the Language setting. Strings is a protocol with no default
 * implementations, so a missing translation is a compile error.
 * Ported from the Android app's Strings.kt: same members, same order, same texts.
 */
protocol Strings: Sendable {
    // Common
    var done: String { get }
    var skip: String { get }
    var cancel: String { get }
    var save: String { get }
    var add: String { get }
    var delete: String { get }
    var allow: String { get }
    var back: String { get }
    var off: String { get }
    var settings: String { get }
    func today(_ count: Int) -> String
    func todayOfGoal(_ count: Int, goal: Int) -> String
    func ofGoal(_ count: Int, goal: Int) -> String
    var quote: String { get }
    var weekdaysShort: [String] { get } // Monday first
    var everyDay: String { get }
    var weekdays: String { get }
    func minutes(_ n: Int) -> String
    func days(_ n: Int) -> String
    func zikrCount(_ n: Int) -> String

    // Main screen
    var todayTitle: String { get }
    func allTime(_ n: Int) -> String
    func thisMonth(_ active: Int, days: Int) -> String // "This month: 18 of 20 days"
    func daysOf(_ active: Int, days: Int) -> String // "18 of 20 days"
    var welcomeBack: String { get }
    var goalReached: String { get }
    var paused: String { get }
    func pausedUntil(_ time: String) -> String
    func quietUntil(_ time: String) -> String
    func nextAt(_ time: String) -> String
    var tip: String { get }
    var remindNow: String { get }
    var pause: String { get }
    var resume: String { get }
    var pauseTitle: String { get }
    var pause30: String { get }
    var pause60: String { get }
    var pauseForever: String { get }
    var tasbihCounter: String { get }
    var tasbihCounterHint: String { get }
    var morningAdhkar: String { get }
    var eveningAdhkar: String { get }
    var adhkarHint: String { get }
    var prayerTimes: String { get }
    var prayerNames: [String] { get } // Fajr, Sunrise, Dhuhr, Asr, Maghrib, Isha
    var setUpPrayer: String { get }
    var setUpPrayerHint: String { get }
    var history: String { get }
    var last7: String { get }
    var last30: String { get }
    func averagePerDay(_ n: Int) -> String
    var notificationsOffTitle: String { get }
    var notificationsOffBody: String { get }
    var turnOn: String { get }
    var fullScreenTitle: String { get }
    var fullScreenBody: String { get }
    var batteryTitle: String { get }
    var batteryBody: String { get }

    // Settings
    var sectionReminders: String { get }
    var interval: String { get }
    func intervalValue(_ minutes: Int) -> String
    var randomInterval: String { get }
    var lockedInterval: String { get }
    var lockedSame: String { get }
    var alert: String { get }
    var alertSound: String { get }
    var alertVibrate: String { get }
    var alertSilent: String { get }
    var stayOnScreen: String { get }
    var stayOnScreenHint: String { get }
    var mindfulDone: String { get }
    var mindfulDoneHint: String { get }
    var fridaySalawat: String { get }
    var fridaySalawatHint: String { get }
    var sectionQuiet: String { get }
    var quietHint: String { get }
    var quietWork: String { get }
    var quietSleep: String { get }
    var changeHours: String { get }
    var start: String { get }
    var end: String { get }
    var daysTitle: String { get }
    var sectionGoal: String { get }
    var dailyGoal: String { get }
    var sectionZikr: String { get }
    var zikrList: String { get }
    func zikrInReminders(_ enabled: Int, total: Int) -> String
    var language: String { get }
    var sectionPrayer: String { get }
    var location: String { get }
    var locationNotSet: String { get }
    var useMyLocation: String { get }
    var enterCoordinates: String { get }
    var latitude: String { get }
    var longitude: String { get }
    var locationFailed: String { get }
    var method: String { get }
    var asr: String { get }
    var asrStandard: String { get }
    var asrHanafi: String { get }
    var pauseForNamaz: String { get }
    var tasbihAfterNamaz: String { get }
    var tasbihAfterNamazHint: String { get }

    // Azan
    var adhan: String { get }
    var adhanAllPrayers: String { get }
    var adhanPrayersTitle: String { get }
    var adhanSound: String { get }
    var adhanBuiltIn: String { get }
    var adhanFromPhone: String { get }
    var adhanFajrSound: String { get }
    var adhanSameAsOthers: String { get }
    var adhanFajrHint: String { get }
    var adhanThroughSilent: String { get }
    var adhanThroughSilentHint: String { get }
    var adhanListen: String { get }
    var adhanNeedsLocation: String { get }
    func adhanTitle(_ prayer: String) -> String
    func adhanText(_ prayer: String) -> String
    var stop: String { get }
    var channelAdhan: String { get }
    var channelAdhanHint: String { get }

    // Qibla
    var qibla: String { get }
    var qiblaNeedsLocation: String { get }
    var qiblaSetLocation: String { get }
    var qiblaFromNorth: String { get }
    var qiblaToMakkah: String { get }
    var qiblaFacing: String { get }
    func qiblaTurn(_ right: Bool, degrees: Int) -> String
    var qiblaHoldFlat: String { get }
    var qiblaCalibrate: String { get }
    var qiblaNoCompassTitle: String { get }
    func qiblaNoCompass(_ degrees: Int) -> String
    var compassPoints: [String] { get } // N, E, S, W
    func km(_ n: Int) -> String
    func qiblaSummary(_ degrees: Int, km: Int) -> String
    var sectionAdhkar: String { get }
    var adhkarReminders: String { get }
    var morning: String { get }
    var evening: String { get }

    // Zikr list
    var zikrListHint: String { get }
    var addZikr: String { get }
    var myZikr: String { get }
    var builtIn: String { get }
    var noZikrYet: String { get }
    var editZikr: String { get }
    var arabic: String { get }
    var transliteration: String { get }
    func meaningIn(_ language: TranslationLanguage) -> String // label of a zikr's meaning field
    var formHint: String { get }
    var formError: String { get }
    var deleteTitle: String { get }
    func deleteMessage(_ name: String) -> String
    var export: String { get }
    var `import`: String { get }
    var nothingToExport: String { get }
    func imported(_ n: Int) -> String
    var importFailed: String { get }
    var exported: String { get }

    // Tasbih
    var tasbih: String { get }
    var afterNamaz: String { get }
    var freeCount: String { get }
    var order: String { get }
    var subhanFirst: String { get }
    var akbarFirst: String { get }
    var target: String { get }
    var noTarget: String { get }
    var tapAnywhere: String { get }
    var reset: String { get }
    var tasbihComplete: String { get }

    // Adhkar
    var tapCard: String { get }
    var oneByOne: String { get }
    var asList: String { get }
    var previous: String { get }
    var next: String { get }
    var tapOrVolume: String { get }
    func times(_ n: Int) -> String
    var adhkarComplete: String { get }

    // Notifications
    var channelReminders: String { get }
    var channelVibrate: String { get }
    var channelSilent: String { get }
    var channelOther: String { get }
    var tasbihNotifTitle: String { get }
    var tasbihNotifText: String { get }
    var openCounter: String { get }
    var adhkarNotifText: String { get }

    // Appearance
    var sectionAppearance: String { get }
    func themeHint(_ theme: AppTheme) -> String

    // Widgets, shortcuts and the quick panel button
    var widgetDescription: String { get }
    var nextAtLabel: String { get } // followed by a time
    var pausedUntilLabel: String { get }
    var quietUntilLabel: String { get }
    var nextPrayer: String { get }
    func inTime(_ time: String) -> String
    var sectionWidgets: String { get }
    var widgets: [(String, String)] { get } // name to description, in Widgets.Kind order
    var widgetsHint: String { get }
    var widgetsManual: String { get }
    var tileLabel: String { get }
    var tileAdd: String { get }
    var tileAddHint: String { get }

    // v2.3: wird, sunnah moments, Islamic calendar, fatigue guard, virtues, pause before apps
    var fatigueNote: String { get }
    var remindAsUsual: String { get }
    var wird: String { get }
    var wirdComplete: String { get }
    func wirdProgress(_ done: Int, total: Int) -> String
    var sleepAdhkar: String { get }
    var sleepAdhkarHint: String { get }
    var islamicCalendar: String { get }
    func inDays(_ n: Int) -> String
    var thisMonthTitle: String { get }
    var gardenHint: String { get }
    var bedtimeTitle: String { get }
    var bedtimeText: String { get }
    var open: String { get }
    func tomorrowIs(_ name: String) -> String
    var momentLeavingTitle: String { get }
    var momentComingTitle: String { get }
    var momentRidingTitle: String { get }
    func pauseBefore(_ app: String) -> String
    var zikrTime: String { get }
    func pauseHint(_ n: Int) -> String
    var notNow: String { get }
    func continueTo(_ app: String) -> String
    func closedToday(_ n: Int) -> String
    var showVirtues: String { get }
    var showVirtuesHint: String { get }
    var lessWhenBusy: String { get }
    var lessWhenBusyHint: String { get }
    var adhkarTiming: String { get }
    var adhkarAfterPrayer: String { get }
    var adhkarFixed: String { get }
    var adhkarNeedsLocation: String { get }
    func afterFajr(_ minutes: Int) -> String
    func afterAsr(_ minutes: Int) -> String
    var wirdReminder: String { get }
    func wirdReminderHint(_ time: String) -> String
    var reminderTime: String { get }
    var sectionMoments: String { get }
    var momentsHint: String { get }
    var momentHome: String { get }
    func homeWifiIs(_ name: String) -> String
    var momentHomeHint: String { get }
    var homeWifiChange: String { get }
    var momentCar: String { get }
    func carIs(_ name: String) -> String
    var momentCarHint: String { get }
    var momentBedtime: String { get }
    func momentBedtimeHint(_ time: String) -> String
    var bedtimeFrom: String { get }
    var sectionCalendar: String { get }
    var hijriAdjust: String { get }
    func daysOffset(_ n: Int) -> String
    var hijriAdjustHint: String { get }
    var fastingReminders: String { get }
    func fastingRemindersHint(_ time: String) -> String
    var mondayThursday: String { get }
    var mondayThursdayHint: String { get }
    var specialZikr: String { get }
    var specialZikrHint: String { get }
    var sectionAppPause: String { get }
    var appPause: String { get }
    var appPauseHint: String { get }
    var appPauseApps: String { get }
    var appPauseTimes: String { get }
    func timesCount(_ n: Int) -> String
    var appPauseNone: String { get }
    var appPauseSetupTitle: String { get }
    var appPauseSetupShort: String { get }
    var appPauseUsageBody: String { get }
    var appPauseOverlayBody: String { get }
    func appPauseWatching(_ apps: String) -> String
    var openSettings: String { get }
    var appInfo: String { get }
    var usageAccessName: String { get }
    var overlayName: String { get }
    var appPauseBlockedTitle: String { get }
    func appPauseBlocked(_ what: String) -> String
    var tryAgain: String { get }
    var permissionMissing: String { get }
    var homePermissionBody: String { get }
    var proceed: String { get }
    var homeBackgroundBody: String { get }
    var homeNoWifi: String { get }
    func homeConfirm(_ wifi: String) -> String
    var noBluetoothDevices: String { get }
    var chooseCar: String { get }

    // Main screen tabs and the Night & Gold screens
    var tabAdhkar: String { get }
    var tabProgress: String { get }
    func ofGoalToday(_ goal: Int) -> String
    var statToday: String { get }
    var statThisMonth: String { get }
    var statGoalDays: String { get }
    var statAllTime: String { get }
    var todaysAdhkar: String { get }
    var badgeNow: String { get }
    func durationShort(_ minutes: Int) -> String
    var wirdShort: String { get }
    var sleepShort: String { get }
    var swipeHint: String { get }
    func round(_ n: Int) -> String
    var counted: String { get }
    var mashaAllah: String { get }
    var legendGoal: String { get }
    var legendSome: String { get }
    var legendMissed: String { get }
    func goalLine(_ goal: Int) -> String
    var countOne: String { get }
    var undoOne: String { get }
    func hijriYear(_ year: Int) -> String
    var freeVerseMeaning: String { get }

    // Feature tour and daily tips (Tour.kt)
    var tourLabel: String { get }
    var tipLabel: String { get }
    var tourClose: String { get }
    var tourNext: String { get }
    var tourStart: String { get }
    var tipTry: String { get }
    func tipCount(_ n: Int, total: Int) -> String
    var tourReminderTitle: String { get }
    var tourReminderBody: String { get }
    var tourDayTitle: String { get }
    var tourDayBody: String { get }
    var tourAppTitle: String { get }
    func tourAppBody(_ tabs: [String]) -> String
    var tipAppPauseTitle: String { get }
    var tipAppPauseBody: String { get }
    var tipMomentsTitle: String { get }
    var tipMomentsBody: String { get }
    var tipAdhkarTitle: String { get }
    var tipAdhkarBody: String { get }
    var tipPrayerTitle: String { get }
    var tipPrayerBody: String { get }
    var tipCalendarTitle: String { get }
    var tipCalendarBody: String { get }
    var tipWidgetsTitle: String { get }
    var tipWidgetsBody: String { get }
    var featuresSection: String { get }
    var featuresRow: String { get }
    // The app's motto and version, at the foot of Settings
    var motto: String { get }
    func versionLine(_ version: String) -> String
    func featuresRowHint(_ count: Int) -> String

    // Share
    var share: String { get }
    var shareTitle: String { get }
    var shareFailed: String { get }
    var sharePost: String { get }
    var shareStory: String { get }
    var shareArabicOnly: String { get }
    var shareSaved: String { get }
    var shareSaveFailed: String { get }

    // My duas and times for dua
    var myDuas: String { get }
    var addDua: String { get }
    var editDua: String { get }
    var duasIntro: String { get }
    var timesForDua: String { get }
    func duaTimeName(_ time: DuaTime) -> String
    func duaTimeShort(_ time: DuaTime) -> String
    func duaTimeWhen(_ time: DuaTime) -> String
    func duaNotifText(_ time: DuaTime) -> String
    func duaNotifYours(_ n: Int) -> String
    func duaUntil(_ time: String) -> String
    func duaNow(_ name: String, until: String) -> String
    func duaNext(_ name: String, at: String) -> String
    func duaAdhanNext(_ prayer: String, at: String) -> String
    func duaCount(_ n: Int) -> String
    var duaReminders: String { get }
    var duaNeedsLocationTitle: String { get }
    var duaNeedsLocation: String { get }
    var duaNeedsLocationShort: String { get }
    var duaEmpty: String { get }
    var duasAnswered: String { get }
    func answeredOn(_ date: String) -> String
    var suggestedDuas: String { get }
    var suggestedDuasHint: String { get }
    var duaAdded: String { get }
    var duaText: String { get }
    var duaTextHint: String { get }
    var duaArabic: String { get }
    var duaAnsweredSwitch: String { get }
    var duaAnsweredHint: String { get }
    var duaFormError: String { get }
    var duaDeleteMessage: String { get }
    var duaFridayHint: String { get }
    var duaLastThirdHint: String { get }
    var duaAdhanHint: String { get }
    var channelDua: String { get }
    var channelDuaQuiet: String { get }
    var tipDuaTitle: String { get }
    var tipDuaBody: String { get }
}

/** Russian plural: 1 минута, 2 минуты, 5 минут. */
func ruPlural(_ n: Int, one: String, few: String, many: String) -> String {
    let m10 = n % 10
    let m100 = n % 100
    if m10 == 1 && m100 != 11 { return one }
    if (2...4).contains(m10) && !(12...14).contains(m100) { return few }
    return many
}

/// Kotlin's `replaceFirstChar { it.lowercase(locale) }`: the first letter in lower case, the rest unchanged.
/// Without a locale, lower case is the same in every language (Kotlin's `Char.lowercase()`).
func lowercasedFirst(_ text: String, locale: Locale? = nil) -> String {
    guard let first = text.first else { return text }
    return String(first).lowercased(with: locale) + text.dropFirst()
}

/// Kotlin's `String.format(locale, "%,d", n)`: the number with the locale's thousands separator, every 3 digits.
func groupedNumber(_ n: Int, locale: Locale) -> String {
    let separator = locale.groupingSeparator ?? ","
    var digits = Array(String(n.magnitude))
    var groups: [String] = []
    while digits.count > 3 {
        groups.insert(String(digits.suffix(3)), at: 0)
        digits.removeLast(3)
    }
    groups.insert(String(digits), at: 0)
    return (n < 0 ? "-" : "") + groups.joined(separator: separator)
}

extension TranslationLanguage {
    /// All interface text in this language.
    var s: Strings {
        switch self {
        case .english: return Self.englishStrings
        case .russian: return Self.russianStrings
        case .azerbaijani: return Self.azerbaijaniStrings
        case .turkish: return Self.turkishStrings
        }
    }

    // One instance each, so reading `language.s` doesn't copy every text.
    private static let englishStrings: Strings = EnglishStrings()
    private static let russianStrings: Strings = RussianStrings()
    private static let azerbaijaniStrings: Strings = AzerbaijaniStrings()
    private static let turkishStrings: Strings = TurkishStrings()
}
