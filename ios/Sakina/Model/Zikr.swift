import Foundation

/// One zikr. Built-in zikr have fixed ids starting with "builtin."; zikr you add get a random UUID.
/// Saved as the same JSON as the Android app (id, arabic, transliteration, english, russian, azerbaijani,
/// turkish); the Mac app reads the same files and ignores azerbaijani and turkish.
struct Zikr: Codable, Equatable, Hashable, Identifiable {
    let id: String
    var arabic: String
    var transliteration: String
    var english: String
    var russian: String
    var azerbaijani: String
    var turkish: String

    init(id: String = UUID().uuidString, arabic: String, transliteration: String,
         english: String, russian: String, azerbaijani: String, turkish: String) {
        self.id = id
        self.arabic = arabic
        self.transliteration = transliteration
        self.english = english
        self.russian = russian
        self.azerbaijani = azerbaijani
        self.turkish = turkish
    }

    /// Positional form, as in the Android source: id, Arabic, transliteration, then the four meanings.
    init(_ id: String, _ arabic: String, _ transliteration: String,
         _ english: String, _ russian: String, _ azerbaijani: String, _ turkish: String) {
        self.init(id: id, arabic: arabic, transliteration: transliteration,
                  english: english, russian: russian, azerbaijani: azerbaijani, turkish: turkish)
    }

    var isBuiltIn: Bool { id.hasPrefix("builtin.") }

    /// The meaning typed for `language` (may be empty).
    func meaningOnly(_ language: TranslationLanguage) -> String {
        language.pick(english, russian, azerbaijani, turkish)
    }

    /// The languages it has a meaning in (all four for built-in zikr, those you typed for yours), or all if none.
    var languages: [TranslationLanguage] {
        let typed = TranslationLanguage.allCases.filter { !meaningOnly($0).isEmpty }
        return typed.isEmpty ? TranslationLanguage.allCases : typed
    }

    /// The meaning in the chosen language, or in the closest language that has one.
    func meaning(_ language: TranslationLanguage) -> String {
        language.fallbacks.lazy.map { meaningOnly($0) }.first { !$0.isEmpty } ?? ""
    }

    // Saved zikr missing a field (e.g. a language added later) load with that field empty.
    private enum CodingKeys: String, CodingKey {
        case id, arabic, transliteration, english, russian, azerbaijani, turkish
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        arabic = try c.decodeIfPresent(String.self, forKey: .arabic) ?? ""
        transliteration = try c.decodeIfPresent(String.self, forKey: .transliteration) ?? ""
        english = try c.decodeIfPresent(String.self, forKey: .english) ?? ""
        russian = try c.decodeIfPresent(String.self, forKey: .russian) ?? ""
        azerbaijani = try c.decodeIfPresent(String.self, forKey: .azerbaijani) ?? ""
        turkish = try c.decodeIfPresent(String.self, forKey: .turkish) ?? ""
    }
}

enum ZikrLibrary {
    /// The zikr that come with the app (same ids and text as the Android and Mac apps).
    static let builtIn: [Zikr] = [
        Zikr("builtin.subhanallah", "سُبْحَانَ اللَّهِ", "SubhanAllah",
             "Glory be to Allah", "Пречист Аллах",
             "Allah hər cür nöqsandan pakdır", "Allah her türlü eksiklikten münezzehtir"),
        Zikr("builtin.alhamdulillah", "الْحَمْدُ لِلَّهِ", "Alhamdulillah",
             "All praise is due to Allah", "Хвала Аллаху",
             "Həmd Allaha məxsusdur", "Hamd Allah'a mahsustur"),
        Zikr("builtin.allahu-akbar", "اللَّهُ أَكْبَرُ", "Allahu Akbar",
             "Allah is the Greatest", "Аллах Велик",
             "Allah ən böyükdür", "Allah en büyüktür"),
        Zikr("builtin.la-ilaha-illallah", "لَا إِلَٰهَ إِلَّا اللَّهُ", "La ilaha illallah",
             "There is no god but Allah", "Нет божества, кроме Аллаха",
             "Allahdan başqa ilah yoxdur", "Allah'tan başka ilah yoktur"),
        Zikr("builtin.astaghfirullah", "أَسْتَغْفِرُ اللَّهَ", "Astaghfirullah",
             "I seek forgiveness from Allah", "Прошу прощения у Аллаха",
             "Allahdan bağışlanma diləyirəm", "Allah'tan bağışlanma dilerim"),
        Zikr("builtin.subhanallahi-wa-bihamdihi", "سُبْحَانَ اللَّهِ وَبِحَمْدِهِ", "SubhanAllahi wa bihamdihi",
             "Glory be to Allah and praise be to Him", "Пречист Аллах и хвала Ему",
             "Allah hər cür nöqsandan pakdır, həmd Ona məxsusdur", "Allah her türlü eksiklikten münezzehtir, hamd O'na mahsustur"),
        Zikr("builtin.subhanallahil-azim", "سُبْحَانَ اللَّهِ الْعَظِيمِ", "SubhanAllahil-Azim",
             "Glory be to Allah, the Magnificent", "Пречист Аллах Великий",
             "Əzəmətli Allah hər cür nöqsandan pakdır", "Yüce Allah her türlü eksiklikten münezzehtir"),
        Zikr("builtin.la-hawla", "لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ", "La hawla wa la quwwata illa billah",
             "There is no power nor strength except with Allah", "Нет силы и мощи ни у кого, кроме Аллаха",
             "Güc və qüvvət yalnız Allahın köməyi ilədir", "Güç ve kuvvet ancak Allah'ın yardımıyladır"),
        Zikr("builtin.salawat", "اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ", "Allahumma salli 'ala Muhammad",
             "O Allah, send blessings upon Muhammad", "О Аллах, благослови Мухаммада",
             "Allahım, Məhəmmədə salavat göndər", "Allah'ım, Muhammed'e salât eyle"),
        Zikr("builtin.hasbunallah", "حَسْبُنَا اللَّهُ وَنِعْمَ الْوَكِيلُ", "Hasbunallahu wa ni'mal wakil",
             "Allah is sufficient for us, and He is the best Disposer of affairs",
             "Нам достаточно Аллаха, и как прекрасен Он как Попечитель",
             "Allah bizə bəsdir, O nə gözəl vəkildir", "Allah bize yeter, O ne güzel vekildir"),
    ]

    static let salawatID = "builtin.salawat"

    /// A random zikr from `pool`, never the same one twice in a row.
    static func random(from pool: [Zikr], excludingID: String?) -> Zikr {
        pool.filter { $0.id != excludingID }.randomElement() ?? pool.first ?? builtIn[0]
    }

    /// The next reminder's zikr. On special days (`special`: takbir in Dhul Hijjah…) and on Fridays (salawat,
    /// with `fridaySalawat` on), that zikr comes up about half the time, but never twice in a row.
    static func pick(from pool: [Zikr], lastID: String?, fridaySalawat: Bool, special: Zikr?,
                     date: Date = Date(), calendar: Calendar = .current,
                     coinFlip: () -> Bool = { Bool.random() }) -> Zikr {
        if let special, lastID != special.id, coinFlip() { return special }
        let isFriday = calendar.component(.weekday, from: date) == 6
        if fridaySalawat, isFriday, lastID != salawatID,
           let salawat = pool.first(where: { $0.id == salawatID }), coinFlip() {
            return salawat
        }
        return random(from: pool, excludingID: lastID)
    }
}

/// The file format for exporting and importing a zikr list: a JSON array of
/// `{"id", "arabic", "transliteration", "english", "russian", "azerbaijani", "turkish"}`, the same as the
/// Android app. Files from the Mac app (without azerbaijani and turkish) read fine.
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
                            english: text("english"), russian: text("russian"),
                            azerbaijani: text("azerbaijani"), turkish: text("turkish"))
            guard !zikr.arabic.isEmpty || !zikr.transliteration.isEmpty else { contents.unusable += 1; continue }
            contents.zikrs.append(zikr)
        }
        return contents
    }
}
