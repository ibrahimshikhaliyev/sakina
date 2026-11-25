import Foundation

/// The app's language: the whole interface plus each zikr's meaning. Same four as the Android app.
enum TranslationLanguage: String, CaseIterable, Codable, Identifiable {
    case english = "en"
    case russian = "ru"
    case azerbaijani = "az"
    case turkish = "tr"

    var id: String { rawValue }
    var code: String { rawValue }

    /// Name shown in the language picker, written in the language itself.
    var displayName: String {
        pick("English", "Русский", "Azərbaycanca", "Türkçe")
    }

    /// For dates, numbers and upper case (Turkish and Azerbaijani i → İ).
    var locale: Locale { Locale(identifier: code) }

    /// The text in this language, from one given per language (English, Russian, Azerbaijani, Turkish).
    func pick<T>(_ english: T, _ russian: T, _ azerbaijani: T, _ turkish: T) -> T {
        switch self {
        case .english: return english
        case .russian: return russian
        case .azerbaijani: return azerbaijani
        case .turkish: return turkish
        }
    }

    /// Where to look when a text you typed has no version in this language: the closest language first.
    var fallbacks: [TranslationLanguage] {
        switch self {
        case .english: return [.english, .russian, .turkish, .azerbaijani]
        case .russian: return [.russian, .english, .azerbaijani, .turkish]
        case .azerbaijani: return [.azerbaijani, .turkish, .english, .russian]
        case .turkish: return [.turkish, .azerbaijani, .english, .russian]
        }
    }

    static func fromCode(_ code: String?) -> TranslationLanguage? {
        allCases.first { $0.code == code }
    }

    /// The language to start with: the phone's own language if the app has it, otherwise English.
    static var preferred: TranslationLanguage {
        for identifier in Locale.preferredLanguages {
            if let language = fromCode(Locale(identifier: identifier).language.languageCode?.identifier) {
                return language
            }
        }
        return .english
    }
}

/// Where a text comes from, as shown under it.
struct Source: Equatable, Hashable {
    let english: String
    let russian: String
    let azerbaijani: String
    let turkish: String

    init(_ english: String, _ russian: String, _ azerbaijani: String, _ turkish: String) {
        self.english = english
        self.russian = russian
        self.azerbaijani = azerbaijani
        self.turkish = turkish
    }

    func text(_ language: TranslationLanguage) -> String {
        language.pick(english, russian, azerbaijani, turkish)
    }
}

/// A short virtue or explanation, with its source.
struct Virtue: Equatable, Hashable {
    let english: String
    let russian: String
    let azerbaijani: String
    let turkish: String
    let source: Source

    init(_ english: String, _ russian: String, _ azerbaijani: String, _ turkish: String, _ source: Source) {
        self.english = english
        self.russian = russian
        self.azerbaijani = azerbaijani
        self.turkish = turkish
        self.source = source
    }

    func text(_ language: TranslationLanguage) -> String {
        language.pick(english, russian, azerbaijani, turkish)
    }
}

/// One dhikr in an adhkar list (morning and evening, wird, before sleep, moments), counted one by one.
struct Dhikr: Equatable, Hashable, Identifiable {
    let id: String
    let arabic: String
    let transliteration: String
    let english: String
    let russian: String
    let azerbaijani: String
    let turkish: String
    /// How many times to say it.
    let repeatCount: Int
    let morning: Bool
    let evening: Bool
    /// Its virtue and source (wird, sleep adhkar and moments), shown under it.
    let virtue: Virtue?

    init(_ id: String, _ arabic: String, _ transliteration: String,
         _ english: String, _ russian: String, _ azerbaijani: String, _ turkish: String,
         repeat repeatCount: Int, morning: Bool = true, evening: Bool = true, virtue: Virtue? = nil) {
        self.id = id
        self.arabic = arabic
        self.transliteration = transliteration
        self.english = english
        self.russian = russian
        self.azerbaijani = azerbaijani
        self.turkish = turkish
        self.repeatCount = repeatCount
        self.morning = morning
        self.evening = evening
        self.virtue = virtue
    }

    func meaning(_ language: TranslationLanguage) -> String {
        language.pick(english, russian, azerbaijani, turkish)
    }
}
