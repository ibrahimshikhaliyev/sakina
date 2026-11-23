import Foundation

/// The language of the whole interface and of each zikr's meaning. The words themselves are in `Strings.swift`.
enum TranslationLanguage: String, CaseIterable {
    case english = "en"
    case russian = "ru"

    /// Name shown in the Language menu, written in the language itself.
    var displayName: String {
        switch self {
        case .english: return "English"
        case .russian: return "Русский"
        }
    }
}

struct Zikr: Codable, Equatable, Identifiable {
    /// Built-in zikr use fixed ids starting with "builtin."; zikr you add get a random UUID.
    let id: String
    var arabic: String
    var transliteration: String
    var english: String
    var russian: String

    init(id: String = UUID().uuidString,
         arabic: String, transliteration: String, english: String, russian: String) {
        self.id = id
        self.arabic = arabic
        self.transliteration = transliteration
        self.english = english
        self.russian = russian
    }

    var isBuiltIn: Bool { id.hasPrefix("builtin.") }

    /// The meaning in the chosen language, or in the other language if that one is empty.
    func meaning(in language: TranslationLanguage) -> String {
        let (preferred, fallback): (String, String)
        switch language {
        case .english: (preferred, fallback) = (english, russian)
        case .russian: (preferred, fallback) = (russian, english)
        }
        return preferred.isEmpty ? fallback : preferred
    }

    // Saved zikr missing a field (e.g. a language added later) load with that field empty.
    private enum CodingKeys: String, CodingKey { case id, arabic, transliteration, english, russian }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        arabic = try c.decodeIfPresent(String.self, forKey: .arabic) ?? ""
        transliteration = try c.decodeIfPresent(String.self, forKey: .transliteration) ?? ""
        english = try c.decodeIfPresent(String.self, forKey: .english) ?? ""
        russian = try c.decodeIfPresent(String.self, forKey: .russian) ?? ""
    }
}

enum ZikrLibrary {
    /// The zikr that come with the app. Zikr you add in the app are saved by `Store`.
    static let builtIn: [Zikr] = [
        Zikr(id: "builtin.subhanallah",
             arabic: "سُبْحَانَ اللَّهِ",
             transliteration: "SubhanAllah",
             english: "Glory be to Allah",
             russian: "Пречист Аллах"),
        Zikr(id: "builtin.alhamdulillah",
             arabic: "الْحَمْدُ لِلَّهِ",
             transliteration: "Alhamdulillah",
             english: "All praise is due to Allah",
             russian: "Хвала Аллаху"),
        Zikr(id: "builtin.allahu-akbar",
             arabic: "اللَّهُ أَكْبَرُ",
             transliteration: "Allahu Akbar",
             english: "Allah is the Greatest",
             russian: "Аллах Велик"),
        Zikr(id: "builtin.la-ilaha-illallah",
             arabic: "لَا إِلَٰهَ إِلَّا اللَّهُ",
             transliteration: "La ilaha illallah",
             english: "There is no god but Allah",
             russian: "Нет божества, кроме Аллаха"),
        Zikr(id: "builtin.astaghfirullah",
             arabic: "أَسْتَغْفِرُ اللَّهَ",
             transliteration: "Astaghfirullah",
             english: "I seek forgiveness from Allah",
             russian: "Прошу прощения у Аллаха"),
        Zikr(id: "builtin.subhanallahi-wa-bihamdihi",
             arabic: "سُبْحَانَ اللَّهِ وَبِحَمْدِهِ",
             transliteration: "SubhanAllahi wa bihamdihi",
             english: "Glory be to Allah and praise be to Him",
             russian: "Пречист Аллах и хвала Ему"),
        Zikr(id: "builtin.subhanallahil-azim",
             arabic: "سُبْحَانَ اللَّهِ الْعَظِيمِ",
             transliteration: "SubhanAllahil-Azim",
             english: "Glory be to Allah, the Magnificent",
             russian: "Пречист Аллах Великий"),
        Zikr(id: "builtin.la-hawla",
             arabic: "لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ",
             transliteration: "La hawla wa la quwwata illa billah",
             english: "There is no power nor strength except with Allah",
             russian: "Нет силы и мощи ни у кого, кроме Аллаха"),
        Zikr(id: "builtin.salawat",
             arabic: "اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ",
             transliteration: "Allahumma salli 'ala Muhammad",
             english: "O Allah, send blessings upon Muhammad",
             russian: "О Аллах, благослови Мухаммада"),
        Zikr(id: "builtin.hasbunallah",
             arabic: "حَسْبُنَا اللَّهُ وَنِعْمَ الْوَكِيلُ",
             transliteration: "Hasbunallahu wa ni'mal wakil",
             english: "Allah is sufficient for us, and He is the best Disposer of affairs",
             russian: "Нам достаточно Аллаха, и как прекрасен Он как Попечитель"),
    ]

    /// The id of "Allahumma salli 'ala Muhammad", shown more often on Fridays.
    static let salawatID = "builtin.salawat"

    /// A random zikr from `pool`, never the same one twice in a row.
    static func random(from pool: [Zikr], excluding previous: Zikr?) -> Zikr {
        pool.filter { $0.id != previous?.id }.randomElement() ?? pool.first ?? builtIn[0]
    }

    /// The zikr for the next card.
    ///
    /// On a special day (`special` is today's zikr from `IslamicCalendarDays.specialZikr`, e.g. takbir in the first
    /// days of Dhul Hijjah), about half of the cards show it. It isn't in your list, so it can't be unticked; turn
    /// "Special zikr on special days" off instead. Like Friday salawat, it may come twice in a row.
    ///
    /// Otherwise, on Fridays (with `fridaySalawat` on), salawat is chosen for about half of the cards, as long as
    /// it's in `pool` (ticked). The other half, and every other day, work like `random(from:excluding:)`.
    static func pick(from pool: [Zikr], excluding previous: Zikr?, fridaySalawat: Bool, special: Zikr? = nil,
                     date: Date = Date(), calendar: Calendar = .current,
                     coinFlip: () -> Bool = { Bool.random() }) -> Zikr {
        if let special, coinFlip() { return special }
        let isFriday = calendar.component(.weekday, from: date) == 6
        guard fridaySalawat, isFriday, let salawat = pool.first(where: { $0.id == salawatID }) else {
            return random(from: pool, excluding: previous)
        }
        if coinFlip() { return salawat }
        let others = pool.filter { $0.id != salawatID }
        return others.isEmpty ? salawat : random(from: others, excluding: previous)
    }
}

/// The file format for exporting and importing a zikr list: a JSON array of
/// `{"id", "arabic", "transliteration", "english", "russian"}`. It's the same format the app
/// uses to save your own zikr (`customZikrs`), and the same one the Android app uses.
enum ZikrFile {
    static func export(_ zikrs: [Zikr]) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        return try encoder.encode(zikrs)
    }

    struct Contents: Equatable {
        var zikrs: [Zikr] = []
        /// Entries that couldn't be used: not an object, or no Arabic and no transliteration.
        var unusable = 0
    }

    /// Reads a zikr list, forgivingly: missing fields are left empty, and a missing id gets a new one.
    /// Returns nil if the data isn't a JSON array.
    static func parse(_ data: Data) -> Contents? {
        guard let array = (try? JSONSerialization.jsonObject(with: data)) as? [Any] else { return nil }
        var contents = Contents()
        for item in array {
            guard let object = item as? [String: Any] else { contents.unusable += 1; continue }
            func text(_ key: String) -> String {
                let value = (object[key] as? String) ?? (object[key] as? NSNumber)?.stringValue ?? ""
                return value.trimmingCharacters(in: .whitespacesAndNewlines)
            }
            var id = text("id")
            if id.isEmpty {
                id = UUID().uuidString
            } else if id.hasPrefix("builtin."), !ZikrLibrary.builtIn.contains(where: { $0.id == id }) {
                // Another app's built-in: keep a stable id, but make it one of your own so you can edit it.
                id = "imported." + id
            }
            let zikr = Zikr(id: id, arabic: text("arabic"), transliteration: text("transliteration"),
                            english: text("english"), russian: text("russian"))
            guard !zikr.arabic.isEmpty || !zikr.transliteration.isEmpty else { contents.unusable += 1; continue }
            contents.zikrs.append(zikr)
        }
        return contents
    }
}
