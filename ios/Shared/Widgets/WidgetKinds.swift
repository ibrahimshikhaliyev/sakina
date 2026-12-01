import Foundation
import WidgetKit

/// The nine widgets, the same as the Android app's and in its order (Widgets.Kind). The raw value is the name iOS
/// knows each widget by: changing one would remove that widget from people's Home Screens.
enum WidgetKind: String, CaseIterable, Identifiable {
    case zikr, tasbih, prayer, times, done, adhkar, progress, week, status

    var id: String { rawValue }

    /// The sizes each one comes in. iPhone has no 1 × 1 or 4 × 1 widgets, so Android's small ones are the small
    /// square here and its wide ones the medium rectangle. Next prayer and Today also fit the Lock Screen.
    var families: [WidgetFamily] {
        switch self {
        case .zikr, .times, .week: return [.systemMedium]
        case .tasbih: return [.systemSmall, .systemMedium]
        case .prayer: return [.systemSmall, .systemMedium, .accessoryRectangular, .accessoryInline]
        case .done, .adhkar, .status: return [.systemSmall]
        case .progress: return [.systemSmall, .accessoryCircular]
        }
    }

    /// Its name in the list of widgets (the Android app's names).
    func name(_ language: TranslationLanguage) -> String {
        let names = language.s.widgets
        let index = WidgetKind.allCases.firstIndex(of: self) ?? 0
        return index < names.count ? names[index].0 : rawValue
    }

    /// What it shows, under its name. The Russian, Azerbaijani and Turkish ones are drafts to check.
    func about(_ language: TranslationLanguage) -> String {
        switch self {
        case .zikr:
            return language.s.widgetDescription
        case .tasbih:
            return language.pick("Tap to count 33 · 33 · 34 after namaz",
                                 "Нажимайте, чтобы считать 33 · 33 · 34 после намаза",
                                 "Namazdan sonra 33 · 33 · 34 saymaq üçün toxunun",
                                 "Namazdan sonra 33 · 33 · 34 saymak için dokunun")
        case .prayer:
            return language.pick("The time left until the next prayer. The wide one shows all of the day's times. Also for the Lock Screen.",
                                 "Сколько осталось до следующего намаза. Широкий показывает все времена дня. Есть и для экрана блокировки.",
                                 "Növbəti namaza qalan vaxt. Enlisi günün bütün vaxtlarını göstərir. Kilid ekranı üçün də var.",
                                 "Sonraki namaza kalan süre. Geniş olanı günün tüm vakitlerini gösterir. Kilit ekranı için de var.")
        case .times:
            return language.pick("All of today's prayer times, with the current and the next one highlighted",
                                 "Все времена намаза на сегодня; текущий и следующий выделены",
                                 "Bu günün bütün namaz vaxtları; cari və növbəti seçilib",
                                 "Bugünün tüm namaz vakitleri; şimdiki ve sonraki vurgulu")
        case .done:
            return language.pick("One tap counts one zikr", "Одно нажатие — один зикр",
                                 "Bir toxunuş — bir zikr", "Bir dokunuş bir zikir sayar")
        case .adhkar:
            return language.pick("Morning or evening adhkar: how many you've read",
                                 "Утренние или вечерние азкары: сколько прочитано",
                                 "Səhər və ya axşam zikrləri: neçəsini oxumusunuz",
                                 "Sabah ya da akşam zikirleri: kaçını okuduğunuz")
        case .progress:
            return language.pick("Your progress to the daily goal, and days this month. Also for the Lock Screen.",
                                 "Прогресс к цели на день и дни в этом месяце. Есть и для экрана блокировки.",
                                 "Günlük hədəfə doğru irəliləyiş və bu ayın günləri. Kilid ekranı üçün də var.",
                                 "Günlük hedefe ilerleme ve bu ayki günler. Kilit ekranı için de var.")
        case .week:
            return language.pick("A bar for each of the last 7 days", "Столбик на каждый из последних 7 дней",
                                 "Son 7 günün hər biri üçün bir sütun", "Son 7 günün her biri için bir çubuk")
        case .status:
            return language.pick("When the next reminder comes. Tap it to pause or resume.",
                                 "Когда придёт следующее напоминание. Нажмите, чтобы поставить на паузу или продолжить.",
                                 "Növbəti xatırlatmanın vaxtı. Fasilə vermək və ya davam etmək üçün toxunun.",
                                 "Sonraki hatırlatmanın zamanı. Duraklatmak ya da sürdürmek için dokunun.")
        }
    }

    /// Where a tap on the widget (outside its buttons) opens the app.
    func link(_ data: WidgetSnapshot) -> URL {
        switch self {
        case .zikr, .done: return WidgetLink.today
        case .tasbih: return WidgetLink.tasbih
        case .prayer, .times: return data.prayer == nil ? WidgetLink.prayerSettings : WidgetLink.today
        case .adhkar: return WidgetLink.adhkar(data.evening ? .evening : .morning)
        case .progress, .week: return WidgetLink.progress
        case .status: return WidgetLink.reminders
        }
    }
}

/// The addresses the widgets open the app at (see AppRouter.open(url:)).
enum WidgetLink {
    static let scheme = "sakina"
    static let today = URL(string: "sakina://today")!
    static let tasbih = URL(string: "sakina://tasbih")!
    static let progress = URL(string: "sakina://progress")!
    /// Settings, at the prayer times section.
    static let prayerSettings = URL(string: "sakina://settings?section=prayer")!
    /// Today, with the choice to pause (or, when paused, to resume).
    static let reminders = URL(string: "sakina://reminders")!

    static func adhkar(_ set: AdhkarSet) -> URL { URL(string: "sakina://adhkar?set=\(set.rawValue)")! }
}

// Texts about the widgets that the Android app doesn't have. The Russian, Azerbaijani and Turkish ones are drafts
// to check.
extension TranslationLanguage {
    var widgetsTitle: String { pick("Widgets", "Виджеты", "Vidcetlər", "Widget'lar") }

    /// The row in Settings that opens the list of widgets.
    var widgetsRow: String {
        pick("See the nine widgets", "Посмотреть девять виджетов", "Doqquz vidcetə baxın", "Dokuz widget'ı görün")
    }

    var widgetsRowHint: String {
        pick("Zikr, tasbih and prayer times on your Home Screen and Lock Screen",
             "Зикр, тасбих и время намаза на экране «Домой» и на экране блокировки",
             "Zikr, təsbeh və namaz vaxtları əsas ekranda və kilid ekranında",
             "Zikir, tesbih ve namaz vakitleri ana ekranınızda ve kilit ekranınızda")
    }

    /// How to add a widget on iPhone (an app can't add one itself).
    var widgetsHowTo: String {
        pick("Touch and hold an empty spot on your Home Screen, tap Edit at the top, then Add Widget, and find Sakina. For the Lock Screen: touch and hold it, then tap Customize.",
             "Удерживайте пустое место на экране «Домой», нажмите «Изменить» вверху, затем «Добавить виджет» и найдите Sakina. Для экрана блокировки: удерживайте его и нажмите «Настроить».",
             "Əsas ekranda boş yeri basıb saxlayın, yuxarıda «Redaktə et», sonra «Vidcet əlavə et» seçin və Sakina tətbiqini tapın. Kilid ekranı üçün: onu basıb saxlayın və «Fərdiləşdir» seçin.",
             "Ana ekranınızda boş bir yere basılı tutun, üstte “Düzenle”ye, sonra “Araç Takımı Ekle”ye dokunun ve Sakina'yı bulun. Kilit ekranı için: ekrana basılı tutun ve “Özelleştir”e dokunun.")
    }

    /// The sizes a widget comes in, under its preview.
    func widgetSizes(_ kind: WidgetKind) -> String {
        let small = pick("Small", "Маленький", "Kiçik", "Küçük")
        let medium = pick("Medium", "Средний", "Orta", "Orta")
        let lock = pick("Lock Screen", "Экран блокировки", "Kilid ekranı", "Kilit ekranı")
        var names: [String] = []
        if kind.families.contains(.systemSmall) { names.append(small) }
        if kind.families.contains(.systemMedium) { names.append(medium) }
        if kind.families.contains(where: { $0 != .systemSmall && $0 != .systemMedium }) { names.append(lock) }
        return names.joined(separator: " · ")
    }
}
