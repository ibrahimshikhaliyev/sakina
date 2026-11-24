import Foundation

/// Every word the app shows: the menu, alerts, the card and both windows.
///
/// There is one implementation per language (`EnglishStrings`, `RussianStrings`) and no default
/// implementations, so adding a line here and forgetting a language is a compile error.
/// Get the current set with `store.translationLanguage.strings`.
protocol Strings {
    // MARK: Menu bar menu
    func counts(today: Int, goal: Int, total: Int) -> String
    /// "This month: 18 of 20 days": days with at least one zikr, out of the days of this month so far.
    func thisMonth(_ activeDays: Int, of daysSoFar: Int) -> String
    var paused: String { get }
    func pausedUntil(_ time: String) -> String
    /// `day` is a short weekday name, or nil when it's today.
    func outsideHours(day: String?, time: String) -> String
    var outsideHoursNoDays: String { get }
    /// `day` is a short weekday name, or nil when it's today.
    func noMoreReminders(day: String?, time: String) -> String
    var reminderOnScreen: String { get }
    func nextReminder(at time: String) -> String
    var remindNow: String { get }
    var remindEvery: String { get }
    func every(minutes: Int) -> String
    var randomInterval: String { get }
    var language: String { get }
    var doneShortcut: String { get }
    var shortcutOff: String { get }
    var manageZikrList: String { get }
    var settings: String { get }
    var pause30Minutes: String { get }
    var pause1Hour: String { get }
    var pauseUntilResumed: String { get }
    var resume: String { get }
    var playSound: String { get }
    var launchAtLogin: String { get }
    var quote: String { get }
    var quit: String { get }
    func statusTooltip(today: Int) -> String
    /// The menu line while "Remind less when I'm busy" has stepped back.
    var remindingLess: String { get }
    var remindAsUsual: String { get }
    /// The menu status while a due card waits for you to stop typing.
    var waitingForTyping: String { get }
    /// Tomorrow's recommended fast, e.g. Ashura. `name` is the special day's name.
    func fastTomorrow(_ name: String) -> String
    /// Tomorrow's weekly recommended fast. `weekday` is from `weekdaysLong`.
    func fastTomorrowWeekday(_ weekday: String) -> String

    // MARK: Alerts
    var ok: String { get }
    func shortcutTaken(_ symbol: String) -> String
    var shortcutTakenInfo: String { get }
    var launchAtLoginFailed: String { get }

    // MARK: Reminder card
    var cardTitle: String { get }
    var doneLabel: String { get }
    var skipHelp: String { get }
    func todayProgress(_ count: Int, goal: Int) -> String

    // MARK: Pause before distracting apps
    func pauseHeader(_ app: String) -> String
    var pausePrompt: String { get }
    var notNow: String { get }
    func notNowHelp(_ app: String) -> String
    func continueTo(_ app: String) -> String

    // MARK: Dates
    /// Short weekday names in `Calendar` order: index 0 is Sunday, 1 is Monday … 6 is Saturday.
    var weekdaysShort: [String] { get }
    /// Full weekday names, as used in the middle of a sentence, in the same order as `weekdaysShort`.
    var weekdaysLong: [String] { get }
    /// "today", "tomorrow", "in 5 days".
    func inDays(_ days: Int) -> String
    var yesterday: String { get }

    // MARK: Zikr List window
    var zikrListTitle: String { get }
    var zikrListHint: String { get }
    var addZikr: String { get }
    var editZikr: String { get }
    var myZikr: String { get }
    var builtIn: String { get }
    /// Can contain **bold** Markdown.
    var noCustomZikr: String { get }
    func zikrInReminders(_ enabled: Int, of total: Int) -> String
    var shownInReminders: String { get }
    var notShownInReminders: String { get }
    var edit: String { get }
    var delete: String { get }
    var cancel: String { get }
    var add: String { get }
    var save: String { get }
    var deleteTitle: String { get }
    func deleteMessage(_ name: String) -> String
    var arabicLabel: String { get }
    var transliterationLabel: String { get }
    var englishMeaningLabel: String { get }
    var russianMeaningLabel: String { get }
    var formHint: String { get }
    var exportList: String { get }
    var exportHelp: String { get }
    var nothingToExport: String { get }
    var importList: String { get }
    var importHelp: String { get }
    func imported(added: Int) -> String
    func importSkipped(existing: Int, unusable: Int) -> String
    var importFailed: String { get }
    var importFailedInfo: String { get }
    var exportFailed: String { get }

    // MARK: Settings window
    var settingsTitle: String { get }
    var motto: String { get }
    func versionLine(_ version: String) -> String
    var activeHours: String { get }
    var activeHoursToggle: String { get }
    var days: String { get }
    var from: String { get }
    var to: String { get }
    var activeHoursHint: String { get }
    var overnightHint: String { get }
    var allDayHint: String { get }
    var reminderCard: String { get }
    var mindfulDone: String { get }
    var mindfulDoneHint: String { get }
    var showVirtues: String { get }
    var showVirtuesHint: String { get }
    var interruptions: String { get }
    var waitForTyping: String { get }
    var remindLessWhenBusy: String { get }
    var interruptionsHint: String { get }
    var islamicCalendar: String { get }
    var hijriDateLabel: String { get }
    /// The date adjustment stepper's label: 0 = none, otherwise e.g. "+1 day".
    func dateAdjustment(_ days: Int) -> String
    var specialZikrToggle: String { get }
    var comingUp: String { get }
    var islamicCalendarHint: String { get }
    var appPause: String { get }
    var appPauseToggle: String { get }
    var addApp: String { get }
    var removeAppHelp: String { get }
    var noPausedApps: String { get }
    var chooseAppsMessage: String { get }
    var appPauseHint: String { get }
    var appearance: String { get }
    func themeHint(_ theme: AppTheme) -> String
    var dailyGoal: String { get }
    var zikrPerDay: String { get }
    var dailyGoalHint: String { get }
    var fridaySalawat: String { get }
    var fridaySalawatToggle: String { get }
    var fridaySalawatHint: String { get }
    var history: String { get }
    var last7Days: String { get }
    var thisMonthHint: String { get }
}

extension TranslationLanguage {
    /// All the words of the interface in this language.
    var strings: Strings {
        switch self {
        case .english: return EnglishStrings()
        case .russian: return RussianStrings()
        }
    }
}

/// Russian plural form for `n`: 1 минута, 2 минуты, 5 минут (and 21 минута, 11 минут…).
func ruPlural(_ n: Int, _ one: String, _ few: String, _ many: String) -> String {
    let n10 = abs(n) % 10, n100 = abs(n) % 100
    if n10 == 1 && n100 != 11 { return one }
    if (2...4).contains(n10) && !(12...14).contains(n100) { return few }
    return many
}

// MARK: - English

struct EnglishStrings: Strings {
    func counts(today: Int, goal: Int, total: Int) -> String { "Today: \(today) / \(goal)     All time: \(total)" }
    func thisMonth(_ activeDays: Int, of daysSoFar: Int) -> String {
        "This month: \(activeDays) of \(daysSoFar) \(daysSoFar == 1 ? "day" : "days")"
    }
    let paused = "Paused"
    func pausedUntil(_ time: String) -> String { "Paused until \(time)" }
    func outsideHours(day: String?, time: String) -> String {
        "Outside active hours — back \(day.map { "\($0) " } ?? "at ")\(time)"
    }
    let outsideHoursNoDays = "Outside active hours — no days chosen in Settings"
    func noMoreReminders(day: String?, time: String) -> String {
        "No more reminders until \(day.map { "\($0) " } ?? "")\(time)"
    }
    let reminderOnScreen = "Reminder is on screen"
    func nextReminder(at time: String) -> String { "Next reminder at \(time)" }
    let remindNow = "Remind Me Now"
    let remindEvery = "Remind Every"
    func every(minutes: Int) -> String {
        if minutes == 1 { return "1 minute" }
        if minutes % 60 == 0 { return minutes == 60 ? "1 hour" : "\(minutes / 60) hours" }
        return "\(minutes) minutes"
    }
    let randomInterval = "Random (5–15 minutes)"
    let language = "Language"
    let doneShortcut = "Done Shortcut"
    let shortcutOff = "Off"
    let manageZikrList = "Manage Zikr List…"
    let settings = "Settings…"
    let pause30Minutes = "Pause for 30 Minutes"
    let pause1Hour = "Pause for 1 Hour"
    let pauseUntilResumed = "Pause Until I Resume"
    let resume = "Resume Reminders"
    let playSound = "Play Sound"
    let launchAtLogin = "Launch at Login"
    let quote = "“Verily, in the remembrance of Allah\ndo hearts find rest.” — Ar-Ra'd 13:28"
    let quit = "Quit Sakina"
    func statusTooltip(today: Int) -> String { "Sakina — \(today) today" }
    let remindingLess = "Reminding less often — you seem busy"
    let remindAsUsual = "Remind as Usual"
    let waitingForTyping = "Waiting for a pause in your typing"
    func fastTomorrow(_ name: String) -> String { "Tomorrow: \(name) — a recommended fast" }
    func fastTomorrowWeekday(_ weekday: String) -> String { "Tomorrow is \(weekday) — a recommended fast" }

    let ok = "OK"
    func shortcutTaken(_ symbol: String) -> String { "\(symbol) is already used by another app" }
    let shortcutTakenInfo = "Please choose a different shortcut under Done Shortcut in the menu."
    let launchAtLoginFailed = "Couldn't change Launch at Login"

    let cardTitle = "Time to remember Allah"
    let doneLabel = "Done"
    let skipHelp = "Skip this one"
    func todayProgress(_ count: Int, goal: Int) -> String { "\(count) / \(goal) today" }

    func pauseHeader(_ app: String) -> String { "Before you open \(app)" }
    let pausePrompt = "Take a breath. Say it once."
    let notNow = "Not now"
    func notNowHelp(_ app: String) -> String { "Hide \(app) for now" }
    func continueTo(_ app: String) -> String { "Continue to \(app)" }

    let weekdaysShort = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
    let weekdaysLong = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
    func inDays(_ days: Int) -> String {
        switch days {
        case 0: return "today"
        case 1: return "tomorrow"
        default: return "in \(days) days"
        }
    }
    let yesterday = "yesterday"

    let zikrListTitle = "Zikr List"
    let zikrListHint = "Tick the zikr you want in your reminders, or add your own."
    let addZikr = "Add Zikr"
    let editZikr = "Edit Zikr"
    let myZikr = "My Zikr"
    let builtIn = "Built-in"
    let noCustomZikr = "You haven't added any zikr yet. Click **Add Zikr** to add your own."
    func zikrInReminders(_ enabled: Int, of total: Int) -> String { "\(enabled) of \(total) zikr in your reminders" }
    let shownInReminders = "Shown in reminders"
    let notShownInReminders = "Not shown in reminders"
    let edit = "Edit"
    let delete = "Delete"
    let cancel = "Cancel"
    let add = "Add"
    let save = "Save"
    let deleteTitle = "Delete this zikr?"
    func deleteMessage(_ name: String) -> String { "\(name) will be removed from your list." }
    let arabicLabel = "Arabic:"
    let transliterationLabel = "Transliteration:"
    let englishMeaningLabel = "English meaning:"
    let russianMeaningLabel = "Russian meaning:"
    let formHint = "Fill in the Arabic, the transliteration, or both. The meanings are optional: if one is empty, the card shows the other."
    let exportList = "Export…"
    let exportHelp = "Save the zikr you added to a file"
    let nothingToExport = "You haven't added any zikr yet"
    let importList = "Import…"
    let importHelp = "Add zikr from a file"
    func imported(added: Int) -> String { added == 0 ? "No new zikr in this file" : "Added \(added) zikr" }
    func importSkipped(existing: Int, unusable: Int) -> String {
        var lines: [String] = []
        if existing > 0 { lines.append("\(existing) already in your list.") }
        if unusable > 0 { lines.append("\(unusable) skipped: no Arabic or transliteration.") }
        return lines.joined(separator: "\n")
    }
    let importFailed = "Couldn't read this file"
    let importFailedInfo = "Choose a JSON file with a zikr list, like one exported from Sakina."
    let exportFailed = "Couldn't save the file"

    let settingsTitle = "Settings"
    let motto = "Remember Allah, find stillness"
    func versionLine(_ version: String) -> String { "Version \(version)" }
    let activeHours = "Active hours"
    let activeHoursToggle = "Only remind me during active hours"
    let days = "Days"
    let from = "From"
    let to = "To"
    let activeHoursHint = "Outside these hours no new reminders appear. A card already on screen stays until you close it."
    let overnightHint = "Ends the next day."
    let allDayHint = "Start and end are the same, so reminders run all day on the chosen days."
    let reminderCard = "Reminder card"
    let mindfulDone = "Mindful Done"
    let mindfulDoneHint = "Done becomes available after 2 seconds — time to actually say the zikr."
    let showVirtues = "Show virtues"
    let showVirtuesHint = "Under the meaning, a short virtue of the zikr from the Qur'an or an authentic hadith, with its source. They take turns."
    let interruptions = "Interruptions"
    let waitForTyping = "Wait until I stop typing"
    let remindLessWhenBusy = "Remind less when I'm busy"
    let interruptionsHint = "Wait until I stop typing: a reminder that comes due while you're typing appears once you stop for 4 seconds, and never waits more than 3 minutes. Remind less when I'm busy: after 3 reminders in a row closed with ×, they come half as often; after 3 more, a third as often. One Done, Remind as Usual in the menu, or a new day brings back your normal interval."
    let islamicCalendar = "Islamic calendar"
    let hijriDateLabel = "Hijri date today"
    func dateAdjustment(_ days: Int) -> String {
        if days == 0 { return "Date adjustment: none" }
        let sign = days > 0 ? "+" : "−"
        return "Date adjustment: \(sign)\(abs(days)) \(abs(days) == 1 ? "day" : "days")"
    }
    let specialZikrToggle = "Special zikr on special days"
    let comingUp = "Coming up"
    let islamicCalendarHint = "Dates follow the Umm al-Qura calendar, like your phone. If the month starts a day earlier or later where you live, adjust the date. With special zikr on, about half of the reminders show takbir in the first 13 days of Dhul Hijjah and on Eid al-Fitr, the dua of Arafah on the day of Arafah, and the dua for pardon in the last ten nights of Ramadan. The menu shows the Hijri date and tomorrow's recommended fast; your phone sends the fasting reminders."
    let appPause = "Pause before distracting apps"
    let appPauseToggle = "Pause before opening these apps"
    let addApp = "Add App…"
    let removeAppHelp = "Remove from the list"
    let noPausedApps = "No apps chosen yet."
    let chooseAppsMessage = "Choose the apps you'd like a pause before"
    let appPauseHint = "When you switch to one of these apps, a calm card asks you to take a breath and say a zikr. After 5 seconds you can choose Not now, which hides the app, or continue to it. Once you continue, it won't ask again until you've been away from that app for more than 2 minutes. It only appears during active hours, and never while reminders are paused or a reminder is on screen."
    let appearance = "Appearance"
    func themeHint(_ theme: AppTheme) -> String {
        switch theme {
        case .sage: return "Calm, muted green with warm white. The default."
        case .sea: return "Teal: blue-green, the hues people find most calming."
        case .sand: return "Warm sand with olive: soft and cosy."
        case .night: return "Deep navy with gold, always dark. Gentle on the eyes in the evening."
        }
    }
    let dailyGoal = "Daily goal"
    let zikrPerDay = "Zikr per day"
    let dailyGoalHint = "Your progress shows in the menu and on the card, e.g. 12 / 100."
    let fridaySalawat = "Friday salawat"
    let fridaySalawatToggle = "Show salawat more often on Fridays"
    let fridaySalawatHint = "On Fridays about half the reminders will be Allahumma salli 'ala Muhammad, if it's ticked in your zikr list."
    let history = "History"
    let last7Days = "Last 7 days"
    let thisMonthHint = "A day counts when you complete at least one zikr on it. A missed day doesn't reset anything."
}

// MARK: - Russian

struct RussianStrings: Strings {
    func counts(today: Int, goal: Int, total: Int) -> String { "Сегодня: \(today) / \(goal)     Всего: \(total)" }
    /// After «из» the noun is genitive: из 1 дня, из 21 дня, but из 2 / 5 / 11 дней.
    func thisMonth(_ activeDays: Int, of daysSoFar: Int) -> String {
        "В этом месяце: \(activeDays) из \(daysSoFar) \(ruPlural(daysSoFar, "дня", "дней", "дней"))"
    }
    let paused = "Пауза"
    func pausedUntil(_ time: String) -> String { "Пауза до \(time)" }
    func outsideHours(day: String?, time: String) -> String {
        "Вне расписания до \(day.map { "\($0.lowercased()), " } ?? "")\(time)"
    }
    let outsideHoursNoDays = "Вне расписания — в настройках не выбраны дни"
    func noMoreReminders(day: String?, time: String) -> String {
        "Напоминаний не будет до \(day.map { "\($0.lowercased()), " } ?? "")\(time)"
    }
    let reminderOnScreen = "Напоминание на экране"
    func nextReminder(at time: String) -> String { "Следующее напоминание в \(time)" }
    let remindNow = "Напомнить сейчас"
    let remindEvery = "Как часто напоминать"
    func every(minutes: Int) -> String {
        if minutes == 1 { return "Каждую минуту" }
        if minutes == 60 { return "Каждый час" }
        if minutes % 60 == 0 {
            let hours = minutes / 60
            return "Каждые \(hours) \(ruPlural(hours, "час", "часа", "часов"))"
        }
        return "Каждые \(minutes) \(ruPlural(minutes, "минуту", "минуты", "минут"))"
    }
    let randomInterval = "Случайно (5–15 минут)"
    let language = "Язык"
    let doneShortcut = "Сочетание клавиш для «Готово»"
    let shortcutOff = "Выключено"
    let manageZikrList = "Список зикров…"
    let settings = "Настройки…"
    let pause30Minutes = "Пауза на 30 минут"
    let pause1Hour = "Пауза на 1 час"
    let pauseUntilResumed = "Пауза, пока не продолжу"
    let resume = "Продолжить напоминания"
    let playSound = "Звук напоминания"
    let launchAtLogin = "Открывать при входе в систему"
    let quote = "«Воистину, сердца утешаются\nпри поминании Аллаха!» — Ар-Раад 13:28"
    let quit = "Завершить Sakina"
    func statusTooltip(today: Int) -> String { "Sakina — сегодня: \(today)" }
    let remindingLess = "Напоминаю реже — похоже, вы заняты"
    let remindAsUsual = "Напоминать как обычно"
    let waitingForTyping = "Жду паузы в наборе текста"
    func fastTomorrow(_ name: String) -> String { "Завтра — \(name), желательный пост" }
    func fastTomorrowWeekday(_ weekday: String) -> String { "Завтра \(weekday) — желательный пост" }

    let ok = "ОК"
    func shortcutTaken(_ symbol: String) -> String { "Сочетание \(symbol) уже занято другой программой" }
    let shortcutTakenInfo = "Выберите в меню другое сочетание клавиш."
    let launchAtLoginFailed = "Не удалось изменить автозапуск"

    let cardTitle = "Время поминать Аллаха"
    let doneLabel = "Готово"
    let skipHelp = "Пропустить"
    func todayProgress(_ count: Int, goal: Int) -> String { "Сегодня: \(count) / \(goal)" }

    func pauseHeader(_ app: String) -> String { "Перед тем как открыть \(app)" }
    let pausePrompt = "Сделайте вдох и скажите это один раз."
    let notNow = "Не сейчас"
    func notNowHelp(_ app: String) -> String { "Скрыть \(app)" }
    func continueTo(_ app: String) -> String { "Открыть \(app)" }

    let weekdaysShort = ["Вс", "Пн", "Вт", "Ср", "Чт", "Пт", "Сб"]
    let weekdaysLong = ["воскресенье", "понедельник", "вторник", "среда", "четверг", "пятница", "суббота"]
    func inDays(_ days: Int) -> String {
        switch days {
        case 0: return "сегодня"
        case 1: return "завтра"
        default: return "через \(days) \(ruPlural(days, "день", "дня", "дней"))"
        }
    }
    let yesterday = "вчера"

    let zikrListTitle = "Список зикров"
    let zikrListHint = "Отметьте зикры для напоминаний или добавьте свои."
    let addZikr = "Добавить зикр"
    let editZikr = "Изменить зикр"
    let myZikr = "Мои зикры"
    let builtIn = "Встроенные"
    let noCustomZikr = "Вы ещё не добавили свои зикры. Нажмите **Добавить зикр**."
    func zikrInReminders(_ enabled: Int, of total: Int) -> String {
        "В напоминаниях \(enabled) из \(total) \(ruPlural(total, "зикра", "зикров", "зикров"))"
    }
    let shownInReminders = "Показывается в напоминаниях"
    let notShownInReminders = "Не показывается в напоминаниях"
    let edit = "Изменить"
    let delete = "Удалить"
    let cancel = "Отменить"
    let add = "Добавить"
    let save = "Сохранить"
    let deleteTitle = "Удалить этот зикр?"
    func deleteMessage(_ name: String) -> String { "«\(name)» будет удалён из списка." }
    let arabicLabel = "Арабский:"
    let transliterationLabel = "Транслитерация:"
    let englishMeaningLabel = "Перевод на английский:"
    let russianMeaningLabel = "Перевод на русский:"
    let formHint = "Заполните арабский текст, транслитерацию или и то и другое. Переводы необязательны: если одного нет, на карточке будет другой."
    let exportList = "Экспорт…"
    let exportHelp = "Сохранить добавленные вами зикры в файл"
    let nothingToExport = "Вы ещё не добавили свои зикры"
    let importList = "Импорт…"
    let importHelp = "Добавить зикры из файла"
    func imported(added: Int) -> String { added == 0 ? "В файле нет новых зикров" : "Добавлено зикров: \(added)" }
    func importSkipped(existing: Int, unusable: Int) -> String {
        var lines: [String] = []
        if existing > 0 { lines.append("Уже были в списке: \(existing).") }
        if unusable > 0 { lines.append("Пропущено без арабского текста и транслитерации: \(unusable).") }
        return lines.joined(separator: "\n")
    }
    let importFailed = "Не удалось прочитать файл"
    let importFailedInfo = "Выберите JSON-файл со списком зикров, например экспортированный из Sakina."
    let exportFailed = "Не удалось сохранить файл"

    let settingsTitle = "Настройки"
    let motto = "Поминай Аллаха — обрети покой"
    func versionLine(_ version: String) -> String { "Версия \(version)" }
    let activeHours = "Расписание"
    let activeHoursToggle = "Напоминать только в заданные часы"
    let days = "Дни"
    let from = "С"
    let to = "До"
    let activeHoursHint = "В остальное время новые напоминания не появляются. Карточка, которая уже на экране, остаётся, пока вы её не закроете."
    let overnightHint = "Заканчивается на следующий день."
    let allDayHint = "Начало и конец совпадают, поэтому напоминания идут весь день в выбранные дни."
    let reminderCard = "Карточка напоминания"
    let mindfulDone = "Осознанное «Готово»"
    let mindfulDoneHint = "«Готово» становится доступным через 2 секунды — время, чтобы произнести зикр."
    let showVirtues = "Показывать достоинства"
    let showVirtuesHint = "Под переводом — короткое достоинство зикра из Корана или достоверного хадиса, с источником. Они сменяют друг друга."
    let interruptions = "Чтобы не мешать"
    let waitForTyping = "Ждать паузы в наборе текста"
    let remindLessWhenBusy = "Реже, когда я занят"
    let interruptionsHint = "Ждать паузы: если напоминание пришло, пока вы печатаете, карточка появится, когда вы остановитесь на 4 секунды, и не позже чем через 3 минуты. Реже, когда я занят: после 3 напоминаний подряд, закрытых крестиком, они приходят в 2 раза реже, ещё после 3 — в 3 раза реже. Одно «Готово», «Напоминать как обычно» в меню или новый день возвращают обычный интервал."
    let islamicCalendar = "Исламский календарь"
    let hijriDateLabel = "Сегодня по хиджре"
    func dateAdjustment(_ days: Int) -> String {
        if days == 0 { return "Поправка даты: нет" }
        let sign = days > 0 ? "+" : "−"
        return "Поправка даты: \(sign)\(abs(days)) \(ruPlural(abs(days), "день", "дня", "дней"))"
    }
    let specialZikrToggle = "Особые зикры в особые дни"
    let comingUp = "Ближайшие даты"
    let islamicCalendarHint = "Даты — по календарю Умм аль-Кура, как на телефоне. Если у вас месяц начинается на день раньше или позже, поправьте дату. С особыми зикрами примерно половина напоминаний — такбир в первые 13 дней зуль-хиджа и в Ураза-байрам, мольба дня Арафа в день Арафа и мольба о прощении в последние десять ночей Рамадана. В меню видны дата по хиджре и желательный пост завтра; напоминания о посте присылает телефон."
    let appPause = "Пауза перед отвлекающими приложениями"
    let appPauseToggle = "Делать паузу перед этими приложениями"
    let addApp = "Добавить приложение…"
    let removeAppHelp = "Убрать из списка"
    let noPausedApps = "Приложения ещё не выбраны."
    let chooseAppsMessage = "Выберите приложения, перед которыми нужна пауза"
    let appPauseHint = "Когда вы переходите в одно из этих приложений, спокойная карточка предлагает сделать вдох и произнести зикр. Через 5 секунд можно выбрать «Не сейчас» — приложение скроется — или открыть его. Если вы его открыли, пауза не повторится, пока вы не пробудете вне этого приложения больше 2 минут. Пауза бывает только в заданные часы и никогда — во время паузы напоминаний или когда на экране напоминание."
    let appearance = "Оформление"
    func themeHint(_ theme: AppTheme) -> String {
        switch theme {
        case .sage: return "Спокойный приглушённый зелёный и тёплый белый. По умолчанию."
        case .sea: return "Сине-зелёный — оттенки, которые людей успокаивают больше всего."
        case .sand: return "Тёплый песочный с оливковым: мягкий и уютный."
        case .night: return "Тёмно-синий с золотом, всегда тёмная. Бережёт глаза вечером."
        }
    }
    let dailyGoal = "Дневная цель"
    let zikrPerDay = "Зикров в день"
    let dailyGoalHint = "Прогресс виден в меню и на карточке, например 12 / 100."
    let fridaySalawat = "Салават в пятницу"
    let fridaySalawatToggle = "Чаще показывать салават по пятницам"
    let fridaySalawatHint = "По пятницам примерно половина напоминаний — «Аллахумма салли ‘аля Мухаммад», если этот зикр отмечен в списке."
    let history = "История"
    let last7Days = "Последние 7 дней"
    let thisMonthHint = "День засчитывается, если в этот день был хотя бы один зикр. Пропущенный день ничего не обнуляет."
}

// MARK: - Dates and times

@MainActor
enum Format {
    private static let timeFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .none
        f.timeStyle = .short
        return f
    }()

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .short
        f.timeStyle = .none
        return f
    }()

    /// A time like "08:00", in the Mac's own 12- or 24-hour style.
    static func time(_ date: Date) -> String { timeFormatter.string(from: date) }

    /// The short weekday name, or nil when `date` is today.
    static func weekday(_ date: Date, _ s: Strings, calendar: Calendar = .current) -> String? {
        if calendar.isDateInToday(date) { return nil }
        return s.weekdaysShort[calendar.component(.weekday, from: date) - 1]
    }

    /// "10:05" today, "yesterday 10:05", "Mon 10:05" within the last week, otherwise a date and time.
    static func dayAndTime(_ date: Date, _ s: Strings, calendar: Calendar = .current) -> String {
        let t = time(date)
        if calendar.isDateInToday(date) { return t }
        if calendar.isDateInYesterday(date) { return "\(s.yesterday) \(t)" }
        if let weekAgo = calendar.date(byAdding: .day, value: -6, to: calendar.startOfDay(for: Date())), date >= weekAgo {
            return "\(s.weekdaysShort[calendar.component(.weekday, from: date) - 1]) \(t)"
        }
        return "\(dateFormatter.string(from: date)) \(t)"
    }
}
