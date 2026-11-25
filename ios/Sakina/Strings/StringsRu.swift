import Foundation

/// The interface in Russian (the Android app's `Ru` in Strings.kt).
struct RussianStrings: Strings {
    let done = "Готово"
    let skip = "Пропустить"
    let cancel = "Отмена"
    let save = "Сохранить"
    let add = "Добавить"
    let delete = "Удалить"
    let allow = "Разрешить"
    let back = "‹ Назад"
    let off = "Выкл."
    let settings = "Настройки"
    func today(_ count: Int) -> String { "Сегодня: \(count)" }
    func todayOfGoal(_ count: Int, goal: Int) -> String { "Сегодня: \(count) / \(goal)" }
    func ofGoal(_ count: Int, goal: Int) -> String { "\(count) из \(goal)" }
    let quote = "«Воистину, сердца утешаются при поминании Аллаха!» — Ар-Раад 13:28"
    let weekdaysShort = ["Пн", "Вт", "Ср", "Чт", "Пт", "Сб", "Вс"]
    let everyDay = "Каждый день"
    let weekdays = "Пн–Пт"
    func minutes(_ n: Int) -> String { "\(n) \(ruPlural(n, one: "минута", few: "минуты", many: "минут"))" }
    func days(_ n: Int) -> String { "\(n) \(ruPlural(n, one: "день", few: "дня", many: "дней"))" }
    func zikrCount(_ n: Int) -> String { "\(n) \(ruPlural(n, one: "зикр", few: "зикра", many: "зикров"))" }

    let todayTitle = "Сегодня"
    func allTime(_ n: Int) -> String { "Всего: \(n)" }
    func thisMonth(_ active: Int, days: Int) -> String { "В этом месяце: \(daysOf(active, days: days))" }
    // After «из» Russian uses the genitive: из 1 дня, из 2 дней, из 21 дня.
    func daysOf(_ active: Int, days: Int) -> String { "\(active)\u{00A0}из\u{00A0}\(days)\u{00A0}\(ruPlural(days, one: "дня", few: "дней", many: "дней"))" }
    let welcomeBack = "С возвращением. Начните с одного зикра — этого достаточно."
    let goalReached = "Цель достигнута — МашаАллах!"
    let paused = "Пауза"
    func pausedUntil(_ time: String) -> String { "Пауза до \(time)" }
    func quietUntil(_ time: String) -> String { "Тихие часы до \(time)" }
    func nextAt(_ time: String) -> String { "Следующее напоминание в \(time)" }
    let tip = "Совет: нажмите на само напоминание, чтобы засчитать его."
    let remindNow = "Напомнить сейчас"
    let pause = "Пауза"
    let resume = "Продолжить"
    let pauseTitle = "Приостановить напоминания"
    let pause30 = "На 30 минут"
    let pause60 = "На 1 час"
    let pauseForever = "Пока не продолжу"
    let tasbihCounter = "Счётчик тасбиха"
    let tasbihCounterHint = "33 · 33 · 34 после намаза или свободный счёт"
    let morningAdhkar = "Утренние азкары"
    let eveningAdhkar = "Вечерние азкары"
    let adhkarHint = "Аят аль-Курси, три последние суры и другие"
    let prayerTimes = "Время намаза"
    let prayerNames = ["Фаджр", "Восход", "Зухр", "Аср", "Магриб", "Иша"]
    let setUpPrayer = "Настроить время намаза"
    let setUpPrayerHint = "Пауза в напоминаниях во время намаза и напоминание о тасбихе после него"
    let history = "История"
    let last7 = "7 дней"
    let last30 = "30 дней"
    func averagePerDay(_ n: Int) -> String { "В среднем: \(n) в день" }
    let notificationsOffTitle = "Уведомления выключены"
    let notificationsOffBody = "Напоминания приходят как уведомления. Включите их, чтобы видеть напоминания."
    let turnOn = "Включить"
    let fullScreenTitle = "Оставлять напоминание на экране"
    let fullScreenBody = "Разрешите полноэкранные уведомления, чтобы напоминание оставалось вверху экрана, пока вы на него не нажмёте, а не пряталось в панели уведомлений."
    let batteryTitle = "Напоминания вовремя"
    let batteryBody = "Samsung может «усыплять» приложения для экономии батареи, и тогда напоминания опаздывают или пропадают. Разрешите Sakina работать в фоне."

    let sectionReminders = "Напоминания"
    let interval = "Как часто"
    func intervalValue(_ minutes: Int) -> String {
        switch minutes {
        case 1: return "Каждую минуту"
        case 60: return "Каждый час"
        case 120: return "Каждые 2 часа"
        default: return "Каждые \(minutes) \(ruPlural(minutes, one: "минуту", few: "минуты", many: "минут"))"
        }
    }
    let randomInterval = "Случайно, каждые 5–15 минут"
    let lockedInterval = "Когда телефон заблокирован"
    let lockedSame = "Как обычно"
    let alert = "Оповещение"
    let alertSound = "Звук и вибрация"
    let alertVibrate = "Только вибрация"
    let alertSilent = "Без звука"
    let stayOnScreen = "Оставлять на экране до ответа"
    let stayOnScreenHint = "Пока вы пользуетесь телефоном, напоминание ждёт вверху экрана, а не прячется в панели"
    let mindfulDone = "Осознанное «Готово»"
    let mindfulDoneHint = "Нажатие на напоминание открывает карточку, где «Готово» становится доступным через 2 секунды — время, чтобы произнести зикр"
    let fridaySalawat = "Больше салавата по пятницам"
    let fridaySalawatHint = "В джума салават будет примерно в половине напоминаний"
    let sectionQuiet = "Тихие часы"
    let quietHint = "В эти часы телефон не напоминает. На работе вам напоминает Mac."
    let quietWork = "Работа"
    let quietSleep = "Сон"
    let changeHours = "Изменить часы"
    let start = "Начало"
    let end = "Конец"
    let daysTitle = "Дни"
    let sectionGoal = "Дневная цель"
    let dailyGoal = "Дневная цель"
    let sectionZikr = "Зикры"
    let zikrList = "Список зикров"
    func zikrInReminders(_ enabled: Int, total: Int) -> String { "\(enabled) из \(total) в напоминаниях" }
    let language = "Язык"
    let sectionPrayer = "Время намаза"
    let location = "Местоположение"
    let locationNotSet = "Не задано"
    let useMyLocation = "Определить автоматически"
    let enterCoordinates = "Ввести координаты"
    let latitude = "Широта (например 55.75)"
    let longitude = "Долгота (например 37.62)"
    let locationFailed = "Не удалось определить местоположение. Включите геолокацию или введите координаты."
    let method = "Метод расчёта"
    let asr = "Время Асра"
    let asrStandard = "Стандартный (шафиитский, маликитский, ханбалитский)"
    let asrHanafi = "Ханафитский"
    let pauseForNamaz = "Пауза во время намаза"
    let tasbihAfterNamaz = "Напоминание о тасбихе после намаза"
    let tasbihAfterNamazHint = "Напомнить о тасбихе, когда закончится пауза для намаза"

    let adhan = "Азан"
    let adhanAllPrayers = "Все пять намазов"
    let adhanPrayersTitle = "Азан в эти намазы"
    let adhanSound = "Звук азана"
    let adhanBuiltIn = "Встроенный азан"
    let adhanFromPhone = "Выбрать из телефона…"
    let adhanFajrSound = "Звук для Фаджра"
    let adhanSameAsOthers = "Как у остальных"
    let adhanFajrHint = "Встроенная запись — обычный азан, без слов «ас-саляту хайрун мин ан-наум». Для Фаджра можно выбрать азан Фаджра, сохранённый на телефоне."
    let adhanThroughSilent = "Даже в беззвучном режиме"
    let adhanThroughSilentHint = "Звучит как будильник — и в беззвучном режиме, и в режиме «Не беспокоить»"
    let adhanListen = "Послушать азан"
    let adhanNeedsLocation = "Укажите место выше, чтобы азан знал время намаза."
    func adhanTitle(_ prayer: String) -> String { "Азан · \(prayer)" }
    func adhanText(_ prayer: String) -> String { "Наступило время намаза \(prayer)" }
    let stop = "Стоп"
    let channelAdhan = "Азан"
    let channelAdhanHint = "Азан во время намаза"

    let qibla = "Кибла"
    let qiblaNeedsLocation = "Укажите место в Настройках → Время намаза — и здесь появится направление на Киблу."
    let qiblaSetLocation = "Указать место"
    let qiblaFromNorth = "от севера"
    let qiblaToMakkah = "до Мекки"
    let qiblaFacing = "Вы смотрите на Киблу"
    func qiblaTurn(_ right: Bool, degrees: Int) -> String { right ? "Поверните направо на \(degrees)°" : "Поверните налево на \(degrees)°" }
    let qiblaHoldFlat = "Держите телефон горизонтально, подальше от металла и магнитов"
    let qiblaCalibrate = "Компасу нужна калибровка: поводите телефоном восьмёркой"
    let qiblaNoCompassTitle = "На телефоне нет компаса"
    func qiblaNoCompass(_ degrees: Int) -> String { "Кибла — \(degrees)° по часовой стрелке от севера. На циферблате север сверху." }
    let compassPoints = ["С", "В", "Ю", "З"]
    func km(_ n: Int) -> String { "\(groupedNumber(n, locale: Locale(identifier: "ru"))) км" }
    func qiblaSummary(_ degrees: Int, km: Int) -> String { "\(degrees)° от севера · до Мекки \(self.km(km))" }
    let sectionAdhkar = "Азкары"
    let adhkarReminders = "Напоминать об утренних и вечерних азкарах"
    let morning = "Утром"
    let evening = "Вечером"

    let zikrListHint = "Отметьте зикры для напоминаний или добавьте свои."
    let addZikr = "+  Добавить зикр"
    let myZikr = "Мои зикры"
    let builtIn = "Встроенные"
    let noZikrYet = "Вы ещё не добавили свои зикры. Нажмите «Добавить зикр»."
    let editZikr = "Изменить зикр"
    let arabic = "Арабский"
    let transliteration = "Транслитерация"
    func meaningIn(_ language: TranslationLanguage) -> String {
        switch language {
        case .english: return "Перевод на английский"
        case .russian: return "Перевод на русский"
        case .azerbaijani: return "Перевод на азербайджанский"
        case .turkish: return "Перевод на турецкий"
        }
    }
    let formHint = "Заполните арабский текст, транслитерацию или и то и другое. Переводы необязательны: если вашего нет, напоминание покажет другой."
    let formError = "Заполните арабский текст или транслитерацию"
    let deleteTitle = "Удалить этот зикр?"
    func deleteMessage(_ name: String) -> String { "«\(name)» будет удалён из списка." }
    let export = "Экспорт"
    let `import` = "Импорт"
    let nothingToExport = "Вы ещё не добавили свои зикры."
    func imported(_ n: Int) -> String { n == 0 ? "В файле нет новых зикров." : "Добавлено: \(zikrCount(n))." }
    let importFailed = "Не удалось прочитать файл."
    let exported = "Список зикров сохранён."

    let tasbih = "Тасбих"
    let afterNamaz = "После намаза"
    let freeCount = "Свободный счёт"
    let order = "Порядок"
    let subhanFirst = "Сначала СубханАллах (33 · 33 · 34)"
    let akbarFirst = "Сначала Аллаху Акбар (34 · 33 · 33)"
    let target = "Цель"
    let noTarget = "Без цели"
    let tapAnywhere = "Нажимайте в любом месте или кнопку громкости"
    let reset = "Сброс"
    let tasbihComplete = "Готово — да примет Аллах"

    let tapCard = "Нажимайте на карточку каждый раз, когда произносите"
    let oneByOne = "По одному"
    let asList = "Списком"
    let previous = "‹ Предыдущий"
    let next = "Следующий ›"
    let tapOrVolume = "Нажимайте в любом месте или кнопку громкости"
    func times(_ n: Int) -> String { "×\(n)" }
    let adhkarComplete = "Всё прочитано — да примет Аллах"

    let channelReminders = "Напоминания о зикре"
    let channelVibrate = "Напоминания о зикре (вибрация)"
    let channelSilent = "Напоминания о зикре (без звука)"
    let channelOther = "Азкары и тасбих"
    let tasbihNotifTitle = "Тасбих после намаза"
    let tasbihNotifText = "33 СубханАллах · 33 Альхамдулиллях · 34 Аллаху Акбар"
    let openCounter = "Открыть счётчик"
    let adhkarNotifText = "Нажмите, чтобы прочитать"

    let widgetDescription = "Текущий зикр, счёт за сегодня и кнопка «Готово»"
    let sectionAppearance = "Оформление"
    func themeHint(_ theme: AppTheme) -> String {
        switch theme {
        case .sage: return "Спокойный приглушённый зелёный и тёплый белый."
        case .sea: return "Сине-зелёный — оттенки, которые людей успокаивают больше всего."
        case .sand: return "Тёплый песочный с оливковым: мягкий и уютный."
        case .sky: return "Мягкий голубой и жемчужно-белый: светлая и воздушная."
        case .night: return "Тёмно-синий с сияющим золотом, всегда тёмная. По умолчанию."
        case .emerald: return "Глубокий изумрудный с золотом, всегда тёмная."
        case .dusk: return "Фиолетовые сумерки с мягкой лавандой, всегда тёмная."
        case .moon: return "Сине-чёрная ночь с серебром, всегда тёмная."
        }
    }
    let nextAtLabel = "Следующее в"
    let pausedUntilLabel = "Пауза до"
    let quietUntilLabel = "Тишина до"
    let nextPrayer = "Следующий намаз"
    func inTime(_ time: String) -> String { "через \(time)" }
    let sectionWidgets = "Виджеты и ярлыки"
    let widgets = [
        ("Текущий зикр", "4 × 2 · зикр, счёт за сегодня и «Готово»"),
        ("Тасбих", "2 × 2 · нажимайте, чтобы считать 33 · 33 · 34"),
        ("Следующий намаз", "4 × 1 · обратный отсчёт; если растянуть — все времена"),
        ("Время намаза", "4 × 1 · все времена со значками, текущий и следующий выделены"),
        ("Кнопка «Готово»", "1 × 1 · одно нажатие — один зикр"),
        ("Азкары", "4 × 1 · утренние или вечерние, сколько прочитано"),
        ("Сегодня", "2 × 2 · прогресс к цели и дни в этом месяце"),
        ("Последние 7 дней", "4 × 2 · столбик на каждый день"),
        ("Напоминания", "2 × 1 · следующее напоминание и кнопка паузы"),
    ]
    let widgetsHint = "Нажмите на виджет, чтобы добавить его на главный экран. А если удерживать значок приложения, появятся ярлыки: тасбих, азкары и «Напомнить сейчас»."
    let widgetsManual = "Удерживайте пустое место на главном экране, нажмите «Виджеты» и найдите Sakina."
    let tileLabel = "Зикр"
    let tileAdd = "Кнопка паузы в шторке"
    let tileAddHint = "Пауза и продолжение напоминаний прямо из шторки"

    let fatigueNote = "Напоминаю реже — похоже, вы заняты"
    let remindAsUsual = "Напоминать как обычно"
    let wird = "Сто раз в день"
    let wirdComplete = "На сегодня всё сказано по 100 раз"
    func wirdProgress(_ done: Int, total: Int) -> String { "Сегодня выполнено \(done) из \(total)" }
    let sleepAdhkar = "Перед сном"
    let sleepAdhkarHint = "Аят аль-Курси, конец «аль-Бакары», три суры «Куль» и тасбих"
    let islamicCalendar = "Исламский календарь"
    func inDays(_ n: Int) -> String {
        switch n {
        case 0: return "сегодня"
        case 1: return "завтра"
        default: return "через \(n) \(ruPlural(n, one: "день", few: "дня", many: "дней"))"
        }
    }
    let thisMonthTitle = "Этот месяц"
    let gardenHint = "листок — день с зикром, золотой — цель"
    let bedtimeTitle = "Перед сном"
    let bedtimeText = "Аят аль-Курси, два последних аята «аль-Бакары», три суры «Куль» и тасбих"
    let open = "Открыть"
    func tomorrowIs(_ name: String) -> String { "Завтра: \(name)" }
    let momentLeavingTitle = "Выходя из дома"
    let momentComingTitle = "Входя в дом"
    let momentRidingTitle = "В машине"
    func pauseBefore(_ app: String) -> String { "Перед \(app)" }
    let zikrTime = "Время зикра"
    func pauseHint(_ n: Int) -> String { n == 1 ? "Произнесите это один раз и нажмите на круг." : "Произнесите это \(n) \(ruPlural(n, one: "раз", few: "раза", many: "раз")), нажимая на круг каждый раз." }
    let notNow = "Не сейчас"
    func continueTo(_ app: String) -> String { "Открыть \(app)" }
    func closedToday(_ n: Int) -> String { "Сегодня вы \(n) \(ruPlural(n, one: "раз", few: "раза", many: "раз")) выбрали «Не сейчас» 🌿" }
    let showVirtues = "Показывать достоинства"
    let showVirtuesHint = "Хадис или аят о зикре, с источником"
    let lessWhenBusy = "Реже, когда я занят"
    let lessWhenBusyHint = "После 3 пропущенных напоминаний подряд интервал на сегодня удваивается (потом утраивается). Одно «Готово» — и всё как обычно."
    let adhkarTiming = "Когда напоминать"
    let adhkarAfterPrayer = "После Фаджра и Асра"
    let adhkarFixed = "В выбранное время"
    let adhkarNeedsLocation = "Нужно указать место (раздел «Время намаза»). Пока его нет — в выбранное время."
    func afterFajr(_ minutes: Int) -> String { minutes == 0 ? "Во время Фаджра" : "Через \(minutes) мин после Фаджра" }
    func afterAsr(_ minutes: Int) -> String { minutes == 0 ? "Во время Асра" : "Через \(minutes) мин после Асра" }
    let wirdReminder = "Напоминание «Сто раз в день»"
    func wirdReminderHint(_ time: String) -> String { "В \(time), если не закончено" }
    let reminderTime = "Время напоминания"
    let sectionMoments = "Сунна в течение дня"
    let momentsHint = "Короткая мольба в тот момент, когда это сунна. Приходит и в тихие часы — ведь вы только что это сделали."
    let momentHome = "Выход из дома и возвращение"
    func homeWifiIs(_ name: String) -> String { "По домашнему Wi-Fi: \(name)" }
    let momentHomeHint = "Узнаёт дом по домашнему Wi-Fi"
    let homeWifiChange = "Домашний Wi-Fi"
    let momentCar = "Посадка в машину"
    func carIs(_ name: String) -> String { "Когда телефон подключается к \(name)" }
    let momentCarHint = "Узнаёт машину по Bluetooth"
    let momentBedtime = "Перед сном"
    func momentBedtimeHint(_ time: String) -> String { "Когда ставите телефон на зарядку после \(time)" }
    let bedtimeFrom = "Начиная с"
    let sectionCalendar = "Исламский календарь"
    let hijriAdjust = "Дата по хиджре"
    func daysOffset(_ n: Int) -> String {
        if n == 0 { return "Без поправки" }
        return "\(n > 0 ? "+" : "−")\(abs(n)) \(ruPlural(abs(n), one: "день", few: "дня", many: "дней"))"
    }
    let hijriAdjustHint = "Дата вычисляется (Умм аль-Кура). Если в вашей общине месяц начали по луне на день раньше или позже — поправьте."
    let fastingReminders = "Напоминать о постах"
    func fastingRemindersHint(_ time: String) -> String { "Накануне Арафы, Ашуры, белых дней и шести дней шавваля, в \(time)" }
    let mondayThursday = "Понедельник и четверг"
    let mondayThursdayHint = "Тоже напоминать накануне"
    let specialZikr = "Особый зикр в особые дни"
    let specialZikrHint = "Такбир в зуль-хиджа, мольба дня Арафа, мольба Ночи предопределения"
    let sectionAppPause = "Пауза перед приложениями"
    let appPause = "Пауза перед отвлекающими приложениями"
    let appPauseHint = "Время зикра перед тем, как приложение откроется"
    let appPauseApps = "Приложения"
    let appPauseTimes = "Произнести зикр"
    func timesCount(_ n: Int) -> String { n == 1 ? "Один раз" : "\(n) \(ruPlural(n, one: "раз", few: "раза", many: "раз"))" }
    let appPauseNone = "Не выбраны"
    let appPauseSetupTitle = "Нужны два разрешения"
    let appPauseSetupShort = "Доступ к истории использования и показ поверх других приложений. Нажмите, чтобы настроить."
    let appPauseUsageBody = "Шаг 1 из 2: доступ к истории использования.\n\nТак приложение видит, какое приложение вы открыли, — и ничего больше: ни того, что на экране, ни ваших сообщений.\n\nНа следующем экране найдите Sakina, включите и вернитесь назад."
    let appPauseOverlayBody = "Шаг 2 из 2: поверх других приложений.\n\nТак пауза сможет появиться поверх открытого приложения.\n\nНа следующем экране включите это для Sakina и вернитесь назад.\n\nЕсли Android пишет «Ограниченная настройка»: нажмите «О приложении», затем ⋮ (справа вверху) → «Разрешить ограниченные настройки» и попробуйте снова."
    func appPauseWatching(_ apps: String) -> String { "Включена для: \(apps)" }
    let openSettings = "Открыть настройки"
    let appInfo = "О приложении"
    let usageAccessName = "Доступ к истории использования"
    let overlayName = "Показ поверх других приложений"
    let appPauseBlockedTitle = "Всё ещё выключено"
    func appPauseBlocked(_ what: String) -> String { "\(what) для Sakina всё ещё выключен.\n\nЕсли переключатель был серым, а Android писал «Ограниченная настройка» или «Приложению запрещён доступ», Android заблокировал его, потому что приложение установлено из файла, а не из Play Маркета. Чтобы разрешить:\n\n1. Нажмите «О приложении».\n2. Нажмите ⋮ (справа вверху) → «Разрешить ограниченные настройки» и подтвердите PIN-кодом или отпечатком.\n3. Вернитесь сюда и включите.\n\nЕсли меню ⋮ нет, сначала попробуйте один раз включить переключатель, затем посмотрите снова." }
    let tryAgain = "Попробовать снова"
    let permissionMissing = "Разрешение не выдано, поэтому функция выключена."
    let homePermissionBody = "Чтобы узнавать дом, приложению нужно название Wi-Fi, к которому вы подключены. Android даёт названия Wi-Fi только приложениям с доступом к местоположению.\n\nПриложение не использует и никуда не отправляет ваше местоположение — оно только сравнивает название Wi-Fi."
    let proceed = "Продолжить"
    let homeBackgroundBody = "Чтобы замечать Wi-Fi, когда приложение закрыто, на следующем экране выберите «Разрешить в любом режиме»."
    let homeNoWifi = "Подключитесь к домашнему Wi-Fi и попробуйте снова. (В шторке должна быть включена геолокация.)"
    func homeConfirm(_ wifi: String) -> String { "Сделать «\(wifi)» домашним Wi-Fi?\n\nВозвращение — когда телефон к нему подключается. Выход — примерно через минуту после того, как телефон переключится на мобильный интернет." }
    let noBluetoothDevices = "Нет сопряжённых Bluetooth-устройств. Сначала подключите телефон к машине."
    let chooseCar = "Bluetooth вашей машины"

    let tabAdhkar = "Азкары"
    let tabProgress = "Прогресс"
    func ofGoalToday(_ goal: Int) -> String { "ИЗ \(goal) СЕГОДНЯ" }
    let statToday = "сегодня"
    let statThisMonth = "дней в месяце"
    let statGoalDays = "дней с целью"
    let statAllTime = "всего"
    let todaysAdhkar = "Азкары на сегодня"
    let badgeNow = "Сейчас"
    func durationShort(_ minutes: Int) -> String {
        if minutes < 60 { return "\(minutes) мин" }
        if minutes % 60 == 0 { return "\(minutes / 60) ч" }
        return "\(minutes / 60) ч \(minutes % 60) мин"
    }
    let wirdShort = "×100"
    let sleepShort = "Сон"
    let swipeHint = "Листайте к следующему · нажмите на карточку, чтобы считать"
    func round(_ n: Int) -> String { "Круг \(n) · 33 бусины в круге" }
    let counted = "посчитано"
    let mashaAllah = "МашаАллах"
    let legendGoal = "Цель"
    let legendSome = "Был зикр"
    let legendMissed = "Пропуск"
    func goalLine(_ goal: Int) -> String { "цель \(goal)" }
    let countOne = "Посчитать"
    let undoOne = "Отменить один"
    func hijriYear(_ year: Int) -> String { "\(year) г. х." }
    let freeVerseMeaning = "Поминайте Аллаха многократно. (Аль-Ахзаб 33:41)"

    let tourLabel = "Добро пожаловать"
    let tipLabel = "Знаете ли?"
    let tourClose = "Закрыть"
    let tourNext = "Далее"
    let tourStart = "Начать"
    let tipTry = "Попробовать"
    func tipCount(_ n: Int, total: Int) -> String { "\(n) из \(total)" }
    let tourReminderTitle = "Напоминание, которое ждёт"
    let tourReminderBody = "В выбранный интервал вверху экрана появляется зикр: арабский текст, транслитерация и перевод. Скажите его и нажмите на напоминание — он засчитается. Пока вы пользуетесь телефоном, оно ждёт вверху, а не прячется в панели."
    let tourDayTitle = "Бережёт ваш день"
    let tourDayBody = "Тихие часы для работы и сна, пауза на время намаза. Когда телефон заблокирован или вы заняты, напоминаний меньше. И никаких серий: пропущенный день ничего не отнимает."
    let tourAppTitle = "Всё под рукой"
    func tourAppBody(_ tabs: [String]) -> String { "Внизу: \(tabs.dropLast(1).joined(separator: ", ")) и \(tabs.last ?? ""). Свои зикры добавляются в Настройках, в первой карточке. А на главном экране раз в день будет одна подсказка о том, что ещё умеет приложение." }
    let tipAppPauseTitle = "Пауза перед приложениями"
    let tipAppPauseBody = "Перед Instagram, YouTube или другим приложением, которое вы выберете, — время зикра: произнесите зикр несколько раз. Потом можно продолжить или вернуться на главный экран."
    let tipMomentsTitle = "Сунна в нужный момент"
    let tipMomentsBody = "Дуа при выходе из дома и возвращении, в машине и перед сном. Телефон сам замечает момент: по домашнему Wi-Fi, Bluetooth машины и времени сна."
    let tipAdhkarTitle = "Азкары как истории"
    let tipAdhkarBody = "Утренние и вечерние азкары по одной карточке: нажимайте, пока произносите, или считайте кнопками громкости. В «×100» сказанное в азкарах уже засчитано."
    let tipPrayerTitle = "Время намаза и азан"
    let tipPrayerBody = "Укажите место — и приложение покажет время намаза, позовёт азаном, приостановит напоминания на время намаза и напомнит о тасбихе после него. А ещё компас киблы."
    let tipCalendarTitle = "Исламский календарь"
    let tipCalendarBody = "Белые дни, Арафа, Тасуа и Ашура, а по желанию — понедельники и четверги: вечером накануне приложение напомнит о посте."
    let tipWidgetsTitle = "Виджеты и кнопка паузы"
    let tipWidgetsBody = "Зикр, тасбих и время намаза прямо на главном экране телефона, а кнопка «Пауза» — в панели быстрых настроек."
    let featuresSection = "Возможности"
    let featuresRow = "Обзор возможностей"
    let motto = "Поминай Аллаха — обрети покой"
    func versionLine(_ version: String) -> String { "Версия \(version)" }
    func featuresRowHint(_ count: Int) -> String { "\(count) \(ruPlural(count, one: "карточка", few: "карточки", many: "карточек")) о том, что умеет приложение" }

    let share = "Поделиться"
    let shareTitle = "Поделиться картинкой"
    let shareFailed = "Не удалось создать картинку"
    let sharePost = "Пост"
    let shareStory = "История"
    let shareArabicOnly = "Только арабский"
    let shareSaved = "Сохранено в галерею"
    let shareSaveFailed = "Не удалось сохранить картинку"

    let myDuas = "Мои дуа"
    let addDua = "+ Добавить дуа"
    let editDua = "Дуа"
    let duasIntro = "Дуа, с которыми вы хотите обратиться, и время, когда мольба принимается. Всё хранится только на этом телефоне."
    let timesForDua = "Время для дуа"
    func duaTimeName(_ time: DuaTime) -> String {
        switch time {
        case .lastThird: return "Последняя треть ночи"
        case .friday: return "Последний час пятницы"
        case .adhan: return "Между азаном и икамой"
        }
    }
    func duaTimeShort(_ time: DuaTime) -> String {
        switch time {
        case .lastThird: return "ночь"
        case .friday: return "пятница"
        case .adhan: return "после азана"
        }
    }
    func duaTimeWhen(_ time: DuaTime) -> String {
        switch time {
        case .lastThird: return "Ночь считается от магриба до фаджра; её последняя треть заканчивается с фаджром."
        case .friday: return "Час перед магрибом в пятницу."
        case .adhan: return "От азана до икамы, на каждом намазе (приложение считает 20 минут)."
        }
    }
    func duaNotifText(_ time: DuaTime) -> String {
        switch time {
        case .lastThird: return "«Кто взывает ко Мне, чтобы Я ответил ему?»"
        case .friday: return "Час пятницы, когда дуа принимается: ищите его перед магрибом."
        case .adhan: return "Мольба между азаном и икамой не отвергается."
        }
    }
    func duaNotifYours(_ n: Int) -> String { "В вашем списке \(n) дуа." }
    func duaUntil(_ time: String) -> String { "До \(time)" }
    func duaNow(_ name: String, until: String) -> String { "Сейчас: \(lowercasedFirst(name)), до \(until)" }
    func duaNext(_ name: String, at: String) -> String { "Далее: \(lowercasedFirst(name)), \(at)" }
    func duaAdhanNext(_ prayer: String, at: String) -> String { "Далее: \(prayer), \(at)" }
    func duaCount(_ n: Int) -> String { n == 0 ? "Пока нет дуа" : "\(n) дуа" }
    let duaReminders = "Напоминания"
    let duaNeedsLocationTitle = "Укажите местоположение"
    let duaNeedsLocation = "Время для дуа считается по времени намаза, а для него нужно ваше местоположение."
    let duaNeedsLocationShort = "Укажите местоположение, чтобы видеть время для дуа"
    let duaEmpty = "Запишите, о чём вы хотите просить Аллаха: для себя, для семьи, для кого угодно. И обращайтесь с этими дуа в часы, указанные выше."
    let duasAnswered = "Исполнилось — альхамдулиллях"
    func answeredOn(_ date: String) -> String { "Исполнилось \(date)" }
    let suggestedDuas = "Из Корана и сунны"
    let suggestedDuasHint = "Нажмите +, чтобы добавить в свои дуа."
    let duaAdded = "Добавлено в ваши дуа"
    let duaText = "Ваше дуа, своими словами"
    let duaTextHint = "напр. Здоровья маме"
    let duaArabic = "На арабском (необязательно)"
    let duaAnsweredSwitch = "Исполнилось"
    let duaAnsweredHint = "Дуа перейдёт в исполнившиеся, с сегодняшней датой"
    let duaFormError = "Напишите дуа или его арабский текст"
    let duaDeleteMessage = "Удалить это дуа?"
    let duaFridayHint = "По пятницам, за час до магриба. В тихие часы — без звука."
    let duaLastThirdHint = "Всегда тихо: без звука и всплывания. Для тех, кто встаёт ночью."
    let duaAdhanHint = "Через несколько минут после каждого азана, вне тихих часов."
    let channelDua = "Время для дуа"
    let channelDuaQuiet = "Время для дуа (тихо)"
    let tipDuaTitle = "Ваши дуа — в нужное время"
    let tipDuaBody = "Храните список своих дуа и получайте мягкое напоминание в последний час пятницы или в последнюю треть ночи, когда мольба принимается."
}
