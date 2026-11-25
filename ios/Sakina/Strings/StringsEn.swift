import Foundation

/// The interface in English (the Android app's `En` in Strings.kt).
struct EnglishStrings: Strings {
    let done = "Done"
    let skip = "Skip"
    let cancel = "Cancel"
    let save = "Save"
    let add = "Add"
    let delete = "Delete"
    let allow = "Allow"
    let back = "‹ Back"
    let off = "Off"
    let settings = "Settings"
    func today(_ count: Int) -> String { "\(count) today" }
    func todayOfGoal(_ count: Int, goal: Int) -> String { "\(count) / \(goal) today" }
    func ofGoal(_ count: Int, goal: Int) -> String { "\(count) of \(goal)" }
    let quote = "“Verily, in the remembrance of Allah do hearts find rest.” — Ar-Ra'd 13:28"
    let weekdaysShort = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
    let everyDay = "Every day"
    let weekdays = "Mon–Fri"
    func minutes(_ n: Int) -> String { n == 1 ? "1 minute" : "\(n) minutes" }
    func days(_ n: Int) -> String { n == 1 ? "1 day" : "\(n) days" }
    func zikrCount(_ n: Int) -> String { "\(n) zikr" }

    let todayTitle = "Today"
    func allTime(_ n: Int) -> String { "All time: \(n)" }
    func thisMonth(_ active: Int, days: Int) -> String { "This month: \(daysOf(active, days: days))" }
    func daysOf(_ active: Int, days: Int) -> String { "\(active)\u{00A0}of\u{00A0}\(days)\u{00A0}\(days == 1 ? "day" : "days")" }
    let welcomeBack = "Welcome back. Start with one zikr — that's enough."
    let goalReached = "Goal reached — MashaAllah!"
    let paused = "Paused"
    func pausedUntil(_ time: String) -> String { "Paused until \(time)" }
    func quietUntil(_ time: String) -> String { "Quiet hours until \(time)" }
    func nextAt(_ time: String) -> String { "Next reminder at \(time)" }
    let tip = "Tip: tap the reminder itself to count it."
    let remindNow = "Remind me now"
    let pause = "Pause"
    let resume = "Resume"
    let pauseTitle = "Pause reminders"
    let pause30 = "For 30 minutes"
    let pause60 = "For 1 hour"
    let pauseForever = "Until I resume"
    let tasbihCounter = "Tasbih counter"
    let tasbihCounterHint = "33 · 33 · 34 after namaz, or count freely"
    let morningAdhkar = "Morning adhkar"
    let eveningAdhkar = "Evening adhkar"
    let adhkarHint = "Ayat al-Kursi, the three Quls and more"
    let prayerTimes = "Prayer times"
    let prayerNames = ["Fajr", "Sunrise", "Dhuhr", "Asr", "Maghrib", "Isha"]
    let setUpPrayer = "Set up prayer times"
    let setUpPrayerHint = "Pause reminders during namaz and get a tasbih reminder after it"
    let history = "History"
    let last7 = "7 days"
    let last30 = "30 days"
    func averagePerDay(_ n: Int) -> String { "Average: \(n) a day" }
    let notificationsOffTitle = "Notifications are off"
    let notificationsOffBody = "Reminders appear as notifications. Turn them on so you can see them."
    let turnOn = "Turn on"
    let fullScreenTitle = "Keep the reminder on screen"
    let fullScreenBody = "Allow full-screen notifications so the reminder waits at the top of the screen until you tap it, instead of hiding in the notification panel."
    let batteryTitle = "Keep reminders on time"
    let batteryBody = "Samsung can put apps to sleep to save battery, which delays or stops reminders. Allow Sakina to run in the background."

    let sectionReminders = "Reminders"
    let interval = "How often"
    func intervalValue(_ minutes: Int) -> String {
        switch minutes {
        case 1: return "Every minute"
        case 60: return "Every hour"
        case 120: return "Every 2 hours"
        default: return "Every \(minutes) minutes"
        }
    }
    let randomInterval = "Random, every 5–15 minutes"
    let lockedInterval = "When the phone is locked"
    let lockedSame = "Same as usual"
    let alert = "Alert"
    let alertSound = "Sound and vibration"
    let alertVibrate = "Vibration only"
    let alertSilent = "Silent"
    let stayOnScreen = "Stay on screen until answered"
    let stayOnScreenHint = "While you use the phone, the reminder waits at the top instead of hiding in the panel"
    let mindfulDone = "Mindful Done"
    let mindfulDoneHint = "Tapping the reminder opens a card where Done becomes available after 2 seconds — time to actually say the zikr"
    let fridaySalawat = "More salawat on Fridays"
    let fridaySalawatHint = "On Jumu'ah, salawat comes up in about half of the reminders"
    let sectionQuiet = "Quiet hours"
    let quietHint = "No reminders from the phone during these hours. At work, your Mac reminds you."
    let quietWork = "Work"
    let quietSleep = "Sleep"
    let changeHours = "Change hours"
    let start = "Start"
    let end = "End"
    let daysTitle = "Days"
    let sectionGoal = "Daily goal"
    let dailyGoal = "Daily goal"
    let sectionZikr = "Zikr"
    let zikrList = "Zikr list"
    func zikrInReminders(_ enabled: Int, total: Int) -> String { "\(enabled) of \(total) in your reminders" }
    let language = "Language"
    let sectionPrayer = "Prayer times"
    let location = "Location"
    let locationNotSet = "Not set"
    let useMyLocation = "Use my location"
    let enterCoordinates = "Enter coordinates"
    let latitude = "Latitude (e.g. 55.75)"
    let longitude = "Longitude (e.g. 37.62)"
    let locationFailed = "Couldn't get your location. Turn on Location, or enter coordinates."
    let method = "Calculation method"
    let asr = "Asr time"
    let asrStandard = "Standard (Shafi'i, Maliki, Hanbali)"
    let asrHanafi = "Hanafi"
    let pauseForNamaz = "Pause reminders during namaz"
    let tasbihAfterNamaz = "Tasbih reminder after namaz"
    let tasbihAfterNamazHint = "A reminder to do tasbih when the namaz pause ends"

    let adhan = "Azan"
    let adhanAllPrayers = "All five prayers"
    let adhanPrayersTitle = "Azan at these prayers"
    let adhanSound = "Azan sound"
    let adhanBuiltIn = "Built-in azan"
    let adhanFromPhone = "Choose from phone…"
    let adhanFajrSound = "Fajr sound"
    let adhanSameAsOthers = "Same as the others"
    let adhanFajrHint = "The built-in recording is the usual azan, without “as-salatu khayrun min an-nawm”. For Fajr you can choose a Fajr azan saved on your phone."
    let adhanThroughSilent = "Even on silent"
    let adhanThroughSilentHint = "Plays like an alarm, also when the phone is on silent or Do Not Disturb"
    let adhanListen = "Listen to the azan"
    let adhanNeedsLocation = "Set your location above, so the azan knows the prayer times."
    func adhanTitle(_ prayer: String) -> String { "Azan · \(prayer)" }
    func adhanText(_ prayer: String) -> String { "It's time for \(prayer)" }
    let stop = "Stop"
    let channelAdhan = "Azan"
    let channelAdhanHint = "The azan at prayer times"

    let qibla = "Qibla"
    let qiblaNeedsLocation = "Set your location in Settings → Prayer times, and the Qibla's direction will appear here."
    let qiblaSetLocation = "Set location"
    let qiblaFromNorth = "from north"
    let qiblaToMakkah = "to Makkah"
    let qiblaFacing = "You're facing the Qibla"
    func qiblaTurn(_ right: Bool, degrees: Int) -> String { right ? "Turn right \(degrees)°" : "Turn left \(degrees)°" }
    let qiblaHoldFlat = "Hold the phone flat, away from metal and magnets"
    let qiblaCalibrate = "The compass needs calibrating: move the phone in a figure of eight"
    let qiblaNoCompassTitle = "No compass on this phone"
    func qiblaNoCompass(_ degrees: Int) -> String { "The Qibla is \(degrees)° clockwise from north. The dial shows north at the top." }
    let compassPoints = ["N", "E", "S", "W"]
    func km(_ n: Int) -> String { "\(groupedNumber(n, locale: Locale(identifier: "en_US"))) km" }
    func qiblaSummary(_ degrees: Int, km: Int) -> String { "\(degrees)° from north · Makkah \(self.km(km))" }
    let sectionAdhkar = "Adhkar"
    let adhkarReminders = "Morning and evening adhkar reminders"
    let morning = "Morning"
    let evening = "Evening"

    let zikrListHint = "Tick the zikr you want in your reminders, or add your own."
    let addZikr = "+  Add zikr"
    let myZikr = "My zikr"
    let builtIn = "Built-in"
    let noZikrYet = "You haven't added any zikr yet. Tap Add zikr to add your own."
    let editZikr = "Edit zikr"
    let arabic = "Arabic"
    let transliteration = "Transliteration"
    func meaningIn(_ language: TranslationLanguage) -> String {
        switch language {
        case .english: return "English meaning"
        case .russian: return "Russian meaning"
        case .azerbaijani: return "Azerbaijani meaning"
        case .turkish: return "Turkish meaning"
        }
    }
    let formHint = "Fill in the Arabic, the transliteration, or both. The meanings are optional: if yours is empty, the reminder shows another."
    let formError = "Fill in the Arabic or the transliteration"
    let deleteTitle = "Delete this zikr?"
    func deleteMessage(_ name: String) -> String { "\(name) will be removed from your list." }
    let export = "Export"
    let `import` = "Import"
    let nothingToExport = "You haven't added any zikr to export yet."
    func imported(_ n: Int) -> String { n == 0 ? "No new zikr in this file." : "Added \(zikrCount(n))." }
    let importFailed = "Couldn't read this file."
    let exported = "Your zikr list was saved."

    let tasbih = "Tasbih"
    let afterNamaz = "After namaz"
    let freeCount = "Free count"
    let order = "Order"
    let subhanFirst = "SubhanAllah first (33 · 33 · 34)"
    let akbarFirst = "Allahu Akbar first (34 · 33 · 33)"
    let target = "Target"
    let noTarget = "No target"
    let tapAnywhere = "Tap anywhere or press a volume button"
    let reset = "Reset"
    let tasbihComplete = "Complete — may Allah accept it"

    let tapCard = "Tap a card each time you say it"
    let oneByOne = "One by one"
    let asList = "As a list"
    let previous = "‹ Previous"
    let next = "Next ›"
    let tapOrVolume = "Tap anywhere or press a volume button"
    func times(_ n: Int) -> String { "×\(n)" }
    let adhkarComplete = "All done — may Allah accept it"

    let channelReminders = "Zikr reminders"
    let channelVibrate = "Zikr reminders (vibration)"
    let channelSilent = "Zikr reminders (silent)"
    let channelOther = "Adhkar and tasbih"
    let tasbihNotifTitle = "Tasbih after namaz"
    let tasbihNotifText = "33 SubhanAllah · 33 Alhamdulillah · 34 Allahu Akbar"
    let openCounter = "Open counter"
    let adhkarNotifText = "Tap to read"

    let widgetDescription = "Current zikr, today's count and a Done button"
    let sectionAppearance = "Appearance"
    func themeHint(_ theme: AppTheme) -> String {
        switch theme {
        case .sage: return "Calm, muted green with warm white."
        case .sea: return "Teal: blue-green, the hues people find most calming."
        case .sand: return "Warm sand with olive: soft and cosy."
        case .sky: return "Soft blue and pearl white: light and airy."
        case .night: return "Deep navy with glowing gold, always dark. The default."
        case .emerald: return "Deep emerald green with gold, always dark."
        case .dusk: return "Violet twilight with soft lavender, always dark."
        case .moon: return "A blue-black night with silver, always dark."
        }
    }
    let nextAtLabel = "Next at"
    let pausedUntilLabel = "Paused until"
    let quietUntilLabel = "Quiet until"
    let nextPrayer = "Next prayer"
    func inTime(_ time: String) -> String { "in \(time)" }
    let sectionWidgets = "Widgets and shortcuts"
    let widgets = [
        ("Current zikr", "4 × 2 · the zikr, today's count and Done"),
        ("Tasbih", "2 × 2 · tap to count 33 · 33 · 34"),
        ("Next prayer", "4 × 1 · countdown; make it taller for all times"),
        ("Prayer times", "4 × 1 · all times with icons, now and next highlighted"),
        ("Done button", "1 × 1 · one tap counts one zikr"),
        ("Adhkar", "4 × 1 · morning or evening, how many you've read"),
        ("Today", "2 × 2 · progress to your goal, and days this month"),
        ("Last 7 days", "4 × 2 · a bar for each day"),
        ("Reminders", "2 × 1 · the next reminder and a Pause button"),
    ]
    let widgetsHint = "Tap a widget to add it to your home screen. Touch and hold the app icon for Tasbih, adhkar and Remind me now."
    let widgetsManual = "Touch and hold an empty spot on your home screen, tap Widgets, then find Sakina."
    let tileLabel = "Zikr"
    let tileAdd = "Pause button in the quick panel"
    let tileAddHint = "Pause or resume reminders from the quick panel"

    let fatigueNote = "Reminding less often — you seem busy"
    let remindAsUsual = "Remind as usual"
    let wird = "100 a day"
    let wirdComplete = "All said 100 times for today"
    func wirdProgress(_ done: Int, total: Int) -> String { "\(done) of \(total) done today" }
    let sleepAdhkar = "Before sleep"
    let sleepAdhkarHint = "Ayat al-Kursi, the end of al-Baqarah, the three Quls and tasbih"
    let islamicCalendar = "Islamic calendar"
    func inDays(_ n: Int) -> String {
        switch n {
        case 0: return "today"
        case 1: return "tomorrow"
        default: return "in \(n) days"
        }
    }
    let thisMonthTitle = "This month"
    let gardenHint = "a leaf for each day with zikr, gold at the goal"
    let bedtimeTitle = "Before sleep"
    let bedtimeText = "Ayat al-Kursi, the last two verses of al-Baqarah, the three Quls and tasbih"
    let open = "Open"
    func tomorrowIs(_ name: String) -> String { "Tomorrow: \(name)" }
    let momentLeavingTitle = "Leaving home"
    let momentComingTitle = "Coming home"
    let momentRidingTitle = "In the car"
    func pauseBefore(_ app: String) -> String { "Before \(app)" }
    let zikrTime = "Zikr time"
    func pauseHint(_ n: Int) -> String { n == 1 ? "Say it once, then tap the circle." : "Say it \(n) times, tapping the circle each time." }
    let notNow = "Not now"
    func continueTo(_ app: String) -> String { "Continue to \(app)" }
    func closedToday(_ n: Int) -> String { "You chose “Not now” \(n) \(n == 1 ? "time" : "times") today 🌿" }
    let showVirtues = "Show virtues"
    let showVirtuesHint = "A hadith or verse about the zikr, with its source"
    let lessWhenBusy = "Remind less when I'm busy"
    let lessWhenBusyHint = "After 3 unanswered reminders in a row, the gap doubles (then triples) for the day. One Done brings it back."
    let adhkarTiming = "When to remind"
    let adhkarAfterPrayer = "After Fajr and Asr"
    let adhkarFixed = "At set times"
    let adhkarNeedsLocation = "Needs your location (Prayer times). Until it's set, the set times are used."
    func afterFajr(_ minutes: Int) -> String { minutes == 0 ? "At Fajr" : "\(minutes) min after Fajr" }
    func afterAsr(_ minutes: Int) -> String { minutes == 0 ? "At Asr" : "\(minutes) min after Asr" }
    let wirdReminder = "“100 a day” reminder"
    func wirdReminderHint(_ time: String) -> String { "At \(time), if it isn't finished" }
    let reminderTime = "Reminder time"
    let sectionMoments = "Sunnah moments"
    let momentsHint = "A short dua at the moment it's sunnah. These come even in quiet hours, because they follow something you just did."
    let momentHome = "Leaving and coming home"
    func homeWifiIs(_ name: String) -> String { "By your home Wi-Fi: \(name)" }
    let momentHomeHint = "Recognised by your home Wi-Fi"
    let homeWifiChange = "Home Wi-Fi"
    let momentCar = "Getting into the car"
    func carIs(_ name: String) -> String { "When the phone connects to \(name)" }
    let momentCarHint = "Recognised by the car's Bluetooth"
    let momentBedtime = "Before sleep"
    func momentBedtimeHint(_ time: String) -> String { "When you put the phone on charge after \(time)" }
    let bedtimeFrom = "From"
    let sectionCalendar = "Islamic calendar"
    let hijriAdjust = "Hijri date"
    func daysOffset(_ n: Int) -> String {
        if n == 0 { return "No adjustment" }
        return "\(n > 0 ? "+" : "−")\(abs(n)) \(abs(n) == 1 ? "day" : "days")"
    }
    let hijriAdjustHint = "Calculated (Umm al-Qura). If your community started the month a day earlier or later by the moon, adjust it."
    let fastingReminders = "Fasting reminders"
    func fastingRemindersHint(_ time: String) -> String { "The evening before Arafah, Ashura, the white days and the six days of Shawwal, at \(time)" }
    let mondayThursday = "Mondays and Thursdays"
    let mondayThursdayHint = "Also remind the evening before"
    let specialZikr = "Special zikr on special days"
    let specialZikrHint = "Takbir in Dhul Hijjah, the dua of Arafah, the dua for Laylat al-Qadr"
    let sectionAppPause = "Pause before apps"
    let appPause = "Pause before distracting apps"
    let appPauseHint = "Zikr time before the app opens"
    let appPauseApps = "Apps"
    let appPauseTimes = "Say the zikr"
    func timesCount(_ n: Int) -> String { n == 1 ? "Once" : "\(n) times" }
    let appPauseNone = "None chosen"
    let appPauseSetupTitle = "Two permissions needed"
    let appPauseSetupShort = "Usage access and display over other apps. Tap to set up."
    let appPauseUsageBody = "Step 1 of 2: Usage access.\n\nThis lets the app see which app you open — nothing else: not what's on the screen, not your messages.\n\nOn the next screen, find Sakina, turn it on, then come back."
    let appPauseOverlayBody = "Step 2 of 2: Display over other apps.\n\nThis lets the pause appear on top of the app you open.\n\nOn the next screen, turn it on for Sakina, then come back.\n\nIf Android says “Restricted setting”: tap App info, then ⋮ (top right) → Allow restricted settings, and try again."
    func appPauseWatching(_ apps: String) -> String { "On for \(apps)" }
    let openSettings = "Open settings"
    let appInfo = "App info"
    let usageAccessName = "Usage access"
    let overlayName = "Display over other apps"
    let appPauseBlockedTitle = "Still off"
    func appPauseBlocked(_ what: String) -> String { "\(what) is still off for Sakina.\n\nIf the switch was grey and Android said “Restricted setting” or “App was denied access”, Android blocked it because the app was installed from a file, not from the Play Store. To allow it:\n\n1. Tap App info.\n2. Tap ⋮ (top right) → Allow restricted settings, and confirm with your PIN or fingerprint.\n3. Come back here and turn it on.\n\nIf there's no ⋮ menu, try turning the switch on once first, then look again." }
    let tryAgain = "Try again"
    let permissionMissing = "Permission not given, so this stays off."
    let homePermissionBody = "To recognise your home, the app needs the name of the Wi-Fi you're on. Android only gives Wi-Fi names to apps with location access.\n\nThe app never uses or sends your location — it only compares the Wi-Fi name."
    let proceed = "Continue"
    let homeBackgroundBody = "To notice the Wi-Fi while the app is closed, choose “Allow all the time” on the next screen."
    let homeNoWifi = "Connect to your home Wi-Fi and try again. (Location must be on in the quick panel.)"
    func homeConfirm(_ wifi: String) -> String { "Use “\(wifi)” as your home Wi-Fi?\n\nComing home: when the phone joins it. Leaving: about a minute after the phone switches to mobile data." }
    let noBluetoothDevices = "No paired Bluetooth devices. Pair the phone with your car first."
    let chooseCar = "Your car's Bluetooth"

    let tabAdhkar = "Adhkar"
    let tabProgress = "Progress"
    func ofGoalToday(_ goal: Int) -> String { "OF \(goal) TODAY" }
    let statToday = "today"
    let statThisMonth = "days this month"
    let statGoalDays = "days at goal"
    let statAllTime = "all time"
    let todaysAdhkar = "Today's adhkar"
    let badgeNow = "Now"
    func durationShort(_ minutes: Int) -> String {
        if minutes < 60 { return "\(minutes) min" }
        if minutes % 60 == 0 { return "\(minutes / 60) h" }
        return "\(minutes / 60) h \(minutes % 60) min"
    }
    let wirdShort = "×100"
    let sleepShort = "Sleep"
    let swipeHint = "Swipe for the next · tap the card to count"
    func round(_ n: Int) -> String { "Round \(n) · 33 beads a round" }
    let counted = "counted"
    let mashaAllah = "MashaAllah"
    let legendGoal = "Goal reached"
    let legendSome = "Some zikr"
    let legendMissed = "Missed"
    func goalLine(_ goal: Int) -> String { "goal \(goal)" }
    let countOne = "Count one"
    let undoOne = "Undo one"
    func hijriYear(_ year: Int) -> String { "\(year) AH" }
    let freeVerseMeaning = "Remember Allah with much remembrance. (Al-Ahzab 33:41)"

    let tourLabel = "Welcome"
    let tipLabel = "Did you know?"
    let tourClose = "Close"
    let tourNext = "Next"
    let tourStart = "Get started"
    let tipTry = "Try it"
    func tipCount(_ n: Int, total: Int) -> String { "\(n) of \(total)" }
    let tourReminderTitle = "A reminder that waits"
    let tourReminderBody = "At your interval, a zikr appears at the top of the screen: the Arabic, the transliteration and the meaning. Say it and tap the reminder to count it. While you use the phone, it waits at the top instead of hiding in the panel."
    let tourDayTitle = "Gentle with your day"
    let tourDayBody = "Quiet hours for work and sleep, and a pause during namaz. Fewer reminders while the phone is locked or you're busy. And no streaks: a missed day takes nothing away."
    let tourAppTitle = "Everything at hand"
    func tourAppBody(_ tabs: [String]) -> String { "At the bottom: \(tabs.dropLast(1).joined(separator: ", ")) and \(tabs.last ?? ""). Add your own zikr in Settings, in the first card. And once a day, Today shows one tip about what else the app can do." }
    let tipAppPauseTitle = "Pause before apps"
    let tipAppPauseBody = "Before Instagram, YouTube or any app you choose: zikr time: say a zikr a few times. Then carry on, or go back to the home screen."
    let tipMomentsTitle = "Sunnah at the right moment"
    let tipMomentsBody = "Duas when leaving and coming home, in the car and before sleep. The phone notices the moment by your home Wi-Fi, the car's Bluetooth and your bedtime."
    let tipAdhkarTitle = "Adhkar like stories"
    let tipAdhkarBody = "Morning and evening adhkar one card at a time: tap as you say them, or count with the volume buttons. In ×100, what you said in the adhkar already counts."
    let tipPrayerTitle = "Prayer times and the azan"
    let tipPrayerBody = "Set your location to see prayer times, hear the azan, pause reminders during namaz and get a tasbih reminder after it. Plus a Qibla compass."
    let tipCalendarTitle = "Islamic calendar"
    let tipCalendarBody = "The white days, Arafah, Tasu'a and Ashura, and Mondays and Thursdays if you like: the evening before, the app reminds you to fast."
    let tipWidgetsTitle = "Widgets and a quick button"
    let tipWidgetsBody = "Zikr, tasbih and prayer times right on your home screen, and a Pause button in the quick settings panel."
    let featuresSection = "Features"
    let featuresRow = "Feature tour"
    let motto = "Remember Allah, find stillness"
    func versionLine(_ version: String) -> String { "Version \(version)" }
    func featuresRowHint(_ count: Int) -> String { "\(count) cards on what the app can do" }

    let share = "Share"
    let shareTitle = "Share as a picture"
    let shareFailed = "Couldn't make the picture"
    let sharePost = "Post"
    let shareStory = "Story"
    let shareArabicOnly = "Arabic only"
    let shareSaved = "Saved to your photos"
    let shareSaveFailed = "Couldn't save the picture"

    let myDuas = "My duas"
    let addDua = "+ Add dua"
    let editDua = "Dua"
    let duasIntro = "The duas you want to make, and the times when dua is answered. Everything stays on this phone."
    let timesForDua = "Times for dua"
    func duaTimeName(_ time: DuaTime) -> String {
        switch time {
        case .lastThird: return "The last third of the night"
        case .friday: return "The last hour of Friday"
        case .adhan: return "Between the adhan and the iqamah"
        }
    }
    func duaTimeShort(_ time: DuaTime) -> String {
        switch time {
        case .lastThird: return "night"
        case .friday: return "Friday"
        case .adhan: return "after the adhan"
        }
    }
    func duaTimeWhen(_ time: DuaTime) -> String {
        switch time {
        case .lastThird: return "The night is counted from Maghrib to Fajr; its last third ends at Fajr."
        case .friday: return "The hour before Maghrib on Friday."
        case .adhan: return "From the adhan until the iqamah, at every prayer (the app counts 20 minutes)."
        }
    }
    func duaNotifText(_ time: DuaTime) -> String {
        switch time {
        case .lastThird: return "“Who is calling upon Me, that I may answer him?”"
        case .friday: return "The hour of Friday when dua is answered: seek it before Maghrib."
        case .adhan: return "A dua between the adhan and the iqamah is not turned away."
        }
    }
    func duaNotifYours(_ n: Int) -> String { n == 1 ? "You have 1 dua in your list." : "You have \(n) duas in your list." }
    func duaUntil(_ time: String) -> String { "Until \(time)" }
    func duaNow(_ name: String, until: String) -> String { "Now: \(name), until \(until)" }
    func duaNext(_ name: String, at: String) -> String { "Next: \(name), \(at)" }
    func duaAdhanNext(_ prayer: String, at: String) -> String { "Next: \(prayer), \(at)" }
    func duaCount(_ n: Int) -> String {
        switch n {
        case 0: return "No duas yet"
        case 1: return "1 dua"
        default: return "\(n) duas"
        }
    }
    let duaReminders = "Reminders"
    let duaNeedsLocationTitle = "Set your location"
    let duaNeedsLocation = "The times for dua follow the prayer times, which need your location."
    let duaNeedsLocationShort = "Set your location to see the times for dua"
    let duaEmpty = "Write what you want to ask Allah for: for yourself, your family, anyone. Then make these duas at the times above."
    let duasAnswered = "Answered — alhamdulillah"
    func answeredOn(_ date: String) -> String { "Answered on \(date)" }
    let suggestedDuas = "From the Qur'an and sunnah"
    let suggestedDuasHint = "Tap + to add one to your duas."
    let duaAdded = "Added to your duas"
    let duaText = "Your dua, in your own words"
    let duaTextHint = "e.g. Health for my mother"
    let duaArabic = "Arabic (optional)"
    let duaAnsweredSwitch = "Answered"
    let duaAnsweredHint = "It moves to the answered duas, with today's date"
    let duaFormError = "Write the dua, or its Arabic"
    let duaDeleteMessage = "Delete this dua?"
    let duaFridayHint = "Fridays, an hour before Maghrib. Quietly during quiet hours."
    let duaLastThirdHint = "Always quiet: no sound, no pop-up. For when you're up at night."
    let duaAdhanHint = "A few minutes after each adhan, outside quiet hours."
    let channelDua = "Times for dua"
    let channelDuaQuiet = "Times for dua (quiet)"
    let tipDuaTitle = "Your duas, at the right times"
    let tipDuaBody = "Keep a list of your duas, and get a gentle reminder in the last hour of Friday or the last third of the night, when dua is answered."
}
