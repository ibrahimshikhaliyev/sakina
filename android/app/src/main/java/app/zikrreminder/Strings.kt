package app.zikrreminder

/**
 * Every word the app shows, in English, Russian (here), Azerbaijani (StringsAz.kt) and Turkish (StringsTr.kt).
 * The interface follows the Language setting. Strings is abstract, so a missing translation is a compile error.
 */
abstract class Strings {
    // Common
    abstract val done: String
    abstract val skip: String
    abstract val cancel: String
    abstract val save: String
    abstract val add: String
    abstract val delete: String
    abstract val allow: String
    abstract val back: String
    abstract val off: String
    abstract val settings: String
    abstract fun today(count: Int): String
    abstract fun todayOfGoal(count: Int, goal: Int): String
    abstract fun ofGoal(count: Int, goal: Int): String
    abstract val quote: String
    abstract val weekdaysShort: List<String> // Monday first
    abstract val everyDay: String
    abstract val weekdays: String
    abstract fun minutes(n: Int): String
    abstract fun days(n: Int): String
    abstract fun zikrCount(n: Int): String

    // Main screen
    abstract val todayTitle: String
    abstract fun allTime(n: Int): String
    abstract fun thisMonth(active: Int, days: Int): String // "This month: 18 of 20 days"
    abstract fun daysOf(active: Int, days: Int): String // "18 of 20 days"
    abstract val welcomeBack: String
    abstract val goalReached: String
    abstract val paused: String
    abstract fun pausedUntil(time: String): String
    abstract fun quietUntil(time: String): String
    abstract fun nextAt(time: String): String
    abstract val tip: String
    abstract val remindNow: String
    abstract val pause: String
    abstract val resume: String
    abstract val pauseTitle: String
    abstract val pause30: String
    abstract val pause60: String
    abstract val pauseForever: String
    abstract val tasbihCounter: String
    abstract val tasbihCounterHint: String
    abstract val morningAdhkar: String
    abstract val eveningAdhkar: String
    abstract val adhkarHint: String
    abstract val prayerTimes: String
    abstract val prayerNames: List<String> // Fajr, Sunrise, Dhuhr, Asr, Maghrib, Isha
    abstract val setUpPrayer: String
    abstract val setUpPrayerHint: String
    abstract val history: String
    abstract val last7: String
    abstract val last30: String
    abstract fun averagePerDay(n: Int): String
    abstract val notificationsOffTitle: String
    abstract val notificationsOffBody: String
    abstract val turnOn: String
    abstract val fullScreenTitle: String
    abstract val fullScreenBody: String
    abstract val batteryTitle: String
    abstract val batteryBody: String

    // Settings
    abstract val sectionReminders: String
    abstract val interval: String
    abstract fun intervalValue(minutes: Int): String
    abstract val randomInterval: String
    abstract val lockedInterval: String
    abstract val lockedSame: String
    abstract val alert: String
    abstract val alertSound: String
    abstract val alertVibrate: String
    abstract val alertSilent: String
    abstract val stayOnScreen: String
    abstract val stayOnScreenHint: String
    abstract val mindfulDone: String
    abstract val mindfulDoneHint: String
    abstract val answerLater: String
    abstract val answerLaterHint: String
    abstract fun waitingTitle(n: Int): String
    abstract fun waitingQuestion(n: Int): String
    abstract fun waitingYes(n: Int): String
    abstract val waitingNo: String
    abstract val waitingSome: String
    abstract val waitingHint: String
    abstract val fridaySalawat: String
    abstract val fridaySalawatHint: String
    abstract val sectionQuiet: String
    abstract val quietHint: String
    abstract val quietWork: String
    abstract val quietSleep: String
    abstract val changeHours: String
    abstract val start: String
    abstract val end: String
    abstract val daysTitle: String
    abstract val sectionGoal: String
    abstract val dailyGoal: String
    abstract val goalCustom: String // the last choice in the goal list: type any number
    abstract val goalCustomHint: String
    abstract val sectionZikr: String
    abstract val zikrList: String
    abstract fun zikrInReminders(enabled: Int, total: Int): String
    abstract val language: String
    abstract val sectionPrayer: String
    abstract val location: String
    abstract val locationNotSet: String
    abstract val useMyLocation: String
    abstract val enterCoordinates: String
    abstract val latitude: String
    abstract val longitude: String
    abstract val locationFailed: String
    abstract val method: String
    abstract val asr: String
    abstract val asrStandard: String
    abstract val asrHanafi: String
    abstract val pauseForNamaz: String
    abstract val tasbihAfterNamaz: String
    abstract val tasbihAfterNamazHint: String

    // Azan
    abstract val adhan: String
    abstract val adhanAllPrayers: String
    abstract val adhanPrayersTitle: String
    abstract val adhanSound: String
    abstract val adhanBuiltIn: String
    abstract val adhanFromPhone: String
    abstract val adhanFajrSound: String
    abstract val adhanSameAsOthers: String
    abstract val adhanFajrHint: String
    abstract val adhanThroughSilent: String
    abstract val adhanThroughSilentHint: String
    abstract val adhanListen: String
    abstract val adhanNeedsLocation: String
    abstract fun adhanTitle(prayer: String): String
    abstract fun adhanText(prayer: String): String
    abstract val stop: String
    abstract val channelAdhan: String
    abstract val channelAdhanHint: String

    // Qibla
    abstract val qibla: String
    abstract val qiblaNeedsLocation: String
    abstract val qiblaSetLocation: String
    abstract val qiblaFromNorth: String
    abstract val qiblaToMakkah: String
    abstract val qiblaFacing: String
    abstract fun qiblaTurn(right: Boolean, degrees: Int): String
    abstract val qiblaHoldFlat: String
    abstract val qiblaCalibrate: String
    abstract val qiblaNoCompassTitle: String
    abstract fun qiblaNoCompass(degrees: Int): String
    abstract val compassPoints: List<String> // N, E, S, W
    abstract fun km(n: Int): String
    abstract fun qiblaSummary(degrees: Int, km: Int): String
    abstract val sectionAdhkar: String
    abstract val adhkarReminders: String
    abstract val morning: String
    abstract val evening: String

    // Zikr list
    abstract val zikrListHint: String
    abstract val addZikr: String
    abstract val myZikr: String
    abstract val builtIn: String
    abstract val noZikrYet: String
    abstract val editZikr: String
    abstract val arabic: String
    abstract val transliteration: String
    abstract fun meaningIn(language: TranslationLanguage): String // label of a zikr's meaning field
    abstract val formHint: String
    abstract val formError: String
    abstract val deleteTitle: String
    abstract fun deleteMessage(name: String): String
    abstract val export: String
    abstract val import: String
    abstract val nothingToExport: String
    abstract fun imported(n: Int): String
    abstract val importFailed: String
    abstract val exported: String

    // Tasbih
    abstract val tasbih: String
    abstract val afterNamaz: String
    abstract val freeCount: String
    abstract val order: String
    abstract val subhanFirst: String
    abstract val akbarFirst: String
    abstract val target: String
    abstract val noTarget: String
    abstract val tapAnywhere: String
    abstract val reset: String
    abstract val tasbihComplete: String

    // Adhkar
    abstract val tapCard: String
    abstract val oneByOne: String
    abstract val asList: String
    abstract val previous: String
    abstract val next: String
    abstract val tapOrVolume: String
    abstract fun times(n: Int): String
    abstract val adhkarComplete: String

    // Notifications
    abstract val channelReminders: String
    abstract val channelVibrate: String
    abstract val channelSilent: String
    abstract val channelOther: String
    abstract val tasbihNotifTitle: String
    abstract val tasbihNotifText: String
    abstract val openCounter: String
    abstract val adhkarNotifText: String

    // Appearance
    abstract val sectionAppearance: String
    abstract fun themeHint(theme: AppTheme): String

    // Widgets, shortcuts and the quick panel button
    abstract val widgetDescription: String
    abstract val nextAtLabel: String // followed by a time
    abstract val pausedUntilLabel: String
    abstract val quietUntilLabel: String
    abstract val nextPrayer: String
    abstract fun inTime(time: String): String
    abstract val sectionWidgets: String
    abstract val widgets: List<Pair<String, String>> // name to description, in Widgets.Kind order
    abstract val widgetsHint: String
    abstract val widgetsManual: String
    abstract val tileLabel: String
    abstract val tileAdd: String
    abstract val tileAddHint: String

    // v2.3: wird, sunnah moments, Islamic calendar, fatigue guard, virtues, pause before apps
    abstract val fatigueNote: String
    abstract val remindAsUsual: String
    abstract val wird: String
    abstract val wirdComplete: String
    abstract fun wirdProgress(done: Int, total: Int): String
    abstract val sleepAdhkar: String
    abstract val sleepAdhkarHint: String
    abstract val islamicCalendar: String
    abstract fun inDays(n: Int): String
    abstract val thisMonthTitle: String
    abstract val gardenHint: String
    abstract val bedtimeTitle: String
    abstract val bedtimeText: String
    abstract val open: String
    abstract fun tomorrowIs(name: String): String
    abstract val momentLeavingTitle: String
    abstract val momentComingTitle: String
    abstract val momentRidingTitle: String
    abstract fun pauseBefore(app: String): String
    abstract val zikrTime: String
    abstract fun pauseHint(n: Int): String
    /** The pause screen's note on the circle after a tap too quick to have said the zikr (it isn't counted). Two lines. */
    abstract val pauseTooQuick: String
    abstract val showVirtues: String
    abstract val showVirtuesHint: String
    abstract val lessWhenBusy: String
    abstract val lessWhenBusyHint: String
    abstract val adhkarTiming: String
    abstract val adhkarAfterPrayer: String
    abstract val adhkarFixed: String
    abstract val adhkarNeedsLocation: String
    abstract fun afterFajr(minutes: Int): String
    abstract fun afterAsr(minutes: Int): String
    abstract val wirdReminder: String
    abstract fun wirdReminderHint(time: String): String
    abstract val reminderTime: String
    abstract val sectionMoments: String
    abstract val momentsHint: String
    abstract val momentHome: String
    abstract fun homeWifiIs(name: String): String
    abstract val momentHomeHint: String
    abstract val homeWifiChange: String
    abstract val momentCar: String
    abstract fun carIs(name: String): String
    abstract val momentCarHint: String
    abstract val momentBedtime: String
    abstract fun momentBedtimeHint(time: String): String
    abstract val bedtimeFrom: String
    abstract val sectionCalendar: String
    abstract val hijriAdjust: String
    abstract fun daysOffset(n: Int): String
    abstract val hijriAdjustHint: String
    abstract val fastingReminders: String
    abstract fun fastingRemindersHint(time: String): String
    abstract val mondayThursday: String
    abstract val mondayThursdayHint: String
    abstract val specialZikr: String
    abstract val specialZikrHint: String
    abstract val sectionAppPause: String
    abstract val appPause: String
    abstract val appPauseHint: String
    abstract val appPauseApps: String
    abstract val appPauseTimes: String
    abstract fun timesCount(n: Int): String
    abstract val appPauseNone: String
    abstract val appPauseSetupTitle: String
    abstract val appPauseSetupShort: String
    abstract val appPauseUsageBody: String
    abstract val appPauseOverlayBody: String
    abstract fun appPauseWatching(apps: String): String
    abstract val appPauseHideNotif: String
    abstract val appPauseHideNotifHint: String
    abstract val appPauseHideNotifBody: String
    abstract val openSettings: String
    abstract val appInfo: String
    abstract val usageAccessName: String
    abstract val overlayName: String
    abstract val appPauseBlockedTitle: String
    abstract fun appPauseBlocked(what: String): String
    abstract val tryAgain: String
    abstract val permissionMissing: String
    abstract val homePermissionBody: String
    abstract val proceed: String
    abstract val homeBackgroundBody: String
    abstract val homeNoWifi: String
    abstract fun homeConfirm(wifi: String): String
    abstract val noBluetoothDevices: String
    abstract val chooseCar: String

    // Main screen tabs and the Night & Gold screens
    abstract val tabAdhkar: String
    abstract val tabProgress: String
    abstract fun ofGoalToday(goal: Int): String
    /** Under the number of times left, after tapping Today's ring. */
    abstract val leftToGoal: String
    abstract val statToday: String
    abstract val statThisMonth: String
    abstract val statGoalDays: String
    abstract val statAllTime: String
    abstract val todaysAdhkar: String
    abstract val badgeNow: String
    abstract fun durationShort(minutes: Int): String
    abstract val wirdShort: String
    abstract val sleepShort: String
    abstract val swipeHint: String
    abstract fun round(n: Int): String
    abstract val counted: String
    abstract val mashaAllah: String
    abstract val legendGoal: String
    abstract val legendSome: String
    abstract val legendMissed: String
    abstract fun goalLine(goal: Int): String
    abstract val countOne: String
    abstract val undoOne: String
    abstract fun hijriYear(year: Int): String
    abstract val freeVerseMeaning: String

    // Feature tour and daily tips (Tour.kt)
    abstract val tourLabel: String
    abstract val tipLabel: String
    abstract val tourClose: String
    abstract val tourNext: String
    abstract val tourStart: String
    abstract val tipTry: String
    abstract fun tipCount(n: Int, total: Int): String
    abstract val tourReminderTitle: String
    abstract val tourReminderBody: String
    abstract val tourDayTitle: String
    abstract val tourDayBody: String
    abstract val tourAppTitle: String
    abstract fun tourAppBody(tabs: List<String>): String
    abstract val tipAppPauseTitle: String
    abstract val tipAppPauseBody: String
    abstract val tipMomentsTitle: String
    abstract val tipMomentsBody: String
    abstract val tipAdhkarTitle: String
    abstract val tipAdhkarBody: String
    abstract val tipPrayerTitle: String
    abstract val tipPrayerBody: String
    abstract val tipCalendarTitle: String
    abstract val tipCalendarBody: String
    abstract val tipWidgetsTitle: String
    abstract val tipWidgetsBody: String
    abstract val featuresSection: String
    abstract val featuresRow: String
    // The app's motto and version, at the foot of Settings
    abstract val motto: String
    abstract fun versionLine(version: String): String
    abstract fun featuresRowHint(count: Int): String

    // Share
    abstract val share: String
    abstract val shareTitle: String
    abstract val shareFailed: String
    abstract val sharePost: String
    abstract val shareStory: String
    abstract val shareArabicOnly: String
    abstract val shareSaved: String
    abstract val shareSaveFailed: String

    // My duas and times for dua
    abstract val myDuas: String
    abstract val addDua: String
    abstract val editDua: String
    abstract val duasIntro: String
    abstract val timesForDua: String
    abstract fun duaTimeName(time: DuaTime): String
    abstract fun duaTimeShort(time: DuaTime): String
    abstract fun duaTimeWhen(time: DuaTime): String
    abstract fun duaNotifText(time: DuaTime): String
    abstract fun duaNotifYours(n: Int): String
    abstract fun duaUntil(time: String): String
    abstract fun duaNow(name: String, until: String): String
    abstract fun duaNext(name: String, at: String): String
    abstract fun duaAdhanNext(prayer: String, at: String): String
    abstract fun duaCount(n: Int): String
    abstract val duaReminders: String
    abstract val duaNeedsLocationTitle: String
    abstract val duaNeedsLocation: String
    abstract val duaNeedsLocationShort: String
    abstract val duaEmpty: String
    abstract val duasAnswered: String
    abstract fun answeredOn(date: String): String
    abstract val suggestedDuas: String
    abstract val suggestedDuasHint: String
    abstract val duaAdded: String
    abstract val duaText: String
    abstract val duaTextHint: String
    abstract val duaArabic: String
    abstract val duaAnsweredSwitch: String
    abstract val duaAnsweredHint: String
    abstract val duaFormError: String
    abstract val duaDeleteMessage: String
    abstract val duaFridayHint: String
    abstract val duaLastThirdHint: String
    abstract val duaAdhanHint: String
    abstract val channelDua: String
    abstract val channelDuaQuiet: String
    abstract val tipDuaTitle: String
    abstract val tipDuaBody: String

}

/** Russian plural: 1 минута, 2 минуты, 5 минут. */
fun ruPlural(n: Int, one: String, few: String, many: String): String {
    val m10 = n % 10
    val m100 = n % 100
    return when {
        m10 == 1 && m100 != 11 -> one
        m10 in 2..4 && m100 !in 12..14 -> few
        else -> many
    }
}

object En : Strings() {
    override val done = "Done"
    override val skip = "Skip"
    override val cancel = "Cancel"
    override val save = "Save"
    override val add = "Add"
    override val delete = "Delete"
    override val allow = "Allow"
    override val back = "‹ Back"
    override val off = "Off"
    override val settings = "Settings"
    override fun today(count: Int) = "$count today"
    override fun todayOfGoal(count: Int, goal: Int) = "$count / $goal today"
    override fun ofGoal(count: Int, goal: Int) = "$count of $goal"
    override val quote = "“Verily, in the remembrance of Allah do hearts find rest.” — Ar-Ra'd 13:28"
    override val weekdaysShort = listOf("Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun")
    override val everyDay = "Every day"
    override val weekdays = "Mon–Fri"
    override fun minutes(n: Int) = if (n == 1) "1 minute" else "$n minutes"
    override fun days(n: Int) = if (n == 1) "1 day" else "$n days"
    override fun zikrCount(n: Int) = "$n zikr"

    override val todayTitle = "Today"
    override fun allTime(n: Int) = "All time: $n"
    override fun thisMonth(active: Int, days: Int) = "This month: ${daysOf(active, days)}"
    override fun daysOf(active: Int, days: Int) = "$active\u00A0of\u00A0$days\u00A0${if (days == 1) "day" else "days"}"
    override val welcomeBack = "Welcome back. Start with one zikr — that's enough."
    override val goalReached = "Goal reached — MashaAllah!"
    override val paused = "Paused"
    override fun pausedUntil(time: String) = "Paused until $time"
    override fun quietUntil(time: String) = "Quiet hours until $time"
    override fun nextAt(time: String) = "Next reminder at $time"
    override val tip = "Tip: tap the reminder itself to count it."
    override val remindNow = "Remind me now"
    override val pause = "Pause"
    override val resume = "Resume"
    override val pauseTitle = "Pause reminders"
    override val pause30 = "For 30 minutes"
    override val pause60 = "For 1 hour"
    override val pauseForever = "Until I resume"
    override val tasbihCounter = "Tasbih counter"
    override val tasbihCounterHint = "33 · 33 · 34 after namaz, or count freely"
    override val morningAdhkar = "Morning adhkar"
    override val eveningAdhkar = "Evening adhkar"
    override val adhkarHint = "Ayat al-Kursi, the three Quls and more"
    override val prayerTimes = "Prayer times"
    override val prayerNames = listOf("Fajr", "Sunrise", "Dhuhr", "Asr", "Maghrib", "Isha")
    override val setUpPrayer = "Set up prayer times"
    override val setUpPrayerHint = "Pause reminders during namaz and get a tasbih reminder after it"
    override val history = "History"
    override val last7 = "7 days"
    override val last30 = "30 days"
    override fun averagePerDay(n: Int) = "Average: $n a day"
    override val notificationsOffTitle = "Notifications are off"
    override val notificationsOffBody = "Reminders appear as notifications. Turn them on so you can see them."
    override val turnOn = "Turn on"
    override val fullScreenTitle = "Keep the reminder on screen"
    override val fullScreenBody = "Allow full-screen notifications so the reminder waits at the top of the screen until you tap it, instead of hiding in the notification panel."
    override val batteryTitle = "Keep reminders on time"
    override val batteryBody = "Samsung can put apps to sleep to save battery, which delays or stops reminders. Allow Sakina to run in the background."

    override val sectionReminders = "Reminders"
    override val interval = "How often"
    override fun intervalValue(minutes: Int) = when (minutes) {
        1 -> "Every minute"
        60 -> "Every hour"
        120 -> "Every 2 hours"
        else -> "Every $minutes minutes"
    }
    override val randomInterval = "Random, every 5–15 minutes"
    override val lockedInterval = "When the phone is locked"
    override val lockedSame = "Same as usual"
    override val alert = "Alert"
    override val alertSound = "Sound and vibration"
    override val alertVibrate = "Vibration only"
    override val alertSilent = "Silent"
    override val stayOnScreen = "Stay on screen until answered"
    override val stayOnScreenHint = "While you use the phone, the reminder waits at the top instead of hiding in the panel"
    override val mindfulDone = "Mindful Done"
    override val mindfulDoneHint = "Tapping the reminder opens a card where Done becomes available after 2 seconds — time to actually say the zikr"
    override val answerLater = "Count reminders later"
    override val answerLaterHint = "Reminders show and go by themselves: no need to tap them. When you open Sakina, it asks whether you said them."
    override fun waitingTitle(n: Int) = if (n == 1) "1 reminder came" else "$n reminders came"
    override fun waitingQuestion(n: Int) = if (n == 1) "Did you say it?" else "Did you say them?"
    override fun waitingYes(n: Int) = "Yes, count $n"
    override val waitingNo = "No, skip"
    override val waitingSome = "Only some of them"
    override val waitingHint = "You don't need to answer a reminder when it comes. Say the zikr, then count them here."
    override val fridaySalawat = "More salawat on Fridays"
    override val fridaySalawatHint = "On Jumu'ah, salawat comes up in about half of the reminders"
    override val sectionQuiet = "Quiet hours"
    override val quietHint = "No reminders from the phone during these hours. At work, your Mac reminds you."
    override val quietWork = "Work"
    override val quietSleep = "Sleep"
    override val changeHours = "Change hours"
    override val start = "Start"
    override val end = "End"
    override val daysTitle = "Days"
    override val sectionGoal = "Daily goal"
    override val dailyGoal = "Daily goal"
    override val goalCustom = "Your own number…"
    override val goalCustomHint = "How many zikr a day? From 1 to 100,000."
    override val sectionZikr = "Zikr"
    override val zikrList = "Zikr list"
    override fun zikrInReminders(enabled: Int, total: Int) = "$enabled of $total in your reminders"
    override val language = "Language"
    override val sectionPrayer = "Prayer times"
    override val location = "Location"
    override val locationNotSet = "Not set"
    override val useMyLocation = "Use my location"
    override val enterCoordinates = "Enter coordinates"
    override val latitude = "Latitude (e.g. 55.75)"
    override val longitude = "Longitude (e.g. 37.62)"
    override val locationFailed = "Couldn't get your location. Turn on Location, or enter coordinates."
    override val method = "Calculation method"
    override val asr = "Asr time"
    override val asrStandard = "Standard (Shafi'i, Maliki, Hanbali)"
    override val asrHanafi = "Hanafi"
    override val pauseForNamaz = "Pause reminders during namaz"
    override val tasbihAfterNamaz = "Tasbih reminder after namaz"
    override val tasbihAfterNamazHint = "A reminder to do tasbih when the namaz pause ends"

    override val adhan = "Azan"
    override val adhanAllPrayers = "All five prayers"
    override val adhanPrayersTitle = "Azan at these prayers"
    override val adhanSound = "Azan sound"
    override val adhanBuiltIn = "Built-in azan"
    override val adhanFromPhone = "Choose from phone…"
    override val adhanFajrSound = "Fajr sound"
    override val adhanSameAsOthers = "Same as the others"
    override val adhanFajrHint = "The built-in recording is the usual azan, without “as-salatu khayrun min an-nawm”. For Fajr you can choose a Fajr azan saved on your phone."
    override val adhanThroughSilent = "Even on silent"
    override val adhanThroughSilentHint = "Plays like an alarm, also when the phone is on silent or Do Not Disturb"
    override val adhanListen = "Listen to the azan"
    override val adhanNeedsLocation = "Set your location above, so the azan knows the prayer times."
    override fun adhanTitle(prayer: String) = "Azan · $prayer"
    override fun adhanText(prayer: String) = "It's time for $prayer"
    override val stop = "Stop"
    override val channelAdhan = "Azan"
    override val channelAdhanHint = "The azan at prayer times"

    override val qibla = "Qibla"
    override val qiblaNeedsLocation = "Set your location in Settings → Prayer times, and the Qibla's direction will appear here."
    override val qiblaSetLocation = "Set location"
    override val qiblaFromNorth = "from north"
    override val qiblaToMakkah = "to Makkah"
    override val qiblaFacing = "You're facing the Qibla"
    override fun qiblaTurn(right: Boolean, degrees: Int) = if (right) "Turn right $degrees°" else "Turn left $degrees°"
    override val qiblaHoldFlat = "Hold the phone flat, away from metal and magnets"
    override val qiblaCalibrate = "The compass needs calibrating: move the phone in a figure of eight"
    override val qiblaNoCompassTitle = "No compass on this phone"
    override fun qiblaNoCompass(degrees: Int) = "The Qibla is $degrees° clockwise from north. The dial shows north at the top."
    override val compassPoints = listOf("N", "E", "S", "W")
    override fun km(n: Int) = String.format(java.util.Locale.US, "%,d km", n)
    override fun qiblaSummary(degrees: Int, km: Int) = "$degrees° from north · Makkah ${km(km)}"
    override val sectionAdhkar = "Adhkar"
    override val adhkarReminders = "Morning and evening adhkar reminders"
    override val morning = "Morning"
    override val evening = "Evening"

    override val zikrListHint = "Tick the zikr you want in your reminders, or add your own."
    override val addZikr = "+  Add zikr"
    override val myZikr = "My zikr"
    override val builtIn = "Built-in"
    override val noZikrYet = "You haven't added any zikr yet. Tap Add zikr to add your own."
    override val editZikr = "Edit zikr"
    override val arabic = "Arabic"
    override val transliteration = "Transliteration"
    override fun meaningIn(language: TranslationLanguage) = when (language) {
        TranslationLanguage.ENGLISH -> "English meaning"
        TranslationLanguage.RUSSIAN -> "Russian meaning"
        TranslationLanguage.AZERBAIJANI -> "Azerbaijani meaning"
        TranslationLanguage.TURKISH -> "Turkish meaning"
    }
    override val formHint = "Fill in the Arabic, the transliteration, or both. The meanings are optional: if yours is empty, the reminder shows another."
    override val formError = "Fill in the Arabic or the transliteration"
    override val deleteTitle = "Delete this zikr?"
    override fun deleteMessage(name: String) = "$name will be removed from your list."
    override val export = "Export"
    override val import = "Import"
    override val nothingToExport = "You haven't added any zikr to export yet."
    override fun imported(n: Int) = if (n == 0) "No new zikr in this file." else "Added ${zikrCount(n)}."
    override val importFailed = "Couldn't read this file."
    override val exported = "Your zikr list was saved."

    override val tasbih = "Tasbih"
    override val afterNamaz = "After namaz"
    override val freeCount = "Free count"
    override val order = "Order"
    override val subhanFirst = "SubhanAllah first (33 · 33 · 34)"
    override val akbarFirst = "Allahu Akbar first (34 · 33 · 33)"
    override val target = "Target"
    override val noTarget = "No target"
    override val tapAnywhere = "Tap anywhere or press a volume button"
    override val reset = "Reset"
    override val tasbihComplete = "Complete — may Allah accept it"

    override val tapCard = "Tap a card each time you say it"
    override val oneByOne = "One by one"
    override val asList = "As a list"
    override val previous = "‹ Previous"
    override val next = "Next ›"
    override val tapOrVolume = "Tap anywhere or press a volume button"
    override fun times(n: Int) = "×$n"
    override val adhkarComplete = "All done — may Allah accept it"

    override val channelReminders = "Zikr reminders"
    override val channelVibrate = "Zikr reminders (vibration)"
    override val channelSilent = "Zikr reminders (silent)"
    override val channelOther = "Adhkar and tasbih"
    override val tasbihNotifTitle = "Tasbih after namaz"
    override val tasbihNotifText = "33 SubhanAllah · 33 Alhamdulillah · 34 Allahu Akbar"
    override val openCounter = "Open counter"
    override val adhkarNotifText = "Tap to read"

    override val widgetDescription = "Current zikr, today's count and a Done button"
    override val sectionAppearance = "Appearance"
    override fun themeHint(theme: AppTheme) = when (theme) {
        AppTheme.SAGE -> "Calm, muted green with warm white."
        AppTheme.SEA -> "Teal: blue-green, the hues people find most calming."
        AppTheme.SAND -> "Warm sand with olive: soft and cosy."
        AppTheme.SKY -> "Soft blue and pearl white: light and airy."
        AppTheme.NIGHT -> "Deep navy with glowing gold, always dark. The default."
        AppTheme.EMERALD -> "Deep emerald green with gold, always dark."
        AppTheme.DUSK -> "Violet twilight with soft lavender, always dark."
        AppTheme.MOON -> "A blue-black night with silver, always dark."
    }
    override val nextAtLabel = "Next at"
    override val pausedUntilLabel = "Paused until"
    override val quietUntilLabel = "Quiet until"
    override val nextPrayer = "Next prayer"
    override fun inTime(time: String) = "in $time"
    override val sectionWidgets = "Widgets and shortcuts"
    override val widgets = listOf(
        "Current zikr" to "4 × 2 · the zikr, today's count and Done",
        "Tasbih" to "2 × 2 · tap to count 33 · 33 · 34",
        "Next prayer" to "4 × 1 · countdown; make it taller for all times",
        "Prayer times" to "4 × 1 · all times with icons, now and next highlighted",
        "Done button" to "1 × 1 · one tap counts one zikr",
        "Adhkar" to "4 × 1 · morning or evening, how many you've read",
        "Today" to "2 × 2 · progress to your goal, and days this month",
        "Last 7 days" to "4 × 2 · a bar for each day",
        "Last 30 days" to "4 × 2 · a bar for each day and your goal line",
        "Reminders" to "2 × 1 · the next reminder and a Pause button",
    )
    override val widgetsHint = "Tap a widget to add it to your home screen. Touch and hold the app icon for Tasbih, adhkar and Remind me now."
    override val widgetsManual = "Touch and hold an empty spot on your home screen, tap Widgets, then find Sakina."
    override val tileLabel = "Zikr"
    override val tileAdd = "Pause button in the quick panel"
    override val tileAddHint = "Pause or resume reminders from the quick panel"

    override val fatigueNote = "Reminding less often — you seem busy"
    override val remindAsUsual = "Remind as usual"
    override val wird = "100 a day"
    override val wirdComplete = "All said 100 times for today"
    override fun wirdProgress(done: Int, total: Int) = "$done of $total done today"
    override val sleepAdhkar = "Before sleep"
    override val sleepAdhkarHint = "Ayat al-Kursi, the end of al-Baqarah, the three Quls and tasbih"
    override val islamicCalendar = "Islamic calendar"
    override fun inDays(n: Int) = when (n) {
        0 -> "today"
        1 -> "tomorrow"
        else -> "in $n days"
    }
    override val thisMonthTitle = "This month"
    override val gardenHint = "a leaf for each day with zikr, gold at the goal"
    override val bedtimeTitle = "Before sleep"
    override val bedtimeText = "Ayat al-Kursi, the last two verses of al-Baqarah, the three Quls and tasbih"
    override val open = "Open"
    override fun tomorrowIs(name: String) = "Tomorrow: $name"
    override val momentLeavingTitle = "Leaving home"
    override val momentComingTitle = "Coming home"
    override val momentRidingTitle = "In the car"
    override fun pauseBefore(app: String) = "Before $app"
    override val zikrTime = "Zikr time"
    override fun pauseHint(n: Int) = if (n == 1) "Say it once, then tap the circle." else "Say it $n times, tapping the circle each time."
    override val pauseTooQuick = "Too quick, not counted.\nSay it first, then tap."
    override val showVirtues = "Show virtues"
    override val showVirtuesHint = "A hadith or verse about the zikr, with its source"
    override val lessWhenBusy = "Remind less when I'm busy"
    override val lessWhenBusyHint = "After 3 unanswered reminders in a row, the gap doubles (then triples) for the day. One Done brings it back."
    override val adhkarTiming = "When to remind"
    override val adhkarAfterPrayer = "After Fajr and Asr"
    override val adhkarFixed = "At set times"
    override val adhkarNeedsLocation = "Needs your location (Prayer times). Until it's set, the set times are used."
    override fun afterFajr(minutes: Int) = if (minutes == 0) "At Fajr" else "$minutes min after Fajr"
    override fun afterAsr(minutes: Int) = if (minutes == 0) "At Asr" else "$minutes min after Asr"
    override val wirdReminder = "“100 a day” reminder"
    override fun wirdReminderHint(time: String) = "At $time, if it isn't finished"
    override val reminderTime = "Reminder time"
    override val sectionMoments = "Sunnah moments"
    override val momentsHint = "A short dua at the moment it's sunnah. These come even in quiet hours, because they follow something you just did."
    override val momentHome = "Leaving and coming home"
    override fun homeWifiIs(name: String) = "By your home Wi-Fi: $name"
    override val momentHomeHint = "Recognised by your home Wi-Fi"
    override val homeWifiChange = "Home Wi-Fi"
    override val momentCar = "Getting into the car"
    override fun carIs(name: String) = "When the phone connects to $name"
    override val momentCarHint = "Recognised by the car's Bluetooth"
    override val momentBedtime = "Before sleep"
    override fun momentBedtimeHint(time: String) = "When you put the phone on charge after $time"
    override val bedtimeFrom = "From"
    override val sectionCalendar = "Islamic calendar"
    override val hijriAdjust = "Hijri date"
    override fun daysOffset(n: Int) = when {
        n == 0 -> "No adjustment"
        else -> "${if (n > 0) "+" else "−"}${kotlin.math.abs(n)} ${if (kotlin.math.abs(n) == 1) "day" else "days"}"
    }
    override val hijriAdjustHint = "Calculated (Umm al-Qura). If your community started the month a day earlier or later by the moon, adjust it."
    override val fastingReminders = "Fasting reminders"
    override fun fastingRemindersHint(time: String) = "The evening before Arafah, Ashura, the white days and the six days of Shawwal, at $time"
    override val mondayThursday = "Mondays and Thursdays"
    override val mondayThursdayHint = "Also remind the evening before"
    override val specialZikr = "Special zikr on special days"
    override val specialZikrHint = "Takbir in Dhul Hijjah, the dua of Arafah, the dua for Laylat al-Qadr"
    override val sectionAppPause = "Pause before apps"
    override val appPause = "Pause before distracting apps"
    override val appPauseHint = "Zikr time before the app opens"
    override val appPauseApps = "Apps"
    override val appPauseTimes = "Say the zikr"
    override fun timesCount(n: Int) = if (n == 1) "Once" else "$n times"
    override val appPauseNone = "None chosen"
    override val appPauseSetupTitle = "Two permissions needed"
    override val appPauseSetupShort = "Usage access and display over other apps. Tap to set up."
    override val appPauseUsageBody = "Step 1 of 2: Usage access.\n\nThis lets the app see which app you open — nothing else: not what's on the screen, not your messages.\n\nOn the next screen, find Sakina, turn it on, then come back."
    override val appPauseOverlayBody = "Step 2 of 2: Display over other apps.\n\nThis lets the pause appear on top of the app you open.\n\nOn the next screen, turn it on for Sakina, then come back.\n\nIf Android says “Restricted setting”: tap App info, then ⋮ (top right) → Allow restricted settings, and try again."
    override fun appPauseWatching(apps: String) = "On for $apps"
    override val appPauseHideNotif = "Hide the notification"
    override val appPauseHideNotifHint = "Android shows one while the pause is on"
    override val appPauseHideNotifBody = "Android shows a notification while Sakina watches for the apps you chose.\n\nTo hide it: on the next screen, turn the switch off. The pause keeps working, and your reminders are not affected."
    override val openSettings = "Open settings"
    override val appInfo = "App info"
    override val usageAccessName = "Usage access"
    override val overlayName = "Display over other apps"
    override val appPauseBlockedTitle = "Still off"
    override fun appPauseBlocked(what: String) = "$what is still off for Sakina.\n\nIf the switch was grey and Android said “Restricted setting” or “App was denied access”, Android blocked it because the app was installed from a file, not from the Play Store. To allow it:\n\n1. Tap App info.\n2. Tap ⋮ (top right) → Allow restricted settings, and confirm with your PIN or fingerprint.\n3. Come back here and turn it on.\n\nIf there's no ⋮ menu, try turning the switch on once first, then look again."
    override val tryAgain = "Try again"
    override val permissionMissing = "Permission not given, so this stays off."
    override val homePermissionBody = "To recognise your home, the app needs the name of the Wi-Fi you're on. Android only gives Wi-Fi names to apps with location access.\n\nThe app never uses or sends your location — it only compares the Wi-Fi name."
    override val proceed = "Continue"
    override val homeBackgroundBody = "To notice the Wi-Fi while the app is closed, choose “Allow all the time” on the next screen."
    override val homeNoWifi = "Connect to your home Wi-Fi and try again. (Location must be on in the quick panel.)"
    override fun homeConfirm(wifi: String) = "Use “$wifi” as your home Wi-Fi?\n\nComing home: when the phone joins it. Leaving: about a minute after the phone switches to mobile data."
    override val noBluetoothDevices = "No paired Bluetooth devices. Pair the phone with your car first."
    override val chooseCar = "Your car's Bluetooth"

    override val tabAdhkar = "Adhkar"
    override val tabProgress = "Progress"
    override fun ofGoalToday(goal: Int) = "OF $goal TODAY"
    override val leftToGoal = "LEFT TO THE GOAL"
    override val statToday = "today"
    override val statThisMonth = "days this month"
    override val statGoalDays = "days at goal"
    override val statAllTime = "all time"
    override val todaysAdhkar = "Today's adhkar"
    override val badgeNow = "Now"
    override fun durationShort(minutes: Int) = when {
        minutes < 60 -> "$minutes min"
        minutes % 60 == 0 -> "${minutes / 60} h"
        else -> "${minutes / 60} h ${minutes % 60} min"
    }
    override val wirdShort = "×100"
    override val sleepShort = "Sleep"
    override val swipeHint = "Swipe for the next · tap the card to count"
    override fun round(n: Int) = "Round $n · 33 beads a round"
    override val counted = "counted"
    override val mashaAllah = "MashaAllah"
    override val legendGoal = "Goal reached"
    override val legendSome = "Some zikr"
    override val legendMissed = "Missed"
    override fun goalLine(goal: Int) = "goal $goal"
    override val countOne = "Count one"
    override val undoOne = "Undo one"
    override fun hijriYear(year: Int) = "$year AH"
    override val freeVerseMeaning = "Remember Allah with much remembrance. (Al-Ahzab 33:41)"

    override val tourLabel = "Welcome"
    override val tipLabel = "Did you know?"
    override val tourClose = "Close"
    override val tourNext = "Next"
    override val tourStart = "Get started"
    override val tipTry = "Try it"
    override fun tipCount(n: Int, total: Int) = "$n of $total"
    override val tourReminderTitle = "A reminder that waits"
    override val tourReminderBody = "At your interval, a zikr appears at the top of the screen: the Arabic, the transliteration and the meaning. Say it and tap the reminder to count it. While you use the phone, it waits at the top instead of hiding in the panel."
    override val tourDayTitle = "Gentle with your day"
    override val tourDayBody = "Quiet hours for work and sleep, and a pause during namaz. Fewer reminders while the phone is locked or you're busy. And no streaks: a missed day takes nothing away."
    override val tourAppTitle = "Everything at hand"
    override fun tourAppBody(tabs: List<String>) = "At the bottom: ${tabs.dropLast(1).joinToString(", ")} and ${tabs.last()}. Add your own zikr in Settings, in the first card. And once a day, Today shows one tip about what else the app can do."
    override val tipAppPauseTitle = "Pause before apps"
    override val tipAppPauseBody = "Before Instagram, YouTube or any app you choose: zikr time: say a zikr a few times, and then the app opens. In a hurry? Tap Skip in the top corner."
    override val tipMomentsTitle = "Sunnah at the right moment"
    override val tipMomentsBody = "Duas when leaving and coming home, in the car and before sleep. The phone notices the moment by your home Wi-Fi, the car's Bluetooth and your bedtime."
    override val tipAdhkarTitle = "Adhkar like stories"
    override val tipAdhkarBody = "Morning and evening adhkar one card at a time: tap as you say them, or count with the volume buttons. In ×100, what you said in the adhkar already counts."
    override val tipPrayerTitle = "Prayer times and the azan"
    override val tipPrayerBody = "Set your location to see prayer times, hear the azan, pause reminders during namaz and get a tasbih reminder after it. Plus a Qibla compass."
    override val tipCalendarTitle = "Islamic calendar"
    override val tipCalendarBody = "The white days, Arafah, Tasu'a and Ashura, and Mondays and Thursdays if you like: the evening before, the app reminds you to fast."
    override val tipWidgetsTitle = "Widgets and a quick button"
    override val tipWidgetsBody = "Zikr, tasbih and prayer times right on your home screen, and a Pause button in the quick settings panel."
    override val featuresSection = "Features"
    override val featuresRow = "Feature tour"
    override val motto = "Remember Allah, find stillness"
    override fun versionLine(version: String) = "Version $version"
    override fun featuresRowHint(count: Int) = "$count cards on what the app can do"

    override val share = "Share"
    override val shareTitle = "Share as a picture"
    override val shareFailed = "Couldn't make the picture"
    override val sharePost = "Post"
    override val shareStory = "Story"
    override val shareArabicOnly = "Arabic only"
    override val shareSaved = "Saved to your photos"
    override val shareSaveFailed = "Couldn't save the picture"

    override val myDuas = "My duas"
    override val addDua = "+ Add dua"
    override val editDua = "Dua"
    override val duasIntro = "The duas you want to make, and the times when dua is answered. Everything stays on this phone."
    override val timesForDua = "Times for dua"
    override fun duaTimeName(time: DuaTime) = when (time) {
        DuaTime.LAST_THIRD -> "The last third of the night"
        DuaTime.FRIDAY -> "The last hour of Friday"
        DuaTime.ADHAN -> "Between the adhan and the iqamah"
    }
    override fun duaTimeShort(time: DuaTime) = when (time) {
        DuaTime.LAST_THIRD -> "night"
        DuaTime.FRIDAY -> "Friday"
        DuaTime.ADHAN -> "after the adhan"
    }
    override fun duaTimeWhen(time: DuaTime) = when (time) {
        DuaTime.LAST_THIRD -> "The night is counted from Maghrib to Fajr; its last third ends at Fajr."
        DuaTime.FRIDAY -> "The hour before Maghrib on Friday."
        DuaTime.ADHAN -> "From the adhan until the iqamah, at every prayer (the app counts 20 minutes)."
    }
    override fun duaNotifText(time: DuaTime) = when (time) {
        DuaTime.LAST_THIRD -> "“Who is calling upon Me, that I may answer him?”"
        DuaTime.FRIDAY -> "The hour of Friday when dua is answered: seek it before Maghrib."
        DuaTime.ADHAN -> "A dua between the adhan and the iqamah is not turned away."
    }
    override fun duaNotifYours(n: Int) = if (n == 1) "You have 1 dua in your list." else "You have $n duas in your list."
    override fun duaUntil(time: String) = "Until $time"
    override fun duaNow(name: String, until: String) = "Now: $name, until $until"
    override fun duaNext(name: String, at: String) = "Next: $name, $at"
    override fun duaAdhanNext(prayer: String, at: String) = "Next: $prayer, $at"
    override fun duaCount(n: Int) = when (n) { 0 -> "No duas yet"; 1 -> "1 dua"; else -> "$n duas" }
    override val duaReminders = "Reminders"
    override val duaNeedsLocationTitle = "Set your location"
    override val duaNeedsLocation = "The times for dua follow the prayer times, which need your location."
    override val duaNeedsLocationShort = "Set your location to see the times for dua"
    override val duaEmpty = "Write what you want to ask Allah for: for yourself, your family, anyone. Then make these duas at the times above."
    override val duasAnswered = "Answered — alhamdulillah"
    override fun answeredOn(date: String) = "Answered on $date"
    override val suggestedDuas = "From the Qur'an and sunnah"
    override val suggestedDuasHint = "Tap + to add one to your duas."
    override val duaAdded = "Added to your duas"
    override val duaText = "Your dua, in your own words"
    override val duaTextHint = "e.g. Health for my mother"
    override val duaArabic = "Arabic (optional)"
    override val duaAnsweredSwitch = "Answered"
    override val duaAnsweredHint = "It moves to the answered duas, with today's date"
    override val duaFormError = "Write the dua, or its Arabic"
    override val duaDeleteMessage = "Delete this dua?"
    override val duaFridayHint = "Fridays, an hour before Maghrib. Quietly during quiet hours."
    override val duaLastThirdHint = "Always quiet: no sound, no pop-up. For when you're up at night."
    override val duaAdhanHint = "A few minutes after each adhan, outside quiet hours."
    override val channelDua = "Times for dua"
    override val channelDuaQuiet = "Times for dua (quiet)"
    override val tipDuaTitle = "Your duas, at the right times"
    override val tipDuaBody = "Keep a list of your duas, and get a gentle reminder in the last hour of Friday or the last third of the night, when dua is answered."

}

object Ru : Strings() {
    override val done = "Готово"
    override val skip = "Пропустить"
    override val cancel = "Отмена"
    override val save = "Сохранить"
    override val add = "Добавить"
    override val delete = "Удалить"
    override val allow = "Разрешить"
    override val back = "‹ Назад"
    override val off = "Выкл."
    override val settings = "Настройки"
    override fun today(count: Int) = "Сегодня: $count"
    override fun todayOfGoal(count: Int, goal: Int) = "Сегодня: $count / $goal"
    override fun ofGoal(count: Int, goal: Int) = "$count из $goal"
    override val quote = "«Воистину, сердца утешаются при поминании Аллаха!» — Ар-Раад 13:28"
    override val weekdaysShort = listOf("Пн", "Вт", "Ср", "Чт", "Пт", "Сб", "Вс")
    override val everyDay = "Каждый день"
    override val weekdays = "Пн–Пт"
    override fun minutes(n: Int) = "$n ${ruPlural(n, "минута", "минуты", "минут")}"
    override fun days(n: Int) = "$n ${ruPlural(n, "день", "дня", "дней")}"
    override fun zikrCount(n: Int) = "$n ${ruPlural(n, "зикр", "зикра", "зикров")}"

    override val todayTitle = "Сегодня"
    override fun allTime(n: Int) = "Всего: $n"
    override fun thisMonth(active: Int, days: Int) = "В этом месяце: ${daysOf(active, days)}"
    // After «из» Russian uses the genitive: из 1 дня, из 2 дней, из 21 дня.
    override fun daysOf(active: Int, days: Int) = "$active\u00A0из\u00A0$days\u00A0${ruPlural(days, "дня", "дней", "дней")}"
    override val welcomeBack = "С возвращением. Начните с одного зикра — этого достаточно."
    override val goalReached = "Цель достигнута — МашаАллах!"
    override val paused = "Пауза"
    override fun pausedUntil(time: String) = "Пауза до $time"
    override fun quietUntil(time: String) = "Тихие часы до $time"
    override fun nextAt(time: String) = "Следующее напоминание в $time"
    override val tip = "Совет: нажмите на само напоминание, чтобы засчитать его."
    override val remindNow = "Напомнить сейчас"
    override val pause = "Пауза"
    override val resume = "Продолжить"
    override val pauseTitle = "Приостановить напоминания"
    override val pause30 = "На 30 минут"
    override val pause60 = "На 1 час"
    override val pauseForever = "Пока не продолжу"
    override val tasbihCounter = "Счётчик тасбиха"
    override val tasbihCounterHint = "33 · 33 · 34 после намаза или свободный счёт"
    override val morningAdhkar = "Утренние азкары"
    override val eveningAdhkar = "Вечерние азкары"
    override val adhkarHint = "Аят аль-Курси, три последние суры и другие"
    override val prayerTimes = "Время намаза"
    override val prayerNames = listOf("Фаджр", "Восход", "Зухр", "Аср", "Магриб", "Иша")
    override val setUpPrayer = "Настроить время намаза"
    override val setUpPrayerHint = "Пауза в напоминаниях во время намаза и напоминание о тасбихе после него"
    override val history = "История"
    override val last7 = "7 дней"
    override val last30 = "30 дней"
    override fun averagePerDay(n: Int) = "В среднем: $n в день"
    override val notificationsOffTitle = "Уведомления выключены"
    override val notificationsOffBody = "Напоминания приходят как уведомления. Включите их, чтобы видеть напоминания."
    override val turnOn = "Включить"
    override val fullScreenTitle = "Оставлять напоминание на экране"
    override val fullScreenBody = "Разрешите полноэкранные уведомления, чтобы напоминание оставалось вверху экрана, пока вы на него не нажмёте, а не пряталось в панели уведомлений."
    override val batteryTitle = "Напоминания вовремя"
    override val batteryBody = "Samsung может «усыплять» приложения для экономии батареи, и тогда напоминания опаздывают или пропадают. Разрешите Sakina работать в фоне."

    override val sectionReminders = "Напоминания"
    override val interval = "Как часто"
    override fun intervalValue(minutes: Int) = when (minutes) {
        1 -> "Каждую минуту"
        60 -> "Каждый час"
        120 -> "Каждые 2 часа"
        else -> "Каждые $minutes ${ruPlural(minutes, "минуту", "минуты", "минут")}"
    }
    override val randomInterval = "Случайно, каждые 5–15 минут"
    override val lockedInterval = "Когда телефон заблокирован"
    override val lockedSame = "Как обычно"
    override val alert = "Оповещение"
    override val alertSound = "Звук и вибрация"
    override val alertVibrate = "Только вибрация"
    override val alertSilent = "Без звука"
    override val stayOnScreen = "Оставлять на экране до ответа"
    override val stayOnScreenHint = "Пока вы пользуетесь телефоном, напоминание ждёт вверху экрана, а не прячется в панели"
    override val mindfulDone = "Осознанное «Готово»"
    override val mindfulDoneHint = "Нажатие на напоминание открывает карточку, где «Готово» становится доступным через 2 секунды — время, чтобы произнести зикр"
    override val answerLater = "Засчитывать напоминания позже"
    override val answerLaterHint = "Напоминания появляются и уходят сами: нажимать на них не нужно. Когда вы откроете Sakina, она спросит, произнесли ли вы их."
    override fun waitingTitle(n: Int) = ruPlural(n, "Пришло $n напоминание", "Пришло $n напоминания", "Пришло $n напоминаний")
    override fun waitingQuestion(n: Int) = if (n == 1) "Вы произнесли его?" else "Вы произнесли их?"
    override fun waitingYes(n: Int) = "Да, засчитать $n"
    override val waitingNo = "Нет, пропустить"
    override val waitingSome = "Только часть"
    override val waitingHint = "Не нужно отвечать на напоминание сразу. Произнесите зикр, а посчитайте их здесь."
    override val fridaySalawat = "Больше салавата по пятницам"
    override val fridaySalawatHint = "В джума салават будет примерно в половине напоминаний"
    override val sectionQuiet = "Тихие часы"
    override val quietHint = "В эти часы телефон не напоминает. На работе вам напоминает Mac."
    override val quietWork = "Работа"
    override val quietSleep = "Сон"
    override val changeHours = "Изменить часы"
    override val start = "Начало"
    override val end = "Конец"
    override val daysTitle = "Дни"
    override val sectionGoal = "Дневная цель"
    override val dailyGoal = "Дневная цель"
    override val goalCustom = "Своё число…"
    override val goalCustomHint = "Сколько зикров в день? От 1 до 100 000."
    override val sectionZikr = "Зикры"
    override val zikrList = "Список зикров"
    override fun zikrInReminders(enabled: Int, total: Int) = "$enabled из $total в напоминаниях"
    override val language = "Язык"
    override val sectionPrayer = "Время намаза"
    override val location = "Местоположение"
    override val locationNotSet = "Не задано"
    override val useMyLocation = "Определить автоматически"
    override val enterCoordinates = "Ввести координаты"
    override val latitude = "Широта (например 55.75)"
    override val longitude = "Долгота (например 37.62)"
    override val locationFailed = "Не удалось определить местоположение. Включите геолокацию или введите координаты."
    override val method = "Метод расчёта"
    override val asr = "Время Асра"
    override val asrStandard = "Стандартный (шафиитский, маликитский, ханбалитский)"
    override val asrHanafi = "Ханафитский"
    override val pauseForNamaz = "Пауза во время намаза"
    override val tasbihAfterNamaz = "Напоминание о тасбихе после намаза"
    override val tasbihAfterNamazHint = "Напомнить о тасбихе, когда закончится пауза для намаза"

    override val adhan = "Азан"
    override val adhanAllPrayers = "Все пять намазов"
    override val adhanPrayersTitle = "Азан в эти намазы"
    override val adhanSound = "Звук азана"
    override val adhanBuiltIn = "Встроенный азан"
    override val adhanFromPhone = "Выбрать из телефона…"
    override val adhanFajrSound = "Звук для Фаджра"
    override val adhanSameAsOthers = "Как у остальных"
    override val adhanFajrHint = "Встроенная запись — обычный азан, без слов «ас-саляту хайрун мин ан-наум». Для Фаджра можно выбрать азан Фаджра, сохранённый на телефоне."
    override val adhanThroughSilent = "Даже в беззвучном режиме"
    override val adhanThroughSilentHint = "Звучит как будильник — и в беззвучном режиме, и в режиме «Не беспокоить»"
    override val adhanListen = "Послушать азан"
    override val adhanNeedsLocation = "Укажите место выше, чтобы азан знал время намаза."
    override fun adhanTitle(prayer: String) = "Азан · $prayer"
    override fun adhanText(prayer: String) = "Наступило время намаза $prayer"
    override val stop = "Стоп"
    override val channelAdhan = "Азан"
    override val channelAdhanHint = "Азан во время намаза"

    override val qibla = "Кибла"
    override val qiblaNeedsLocation = "Укажите место в Настройках → Время намаза — и здесь появится направление на Киблу."
    override val qiblaSetLocation = "Указать место"
    override val qiblaFromNorth = "от севера"
    override val qiblaToMakkah = "до Мекки"
    override val qiblaFacing = "Вы смотрите на Киблу"
    override fun qiblaTurn(right: Boolean, degrees: Int) = if (right) "Поверните направо на $degrees°" else "Поверните налево на $degrees°"
    override val qiblaHoldFlat = "Держите телефон горизонтально, подальше от металла и магнитов"
    override val qiblaCalibrate = "Компасу нужна калибровка: поводите телефоном восьмёркой"
    override val qiblaNoCompassTitle = "На телефоне нет компаса"
    override fun qiblaNoCompass(degrees: Int) = "Кибла — $degrees° по часовой стрелке от севера. На циферблате север сверху."
    override val compassPoints = listOf("С", "В", "Ю", "З")
    override fun km(n: Int) = String.format(java.util.Locale.forLanguageTag("ru"), "%,d км", n)
    override fun qiblaSummary(degrees: Int, km: Int) = "$degrees° от севера · до Мекки ${km(km)}"
    override val sectionAdhkar = "Азкары"
    override val adhkarReminders = "Напоминать об утренних и вечерних азкарах"
    override val morning = "Утром"
    override val evening = "Вечером"

    override val zikrListHint = "Отметьте зикры для напоминаний или добавьте свои."
    override val addZikr = "+  Добавить зикр"
    override val myZikr = "Мои зикры"
    override val builtIn = "Встроенные"
    override val noZikrYet = "Вы ещё не добавили свои зикры. Нажмите «Добавить зикр»."
    override val editZikr = "Изменить зикр"
    override val arabic = "Арабский"
    override val transliteration = "Транслитерация"
    override fun meaningIn(language: TranslationLanguage) = when (language) {
        TranslationLanguage.ENGLISH -> "Перевод на английский"
        TranslationLanguage.RUSSIAN -> "Перевод на русский"
        TranslationLanguage.AZERBAIJANI -> "Перевод на азербайджанский"
        TranslationLanguage.TURKISH -> "Перевод на турецкий"
    }
    override val formHint = "Заполните арабский текст, транслитерацию или и то и другое. Переводы необязательны: если вашего нет, напоминание покажет другой."
    override val formError = "Заполните арабский текст или транслитерацию"
    override val deleteTitle = "Удалить этот зикр?"
    override fun deleteMessage(name: String) = "«$name» будет удалён из списка."
    override val export = "Экспорт"
    override val import = "Импорт"
    override val nothingToExport = "Вы ещё не добавили свои зикры."
    override fun imported(n: Int) = if (n == 0) "В файле нет новых зикров." else "Добавлено: ${zikrCount(n)}."
    override val importFailed = "Не удалось прочитать файл."
    override val exported = "Список зикров сохранён."

    override val tasbih = "Тасбих"
    override val afterNamaz = "После намаза"
    override val freeCount = "Свободный счёт"
    override val order = "Порядок"
    override val subhanFirst = "Сначала СубханАллах (33 · 33 · 34)"
    override val akbarFirst = "Сначала Аллаху Акбар (34 · 33 · 33)"
    override val target = "Цель"
    override val noTarget = "Без цели"
    override val tapAnywhere = "Нажимайте в любом месте или кнопку громкости"
    override val reset = "Сброс"
    override val tasbihComplete = "Готово — да примет Аллах"

    override val tapCard = "Нажимайте на карточку каждый раз, когда произносите"
    override val oneByOne = "По одному"
    override val asList = "Списком"
    override val previous = "‹ Предыдущий"
    override val next = "Следующий ›"
    override val tapOrVolume = "Нажимайте в любом месте или кнопку громкости"
    override fun times(n: Int) = "×$n"
    override val adhkarComplete = "Всё прочитано — да примет Аллах"

    override val channelReminders = "Напоминания о зикре"
    override val channelVibrate = "Напоминания о зикре (вибрация)"
    override val channelSilent = "Напоминания о зикре (без звука)"
    override val channelOther = "Азкары и тасбих"
    override val tasbihNotifTitle = "Тасбих после намаза"
    override val tasbihNotifText = "33 СубханАллах · 33 Альхамдулиллях · 34 Аллаху Акбар"
    override val openCounter = "Открыть счётчик"
    override val adhkarNotifText = "Нажмите, чтобы прочитать"

    override val widgetDescription = "Текущий зикр, счёт за сегодня и кнопка «Готово»"
    override val sectionAppearance = "Оформление"
    override fun themeHint(theme: AppTheme) = when (theme) {
        AppTheme.SAGE -> "Спокойный приглушённый зелёный и тёплый белый."
        AppTheme.SEA -> "Сине-зелёный — оттенки, которые людей успокаивают больше всего."
        AppTheme.SAND -> "Тёплый песочный с оливковым: мягкий и уютный."
        AppTheme.SKY -> "Мягкий голубой и жемчужно-белый: светлая и воздушная."
        AppTheme.NIGHT -> "Тёмно-синий с сияющим золотом, всегда тёмная. По умолчанию."
        AppTheme.EMERALD -> "Глубокий изумрудный с золотом, всегда тёмная."
        AppTheme.DUSK -> "Фиолетовые сумерки с мягкой лавандой, всегда тёмная."
        AppTheme.MOON -> "Сине-чёрная ночь с серебром, всегда тёмная."
    }
    override val nextAtLabel = "Следующее в"
    override val pausedUntilLabel = "Пауза до"
    override val quietUntilLabel = "Тишина до"
    override val nextPrayer = "Следующий намаз"
    override fun inTime(time: String) = "через $time"
    override val sectionWidgets = "Виджеты и ярлыки"
    override val widgets = listOf(
        "Текущий зикр" to "4 × 2 · зикр, счёт за сегодня и «Готово»",
        "Тасбих" to "2 × 2 · нажимайте, чтобы считать 33 · 33 · 34",
        "Следующий намаз" to "4 × 1 · обратный отсчёт; если растянуть — все времена",
        "Время намаза" to "4 × 1 · все времена со значками, текущий и следующий выделены",
        "Кнопка «Готово»" to "1 × 1 · одно нажатие — один зикр",
        "Азкары" to "4 × 1 · утренние или вечерние, сколько прочитано",
        "Сегодня" to "2 × 2 · прогресс к цели и дни в этом месяце",
        "Последние 7 дней" to "4 × 2 · столбик на каждый день",
        "Последние 30 дней" to "4 × 2 · столбик на каждый день и линия цели",
        "Напоминания" to "2 × 1 · следующее напоминание и кнопка паузы",
    )
    override val widgetsHint = "Нажмите на виджет, чтобы добавить его на главный экран. А если удерживать значок приложения, появятся ярлыки: тасбих, азкары и «Напомнить сейчас»."
    override val widgetsManual = "Удерживайте пустое место на главном экране, нажмите «Виджеты» и найдите Sakina."
    override val tileLabel = "Зикр"
    override val tileAdd = "Кнопка паузы в шторке"
    override val tileAddHint = "Пауза и продолжение напоминаний прямо из шторки"

    override val fatigueNote = "Напоминаю реже — похоже, вы заняты"
    override val remindAsUsual = "Напоминать как обычно"
    override val wird = "Сто раз в день"
    override val wirdComplete = "На сегодня всё сказано по 100 раз"
    override fun wirdProgress(done: Int, total: Int) = "Сегодня выполнено $done из $total"
    override val sleepAdhkar = "Перед сном"
    override val sleepAdhkarHint = "Аят аль-Курси, конец «аль-Бакары», три суры «Куль» и тасбих"
    override val islamicCalendar = "Исламский календарь"
    override fun inDays(n: Int) = when (n) {
        0 -> "сегодня"
        1 -> "завтра"
        else -> "через $n ${ruPlural(n, "день", "дня", "дней")}"
    }
    override val thisMonthTitle = "Этот месяц"
    override val gardenHint = "листок — день с зикром, золотой — цель"
    override val bedtimeTitle = "Перед сном"
    override val bedtimeText = "Аят аль-Курси, два последних аята «аль-Бакары», три суры «Куль» и тасбих"
    override val open = "Открыть"
    override fun tomorrowIs(name: String) = "Завтра: $name"
    override val momentLeavingTitle = "Выходя из дома"
    override val momentComingTitle = "Входя в дом"
    override val momentRidingTitle = "В машине"
    override fun pauseBefore(app: String) = "Перед $app"
    override val zikrTime = "Время зикра"
    override fun pauseHint(n: Int) = if (n == 1) "Произнесите это один раз и нажмите на круг." else "Произнесите это $n ${ruPlural(n, "раз", "раза", "раз")}, нажимая на круг каждый раз."
    override val pauseTooQuick = "Слишком быстро, не засчитано.\nСначала произнесите, потом нажмите."
    override val showVirtues = "Показывать достоинства"
    override val showVirtuesHint = "Хадис или аят о зикре, с источником"
    override val lessWhenBusy = "Реже, когда я занят"
    override val lessWhenBusyHint = "После 3 пропущенных напоминаний подряд интервал на сегодня удваивается (потом утраивается). Одно «Готово» — и всё как обычно."
    override val adhkarTiming = "Когда напоминать"
    override val adhkarAfterPrayer = "После Фаджра и Асра"
    override val adhkarFixed = "В выбранное время"
    override val adhkarNeedsLocation = "Нужно указать место (раздел «Время намаза»). Пока его нет — в выбранное время."
    override fun afterFajr(minutes: Int) = if (minutes == 0) "Во время Фаджра" else "Через $minutes мин после Фаджра"
    override fun afterAsr(minutes: Int) = if (minutes == 0) "Во время Асра" else "Через $minutes мин после Асра"
    override val wirdReminder = "Напоминание «Сто раз в день»"
    override fun wirdReminderHint(time: String) = "В $time, если не закончено"
    override val reminderTime = "Время напоминания"
    override val sectionMoments = "Сунна в течение дня"
    override val momentsHint = "Короткая мольба в тот момент, когда это сунна. Приходит и в тихие часы — ведь вы только что это сделали."
    override val momentHome = "Выход из дома и возвращение"
    override fun homeWifiIs(name: String) = "По домашнему Wi-Fi: $name"
    override val momentHomeHint = "Узнаёт дом по домашнему Wi-Fi"
    override val homeWifiChange = "Домашний Wi-Fi"
    override val momentCar = "Посадка в машину"
    override fun carIs(name: String) = "Когда телефон подключается к $name"
    override val momentCarHint = "Узнаёт машину по Bluetooth"
    override val momentBedtime = "Перед сном"
    override fun momentBedtimeHint(time: String) = "Когда ставите телефон на зарядку после $time"
    override val bedtimeFrom = "Начиная с"
    override val sectionCalendar = "Исламский календарь"
    override val hijriAdjust = "Дата по хиджре"
    override fun daysOffset(n: Int) = when {
        n == 0 -> "Без поправки"
        else -> "${if (n > 0) "+" else "−"}${kotlin.math.abs(n)} ${ruPlural(kotlin.math.abs(n), "день", "дня", "дней")}"
    }
    override val hijriAdjustHint = "Дата вычисляется (Умм аль-Кура). Если в вашей общине месяц начали по луне на день раньше или позже — поправьте."
    override val fastingReminders = "Напоминать о постах"
    override fun fastingRemindersHint(time: String) = "Накануне Арафы, Ашуры, белых дней и шести дней шавваля, в $time"
    override val mondayThursday = "Понедельник и четверг"
    override val mondayThursdayHint = "Тоже напоминать накануне"
    override val specialZikr = "Особый зикр в особые дни"
    override val specialZikrHint = "Такбир в зуль-хиджа, мольба дня Арафа, мольба Ночи предопределения"
    override val sectionAppPause = "Пауза перед приложениями"
    override val appPause = "Пауза перед отвлекающими приложениями"
    override val appPauseHint = "Время зикра перед тем, как приложение откроется"
    override val appPauseApps = "Приложения"
    override val appPauseTimes = "Произнести зикр"
    override fun timesCount(n: Int) = if (n == 1) "Один раз" else "$n ${ruPlural(n, "раз", "раза", "раз")}"
    override val appPauseNone = "Не выбраны"
    override val appPauseSetupTitle = "Нужны два разрешения"
    override val appPauseSetupShort = "Доступ к истории использования и показ поверх других приложений. Нажмите, чтобы настроить."
    override val appPauseUsageBody = "Шаг 1 из 2: доступ к истории использования.\n\nТак приложение видит, какое приложение вы открыли, — и ничего больше: ни того, что на экране, ни ваших сообщений.\n\nНа следующем экране найдите Sakina, включите и вернитесь назад."
    override val appPauseOverlayBody = "Шаг 2 из 2: поверх других приложений.\n\nТак пауза сможет появиться поверх открытого приложения.\n\nНа следующем экране включите это для Sakina и вернитесь назад.\n\nЕсли Android пишет «Ограниченная настройка»: нажмите «О приложении», затем ⋮ (справа вверху) → «Разрешить ограниченные настройки» и попробуйте снова."
    override fun appPauseWatching(apps: String) = "Включена для: $apps"
    override val appPauseHideNotif = "Скрыть уведомление"
    override val appPauseHideNotifHint = "Android показывает его, пока пауза включена"
    override val appPauseHideNotifBody = "Android показывает уведомление, пока Sakina следит за выбранными приложениями.\n\nЧтобы скрыть его, на следующем экране выключите переключатель. Пауза продолжит работать, напоминания не изменятся."
    override val openSettings = "Открыть настройки"
    override val appInfo = "О приложении"
    override val usageAccessName = "Доступ к истории использования"
    override val overlayName = "Показ поверх других приложений"
    override val appPauseBlockedTitle = "Всё ещё выключено"
    override fun appPauseBlocked(what: String) = "$what для Sakina всё ещё выключен.\n\nЕсли переключатель был серым, а Android писал «Ограниченная настройка» или «Приложению запрещён доступ», Android заблокировал его, потому что приложение установлено из файла, а не из Play Маркета. Чтобы разрешить:\n\n1. Нажмите «О приложении».\n2. Нажмите ⋮ (справа вверху) → «Разрешить ограниченные настройки» и подтвердите PIN-кодом или отпечатком.\n3. Вернитесь сюда и включите.\n\nЕсли меню ⋮ нет, сначала попробуйте один раз включить переключатель, затем посмотрите снова."
    override val tryAgain = "Попробовать снова"
    override val permissionMissing = "Разрешение не выдано, поэтому функция выключена."
    override val homePermissionBody = "Чтобы узнавать дом, приложению нужно название Wi-Fi, к которому вы подключены. Android даёт названия Wi-Fi только приложениям с доступом к местоположению.\n\nПриложение не использует и никуда не отправляет ваше местоположение — оно только сравнивает название Wi-Fi."
    override val proceed = "Продолжить"
    override val homeBackgroundBody = "Чтобы замечать Wi-Fi, когда приложение закрыто, на следующем экране выберите «Разрешить в любом режиме»."
    override val homeNoWifi = "Подключитесь к домашнему Wi-Fi и попробуйте снова. (В шторке должна быть включена геолокация.)"
    override fun homeConfirm(wifi: String) = "Сделать «$wifi» домашним Wi-Fi?\n\nВозвращение — когда телефон к нему подключается. Выход — примерно через минуту после того, как телефон переключится на мобильный интернет."
    override val noBluetoothDevices = "Нет сопряжённых Bluetooth-устройств. Сначала подключите телефон к машине."
    override val chooseCar = "Bluetooth вашей машины"

    override val tabAdhkar = "Азкары"
    override val tabProgress = "Прогресс"
    override fun ofGoalToday(goal: Int) = "ИЗ $goal СЕГОДНЯ"
    override val leftToGoal = "ОСТАЛОСЬ ДО ЦЕЛИ"
    override val statToday = "сегодня"
    override val statThisMonth = "дней в месяце"
    override val statGoalDays = "дней с целью"
    override val statAllTime = "всего"
    override val todaysAdhkar = "Азкары на сегодня"
    override val badgeNow = "Сейчас"
    override fun durationShort(minutes: Int) = when {
        minutes < 60 -> "$minutes мин"
        minutes % 60 == 0 -> "${minutes / 60} ч"
        else -> "${minutes / 60} ч ${minutes % 60} мин"
    }
    override val wirdShort = "×100"
    override val sleepShort = "Сон"
    override val swipeHint = "Листайте к следующему · нажмите на карточку, чтобы считать"
    override fun round(n: Int) = "Круг $n · 33 бусины в круге"
    override val counted = "посчитано"
    override val mashaAllah = "МашаАллах"
    override val legendGoal = "Цель"
    override val legendSome = "Был зикр"
    override val legendMissed = "Пропуск"
    override fun goalLine(goal: Int) = "цель $goal"
    override val countOne = "Посчитать"
    override val undoOne = "Отменить один"
    override fun hijriYear(year: Int) = "$year г. х."
    override val freeVerseMeaning = "Поминайте Аллаха многократно. (Аль-Ахзаб 33:41)"

    override val tourLabel = "Добро пожаловать"
    override val tipLabel = "Знаете ли?"
    override val tourClose = "Закрыть"
    override val tourNext = "Далее"
    override val tourStart = "Начать"
    override val tipTry = "Попробовать"
    override fun tipCount(n: Int, total: Int) = "$n из $total"
    override val tourReminderTitle = "Напоминание, которое ждёт"
    override val tourReminderBody = "В выбранный интервал вверху экрана появляется зикр: арабский текст, транслитерация и перевод. Скажите его и нажмите на напоминание — он засчитается. Пока вы пользуетесь телефоном, оно ждёт вверху, а не прячется в панели."
    override val tourDayTitle = "Бережёт ваш день"
    override val tourDayBody = "Тихие часы для работы и сна, пауза на время намаза. Когда телефон заблокирован или вы заняты, напоминаний меньше. И никаких серий: пропущенный день ничего не отнимает."
    override val tourAppTitle = "Всё под рукой"
    override fun tourAppBody(tabs: List<String>) = "Внизу: ${tabs.dropLast(1).joinToString(", ")} и ${tabs.last()}. Свои зикры добавляются в Настройках, в первой карточке. А на главном экране раз в день будет одна подсказка о том, что ещё умеет приложение."
    override val tipAppPauseTitle = "Пауза перед приложениями"
    override val tipAppPauseBody = "Перед Instagram, YouTube или другим приложением, которое вы выберете, — время зикра: произнесите зикр несколько раз, и приложение откроется. Спешите? Нажмите «Пропустить» в верхнем углу."
    override val tipMomentsTitle = "Сунна в нужный момент"
    override val tipMomentsBody = "Дуа при выходе из дома и возвращении, в машине и перед сном. Телефон сам замечает момент: по домашнему Wi-Fi, Bluetooth машины и времени сна."
    override val tipAdhkarTitle = "Азкары как истории"
    override val tipAdhkarBody = "Утренние и вечерние азкары по одной карточке: нажимайте, пока произносите, или считайте кнопками громкости. В «×100» сказанное в азкарах уже засчитано."
    override val tipPrayerTitle = "Время намаза и азан"
    override val tipPrayerBody = "Укажите место — и приложение покажет время намаза, позовёт азаном, приостановит напоминания на время намаза и напомнит о тасбихе после него. А ещё компас киблы."
    override val tipCalendarTitle = "Исламский календарь"
    override val tipCalendarBody = "Белые дни, Арафа, Тасуа и Ашура, а по желанию — понедельники и четверги: вечером накануне приложение напомнит о посте."
    override val tipWidgetsTitle = "Виджеты и кнопка паузы"
    override val tipWidgetsBody = "Зикр, тасбих и время намаза прямо на главном экране телефона, а кнопка «Пауза» — в панели быстрых настроек."
    override val featuresSection = "Возможности"
    override val featuresRow = "Обзор возможностей"
    override val motto = "Поминай Аллаха — обрети покой"
    override fun versionLine(version: String) = "Версия $version"
    override fun featuresRowHint(count: Int) = "$count ${ruPlural(count, "карточка", "карточки", "карточек")} о том, что умеет приложение"

    override val share = "Поделиться"
    override val shareTitle = "Поделиться картинкой"
    override val shareFailed = "Не удалось создать картинку"
    override val sharePost = "Пост"
    override val shareStory = "История"
    override val shareArabicOnly = "Только арабский"
    override val shareSaved = "Сохранено в галерею"
    override val shareSaveFailed = "Не удалось сохранить картинку"

    override val myDuas = "Мои дуа"
    override val addDua = "+ Добавить дуа"
    override val editDua = "Дуа"
    override val duasIntro = "Дуа, с которыми вы хотите обратиться, и время, когда мольба принимается. Всё хранится только на этом телефоне."
    override val timesForDua = "Время для дуа"
    override fun duaTimeName(time: DuaTime) = when (time) {
        DuaTime.LAST_THIRD -> "Последняя треть ночи"
        DuaTime.FRIDAY -> "Последний час пятницы"
        DuaTime.ADHAN -> "Между азаном и икамой"
    }
    override fun duaTimeShort(time: DuaTime) = when (time) {
        DuaTime.LAST_THIRD -> "ночь"
        DuaTime.FRIDAY -> "пятница"
        DuaTime.ADHAN -> "после азана"
    }
    override fun duaTimeWhen(time: DuaTime) = when (time) {
        DuaTime.LAST_THIRD -> "Ночь считается от магриба до фаджра; её последняя треть заканчивается с фаджром."
        DuaTime.FRIDAY -> "Час перед магрибом в пятницу."
        DuaTime.ADHAN -> "От азана до икамы, на каждом намазе (приложение считает 20 минут)."
    }
    override fun duaNotifText(time: DuaTime) = when (time) {
        DuaTime.LAST_THIRD -> "«Кто взывает ко Мне, чтобы Я ответил ему?»"
        DuaTime.FRIDAY -> "Час пятницы, когда дуа принимается: ищите его перед магрибом."
        DuaTime.ADHAN -> "Мольба между азаном и икамой не отвергается."
    }
    override fun duaNotifYours(n: Int) = "В вашем списке $n дуа."
    override fun duaUntil(time: String) = "До $time"
    override fun duaNow(name: String, until: String) = "Сейчас: ${name.replaceFirstChar { it.lowercase() }}, до $until"
    override fun duaNext(name: String, at: String) = "Далее: ${name.replaceFirstChar { it.lowercase() }}, $at"
    override fun duaAdhanNext(prayer: String, at: String) = "Далее: $prayer, $at"
    override fun duaCount(n: Int) = if (n == 0) "Пока нет дуа" else "$n дуа"
    override val duaReminders = "Напоминания"
    override val duaNeedsLocationTitle = "Укажите местоположение"
    override val duaNeedsLocation = "Время для дуа считается по времени намаза, а для него нужно ваше местоположение."
    override val duaNeedsLocationShort = "Укажите местоположение, чтобы видеть время для дуа"
    override val duaEmpty = "Запишите, о чём вы хотите просить Аллаха: для себя, для семьи, для кого угодно. И обращайтесь с этими дуа в часы, указанные выше."
    override val duasAnswered = "Исполнилось — альхамдулиллях"
    override fun answeredOn(date: String) = "Исполнилось $date"
    override val suggestedDuas = "Из Корана и сунны"
    override val suggestedDuasHint = "Нажмите +, чтобы добавить в свои дуа."
    override val duaAdded = "Добавлено в ваши дуа"
    override val duaText = "Ваше дуа, своими словами"
    override val duaTextHint = "напр. Здоровья маме"
    override val duaArabic = "На арабском (необязательно)"
    override val duaAnsweredSwitch = "Исполнилось"
    override val duaAnsweredHint = "Дуа перейдёт в исполнившиеся, с сегодняшней датой"
    override val duaFormError = "Напишите дуа или его арабский текст"
    override val duaDeleteMessage = "Удалить это дуа?"
    override val duaFridayHint = "По пятницам, за час до магриба. В тихие часы — без звука."
    override val duaLastThirdHint = "Всегда тихо: без звука и всплывания. Для тех, кто встаёт ночью."
    override val duaAdhanHint = "Через несколько минут после каждого азана, вне тихих часов."
    override val channelDua = "Время для дуа"
    override val channelDuaQuiet = "Время для дуа (тихо)"
    override val tipDuaTitle = "Ваши дуа — в нужное время"
    override val tipDuaBody = "Храните список своих дуа и получайте мягкое напоминание в последний час пятницы или в последнюю треть ночи, когда мольба принимается."

}
