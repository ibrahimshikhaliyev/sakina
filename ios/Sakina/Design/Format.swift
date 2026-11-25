import Foundation

/// Dates, times and numbers as the screens show them.
enum Fmt {
    /// A clock time in the phone's own 12/24-hour style, e.g. "17:41" or "5:41 PM".
    static func time(_ date: Date) -> String {
        let f = DateFormatter()
        f.timeStyle = .short
        f.dateStyle = .none
        return f.string(from: date)
    }

    /// The weekday in the app's language, with a capital first letter ("Çərşənbə", "Среда").
    static func weekday(_ date: Date, _ language: TranslationLanguage) -> String {
        capitalizedFirst(format(date, "EEEE", language), language)
    }

    /// The short weekday ("Wed", "Ср").
    static func weekdayShort(_ date: Date, _ language: TranslationLanguage) -> String {
        capitalizedFirst(format(date, "EEE", language), language)
    }

    /// "25 November", "25 ноября", "25 noyabr".
    static func dayMonth(_ date: Date, _ language: TranslationLanguage) -> String {
        format(date, "d MMMM", language)
    }

    /// "November 2026" / "Ноябрь 2026" (the month as a title).
    static func monthYear(_ date: Date, _ language: TranslationLanguage) -> String {
        capitalizedFirst(format(date, "LLLL yyyy", language), language)
    }

    /// A whole number with the language's grouping: "2,240", "2 240", "2.240".
    static func number(_ n: Int, _ language: TranslationLanguage) -> String {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.locale = language == .english ? Locale(identifier: "en_US") : language.locale
        return f.string(from: NSNumber(value: n)) ?? String(n)
    }

    private static func format(_ date: Date, _ pattern: String, _ language: TranslationLanguage) -> String {
        let f = DateFormatter()
        f.locale = language.locale
        f.dateFormat = pattern
        return f.string(from: date)
    }

    private static func capitalizedFirst(_ text: String, _ language: TranslationLanguage) -> String {
        guard let first = text.first else { return text }
        return String(first).uppercased(with: language.locale) + text.dropFirst()
    }
}
