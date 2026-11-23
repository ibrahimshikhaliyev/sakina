import Foundation

/*
 * Religious texts added in v1.3: virtues shown on reminders and the Islamic calendar.
 *
 * Ported character for character from the Android app (android/…/Sunnah.kt), which lists every text and
 * source in docs/SOURCES.md for review. Only the Qur'an, Sahih al-Bukhari and Sahih Muslim, or hadith graded
 * sahih/hasan by Shaykh al-Albani, as collected in Hisn al-Muslim. Nothing for days that have no established
 * sunnah (15 Sha'ban, Rajab, Mawlid, Isra and Mi'raj). Keep both apps in sync: change a text in both or neither.
 * The phone-only parts (daily wird, sunnah moments, before-sleep adhkar) aren't here.
 */

/// Where a text comes from, as shown under it.
struct Source: Equatable {
    let english: String
    let russian: String

    func text(_ language: TranslationLanguage) -> String { language == .russian ? russian : english }
}

/// A short virtue or explanation, with its source.
struct Virtue: Equatable {
    let english: String
    let russian: String
    let source: Source

    init(_ english: String, _ russian: String, _ source: Source) {
        self.english = english
        self.russian = russian
        self.source = source
    }

    func text(_ language: TranslationLanguage) -> String { language == .russian ? russian : english }
}

private enum Src {
    static let BUKHARI_6405_MUSLIM_2691 = Source(english: "al-Bukhari 6405, Muslim 2691", russian: "аль-Бухари, 6405; Муслим, 2691")
    static let MUSLIM_2698 = Source(english: "Muslim 2698", russian: "Муслим, 2698")
    static let MUSLIM_223 = Source(english: "Muslim 223", russian: "Муслим, 223")
    static let MUSLIM_2137 = Source(english: "Muslim 2137", russian: "Муслим, 2137")
    static let MUSLIM_2695 = Source(english: "Muslim 2695", russian: "Муслим, 2695")
    static let MUSLIM_2731 = Source(english: "Muslim 2731", russian: "Муслим, 2731")
    static let MUSLIM_2734 = Source(english: "Muslim 2734", russian: "Муслим, 2734")
    static let MUSLIM_408 = Source(english: "Muslim 408", russian: "Муслим, 408")
    static let MUSLIM_2676 = Source(english: "Muslim 2676", russian: "Муслим, 2676")
    static let BUKHARI_6307 = Source(english: "al-Bukhari 6307", russian: "аль-Бухари, 6307")
    static let BUKHARI_6406_MUSLIM_2694 = Source(english: "al-Bukhari 6406, Muslim 2694", russian: "аль-Бухари, 6406; Муслим, 2694")
    static let BUKHARI_6384_MUSLIM_2704 = Source(english: "al-Bukhari 6384, Muslim 2704", russian: "аль-Бухари, 6384; Муслим, 2704")
    static let BUKHARI_4563 = Source(english: "al-Bukhari 4563", russian: "аль-Бухари, 4563")
    static let BUKHARI_6407 = Source(english: "al-Bukhari 6407", russian: "аль-Бухари, 6407")
    static let BUKHARI_7405_MUSLIM_2675 = Source(english: "al-Bukhari 7405, Muslim 2675", russian: "аль-Бухари, 7405; Муслим, 2675")
    static let TIRMIDHI_3383 = Source(english: "at-Tirmidhi 3383; hasan (al-Albani)", russian: "ат-Тирмизи, 3383; хасан (аль-Албани)")
    static let TIRMIDHI_3464 = Source(english: "at-Tirmidhi 3464; sahih (al-Albani)", russian: "ат-Тирмизи, 3464; достоверный (аль-Албани)")
    static let TIRMIDHI_3375 = Source(english: "at-Tirmidhi 3375; sahih (al-Albani)", russian: "ат-Тирмизи, 3375; достоверный (аль-Албани)")
    static let ABU_DAWUD_1047 = Source(english: "Abu Dawud 1047; sahih (al-Albani)", russian: "Абу Дауд, 1047; достоверный (аль-Албани)")
    static let QURAN_2_152 = Source(english: "Al-Baqarah 2:152", russian: "Аль-Бакара 2:152")
    static let QURAN_13_28 = Source(english: "Ar-Ra'd 13:28", russian: "Ар-Ра'д 13:28")
    static let QURAN_14_7 = Source(english: "Ibrahim 14:7", russian: "Ибрахим 14:7")
    static let QURAN_33_41 = Source(english: "Al-Ahzab 33:41–42", russian: "Аль-Ахзаб 33:41–42")
    static let QURAN_33_56 = Source(english: "Al-Ahzab 33:56", russian: "Аль-Ахзаб 33:56")
    static let QURAN_47_19 = Source(english: "Muhammad 47:19", russian: "Мухаммад 47:19")
    static let QURAN_56_74 = Source(english: "Al-Waqi'ah 56:74", russian: "Аль-Ваки'а 56:74")
    static let QURAN_65_3 = Source(english: "At-Talaq 65:3", russian: "Ат-Таляк 65:3")
    static let QURAN_71_10 = Source(english: "Nuh 71:10–12", russian: "Нух 71:10–12")
}

// MARK: - Virtues

/// Virtues shown on reminders, so a familiar zikr keeps its meaning. They rotate; never the same twice in a row.
enum Virtues {
    private static let FOUR_WORDS = Virtue(
        "“The most beloved words to Allah are four: SubhanAllah, Alhamdulillah, La ilaha illallah and Allahu akbar. It does not matter which you begin with.”",
        "«Самых любимых Аллахом слов четыре: „Субхана-Ллах“, „аль-хамду ли-Ллях“, „ля иляха илля-Ллах“ и „Аллаху акбар“. Неважно, с какого из них ты начнёшь».",
        Src.MUSLIM_2137
    )
    private static let SUN_RISES_OVER = Virtue(
        "“Saying SubhanAllah, Alhamdulillah, La ilaha illallah and Allahu akbar is more beloved to me than everything the sun rises over.”",
        "«Сказать „Субхана-Ллах, валь-хамду ли-Ллях, ва ля иляха илля-Ллах, ва-Ллаху акбар“ для меня любимее всего, над чем восходит солнце».",
        Src.MUSLIM_2695
    )
    private static let FILLS_SCALE = Virtue(
        "“Alhamdulillah fills the Scale, and SubhanAllah and Alhamdulillah fill what is between the heavens and the earth.”",
        "«„Аль-хамду ли-Ллях“ наполняет весы, а „Субхана-Ллах“ и „аль-хамду ли-Ллях“ наполняют то, что между небесами и землёй».",
        Src.MUSLIM_223
    )

    /// Each built-in zikr's own virtues, by the same ids as `ZikrLibrary.builtIn` (and the phone).
    static let byZikr: [String: [Virtue]] = [
        "builtin.subhanallah": [
            Virtue(
                "“Is any of you unable to earn a thousand good deeds every day? He glorifies Allah a hundred times, and a thousand good deeds are written for him or a thousand sins are wiped away.”",
                "«Разве не способен кто-нибудь из вас приобретать каждый день по тысяче благих дел? Пусть он сто раз скажет „Субхана-Ллах“, и ему запишется тысяча благих дел или с него будет снята тысяча грехов».",
                Src.MUSLIM_2698
            ),
            FILLS_SCALE, FOUR_WORDS,
        ],
        "builtin.alhamdulillah": [
            FILLS_SCALE,
            Virtue(
                "“Allah is pleased with His servant who eats and praises Him for it, and drinks and praises Him for it.”",
                "«Поистине, Аллах доволен Своим рабом, который, поев, восхваляет Его за это и, попив, восхваляет Его за это».",
                Src.MUSLIM_2734
            ),
            Virtue("“If you are grateful, I will surely give you more.”", "«Если вы будете благодарны, Я непременно дам вам ещё больше».", Src.QURAN_14_7),
        ],
        "builtin.allahu-akbar": [FOUR_WORDS, SUN_RISES_OVER],
        "builtin.la-ilaha-illallah": [
            Virtue("“The best remembrance is La ilaha illallah.”", "«Лучший зикр — „ля иляха илля-Ллах“».", Src.TIRMIDHI_3383),
            Virtue(
                "“Know that there is no god but Allah, and ask forgiveness for your sin.”",
                "«Знай же, что нет божества, кроме Аллаха, и проси прощения за свой грех».",
                Src.QURAN_47_19
            ),
            FOUR_WORDS,
        ],
        "builtin.astaghfirullah": [
            Virtue(
                "“By Allah, I ask Allah's forgiveness and turn to Him in repentance more than seventy times a day.”",
                "«Клянусь Аллахом, поистине, я прошу у Аллаха прощения и приношу Ему покаяние более семидесяти раз в день».",
                Src.BUKHARI_6307
            ),
            Virtue(
                "“Ask forgiveness of your Lord. Indeed, He is ever a Perpetual Forgiver. He will send rain from the sky upon you in abundance and give you increase in wealth and children.”",
                "«Просите прощения у вашего Господа, ибо Он — Прощающий. Он пошлёт вам с неба обильные дожди, поможет вам имуществом и сыновьями».",
                Src.QURAN_71_10
            ),
        ],
        "builtin.subhanallahi-wa-bihamdihi": [
            Virtue(
                "“Whoever says ‘SubhanAllahi wa bihamdihi’ a hundred times a day, his sins are wiped away, even if they were like the foam of the sea.”",
                "«Тому, кто сто раз в день скажет „Субхана-Ллахи ва би-хамдихи“, простятся его грехи, даже если их было столько, сколько пены в море».",
                Src.BUKHARI_6405_MUSLIM_2691
            ),
            Virtue(
                "“The most beloved words to Allah: SubhanAllahi wa bihamdihi.”",
                "«Самые любимые Аллахом слова: „Субхана-Ллахи ва би-хамдихи“».",
                Src.MUSLIM_2731
            ),
        ],
        "builtin.subhanallahil-azim": [
            Virtue(
                "“Two words, light on the tongue, heavy on the Scale, beloved to the Most Merciful: SubhanAllahi wa bihamdihi, SubhanAllahil-'Azim.”",
                "«Два слова, лёгкие для языка, тяжёлые на весах и любимые Милостивым: „Субхана-Ллахи ва би-хамдихи, Субхана-Ллахиль-‘Азым“».",
                Src.BUKHARI_6406_MUSLIM_2694
            ),
            Virtue(
                "“Whoever says ‘SubhanAllahil-'Azim wa bihamdihi’, a palm tree is planted for him in Paradise.”",
                "«Тому, кто скажет „Субхана-Ллахиль-‘Азыми ва би-хамдихи“, будет посажена пальма в Раю».",
                Src.TIRMIDHI_3464
            ),
            Virtue("“So glorify the name of your Lord, the Most Great.”", "«Прославляй же имя твоего Господа Великого!»", Src.QURAN_56_74),
        ],
        "builtin.la-hawla": [
            Virtue(
                "“Shall I not tell you of a treasure from the treasures of Paradise? La hawla wa la quwwata illa billah.”",
                "«Не указать ли тебе на одно из сокровищ Рая? Это „ля хауля ва ля куввата илля би-Ллях“».",
                Src.BUKHARI_6384_MUSLIM_2704
            ),
        ],
        "builtin.salawat": [
            Virtue(
                "“Whoever sends one blessing upon me, Allah sends ten blessings upon him.”",
                "«Тому, кто благословит меня один раз, Аллах воздаст за это десятикратно».",
                Src.MUSLIM_408
            ),
            Virtue(
                "“Allah and His angels send blessings upon the Prophet. O you who believe, send blessings upon him and greet him with peace.”",
                "«Воистину, Аллах и Его ангелы благословляют Пророка. О те, которые уверовали! Благословляйте его и приветствуйте миром».",
                Src.QURAN_33_56
            ),
            Virtue(
                "“Send many blessings upon me on Friday, for your blessings are shown to me.”",
                "«Почаще благословляйте меня в пятницу, ибо ваши благословения представляются мне».",
                Src.ABU_DAWUD_1047
            ),
        ],
        "builtin.hasbunallah": [
            Virtue(
                "Ibrahim said “Hasbunallahu wa ni'mal wakil” when he was thrown into the fire, and Muhammad ﷺ said it when told: “The people have gathered against you.”",
                "„Хасбуна-Ллаху ва ни‘маль-вакиль“ сказал Ибрахим, когда его бросили в огонь, и это же сказал Мухаммад ﷺ, когда ему сказали: «Люди собрались против вас».",
                Src.BUKHARI_4563
            ),
            Virtue("“Whoever relies upon Allah, He is sufficient for him.”", "«Тому, кто уповает на Аллаха, достаточно Его».", Src.QURAN_65_3),
        ],
    ]

    /// For any zikr, including your own.
    static let general: [Virtue] = [
        Virtue("“Remember Me; I will remember you.”", "«Поминайте Меня, и Я буду помнить о вас».", Src.QURAN_2_152),
        Virtue("“Verily, in the remembrance of Allah do hearts find rest.”", "«Воистину, сердца успокаиваются при поминании Аллаха».", Src.QURAN_13_28),
        Virtue(
            "“The one who remembers his Lord and the one who does not are like the living and the dead.”",
            "«Тот, кто поминает своего Господа, и тот, кто не поминает Его, подобны живому и мёртвому».",
            Src.BUKHARI_6407
        ),
        Virtue(
            "Allah says: “I am with My servant when he remembers Me. If he remembers Me to himself, I remember him to Myself; if he remembers Me in a gathering, I remember him in a better gathering.”",
            "Аллах говорит: «Я — с Моим рабом, когда он поминает Меня. Если он помянет Меня про себя, Я помяну его про Себя, а если помянет Меня среди людей, Я помяну его среди тех, кто лучше их».",
            Src.BUKHARI_7405_MUSLIM_2675
        ),
        Virtue(
            "“Let your tongue stay moist with the remembrance of Allah.”",
            "«Пусть твой язык не перестаёт быть влажным от поминания Аллаха».",
            Src.TIRMIDHI_3375
        ),
        Virtue(
            "“The mufarridun have gone ahead.” They asked: who are they? He said: “The men and women who remember Allah much.”",
            "«Муфарридун опередили всех». Его спросили: «А кто такие муфарридун?» Он ответил: «Мужчины и женщины, которые часто поминают Аллаха».",
            Src.MUSLIM_2676
        ),
        Virtue(
            "“O you who believe, remember Allah with much remembrance, and glorify Him morning and evening.”",
            "«О те, которые уверовали! Поминайте Аллаха многократно и прославляйте Его утром и перед закатом».",
            Src.QURAN_33_41
        ),
    ]

    /// All virtues that fit `zikrID`, its own first.
    static func forZikr(_ zikrID: String) -> [Virtue] { (byZikr[zikrID] ?? []) + general }

    /// A virtue for `zikrID`: its own about two times in three, otherwise a general one (your own zikr always get
    /// a general one). Never the one with `lastKey` again. `roll` is 0, 1 or 2; 0 and 1 mean "its own".
    static func pick(zikrID: String, lastKey: String?, roll: Int = Int.random(in: 0..<3)) -> Virtue {
        let own = (byZikr[zikrID] ?? []).filter { key($0) != lastKey }
        let other = general.filter { key($0) != lastKey }
        if let ownPick = own.randomElement(), other.isEmpty || roll < 2 { return ownPick }
        return other.randomElement() ?? general[0]
    }

    /// A short stable key, to avoid showing the same virtue twice in a row.
    static func key(_ v: Virtue) -> String { v.source.english + "|" + String(v.english.prefix(24)) }
}

// MARK: - Hijri date

/// A date in the Hijri (Umm al-Qura) calendar. `month` is 1 (Muharram) … 12 (Dhul Hijjah).
struct HijriDate: Equatable {
    let year: Int
    let month: Int
    let day: Int
}

enum Hijri {
    private static let EN = [
        "Muharram", "Safar", "Rabi' al-Awwal", "Rabi' al-Akhir", "Jumada al-Ula", "Jumada al-Akhirah",
        "Rajab", "Sha'ban", "Ramadan", "Shawwal", "Dhul Qa'dah", "Dhul Hijjah",
    ]
    private static let RU = [
        "Мухаррам", "Сафар", "Раби аль-авваль", "Раби ас-сани", "Джумада аль-уля", "Джумада аль-ахира",
        "Раджаб", "Шаабан", "Рамадан", "Шавваль", "Зуль-када", "Зуль-хиджа",
    ]

    /// Allowed values of the date adjustment (Settings → Islamic calendar).
    static let offsetRange = -2...2

    /// The Hijri date of `date`'s day, in the Mac's time zone. `offsetDays` (−2…+2, Settings) moves it to match
    /// local moon sighting, since the Umm al-Qura calculation can differ by a day.
    ///
    /// Foundation's `.islamicUmmAlQura` and the phone's ICU `ISLAMIC_UMALQURA` are the same ICU tables,
    /// so both apps show the same date.
    static func of(_ date: Date, offsetDays: Int, calendar: Calendar = .current) -> HijriDate {
        let shifted = calendar.date(byAdding: .day, value: offsetDays, to: date) ?? date
        var islamic = Calendar(identifier: .islamicUmmAlQura)
        islamic.timeZone = calendar.timeZone
        let c = islamic.dateComponents([.year, .month, .day], from: shifted)
        return HijriDate(year: c.year ?? 0, month: c.month ?? 1, day: c.day ?? 1)
    }

    static func monthName(_ month: Int, _ language: TranslationLanguage) -> String {
        (language == .russian ? RU : EN)[min(max(month - 1, 0), 11)]
    }

    /// "10 Jumada al-Akhirah 1448 AH" / "10 Джумада аль-ахира 1448 г. х."
    static func format(_ date: HijriDate, _ language: TranslationLanguage) -> String {
        language == .russian
            ? "\(date.day) \(monthName(date.month, language)) \(date.year) г. х."
            : "\(date.day) \(monthName(date.month, language)) \(date.year) AH"
    }
}

// MARK: - Special days

/// A special day or period in the Islamic year (or week).
struct SacredDay {
    let id: String
    let english: String
    let russian: String
    /// What the sunnah is, with its virtue.
    let noteEnglish: String
    let noteRussian: String
    let source: Source
    /// A recommended fast. The phone reminds the evening before; the Mac only mentions it in the menu.
    var fast = false
    /// Days on which fasting is not allowed.
    var noFasting = false
    /// Monday/Thursday and Friday: left out of "today" and "coming up", which are about the year's special days.
    var weekly = false
    /// Whether the day is this one. `weekday` is Monday = 0 … Sunday = 6, like the phone.
    let matches: (HijriDate, _ weekday: Int) -> Bool

    func name(_ language: TranslationLanguage) -> String { language == .russian ? russian : english }
    func note(_ language: TranslationLanguage) -> String { language == .russian ? noteRussian : noteEnglish }
}

enum IslamicCalendarDays {
    /// Shown on reminders during these days (about half the time).
    static let TAKBIR = Zikr(
        id: "special.takbir",
        arabic: "اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، لَا إِلَٰهَ إِلَّا اللَّهُ، وَاللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، وَلِلَّهِ الْحَمْدُ",
        transliteration: "Allahu akbar, Allahu akbar, la ilaha illallah, wallahu akbar, Allahu akbar, wa lillahil-hamd",
        english: "Allah is the Greatest, Allah is the Greatest, there is no god but Allah; Allah is the Greatest, Allah is the Greatest, and all praise is for Allah.",
        russian: "Аллах велик, Аллах велик, нет божества, кроме Аллаха; Аллах велик, Аллах велик, и хвала Аллаху."
    )
    static let TAKBIR_VIRTUE = Virtue(
        "The takbir of Ibn Mas'ud. In the ten days of Dhul Hijjah, Ibn Umar and Abu Hurayrah would go out to the market saying takbir, and the people said takbir with them.",
        "Такбир Ибн Мас‘уда. В десять дней зуль-хиджа Ибн Умар и Абу Хурайра выходили на рынок, произнося такбир, и люди произносили такбир вслед за ними.",
        Source(
            english: "Ibn Abi Shaybah, chain sahih (al-Albani, Irwa' al-Ghalil 3/125); al-Bukhari, Book of the Two Eids, before 969",
            russian: "Ибн Аби Шейба, иснад достоверный (аль-Албани, «Ирва аль-галиль», 3/125); аль-Бухари, «Книга двух праздников», перед 969"
        )
    )
    static let ARAFAH_DUA = Zikr(
        id: "special.arafah",
        arabic: "لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ",
        transliteration: "La ilaha illallahu wahdahu la sharika lah, lahul-mulku wa lahul-hamd, wa huwa 'ala kulli shay'in qadir",
        english: "There is no god but Allah alone, with no partner. His is the dominion and His is the praise, and He has power over all things.",
        russian: "Нет божества, кроме одного лишь Аллаха, у Которого нет сотоварища. Ему принадлежит владычество, Ему хвала, и Он всё может."
    )
    static let ARAFAH_VIRTUE = Virtue(
        "“The best supplication is the supplication of the day of Arafah, and the best thing that I and the prophets before me have said is: La ilaha illallahu wahdahu la sharika lah…”",
        "«Лучшая мольба — мольба в день Арафа, и лучшее из того, что говорил я и пророки до меня: „Ля иляха илля-Ллаху вахдаху ля шарика лях…“».",
        Source(english: "at-Tirmidhi 3585; hasan (al-Albani)", russian: "ат-Тирмизи, 3585; хасан (аль-Албани)")
    )
    static let AFW_DUA = Zikr(
        id: "special.afw",
        arabic: "اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي",
        transliteration: "Allahumma innaka 'afuwwun tuhibbul-'afwa fa'fu 'anni",
        english: "O Allah, You are Pardoning and You love to pardon, so pardon me.",
        russian: "О Аллах, поистине, Ты — Прощающий, любишь прощать, так прости же меня."
    )
    static let AFW_VIRTUE = Virtue(
        "Aishah asked what to say if she knew which night is Laylat al-Qadr, and the Prophet ﷺ taught her this.",
        "Аиша спросила, что говорить, если она узнает, какая ночь — Ночь предопределения, и Пророк ﷺ научил её этим словам.",
        Source(english: "at-Tirmidhi 3513, Ibn Majah 3850; sahih (al-Albani)", russian: "ат-Тирмизи, 3513; Ибн Маджа, 3850; достоверный (аль-Албани)")
    )

    private static let MONDAY = 0
    private static let THURSDAY = 3
    private static let FRIDAY = 4

    /// In order of importance: the first one that matches a day is its main one. Same ids, order and rules as the phone.
    static let all: [SacredDay] = [
        SacredDay(
            id: "arafah", english: "Day of Arafah", russian: "День Арафа",
            noteEnglish: "Fasting it expiates the sins of the past year and the coming year (for those not on Hajj). The best dua is on this day.",
            noteRussian: "Пост в этот день искупает грехи прошлого и будущего года (для тех, кто не в хадже). Лучшая мольба — в этот день.",
            source: Source(english: "Muslim 1162; at-Tirmidhi 3585, hasan (al-Albani)", russian: "Муслим, 1162; ат-Тирмизи, 3585, хасан (аль-Албани)"),
            fast: true
        ) { d, _ in d.month == 12 && d.day == 9 },
        SacredDay(
            id: "eid-adha", english: "Eid al-Adha", russian: "Курбан-байрам",
            noteEnglish: "Takbir, the Eid prayer and the sacrifice. No fasting on the day of Eid.",
            noteRussian: "Такбир, праздничная молитва и жертвоприношение. В день праздника не постятся.",
            source: Source(english: "al-Bukhari 1990, Muslim 1137", russian: "аль-Бухари, 1990; Муслим, 1137"),
            noFasting: true
        ) { d, _ in d.month == 12 && d.day == 10 },
        SacredDay(
            id: "tashriq", english: "Days of tashriq", russian: "Дни ташрика",
            noteEnglish: "“Days of eating, drinking and remembering Allah.” Takbir continues; no fasting.",
            noteRussian: "«Дни еды, питья и поминания Аллаха». Такбир продолжается; поститься нельзя.",
            source: Source(english: "Muslim 1141", russian: "Муслим, 1141"),
            noFasting: true
        ) { d, _ in d.month == 12 && (11...13).contains(d.day) },
        SacredDay(
            id: "dhul-hijjah-ten", english: "The ten days of Dhul Hijjah", russian: "Десять дней зуль-хиджа",
            noteEnglish: "No days are better for good deeds than these. Say takbir often.",
            noteRussian: "Нет дней, в которые благие дела были бы лучше, чем в эти. Чаще произноси такбир.",
            source: Source(english: "al-Bukhari 969 and the chapter before it", russian: "аль-Бухари, 969, и глава перед ним")
        ) { d, _ in d.month == 12 && (1...8).contains(d.day) },
        SacredDay(
            id: "eid-fitr", english: "Eid al-Fitr", russian: "Ураза-байрам",
            noteEnglish: "Takbir and the Eid prayer. No fasting on the day of Eid.",
            noteRussian: "Такбир и праздничная молитва. В день праздника не постятся.",
            source: Source(english: "Al-Baqarah 2:185; al-Bukhari 1990, Muslim 1137", russian: "Аль-Бакара 2:185; аль-Бухари, 1990; Муслим, 1137"),
            noFasting: true
        ) { d, _ in d.month == 10 && d.day == 1 },
        SacredDay(
            id: "ramadan-last-ten", english: "The last ten nights of Ramadan", russian: "Последние десять ночей Рамадана",
            noteEnglish: "Seek Laylat al-Qadr in the odd nights of the last ten. It is better than a thousand months.",
            noteRussian: "Ищите Ночь предопределения в нечётные ночи последней десятки. Она лучше тысячи месяцев.",
            source: Source(english: "al-Bukhari 2017; Al-Qadr 97:3", russian: "аль-Бухари, 2017; Аль-Кадр 97:3")
        ) { d, _ in d.month == 9 && d.day >= 21 },
        SacredDay(
            id: "ramadan", english: "Ramadan", russian: "Рамадан",
            noteEnglish: "The month in which the Qur'an was revealed. “Whoever fasts Ramadan out of faith and hoping for reward, his past sins are forgiven.”",
            noteRussian: "Месяц, в который был ниспослан Коран. «Тому, кто постился в Рамадан с верой и надеждой на награду, простятся прежние грехи».",
            source: Source(english: "Al-Baqarah 2:185; al-Bukhari 38, Muslim 760", russian: "Аль-Бакара 2:185; аль-Бухари, 38; Муслим, 760")
        ) { d, _ in d.month == 9 },
        SacredDay(
            id: "tasua", english: "Tasu'a (9 Muharram)", russian: "Тасу‘а (9 мухаррама)",
            noteEnglish: "The Prophet ﷺ intended to fast the ninth together with Ashura.",
            noteRussian: "Пророк ﷺ собирался поститься девятого числа вместе с Ашурой.",
            source: Source(english: "Muslim 1134", russian: "Муслим, 1134"),
            fast: true
        ) { d, _ in d.month == 1 && d.day == 9 },
        SacredDay(
            id: "ashura", english: "Ashura (10 Muharram)", russian: "Ашура (10 мухаррама)",
            noteEnglish: "Fasting it expiates the sins of the past year.",
            noteRussian: "Пост в этот день искупает грехи прошлого года.",
            source: Source(english: "Muslim 1162", russian: "Муслим, 1162"),
            fast: true
        ) { d, _ in d.month == 1 && d.day == 10 },
        SacredDay(
            id: "shawwal-six", english: "Six days of Shawwal", russian: "Шесть дней шавваля",
            noteEnglish: "“Whoever fasts Ramadan and follows it with six days of Shawwal, it is as if he fasted the whole year.”",
            noteRussian: "«Кто постился в Рамадан, а затем добавил к нему шесть дней шавваля, тот словно постился весь год».",
            source: Source(english: "Muslim 1164", russian: "Муслим, 1164")
        ) { d, _ in d.month == 10 && d.day >= 2 },
        SacredDay(
            id: "muharram", english: "Muharram, the month of Allah", russian: "Мухаррам — месяц Аллаха",
            noteEnglish: "“The best fasting after Ramadan is in Allah's month, Muharram.”",
            noteRussian: "«Лучший пост после Рамадана — в месяц Аллаха мухаррам».",
            source: Source(english: "Muslim 1163", russian: "Муслим, 1163")
        ) { d, _ in d.month == 1 },
        SacredDay(
            id: "white-days", english: "The white days", russian: "Белые дни",
            noteEnglish: "Fasting three days every month is like fasting all year; the Prophet ﷺ named the 13th, 14th and 15th.",
            noteRussian: "Пост трёх дней каждого месяца подобен посту весь год; Пророк ﷺ назвал 13-е, 14-е и 15-е числа.",
            source: Source(english: "al-Bukhari 1981, Muslim 721; at-Tirmidhi 761, hasan (al-Albani)", russian: "аль-Бухари, 1981; Муслим, 721; ат-Тирмизи, 761, хасан (аль-Албани)"),
            fast: true
        ) { d, _ in (13...15).contains(d.day) && d.month != 9 && d.month != 12 },
        SacredDay(
            id: "monday-thursday", english: "Monday and Thursday", russian: "Понедельник и четверг",
            noteEnglish: "“Deeds are presented on Monday and Thursday, and I love that my deeds are presented while I am fasting.”",
            noteRussian: "«Деяния представляются в понедельник и четверг, и я люблю, чтобы мои деяния представлялись, когда я пощусь».",
            source: Source(english: "at-Tirmidhi 747; sahih (al-Albani)", russian: "ат-Тирмизи, 747; достоверный (аль-Албани)"),
            fast: true, weekly: true
        ) { d, w in (w == MONDAY || w == THURSDAY) && d.month != 9 },
        SacredDay(
            id: "friday", english: "Friday", russian: "Пятница",
            noteEnglish: "Send many blessings upon the Prophet ﷺ, and read Surat al-Kahf.",
            noteRussian: "Почаще благословляй Пророка ﷺ и прочитай суру «Аль-Кахф».",
            source: Source(english: "Abu Dawud 1047; al-Hakim — both sahih (al-Albani, Sahih al-Jami' 6470)", russian: "Абу Дауд, 1047; аль-Хаким — оба достоверны (аль-Албани, «Сахих аль-джами‘», 6470)"),
            weekly: true
        ) { _, w in w == FRIDAY },
    ]

    /// Monday = 0 … Sunday = 6, like the phone's QuietPeriod (`Calendar` has Sunday = 1 … Saturday = 7).
    static func weekday(_ date: Date, calendar: Calendar = .current) -> Int {
        (calendar.component(.weekday, from: date) + 5) % 7
    }

    /// The special days that `date` falls on, most important first. Weekly ones only if `weekly`.
    static func on(_ date: Date, offsetDays: Int, weekly: Bool = true, calendar: Calendar = .current) -> [SacredDay] {
        let hijri = Hijri.of(date, offsetDays: offsetDays, calendar: calendar)
        let w = weekday(date, calendar: calendar)
        let days = all.filter { $0.matches(hijri, w) && (weekly || !$0.weekly) }
        // No recommended fast on a day when fasting isn't allowed (e.g. a Monday that is Eid).
        return days.contains { $0.noFasting } ? days.filter { !$0.fast } : days
    }

    /// The recommended fast tomorrow, if any. Mondays and Thursdays only if `includeWeekly`.
    /// The Mac only shows it in the menu; the phone sends the evening reminder.
    static func fastTomorrow(offsetDays: Int, includeWeekly: Bool, now: Date = Date(),
                             calendar: Calendar = .current) -> SacredDay? {
        guard let tomorrow = calendar.date(byAdding: .day, value: 1, to: now) else { return nil }
        return on(tomorrow, offsetDays: offsetDays, calendar: calendar).first { $0.fast && (!$0.weekly || includeWeekly) }
    }

    /// The next special days (one per period, weekly ones left out), starting today, each with its number of days
    /// from today.
    static func upcoming(offsetDays: Int, count: Int, now: Date = Date(),
                         calendar: Calendar = .current) -> [(day: SacredDay, inDays: Int)] {
        var result: [(day: SacredDay, inDays: Int)] = []
        var seen = Set<String>()
        for i in 0..<400 {
            guard let date = calendar.date(byAdding: .day, value: i, to: now) else { continue }
            for day in on(date, offsetDays: offsetDays, weekly: false, calendar: calendar) where !seen.contains(day.id) {
                seen.insert(day.id)
                result.append((day, i))
            }
            if result.count >= count { break }
        }
        return Array(result.prefix(count))
    }

    /// A zikr that suits today (takbir, the Arafah dua, the 'afw dua) with its virtue, or nil.
    /// On the day of Arafah, `coinFlip` chooses between the Arafah dua and takbir.
    static func specialZikr(offsetDays: Int, now: Date = Date(), calendar: Calendar = .current,
                            coinFlip: () -> Bool = { Bool.random() }) -> (zikr: Zikr, virtue: Virtue)? {
        let d = Hijri.of(now, offsetDays: offsetDays, calendar: calendar)
        if d.month == 12 && d.day == 9 { return coinFlip() ? (ARAFAH_DUA, ARAFAH_VIRTUE) : (TAKBIR, TAKBIR_VIRTUE) }
        if d.month == 12 && (1...13).contains(d.day) { return (TAKBIR, TAKBIR_VIRTUE) }
        if d.month == 10 && d.day == 1 { return (TAKBIR, TAKBIR_VIRTUE) }
        if d.month == 9 && d.day >= 21 { return (AFW_DUA, AFW_VIRTUE) }
        return nil
    }

    static let specialZikrs = [TAKBIR, ARAFAH_DUA, AFW_DUA]
}
