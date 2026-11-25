import Foundation

/*
 * Religious texts: virtues shown on reminders, the daily wird, sunnah moments, the before-sleep adhkar and the
 * Islamic calendar (added in v2.3 of the Android app).
 *
 * Only the Qur'an, Sahih al-Bukhari and Sahih Muslim, or hadith graded sahih/hasan by Shaykh al-Albani,
 * as collected in Hisn al-Muslim. Nothing for days that have no established sunnah (15 Sha'ban, Rajab,
 * Mawlid, Isra and Mi'raj). Every text and source is listed in docs/SOURCES.md for review.
 * Ported character for character from the Android app (android/…/Sunnah.kt), which has the same texts in the same
 * four languages. The Mac app (Sources/Sunnah.swift) has the same virtues and calendar in English and Russian.
 * Keep them in sync: change a text in all of them or in none.
 *
 * Each text is given in English, Russian, Azerbaijani and Turkish. Qur'an verses: Sahih International, Kuliev,
 * Məmmədəliyev–Bünyadov (without its explanatory brackets, in today's spelling) and the Diyanet İşleri meal.
 *
 * Source and Virtue themselves are in Language.swift.
 */

fileprivate extension Dhikr {
    /// The same dhikr with some fields changed, like a Kotlin data class's `copy`.
    /// A `nil` argument keeps the field; `virtue: .some(nil)` removes the virtue.
    func copy(id: String? = nil, arabic: String? = nil, transliteration: String? = nil,
              english: String? = nil, russian: String? = nil, azerbaijani: String? = nil, turkish: String? = nil,
              repeat repeatCount: Int? = nil, morning: Bool? = nil, evening: Bool? = nil,
              virtue: Virtue?? = nil) -> Dhikr {
        Dhikr(id ?? self.id, arabic ?? self.arabic, transliteration ?? self.transliteration,
              english ?? self.english, russian ?? self.russian, azerbaijani ?? self.azerbaijani, turkish ?? self.turkish,
              repeat: repeatCount ?? self.repeatCount, morning: morning ?? self.morning, evening: evening ?? self.evening,
              virtue: virtue ?? self.virtue)
    }
}

private enum Src {
    static let bukhari6405Muslim2691 = Source("al-Bukhari 6405, Muslim 2691", "аль-Бухари, 6405; Муслим, 2691", "Buxari, 6405; Müslim, 2691", "Buhari, 6405; Müslim, 2691")
    static let bukhari6403Muslim2691 = Source("al-Bukhari 3293, 6403; Muslim 2691", "аль-Бухари, 3293, 6403; Муслим, 2691", "Buxari, 3293, 6403; Müslim, 2691", "Buhari, 3293, 6403; Müslim, 2691")
    static let muslim2698 = Source("Muslim 2698", "Муслим, 2698", "Müslim, 2698", "Müslim, 2698")
    static let muslim2702 = Source("Muslim 2702", "Муслим, 2702", "Müslim, 2702", "Müslim, 2702")
    static let muslim223 = Source("Muslim 223", "Муслим, 223", "Müslim, 223", "Müslim, 223")
    static let muslim2137 = Source("Muslim 2137", "Муслим, 2137", "Müslim, 2137", "Müslim, 2137")
    static let muslim2695 = Source("Muslim 2695", "Муслим, 2695", "Müslim, 2695", "Müslim, 2695")
    static let muslim2731 = Source("Muslim 2731", "Муслим, 2731", "Müslim, 2731", "Müslim, 2731")
    static let muslim2734 = Source("Muslim 2734", "Муслим, 2734", "Müslim, 2734", "Müslim, 2734")
    static let muslim408 = Source("Muslim 408", "Муслим, 408", "Müslim, 408", "Müslim, 408")
    static let muslim2676 = Source("Muslim 2676", "Муслим, 2676", "Müslim, 2676", "Müslim, 2676")
    static let bukhari6307 = Source("al-Bukhari 6307", "аль-Бухари, 6307", "Buxari, 6307", "Buhari, 6307")
    static let bukhari6406Muslim2694 = Source("al-Bukhari 6406, Muslim 2694", "аль-Бухари, 6406; Муслим, 2694", "Buxari, 6406; Müslim, 2694", "Buhari, 6406; Müslim, 2694")
    static let bukhari6384Muslim2704 = Source("al-Bukhari 6384, Muslim 2704", "аль-Бухари, 6384; Муслим, 2704", "Buxari, 6384; Müslim, 2704", "Buhari, 6384; Müslim, 2704")
    static let bukhari4563 = Source("al-Bukhari 4563", "аль-Бухари, 4563", "Buxari, 4563", "Buhari, 4563")
    static let bukhari6407 = Source("al-Bukhari 6407", "аль-Бухари, 6407", "Buxari, 6407", "Buhari, 6407")
    static let bukhari7405Muslim2675 = Source("al-Bukhari 7405, Muslim 2675", "аль-Бухари, 7405; Муслим, 2675", "Buxari, 7405; Müslim, 2675", "Buhari, 7405; Müslim, 2675")
    static let tirmidhi3383 = Source("at-Tirmidhi 3383; hasan (al-Albani)", "ат-Тирмизи, 3383; хасан (аль-Албани)", "Tirmizi, 3383; həsən (Albani)", "Tirmizi, 3383; hasen (Elbani)")
    static let tirmidhi3464 = Source("at-Tirmidhi 3464; sahih (al-Albani)", "ат-Тирмизи, 3464; достоверный (аль-Албани)", "Tirmizi, 3464; səhih (Albani)", "Tirmizi, 3464; sahih (Elbani)")
    static let tirmidhi3375 = Source("at-Tirmidhi 3375; sahih (al-Albani)", "ат-Тирмизи, 3375; достоверный (аль-Албани)", "Tirmizi, 3375; səhih (Albani)", "Tirmizi, 3375; sahih (Elbani)")
    static let abuDawud1047 = Source("Abu Dawud 1047; sahih (al-Albani)", "Абу Дауд, 1047; достоверный (аль-Албани)", "Əbu Davud, 1047; səhih (Albani)", "Ebu Davud, 1047; sahih (Elbani)")
    static let quran2_152 = Source("Al-Baqarah 2:152", "Аль-Бакара 2:152", "Bəqərə 2:152", "Bakara 2:152")
    static let quran13_28 = Source("Ar-Ra'd 13:28", "Ар-Ра'д 13:28", "Rəd 13:28", "Ra'd 13:28")
    static let quran14_7 = Source("Ibrahim 14:7", "Ибрахим 14:7", "İbrahim 14:7", "İbrahim 14:7")
    static let quran33_41 = Source("Al-Ahzab 33:41–42", "Аль-Ахзаб 33:41–42", "Əhzab 33:41–42", "Ahzab 33:41–42")
    static let quran33_56 = Source("Al-Ahzab 33:56", "Аль-Ахзаб 33:56", "Əhzab 33:56", "Ahzab 33:56")
    static let quran47_19 = Source("Muhammad 47:19", "Мухаммад 47:19", "Muhəmməd 47:19", "Muhammed 47:19")
    static let quran56_74 = Source("Al-Waqi'ah 56:74", "Аль-Ваки'а 56:74", "Vaqiə 56:74", "Vakıa 56:74")
    static let quran65_3 = Source("At-Talaq 65:3", "Ат-Таляк 65:3", "Talaq 65:3", "Talak 65:3")
    static let quran71_10 = Source("Nuh 71:10–12", "Нух 71:10–12", "Nuh 71:10–12", "Nuh 71:10–12")
}

/// Virtues shown on reminders, so a familiar zikr keeps its meaning. They rotate; never the same twice in a row.
enum Virtues {
    private static let fourWords = Virtue(
        "“The most beloved words to Allah are four: SubhanAllah, Alhamdulillah, La ilaha illallah and Allahu akbar. It does not matter which you begin with.”",
        "«Самых любимых Аллахом слов четыре: „Субхана-Ллах“, „аль-хамду ли-Ллях“, „ля иляха илля-Ллах“ и „Аллаху акбар“. Неважно, с какого из них ты начнёшь».",
        "«Allaha ən sevimli sözlər dörddür: „Sübhanallah“, „Əlhəmdulillah“, „La ilahə illallah“ və „Allahu əkbər“. Hansından başlamağının fərqi yoxdur».",
        "“Allah'a en sevimli söz dörttür: Sübhanallah, Elhamdülillah, La ilahe illallah ve Allahu ekber. Hangisiyle başladığının bir önemi yoktur.”",
        Src.muslim2137
    )
    private static let sunRisesOver = Virtue(
        "“Saying SubhanAllah, Alhamdulillah, La ilaha illallah and Allahu akbar is more beloved to me than everything the sun rises over.”",
        "«Сказать „Субхана-Ллах, валь-хамду ли-Ллях, ва ля иляха илля-Ллах, ва-Ллаху акбар“ для меня любимее всего, над чем восходит солнце».",
        "«„Sübhanallah, əlhəmdulillah, la ilahə illallah, Allahu əkbər“ deməyim mənim üçün üzərinə günəş doğan hər şeydən daha sevimlidir».",
        "“Sübhanallah, elhamdülillah, la ilahe illallah ve Allahu ekber demem, bana üzerine güneşin doğduğu her şeyden daha sevimlidir.”",
        Src.muslim2695
    )
    private static let fillsScale = Virtue(
        "“Alhamdulillah fills the Scale, and SubhanAllah and Alhamdulillah fill what is between the heavens and the earth.”",
        "«„Аль-хамду ли-Ллях“ наполняет весы, а „Субхана-Ллах“ и „аль-хамду ли-Ллях“ наполняют то, что между небесами и землёй».",
        "«„Əlhəmdulillah“ Mizanı doldurur, „Sübhanallah“ və „Əlhəmdulillah“ isə göylərlə yer arasını doldurur».",
        "“Elhamdülillah mizanı doldurur; Sübhanallah ve Elhamdülillah ise gökler ile yer arasını doldurur.”",
        Src.muslim223
    )

    static let byZikr: [String: [Virtue]] = [
        "builtin.subhanallah": [
            Virtue(
                "“Is any of you unable to earn a thousand good deeds every day? He glorifies Allah a hundred times, and a thousand good deeds are written for him or a thousand sins are wiped away.”",
                "«Разве не способен кто-нибудь из вас приобретать каждый день по тысяче благих дел? Пусть он сто раз скажет „Субхана-Ллах“, и ему запишется тысяча благих дел или с него будет снята тысяча грехов».",
                "«Məgər sizdən biriniz hər gün min savab qazanmaqdan acizdirmi? Allahı yüz dəfə təsbih etsin, ona min savab yazılar və ya min günahı silinər».",
                "“Sizden biriniz her gün bin sevap kazanmaktan aciz midir? Allah'ı yüz defa tesbih etsin; ona bin sevap yazılır ya da bin günahı silinir.”",
                Src.muslim2698
            ),
            fillsScale, fourWords,
        ],
        "builtin.alhamdulillah": [
            fillsScale,
            Virtue(
                "“Allah is pleased with His servant who eats and praises Him for it, and drinks and praises Him for it.”",
                "«Поистине, Аллах доволен Своим рабом, который, поев, восхваляет Его за это и, попив, восхваляет Его за это».",
                "«Allah yeyib buna görə Ona həmd edən, içib buna görə Ona həmd edən bəndəsindən razı qalır».",
                "“Allah, yiyip de bunun için O'na hamd eden, içip de bunun için O'na hamd eden kulundan razı olur.”",
                Src.muslim2734
            ),
            Virtue("“If you are grateful, I will surely give you more.”", "«Если вы будете благодарны, Я непременно дам вам ещё больше».", "«Əgər Mənə şükür etsəniz, sizə olan nemətimi artıracağam».", "“Şükrederseniz and olsun ki, size karşılığını artıracağım.”", Src.quran14_7),
        ],
        "builtin.allahu-akbar": [fourWords, sunRisesOver],
        "builtin.la-ilaha-illallah": [
            Virtue("“The best remembrance is La ilaha illallah.”", "«Лучший зикр — „ля иляха илля-Ллах“».", "«Zikrin ən fəzilətlisi „La ilahə illallah“dır».", "“Zikrin en faziletlisi ‘La ilahe illallah’tır.”", Src.tirmidhi3383),
            Virtue(
                "“Know that there is no god but Allah, and ask forgiveness for your sin.”",
                "«Знай же, что нет божества, кроме Аллаха, и проси прощения за свой грех».",
                "«Bil ki, Allahdan başqa heç bir tanrı yoxdur. Həm öz günahlarının, həm də mömin kişilərin və qadınların bağışlanmasını dilə».",
                "“Bil ki, Allah'tan başka tanrı yoktur; kendinin, inanmış erkek ve kadınların günahlarının bağışlanmasını dile.”",
                Src.quran47_19
            ),
            fourWords,
        ],
        "builtin.astaghfirullah": [
            Virtue(
                "“By Allah, I ask Allah's forgiveness and turn to Him in repentance more than seventy times a day.”",
                "«Клянусь Аллахом, поистине, я прошу у Аллаха прощения и приношу Ему покаяние более семидесяти раз в день».",
                "«Allaha and olsun ki, mən gündə yetmiş dəfədən çox Allahdan bağışlanma diləyir və Ona tövbə edirəm».",
                "“Allah'a yemin ederim ki, ben günde yetmiş defadan fazla Allah'tan bağışlanma diler ve O'na tövbe ederim.”",
                Src.bukhari6307
            ),
            Virtue(
                "“Ask forgiveness of your Lord. Indeed, He is ever a Perpetual Forgiver. He will send rain from the sky upon you in abundance and give you increase in wealth and children.”",
                "«Просите прощения у вашего Господа, ибо Он — Прощающий. Он пошлёт вам с неба обильные дожди, поможет вам имуществом и сыновьями».",
                "«Rəbbinizdən bağışlanmağınızı diləyin. Çünki O, çox bağışlayandır! O sizə göydən bol yağış göndərər, sizə mal-dövlət, oğul-uşaq əta edər».",
                "“Rabbinizden bağışlanma dileyin; doğrusu O, çok bağışlayandır. Size gökten bol bol yağmur indirsin, sizi mallar ve oğullarla desteklesin.”",
                Src.quran71_10
            ),
        ],
        "builtin.subhanallahi-wa-bihamdihi": [
            Virtue(
                "“Whoever says ‘SubhanAllahi wa bihamdihi’ a hundred times a day, his sins are wiped away, even if they were like the foam of the sea.”",
                "«Тому, кто сто раз в день скажет „Субхана-Ллахи ва би-хамдихи“, простятся его грехи, даже если их было столько, сколько пены в море».",
                "«Kim gündə yüz dəfə „Sübhanallahi və bihəmdihi“ desə, günahları dəniz köpüyü qədər olsa belə, silinər».",
                "“Kim günde yüz defa ‘Sübhanallahi ve bihamdihi’ derse, günahları deniz köpüğü kadar olsa bile silinir.”",
                Src.bukhari6405Muslim2691
            ),
            Virtue(
                "“The most beloved words to Allah: SubhanAllahi wa bihamdihi.”",
                "«Самые любимые Аллахом слова: „Субхана-Ллахи ва би-хамдихи“».",
                "«Allaha ən sevimli söz: „Sübhanallahi və bihəmdihi“».",
                "“Allah'a en sevimli söz: Sübhanallahi ve bihamdihi.”",
                Src.muslim2731
            ),
        ],
        "builtin.subhanallahil-azim": [
            Virtue(
                "“Two words, light on the tongue, heavy on the Scale, beloved to the Most Merciful: SubhanAllahi wa bihamdihi, SubhanAllahil-'Azim.”",
                "«Два слова, лёгкие для языка, тяжёлые на весах и любимые Милостивым: „Субхана-Ллахи ва би-хамдихи, Субхана-Ллахиль-‘Азым“».",
                "«İki kəlmə var ki, dilə yüngül, Mizanda ağır, Rəhmana sevimlidir: „Sübhanallahi və bihəmdihi, Sübhanallahil-Əzim“».",
                "“İki kelime vardır ki dile hafif, mizanda ağır, Rahman'a sevimlidir: Sübhanallahi ve bihamdihi, Sübhanallahil-azim.”",
                Src.bukhari6406Muslim2694
            ),
            Virtue(
                "“Whoever says ‘SubhanAllahil-'Azim wa bihamdihi’, a palm tree is planted for him in Paradise.”",
                "«Тому, кто скажет „Субхана-Ллахиль-‘Азыми ва би-хамдихи“, будет посажена пальма в Раю».",
                "«Kim „Sübhanallahil-Əzimi və bihəmdihi“ desə, onun üçün Cənnətdə bir xurma ağacı əkilər».",
                "“Kim ‘Sübhanallahil-azimi ve bihamdihi’ derse, onun için cennette bir hurma ağacı dikilir.”",
                Src.tirmidhi3464
            ),
            Virtue("“So glorify the name of your Lord, the Most Great.”", "«Прославляй же имя твоего Господа Великого!»", "«Belə olduqda ulu olan Rəbbinin adını müqəddəs tutub zikr et!»", "“Öyleyse çok büyük Rabbinin adını tesbih et.”", Src.quran56_74),
        ],
        "builtin.la-hawla": [
            Virtue(
                "“Shall I not tell you of a treasure from the treasures of Paradise? La hawla wa la quwwata illa billah.”",
                "«Не указать ли тебе на одно из сокровищ Рая? Это „ля хауля ва ля куввата илля би-Ллях“».",
                "«Sənə Cənnət xəzinələrindən bir xəzinəni xəbər verimmi? „La həvlə və la quvvətə illa billah“».",
                "“Sana cennet hazinelerinden bir hazineyi haber vereyim mi? La havle ve la kuvvete illa billah.”",
                Src.bukhari6384Muslim2704
            ),
        ],
        "builtin.salawat": [
            Virtue(
                "“Whoever sends one blessing upon me, Allah sends ten blessings upon him.”",
                "«Тому, кто благословит меня один раз, Аллах воздаст за это десятикратно».",
                "«Kim mənə bir dəfə salavat göndərsə, Allah ona on dəfə rəhmət göndərər».",
                "“Kim bana bir defa salavat getirirse, Allah da ona on defa rahmet eder.”",
                Src.muslim408
            ),
            Virtue(
                "“Allah and His angels send blessings upon the Prophet. O you who believe, send blessings upon him and greet him with peace.”",
                "«Воистину, Аллах и Его ангелы благословляют Пророка. О те, которые уверовали! Благословляйте его и приветствуйте миром».",
                "«Həqiqətən, Allah və Onun mələkləri Peyğəmbərə salavat göndərirlər. Ey iman gətirənlər! Siz də ona salavat göndərib layiqincə salamlayın!»",
                "“Şüphesiz Allah ve melekleri Peygamberi överler. Ey inananlar! Siz de onu övün, ona salat ve selam getirin.”",
                Src.quran33_56
            ),
            Virtue(
                "“Send many blessings upon me on Friday, for your blessings are shown to me.”",
                "«Почаще благословляйте меня в пятницу, ибо ваши благословения представляются мне».",
                "«Cümə günü mənə çoxlu salavat göndərin, çünki salavatlarınız mənə təqdim olunur».",
                "“Cuma günü bana çokça salavat getirin; çünkü salavatınız bana arz olunur.”",
                Src.abuDawud1047
            ),
        ],
        "builtin.hasbunallah": [
            Virtue(
                "Ibrahim said “Hasbunallahu wa ni'mal wakil” when he was thrown into the fire, and Muhammad ﷺ said it when told: “The people have gathered against you.”",
                "„Хасбуна-Ллаху ва ни‘маль-вакиль“ сказал Ибрахим, когда его бросили в огонь, и это же сказал Мухаммад ﷺ, когда ему сказали: «Люди собрались против вас».",
                "„Həsbunallahu və nimal-vəkil“ sözlərini İbrahim oda atılanda dedi, Məhəmməd ﷺ də ona «İnsanlar sizə qarşı toplaşıblar» deyiləndə bunu söylədi.",
                "İbrahim, ateşe atıldığında “Hasbunallahu ve ni'mel vekil” dedi; Muhammed ﷺ de kendisine “İnsanlar size karşı toplandı” denildiğinde bunu söyledi.",
                Src.bukhari4563
            ),
            Virtue("“Whoever relies upon Allah, He is sufficient for him.”", "«Тому, кто уповает на Аллаха, достаточно Его».", "«Kim Allaha təvəkkül etsə, Allah ona kifayət edər».", "“Allah'a güvenen kimseye O yeter.”", Src.quran65_3),
        ],
    ]

    /// For any zikr, including your own.
    static let general: [Virtue] = [
        Virtue("“Remember Me; I will remember you.”", "«Поминайте Меня, и Я буду помнить о вас».", "«Belə olduqda siz Məni xatırlayın ki, Mən də sizi yada salım!»", "“Artık Beni anın, Ben de sizi anayım.”", Src.quran2_152),
        Virtue("“Verily, in the remembrance of Allah do hearts find rest.”", "«Воистину, сердца успокаиваются при поминании Аллаха».", "«Bilin ki, qəlblər yalnız Allahı zikr etməklə aram tapar!»", "“Dikkat edin, kalbler ancak Allah'ı anmakla huzura kavuşur.”", Src.quran13_28),
        Virtue(
            "“The one who remembers his Lord and the one who does not are like the living and the dead.”",
            "«Тот, кто поминает своего Господа, и тот, кто не поминает Его, подобны живому и мёртвому».",
            "«Rəbbini zikr edənlə zikr etməyən diri ilə ölü kimidir».",
            "“Rabbini anan ile anmayan, diri ile ölü gibidir.”",
            Src.bukhari6407
        ),
        Virtue(
            "Allah says: “I am with My servant when he remembers Me. If he remembers Me to himself, I remember him to Myself; if he remembers Me in a gathering, I remember him in a better gathering.”",
            "Аллах говорит: «Я — с Моим рабом, когда он поминает Меня. Если он помянет Меня про себя, Я помяну его про Себя, а если помянет Меня среди людей, Я помяну его среди тех, кто лучше их».",
            "Allah buyurur: «Bəndəm Məni zikr edəndə Mən onunlayam. Əgər Məni içində zikr etsə, Mən də onu Öz yanımda zikr edərəm; Məni bir camaat içində zikr etsə, Mən də onu daha xeyirli bir camaat içində zikr edərəm».",
            "Allah buyurur: “Kulum Beni andığında Ben onunla beraberim. Beni içinden anarsa, Ben de onu kendi katımda anarım; Beni bir topluluk içinde anarsa, Ben de onu daha hayırlı bir topluluk içinde anarım.”",
            Src.bukhari7405Muslim2675
        ),
        Virtue(
            "“Let your tongue stay moist with the remembrance of Allah.”",
            "«Пусть твой язык не перестаёт быть влажным от поминания Аллаха».",
            "«Dilin daim Allahın zikri ilə nəm olsun».",
            "“Dilin daima Allah'ın zikriyle ıslak olsun.”",
            Src.tirmidhi3375
        ),
        Virtue(
            "“The mufarridun have gone ahead.” They asked: who are they? He said: “The men and women who remember Allah much.”",
            "«Муфарридун опередили всех». Его спросили: «А кто такие муфарридун?» Он ответил: «Мужчины и женщины, которые часто поминают Аллаха».",
            "«Müfərridun önə keçdi». Soruşdular: «Müfərridun kimlərdir?» Buyurdu: «Allahı çox zikr edən kişilər və qadınlar».",
            "“Müferridun öne geçti.” “Müferridun kimlerdir?” diye sordular. Buyurdu ki: “Allah'ı çokça anan erkekler ve kadınlar.”",
            Src.muslim2676
        ),
        Virtue(
            "“O you who believe, remember Allah with much remembrance, and glorify Him morning and evening.”",
            "«О те, которые уверовали! Поминайте Аллаха многократно и прославляйте Его утром и перед закатом».",
            "«Ey iman gətirənlər! Allahı çox zikr edin! Onu səhər-axşam təqdis edib şəninə təriflər deyin!»",
            "“Ey inananlar! Allah'ı çok anın. O'nu sabah akşam tesbih edin.”",
            Src.quran33_41
        ),
    ]

    /// All virtues that fit `zikrID`, its own first.
    static func forZikr(_ zikrID: String) -> [Virtue] { (byZikr[zikrID] ?? []) + general }

    /// A virtue for `zikrID`: its own about two times in three, otherwise a general one. Not the one with `lastKey` again.
    static func pick(zikrID: String, lastKey: String?) -> Virtue {
        let own = (byZikr[zikrID] ?? []).filter { key($0) != lastKey }
        let other = general.filter { key($0) != lastKey }
        if !own.isEmpty && (other.isEmpty || Int.random(in: 0..<3) < 2) { return own.randomElement()! }
        return other.randomElement() ?? general[0]
    }

    /// A short stable key, to avoid showing the same virtue twice in a row.
    static func key(_ v: Virtue) -> String { v.source.english + "|" + String(v.english.prefix(24)) }

    /// The virtue for a reminder: a special-day zikr has its own; others rotate.
    static func forReminder(_ zikr: Zikr, lastKey: String?) -> Virtue {
        IslamicCalendarDays.virtueOf(zikr.id) ?? pick(zikrID: zikr.id, lastKey: lastKey)
    }

    /// The virtue with this key (the one on the current reminder), or nil.
    static func byKey(_ key: String?) -> Virtue? {
        guard let k = key else { return nil }
        return (byZikr.values.flatMap { $0 } + general + IslamicCalendarDays.specialVirtues).first { Virtues.key($0) == k }
    }
}

/// Daily sunnah counts, each with a clear number in an authentic hadith. Same ids as the adhkar, so they add up.
enum Wird {
    static let list: [Dhikr] = [
        Dhikr(
            "wird-subhanallah", "سُبْحَانَ اللَّهِ", "SubhanAllah",
            "Glory be to Allah", "Пречист Аллах", "Allah hər cür nöqsandan pakdır", "Allah her türlü eksiklikten münezzehtir", repeat: 100,
            virtue: Virtue(
                "“Is any of you unable to earn a thousand good deeds every day? He glorifies Allah a hundred times, and a thousand good deeds are written for him or a thousand sins are wiped away.”",
                "«Разве не способен кто-нибудь из вас приобретать каждый день по тысяче благих дел? Пусть он сто раз скажет „Субхана-Ллах“, и ему запишется тысяча благих дел или с него будет снята тысяча грехов».",
                "«Məgər sizdən biriniz hər gün min savab qazanmaqdan acizdirmi? Allahı yüz dəfə təsbih etsin, ona min savab yazılar və ya min günahı silinər».",
                "“Sizden biriniz her gün bin sevap kazanmaktan aciz midir? Allah'ı yüz defa tesbih etsin; ona bin sevap yazılır ya da bin günahı silinir.”",
                Src.muslim2698
            )
        ),
        Dhikr(
            "subhanallahi-wa-bihamdihi", "سُبْحَانَ اللَّهِ وَبِحَمْدِهِ", "SubhanAllahi wa bihamdihi",
            "Glory be to Allah and praise be to Him", "Пречист Аллах и хвала Ему", "Allah hər cür nöqsandan pakdır, həmd Ona məxsusdur", "Allah her türlü eksiklikten münezzehtir, hamd O'na mahsustur", repeat: 100,
            virtue: Virtue(
                "“Whoever says it a hundred times a day, his sins are wiped away, even if they were like the foam of the sea.”",
                "«Тому, кто скажет это сто раз в день, простятся его грехи, даже если их было столько, сколько пены в море».",
                "«Kim bunu gündə yüz dəfə desə, günahları dəniz köpüyü qədər olsa belə, silinər».",
                "“Kim bunu günde yüz defa söylerse, günahları deniz köpüğü kadar olsa bile silinir.”",
                Src.bukhari6405Muslim2691
            )
        ),
        Dhikr(
            "la-ilaha-wahdahu",
            "لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ",
            "La ilaha illallahu wahdahu la sharika lah, lahul-mulku wa lahul-hamd, wa huwa 'ala kulli shay'in qadir",
            "There is no god but Allah alone, with no partner. His is the dominion and His is the praise, and He has power over all things.",
            "Нет божества, кроме одного лишь Аллаха, у Которого нет сотоварища. Ему принадлежит владычество, Ему хвала, и Он всё может.",
            "Allahdan başqa ilah yoxdur; O təkdir, şəriki yoxdur. Mülk Onundur, həmd Ona məxsusdur və O, hər şeyə qadirdir.",
            "Allah'tan başka ilah yoktur; O tektir, ortağı yoktur. Mülk O'nundur, hamd O'na mahsustur ve O her şeye kadirdir.",
            repeat: 100,
            virtue: Virtue(
                "“Whoever says it a hundred times a day: it equals freeing ten slaves, a hundred good deeds are written for him, a hundred sins are wiped away, and it protects him from Shaytan that day until evening.”",
                "«Кто скажет это сто раз в день, получит награду, равную освобождению десяти рабов; ему запишется сто благих дел, с него снимется сто грехов, и это будет защитой от шайтана в тот день до вечера».",
                "«Kim bunu gündə yüz dəfə desə, on qul azad etmiş kimi savab alar, ona yüz savab yazılar, yüz günahı silinər və o gün axşama qədər şeytandan qorunar».",
                "“Kim bunu günde yüz defa söylerse, on köle azat etmiş gibi sevap alır, ona yüz sevap yazılır, yüz günahı silinir ve o gün akşama kadar şeytandan korunur.”",
                Src.bukhari6403Muslim2691
            )
        ),
        Dhikr(
            "astaghfirullah-wa-atubu", "أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ", "Astaghfirullaha wa atubu ilayh",
            "I seek Allah's forgiveness and turn to Him in repentance.", "Прошу прощения у Аллаха и приношу Ему покаяние.", "Allahdan bağışlanma diləyir, Ona tövbə edirəm.", "Allah'tan bağışlanma diler, O'na tövbe ederim.", repeat: 100,
            virtue: Virtue(
                "“O people, turn to Allah in repentance, for I turn to Him a hundred times a day.”",
                "«О люди, приносите покаяние Аллаху, ибо, поистине, я приношу Ему покаяние сто раз в день».",
                "«Ey insanlar! Allaha tövbə edin, çünki mən Ona gündə yüz dəfə tövbə edirəm».",
                "“Ey insanlar! Allah'a tövbe edin; ben O'na günde yüz defa tövbe ediyorum.”",
                Src.muslim2702
            )
        ),
    ]
}

/// What to say at moments the phone can notice: leaving and coming home, getting into the car, going to bed.
enum Moments {
    static let leavingHome = Dhikr(
        "moment-leaving", "بِسْمِ اللَّهِ، تَوَكَّلْتُ عَلَى اللَّهِ، وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ",
        "Bismillah, tawakkaltu 'alallah, wa la hawla wa la quwwata illa billah",
        "In the name of Allah, I put my trust in Allah, and there is no power nor strength except with Allah.",
        "С именем Аллаха, уповаю на Аллаха, и нет силы и мощи ни у кого, кроме Аллаха.",
        "Allahın adı ilə. Allaha təvəkkül etdim. Güc və qüvvət yalnız Allahın köməyi ilədir.",
        "Allah'ın adıyla. Allah'a tevekkül ettim. Güç ve kuvvet ancak Allah'ın yardımıyladır.",
        repeat: 1,
        virtue: Virtue(
            "Whoever says this when leaving home, it is said to him: “You are guided, you are sufficed and you are protected,” and Shaytan turns away from him.",
            "Тому, кто скажет это, выходя из дома, говорится: «Ты наставлен на прямой путь, избавлен от забот и защищён», и шайтан отходит от него.",
            "Kim evdən çıxanda bunu desə, ona: «Doğru yola yönəldildin, ehtiyacın ödəndi və qorundun» deyilər və şeytan ondan uzaqlaşar.",
            "Kim evinden çıkarken bunu söylerse, ona: “Doğru yola iletildin, ihtiyacın karşılandı ve korundun” denir ve şeytan ondan uzaklaşır.",
            Source("Abu Dawud 5095, at-Tirmidhi 3426; sahih (al-Albani)", "Абу Дауд, 5095; ат-Тирмизи, 3426; достоверный (аль-Албани)", "Əbu Davud, 5095; Tirmizi, 3426; səhih (Albani)", "Ebu Davud, 5095; Tirmizi, 3426; sahih (Elbani)")
        )
    )

    static let comingHome = Dhikr(
        "moment-arriving", "بِسْمِ اللَّهِ\nالسَّلَامُ عَلَيْكُمْ",
        "Bismillah. As-salamu 'alaykum",
        "In the name of Allah. Peace be upon you — say it to those at home.",
        "С именем Аллаха. Мир вам — приветствуй домашних.",
        "Allahın adı ilə. Salam olsun sizə — evdəkiləri salamla.",
        "Allah'ın adıyla. Selam üzerinize olsun — ev halkına selam ver.",
        repeat: 1,
        virtue: Virtue(
            "“When a man enters his house and remembers Allah as he enters and when he eats, Shaytan says: there is no place for you to stay and no dinner.” And greet one another when you enter houses (an-Nur 24:61).",
            "«Когда человек входит в свой дом и поминает Аллаха при входе и во время еды, шайтан говорит: „Нет вам ни ночлега, ни ужина“». И приветствуйте друг друга, входя в дома (ан-Нур 24:61).",
            "«Kişi evinə girəndə və yemək yeyəndə Allahı zikr etsə, şeytan deyər: „Sizə burada nə gecələməyə yer var, nə də şam yeməyi“». Evlərə girəndə də bir-birinizi salamlayın (Nur 24:61).",
            "“Kişi evine girerken ve yemek yerken Allah'ı anarsa, şeytan der ki: ‘Size burada ne kalacak yer var ne de akşam yemeği.’” Evlere girdiğinizde de birbirinize selam verin (Nur 24:61).",
            Source("Muslim 2018; An-Nur 24:61", "Муслим, 2018; Ан-Нур 24:61", "Müslim, 2018; Nur 24:61", "Müslim, 2018; Nur 24:61")
        )
    )

    static let riding = Dhikr(
        "moment-riding",
        "بِسْمِ اللَّهِ، الْحَمْدُ لِلَّهِ، سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَٰذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ، وَإِنَّا إِلَىٰ رَبِّنَا لَمُنْقَلِبُونَ، الْحَمْدُ لِلَّهِ، الْحَمْدُ لِلَّهِ، الْحَمْدُ لِلَّهِ، اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، سُبْحَانَكَ اللَّهُمَّ إِنِّي ظَلَمْتُ نَفْسِي فَاغْفِرْ لِي، فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ",
        "Bismillah. Alhamdulillah. Subhanal-ladhi sakhkhara lana hadha wa ma kunna lahu muqrinin, wa inna ila rabbina lamunqalibun. Alhamdulillah, alhamdulillah, alhamdulillah. Allahu akbar, Allahu akbar, Allahu akbar. Subhanakallahumma inni dhalamtu nafsi faghfir li, fa-innahu la yaghfirudh-dhunuba illa ant.",
        "In the name of Allah. Praise be to Allah. Glory be to Him who has subjected this to us, and we could never have done it by ourselves, and to our Lord we will surely return. Praise be to Allah (3 times). Allah is the Greatest (3 times). Glory be to You, O Allah; I have wronged myself, so forgive me, for none forgives sins but You.",
        "С именем Аллаха. Хвала Аллаху. Пречист Тот, Кто подчинил нам это, ведь сами мы не смогли бы этого сделать, и, поистине, мы вернёмся к нашему Господу. Хвала Аллаху (3 раза). Аллах велик (3 раза). Пречист Ты, о Аллах! Поистине, я поступил несправедливо по отношению к самому себе, прости же меня, ибо никто не прощает грехов, кроме Тебя.",
        "Allahın adı ilə. Həmd Allaha məxsusdur. Bunu bizə ram edən Allah pakdır, yoxsa bizim buna gücümüz çatmazdı. Həqiqətən, biz Rəbbimizə qayıdacağıq. Həmd Allaha məxsusdur (3 dəfə). Allah ən böyükdür (3 dəfə). Allahım, Sən paksan! Mən özümə zülm etdim, məni bağışla, çünki günahları Səndən başqa bağışlayan yoxdur.",
        "Allah'ın adıyla. Hamd Allah'a mahsustur. Bunu bizim hizmetimize veren Allah ne yücedir; yoksa bizim buna gücümüz yetmezdi. Şüphesiz biz Rabbimize döneceğiz. Hamd Allah'a mahsustur (3 kez). Allah en büyüktür (3 kez). Allah'ım, Sen münezzehsin! Ben kendime zulmettim, beni bağışla; çünkü günahları Senden başka bağışlayan yoktur.",
        repeat: 1,
        virtue: Virtue(
            "Said by Ali when he mounted his riding animal; then he laughed and said the Prophet ﷺ had done the same, and said: “Your Lord marvels at His servant when he says ‘forgive me my sins’, knowing that none forgives sins but Him.” The verse is az-Zukhruf 43:13–14.",
            "Это сказал Али, садясь верхом, а потом засмеялся и сказал, что так делал Пророк ﷺ, который сказал: «Поистине, твой Господь удивляется Своему рабу, когда тот говорит: „Прости мне мои грехи“, — зная, что никто, кроме Него, не прощает грехов». Аят — аз-Зухруф 43:13–14.",
            "Bunu Əli minik heyvanına minəndə dedi, sonra güldü və Peyğəmbərin ﷺ də belə etdiyini və belə buyurduğunu söylədi: «Bəndə „Günahlarımı bağışla“ deyəndə, günahları Ondan başqa heç kəsin bağışlamadığını bildiyi üçün Rəbbin ona təəccüblənir». Ayə: Zuxruf 43:13–14.",
            "Ali bineğine binerken bunu söyledi; sonra güldü ve Peygamber'in ﷺ de böyle yapıp şöyle buyurduğunu anlattı: “Rabbin, kulu ‘Günahlarımı bağışla’ dediğinde, günahları O'ndan başkasının bağışlamadığını bildiği için ona hayret eder.” Ayet: Zuhruf 43:13–14.",
            Source("Abu Dawud 2602, at-Tirmidhi 3446; sahih (al-Albani)", "Абу Дауд, 2602; ат-Тирмизи, 3446; достоверный (аль-Албани)", "Əbu Davud, 2602; Tirmizi, 3446; səhih (Albani)", "Ebu Davud, 2602; Tirmizi, 3446; sahih (Elbani)")
        )
    )
}

/// Before sleep, from the sunnah. Opened from the bedtime reminder or the main screen.
enum SleepAdhkar {
    private static let tasbihFatima = Virtue(
        "The Prophet ﷺ taught Ali and Fatimah: when you go to bed, say SubhanAllah 33 times, Alhamdulillah 33 times and Allahu akbar 34 times — “that is better for you than a servant.”",
        "Пророк ﷺ научил Али и Фатиму: когда ляжете в постель, скажите „Субхана-Ллах“ 33 раза, „аль-хамду ли-Ллях“ 33 раза и „Аллаху акбар“ 34 раза — «это лучше для вас, чем слуга».",
        "Peyğəmbər ﷺ Əli ilə Fatiməyə öyrətdi: yatağa girəndə 33 dəfə „Sübhanallah“, 33 dəfə „Əlhəmdulillah“ və 34 dəfə „Allahu əkbər“ deyin — «bu sizin üçün xidmətçidən daha xeyirlidir».",
        "Peygamber ﷺ Ali ile Fatıma'ya şunu öğretti: yatağınıza girdiğinizde 33 kez Sübhanallah, 33 kez Elhamdülillah ve 34 kez Allahu ekber deyin — “bu sizin için bir hizmetçiden daha hayırlıdır.”",
        Source("al-Bukhari 6318, Muslim 2727", "аль-Бухари, 6318; Муслим, 2727", "Buxari, 6318; Müslim, 2727", "Buhari, 6318; Müslim, 2727")
    )

    static let list: [Dhikr] = {
        let kursi = Adhkar.byID("ayat-al-kursi")!
        return [
            kursi.copy(
                virtue: Virtue(
                    "“When you go to bed, recite Ayat al-Kursi: a guardian from Allah will stay with you, and no devil will come near you until morning.”",
                    "«Когда ляжешь в постель, прочитай „Аят аль-Курси“: Аллах приставит к тебе хранителя, и шайтан не приблизится к тебе до утра».",
                    "«Yatağa girəndə Ayətəl-Kürsini oxu: Allah tərəfindən bir qoruyucu səninlə olar və səhərə qədər şeytan sənə yaxınlaşmaz».",
                    "“Yatağına girdiğinde Ayetel Kürsi'yi oku; Allah tarafından bir koruyucu seninle olur ve sabaha kadar şeytan sana yaklaşmaz.”",
                    Source("al-Bukhari 5010", "аль-Бухари, 5010", "Buxari, 5010", "Buhari, 5010")
                )
            ),
            Dhikr(
                "baqarah-285-286",
                "آمَنَ الرَّسُولُ بِمَا أُنْزِلَ إِلَيْهِ مِنْ رَبِّهِ وَالْمُؤْمِنُونَ ۚ كُلٌّ آمَنَ بِاللَّهِ وَمَلَائِكَتِهِ وَكُتُبِهِ وَرُسُلِهِ لَا نُفَرِّقُ بَيْنَ أَحَدٍ مِنْ رُسُلِهِ ۚ وَقَالُوا سَمِعْنَا وَأَطَعْنَا ۖ غُفْرَانَكَ رَبَّنَا وَإِلَيْكَ الْمَصِيرُ ۝ لَا يُكَلِّفُ اللَّهُ نَفْسًا إِلَّا وُسْعَهَا ۚ لَهَا مَا كَسَبَتْ وَعَلَيْهَا مَا اكْتَسَبَتْ ۗ رَبَّنَا لَا تُؤَاخِذْنَا إِنْ نَسِينَا أَوْ أَخْطَأْنَا ۚ رَبَّنَا وَلَا تَحْمِلْ عَلَيْنَا إِصْرًا كَمَا حَمَلْتَهُ عَلَى الَّذِينَ مِنْ قَبْلِنَا ۚ رَبَّنَا وَلَا تُحَمِّلْنَا مَا لَا طَاقَةَ لَنَا بِهِ ۖ وَاعْفُ عَنَّا وَاغْفِرْ لَنَا وَارْحَمْنَا ۚ أَنْتَ مَوْلَانَا فَانْصُرْنَا عَلَى الْقَوْمِ الْكَافِرِينَ",
                "Amanar-rasulu bima unzila ilayhi mir-rabbihi wal-mu'minun. Kullun amana billahi wa mala'ikatihi wa kutubihi wa rusulih, la nufarriqu bayna ahadim-mir-rusulih. Wa qalu sami'na wa ata'na, ghufranaka rabbana wa ilaykal-masir. La yukallifullahu nafsan illa wus'aha, laha ma kasabat wa 'alayha maktasabat. Rabbana la tu'akhidhna in nasina aw akhta'na. Rabbana wa la tahmil 'alayna isran kama hamaltahu 'alal-ladhina min qablina. Rabbana wa la tuhammilna ma la taqata lana bih. Wa'fu 'anna, waghfir lana, warhamna. Anta mawlana fansurna 'alal-qawmil-kafirin.",
                "The Messenger has believed in what was revealed to him from his Lord, and so have the believers. All of them have believed in Allah, His angels, His books and His messengers: “We make no distinction between any of His messengers.” And they say: “We hear and we obey. Your forgiveness, our Lord, and to You is the final return.” Allah does not burden a soul beyond what it can bear. It gets the good it has earned, and bears the evil it has earned. “Our Lord, do not take us to task if we forget or make a mistake. Our Lord, do not place on us a burden like the one You placed on those before us. Our Lord, do not burden us with what we cannot bear. Pardon us, forgive us and have mercy on us. You are our Protector, so help us against the disbelieving people.” (Al-Baqarah 2:285–286)",
                "Посланник и верующие уверовали в то, что ниспослано ему от Господа. Все они уверовали в Аллаха, Его ангелов, Его Писания и Его посланников. Они говорят: «Мы не делаем различий между Его посланниками». Они говорят: «Слушаем и повинуемся! Прощения Твоего просим, Господь наш, и к Тебе предстоит прибытие». Аллах не возлагает на человека сверх его возможностей. Ему достанется то, что он приобрёл, и против него будет то, что он приобрёл. «Господь наш! Не наказывай нас, если мы забыли или ошиблись. Господь наш! Не возлагай на нас бремя, которое Ты возложил на наших предшественников. Господь наш! Не обременяй нас тем, что нам не по силам. Будь снисходителен к нам! Прости нас и помилуй! Ты — наш Покровитель. Помоги же нам одержать верх над неверующими людьми». (Аль-Бакара 2:285–286)",
                "Peyğəmbər Rəbbi tərəfindən ona nazil edilənə inanmış və möminlər də iman gətirmişlər. Onların hamısı Allaha, Onun mələklərinə, kitablarına və peyğəmbərlərinə iman gətirərək dedilər: «Biz Onun peyğəmbərləri arasında fərq qoymuruq. Eşitdik və itaət etdik. Ey Rəbbimiz, bizi bağışla, Sənin hüzuruna qayıdacağıq!» Allah hər kəsi yalnız qüvvəsi yetdiyi qədər yükləyər. Hər kəsin qazandığı yaxşı əməl də, pis əməl də özünə aiddir. «Ey Rəbbimiz, unutduqda və ya yanıldıqda bizi cəzalandırma! Ey Rəbbimiz, bizdən əvvəlkiləri yüklədiyin kimi, bizi ağır yükləmə! Ey Rəbbimiz, gücümüz çatmayan şeyi bizə yükləyib daşıtdırma! Bizi əfv edib bağışla, bizə rəhm et! Sən bizim ixtiyar sahibimizsən. Kafirlərə qələbə çalmaqda bizə kömək et!» (Bəqərə 2:285–286)",
                "Peygamber ve inananlar, ona Rabb'inden indirilene inandı. Hepsi Allah'a, meleklerine, kitaplarına, peygamberlerine inandı. “Peygamberleri arasından hiçbirini ayırdetmeyiz, işittik, itaat ettik, Rabbimiz! Affını dileriz, dönüş Sanadır” dediler. Allah kişiye ancak gücünün yeteceği kadar yükler; kazandığı iyilik lehine, ettiği kötülük de aleyhinedir. “Rabbimiz! Eğer unutacak veya yanılacak olursak bizi sorumlu tutma. Rabbimiz! Bizden öncekilere yüklediğin gibi, bize de ağır yük yükleme. Rabbimiz! Bize gücümüzün yetmeyeceği şeyi taşıtma, bizi affet, bizi bağışla, bize acı. Sen Mevlamızsın, kafirlere karşı bize yardım et.” (Bakara 2:285–286)",
                repeat: 1,
                virtue: Virtue(
                    "“Whoever recites the last two verses of Surat al-Baqarah at night, they will suffice him.”",
                    "«Тому, кто прочтёт ночью два последних аята суры „аль-Бакара“, их будет достаточно».",
                    "«Kim gecə Bəqərə surəsinin son iki ayəsini oxusa, bu ona kifayət edər».",
                    "“Kim geceleyin Bakara suresinin son iki ayetini okursa, bu ona yeter.”",
                    Source("al-Bukhari 5009, Muslim 807", "аль-Бухари, 5009; Муслим, 807", "Buxari, 5009; Müslim, 807", "Buhari, 5009; Müslim, 807")
                )
            ),
            Dhikr(
                "three-quls",
                ["al-ikhlas", "al-falaq", "an-nas"].map { Adhkar.byID($0)!.arabic }.joined(separator: "\n\n"),
                "Qul huwallahu ahad… · Qul a'udhu bi-rabbil-falaq… · Qul a'udhu bi-rabbin-nas…",
                "Cup your hands, blow into them lightly and recite Al-Ikhlas, Al-Falaq and An-Nas. Then wipe your hands over as much of your body as you can, starting with your head and face. Do this three times.",
                "Сложи ладони, слегка подуй в них и прочитай суры «Аль-Ихлас», «Аль-Фаляк» и «Ан-Нас». Затем оботри ладонями тело, сколько сможешь, начиная с головы и лица. Сделай так три раза.",
                "Ovuclarını birləşdir, onlara yüngülcə üfür və İxlas, Fələq və Nas surələrini oxu. Sonra başından və üzündən başlayaraq əllərini bədənində çata bildiyin yerlərə çək. Bunu üç dəfə et.",
                "Avuçlarını birleştir, içine hafifçe üfle ve İhlas, Felak ve Nas surelerini oku. Sonra başından ve yüzünden başlayarak ellerini vücudunun yetişebildiğin yerlerine sür. Bunu üç kez yap.",
                repeat: 3,
                virtue: Virtue(
                    "What the Prophet ﷺ did every night when he went to bed.",
                    "Так Пророк ﷺ делал каждую ночь, ложась в постель.",
                    "Peyğəmbər ﷺ hər gecə yatağa girəndə belə edərdi.",
                    "Peygamber ﷺ her gece yatağına girdiğinde böyle yapardı.",
                    Source("al-Bukhari 5017", "аль-Бухари, 5017", "Buxari, 5017", "Buhari, 5017")
                )
            ),
            Dhikr("sleep-subhanallah", "سُبْحَانَ اللَّهِ", "SubhanAllah", "Glory be to Allah", "Пречист Аллах", "Allah hər cür nöqsandan pakdır", "Allah her türlü eksiklikten münezzehtir", repeat: 33, virtue: tasbihFatima),
            Dhikr("sleep-alhamdulillah", "الْحَمْدُ لِلَّهِ", "Alhamdulillah", "All praise is due to Allah", "Хвала Аллаху", "Həmd Allaha məxsusdur", "Hamd Allah'a mahsustur", repeat: 33, virtue: tasbihFatima),
            Dhikr("sleep-allahu-akbar", "اللَّهُ أَكْبَرُ", "Allahu akbar", "Allah is the Greatest", "Аллах велик", "Allah ən böyükdür", "Allah en büyüktür", repeat: 34, virtue: tasbihFatima),
            Dhikr(
                "bismika-amutu", "بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا", "Bismika Allahumma amutu wa ahya",
                "In Your name, O Allah, I die and I live.", "С Твоим именем, о Аллах, я умираю и оживаю.", "Allahım, Sənin adınla ölür və dirilirəm.", "Allah'ım, Senin adınla ölür ve dirilirim.",
                repeat: 1,
                virtue: Virtue(
                    "What the Prophet ﷺ said when he lay down to sleep.",
                    "Так говорил Пророк ﷺ, когда ложился спать.",
                    "Peyğəmbər ﷺ yatmaq üçün uzananda belə deyərdi.",
                    "Peygamber ﷺ uyumak için uzandığında böyle derdi.",
                    Source("al-Bukhari 6312, 6324", "аль-Бухари, 6312, 6324", "Buxari, 6312, 6324", "Buhari, 6312, 6324")
                )
            ),
        ]
    }()
}

/// A date in the Hijri (Umm al-Qura) calendar. `month` is 1 (Muharram) … 12 (Dhul Hijjah).
struct HijriDate: Equatable, Hashable {
    let year: Int
    let month: Int
    let day: Int
}

enum Hijri {
    private static let en = [
        "Muharram", "Safar", "Rabi' al-Awwal", "Rabi' al-Akhir", "Jumada al-Ula", "Jumada al-Akhirah",
        "Rajab", "Sha'ban", "Ramadan", "Shawwal", "Dhul Qa'dah", "Dhul Hijjah",
    ]
    private static let ru = [
        "Мухаррам", "Сафар", "Раби аль-авваль", "Раби ас-сани", "Джумада аль-уля", "Джумада аль-ахира",
        "Раджаб", "Шаабан", "Рамадан", "Шавваль", "Зуль-када", "Зуль-хиджа",
    ]
    private static let az = [
        "Məhərrəm", "Səfər", "Rəbiüləvvəl", "Rəbiülaxır", "Cəmadiyələvvəl", "Cəmadiyəlaxır",
        "Rəcəb", "Şaban", "Ramazan", "Şəvval", "Zilqədə", "Zilhiccə",
    ]
    private static let tr = [
        "Muharrem", "Safer", "Rebiülevvel", "Rebiülahir", "Cemaziyelevvel", "Cemaziyelahir",
        "Recep", "Şaban", "Ramazan", "Şevval", "Zilkade", "Zilhicce",
    ]

    /// The Hijri date of `date`'s day. `offsetDays` (−2…+2, Settings) moves it to match local moon sighting,
    /// since the Umm al-Qura calculation can differ by a day.
    ///
    /// Foundation's `.islamicUmmAlQura` and Android's ICU `ISLAMIC_UMALQURA` are the same ICU tables,
    /// so the apps show the same date. The day is the one in `calendar`'s time zone.
    static func of(_ date: Date, offsetDays: Int, calendar: Calendar = .current) -> HijriDate {
        let shifted = calendar.date(byAdding: .day, value: offsetDays, to: date) ?? date
        var islamic = Calendar(identifier: .islamicUmmAlQura)
        islamic.timeZone = calendar.timeZone
        let c = islamic.dateComponents([.year, .month, .day], from: shifted)
        return HijriDate(year: c.year ?? 0, month: c.month ?? 1, day: c.day ?? 1)
    }

    /// Today's Hijri date, with the adjustment from Settings (`offsetDays`).
    static func today(offsetDays: Int, now: Date = Date(), calendar: Calendar = .current) -> HijriDate {
        of(now, offsetDays: offsetDays, calendar: calendar)
    }

    static func monthName(_ month: Int, _ language: TranslationLanguage) -> String {
        language.pick(en, ru, az, tr)[min(max(month - 1, 0), 11)]
    }

    static func format(_ date: HijriDate, _ language: TranslationLanguage) -> String {
        "\(date.day) \(monthName(date.month, language)) \(date.year) " + language.pick("AH", "г. х.", "h.", "H.")
    }
}

/// A special day or period in the Islamic year (or week).
struct SacredDay: Identifiable, Sendable {
    let id: String
    let english: String
    let russian: String
    let azerbaijani: String
    let turkish: String
    /// What the sunnah is, with its virtue.
    let noteEnglish: String
    let noteRussian: String
    let noteAzerbaijani: String
    let noteTurkish: String
    let source: Source
    /// A recommended fast: reminded the evening before (Settings → Islamic calendar).
    let fast: Bool
    /// Days on which fasting is not allowed.
    let noFasting: Bool
    /// Only for the "Mondays and Thursdays" setting.
    let weekly: Bool
    /// For a run of days (white days, six of Shawwal): remind only before the first one.
    let firstDayOnly: Bool
    /// Its name in Arabic, the heading of its share picture.
    let arabic: String
    /// Whether a day is this one. `weekday` is Monday = 0 … Sunday = 6, like QuietPeriod.
    let matches: @Sendable (HijriDate, _ weekday: Int) -> Bool

    init(_ id: String, _ english: String, _ russian: String, _ azerbaijani: String, _ turkish: String,
         _ noteEnglish: String, _ noteRussian: String, _ noteAzerbaijani: String, _ noteTurkish: String,
         _ source: Source, fast: Bool = false, noFasting: Bool = false, weekly: Bool = false,
         firstDayOnly: Bool = false, arabic: String = "",
         matches: @escaping @Sendable (HijriDate, _ weekday: Int) -> Bool) {
        self.id = id
        self.english = english
        self.russian = russian
        self.azerbaijani = azerbaijani
        self.turkish = turkish
        self.noteEnglish = noteEnglish
        self.noteRussian = noteRussian
        self.noteAzerbaijani = noteAzerbaijani
        self.noteTurkish = noteTurkish
        self.source = source
        self.fast = fast
        self.noFasting = noFasting
        self.weekly = weekly
        self.firstDayOnly = firstDayOnly
        self.arabic = arabic
        self.matches = matches
    }

    func name(_ language: TranslationLanguage) -> String { language.pick(english, russian, azerbaijani, turkish) }
    func note(_ language: TranslationLanguage) -> String { language.pick(noteEnglish, noteRussian, noteAzerbaijani, noteTurkish) }
}

enum IslamicCalendarDays {
    /// Shown on reminders during these days (about half the time).
    static let takbir = Zikr(
        "special.takbir",
        "اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، لَا إِلَٰهَ إِلَّا اللَّهُ، وَاللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، وَلِلَّهِ الْحَمْدُ",
        "Allahu akbar, Allahu akbar, la ilaha illallah, wallahu akbar, Allahu akbar, wa lillahil-hamd",
        "Allah is the Greatest, Allah is the Greatest, there is no god but Allah; Allah is the Greatest, Allah is the Greatest, and all praise is for Allah.",
        "Аллах велик, Аллах велик, нет божества, кроме Аллаха; Аллах велик, Аллах велик, и хвала Аллаху.",
        "Allah ən böyükdür, Allah ən böyükdür, Allahdan başqa ilah yoxdur; Allah ən böyükdür, Allah ən böyükdür və həmd Allaha məxsusdur.",
        "Allah en büyüktür, Allah en büyüktür, Allah'tan başka ilah yoktur; Allah en büyüktür, Allah en büyüktür ve hamd Allah'a mahsustur."
    )
    static let takbirVirtue = Virtue(
        "The takbir of Ibn Mas'ud. In the ten days of Dhul Hijjah, Ibn Umar and Abu Hurayrah would go out to the market saying takbir, and the people said takbir with them.",
        "Такбир Ибн Мас‘уда. В десять дней зуль-хиджа Ибн Умар и Абу Хурайра выходили на рынок, произнося такбир, и люди произносили такбир вслед за ними.",
        "İbn Məsudun təkbiri. Zilhiccənin ilk on günündə İbn Ömər və Əbu Hureyrə təkbir deyərək bazara çıxar, camaat da onlarla birlikdə təkbir deyərdi.",
        "İbn Mes'ud'un tekbiri. Zilhicce'nin ilk on gününde İbn Ömer ve Ebu Hureyre tekbir getirerek çarşıya çıkar, insanlar da onlarla birlikte tekbir getirirdi.",
        Source(
            "Ibn Abi Shaybah, chain sahih (al-Albani, Irwa' al-Ghalil 3/125); al-Bukhari, Book of the Two Eids, before 969",
            "Ибн Аби Шейба, иснад достоверный (аль-Албани, «Ирва аль-галиль», 3/125); аль-Бухари, «Книга двух праздников», перед 969",
            "İbn Əbi Şeybə, sənədi səhih (Albani, «İrvaul-Ğəlil», 3/125); Buxari, «İki bayram kitabı», 969-dan əvvəl",
            "İbn Ebi Şeybe, senedi sahih (Elbani, İrvâü'l-Ğalîl, 3/125); Buhari, İki Bayram Kitabı, 969'dan önce"
        )
    )
    static let arafahDua = Zikr(
        "special.arafah",
        "لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ",
        "La ilaha illallahu wahdahu la sharika lah, lahul-mulku wa lahul-hamd, wa huwa 'ala kulli shay'in qadir",
        "There is no god but Allah alone, with no partner. His is the dominion and His is the praise, and He has power over all things.",
        "Нет божества, кроме одного лишь Аллаха, у Которого нет сотоварища. Ему принадлежит владычество, Ему хвала, и Он всё может.",
        "Allahdan başqa ilah yoxdur; O təkdir, şəriki yoxdur. Mülk Onundur, həmd Ona məxsusdur və O, hər şeyə qadirdir.",
        "Allah'tan başka ilah yoktur; O tektir, ortağı yoktur. Mülk O'nundur, hamd O'na mahsustur ve O her şeye kadirdir."
    )
    static let arafahVirtue = Virtue(
        "“The best supplication is the supplication of the day of Arafah, and the best thing that I and the prophets before me have said is: La ilaha illallahu wahdahu la sharika lah…”",
        "«Лучшая мольба — мольба в день Арафа, и лучшее из того, что говорил я и пророки до меня: „Ля иляха илля-Ллаху вахдаху ля шарика лях…“».",
        "«Duaların ən xeyirlisi Ərəfə günü edilən duadır. Mənim və məndən əvvəlki peyğəmbərlərin dediyi sözlərin ən xeyirlisi isə budur: „La ilahə illallahu vəhdəhu la şərikə ləh…“».",
        "“Duaların en hayırlısı Arefe günü yapılan duadır. Benim ve benden önceki peygamberlerin söylediği sözlerin en hayırlısı da şudur: La ilahe illallahu vahdehu la şerike leh…”",
        Source("at-Tirmidhi 3585; hasan (al-Albani)", "ат-Тирмизи, 3585; хасан (аль-Албани)", "Tirmizi, 3585; həsən (Albani)", "Tirmizi, 3585; hasen (Elbani)")
    )
    static let afwDua = Zikr(
        "special.afw",
        "اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي",
        "Allahumma innaka 'afuwwun tuhibbul-'afwa fa'fu 'anni",
        "O Allah, You are Pardoning and You love to pardon, so pardon me.",
        "О Аллах, поистине, Ты — Прощающий, любишь прощать, так прости же меня.",
        "Allahım! Sən əfv edənsən, əfv etməyi sevirsən, məni də əfv et.",
        "Allah'ım! Sen affedicisin, affetmeyi seversin; beni de affet."
    )
    static let afwVirtue = Virtue(
        "Aishah asked what to say if she knew which night is Laylat al-Qadr, and the Prophet ﷺ taught her this.",
        "Аиша спросила, что говорить, если она узнает, какая ночь — Ночь предопределения, и Пророк ﷺ научил её этим словам.",
        "Aişə Qədr gecəsinin hansı gecə olduğunu bilsə, nə deməli olduğunu soruşdu və Peyğəmbər ﷺ ona bu sözləri öyrətdi.",
        "Aişe, Kadir Gecesi'nin hangi gece olduğunu bilirse ne söylemesi gerektiğini sordu; Peygamber ﷺ de ona bunu öğretti.",
        Source("at-Tirmidhi 3513, Ibn Majah 3850; sahih (al-Albani)", "ат-Тирмизи, 3513; Ибн Маджа, 3850; достоверный (аль-Албани)", "Tirmizi, 3513; İbn Macə, 3850; səhih (Albani)", "Tirmizi, 3513; İbn Mace, 3850; sahih (Elbani)")
    )

    private static let monday = 0
    private static let thursday = 3
    private static let friday = 4

    /// In order of importance: the first one that matches a day is its main one.
    static let all: [SacredDay] = [
        SacredDay(
            "arafah", "Day of Arafah", "День Арафа", "Ərəfə günü", "Arefe günü",
            "Fasting it expiates the sins of the past year and the coming year (for those not on Hajj). The best dua is on this day.",
            "Пост в этот день искупает грехи прошлого и будущего года (для тех, кто не в хадже). Лучшая мольба — в этот день.",
            "Bu günün orucu keçən və gələn ilin günahlarına kəffarə olur (həcdə olmayanlar üçün). Ən xeyirli dua bu gün edilən duadır.",
            "Bu günün orucu geçmiş ve gelecek yılın günahlarına kefaret olur (hacda olmayanlar için). En hayırlı dua bu gün yapılandır.",
            Source("Muslim 1162; at-Tirmidhi 3585, hasan (al-Albani)", "Муслим, 1162; ат-Тирмизи, 3585, хасан (аль-Албани)", "Müslim, 1162; Tirmizi, 3585, həsən (Albani)", "Müslim, 1162; Tirmizi, 3585, hasen (Elbani)"),
            fast: true,
            arabic: "يَوْمُ عَرَفَة"
        ) { d, _ in d.month == 12 && d.day == 9 },
        SacredDay(
            "eid-adha", "Eid al-Adha", "Курбан-байрам", "Qurban bayramı", "Kurban Bayramı",
            "Takbir, the Eid prayer and the sacrifice. No fasting on the day of Eid.",
            "Такбир, праздничная молитва и жертвоприношение. В день праздника не постятся.",
            "Təkbir, bayram namazı və qurban. Bayram günü oruc tutulmur.",
            "Tekbir, bayram namazı ve kurban. Bayram günü oruç tutulmaz.",
            Source("al-Bukhari 1990, Muslim 1137", "аль-Бухари, 1990; Муслим, 1137", "Buxari, 1990; Müslim, 1137", "Buhari, 1990; Müslim, 1137"),
            noFasting: true,
            arabic: "عِيدُ الْأَضْحَى"
        ) { d, _ in d.month == 12 && d.day == 10 },
        SacredDay(
            "tashriq", "Days of tashriq", "Дни ташрика", "Təşriq günləri", "Teşrik günleri",
            "“Days of eating, drinking and remembering Allah.” Takbir continues; no fasting.",
            "«Дни еды, питья и поминания Аллаха». Такбир продолжается; поститься нельзя.",
            "«Yemək, içmək və Allahı zikr etmək günləridir». Təkbir davam edir; oruc tutulmur.",
            "“Yeme, içme ve Allah'ı anma günleridir.” Tekbir devam eder; oruç tutulmaz.",
            Source("Muslim 1141", "Муслим, 1141", "Müslim, 1141", "Müslim, 1141"),
            noFasting: true,
            arabic: "أَيَّامُ التَّشْرِيق"
        ) { d, _ in d.month == 12 && (11...13).contains(d.day) },
        SacredDay(
            "dhul-hijjah-ten", "The ten days of Dhul Hijjah", "Десять дней зуль-хиджа", "Zilhiccənin ilk on günü", "Zilhicce'nin ilk on günü",
            "No days are better for good deeds than these. Say takbir often.",
            "Нет дней, в которые благие дела были бы лучше, чем в эти. Чаще произноси такбир.",
            "Saleh əməl üçün bu günlərdən daha xeyirli günlər yoxdur. Tez-tez təkbir de.",
            "Salih amel için bu günlerden daha hayırlı günler yoktur. Sık sık tekbir getir.",
            Source("al-Bukhari 969 and the chapter before it", "аль-Бухари, 969, и глава перед ним", "Buxari, 969, və ondan əvvəlki fəsil", "Buhari, 969, ve ondan önceki bab"),
            arabic: "عَشْرُ ذِي الْحِجَّة"
        ) { d, _ in d.month == 12 && (1...8).contains(d.day) },
        SacredDay(
            "eid-fitr", "Eid al-Fitr", "Ураза-байрам", "Ramazan bayramı", "Ramazan Bayramı",
            "Takbir and the Eid prayer. No fasting on the day of Eid.",
            "Такбир и праздничная молитва. В день праздника не постятся.",
            "Təkbir və bayram namazı. Bayram günü oruc tutulmur.",
            "Tekbir ve bayram namazı. Bayram günü oruç tutulmaz.",
            Source("Al-Baqarah 2:185; al-Bukhari 1990, Muslim 1137", "Аль-Бакара 2:185; аль-Бухари, 1990; Муслим, 1137", "Bəqərə 2:185; Buxari, 1990; Müslim, 1137", "Bakara 2:185; Buhari, 1990; Müslim, 1137"),
            noFasting: true,
            arabic: "عِيدُ الْفِطْر"
        ) { d, _ in d.month == 10 && d.day == 1 },
        SacredDay(
            "ramadan-last-ten", "The last ten nights of Ramadan", "Последние десять ночей Рамадана", "Ramazanın son on gecəsi", "Ramazan'ın son on gecesi",
            "Seek Laylat al-Qadr in the odd nights of the last ten. It is better than a thousand months.",
            "Ищите Ночь предопределения в нечётные ночи последней десятки. Она лучше тысячи месяцев.",
            "Qədr gecəsini son on gecənin tək gecələrində axtarın. O, min aydan xeyirlidir.",
            "Kadir Gecesi'ni son on gecenin tek gecelerinde arayın. O, bin aydan hayırlıdır.",
            Source("al-Bukhari 2017; Al-Qadr 97:3", "аль-Бухари, 2017; Аль-Кадр 97:3", "Buxari, 2017; Qədr 97:3", "Buhari, 2017; Kadir 97:3"),
            arabic: "الْعَشْرُ الْأَوَاخِر"
        ) { d, _ in d.month == 9 && d.day >= 21 },
        SacredDay(
            "ramadan", "Ramadan", "Рамадан", "Ramazan", "Ramazan",
            "The month in which the Qur'an was revealed. “Whoever fasts Ramadan out of faith and hoping for reward, his past sins are forgiven.”",
            "Месяц, в который был ниспослан Коран. «Тому, кто постился в Рамадан с верой и надеждой на награду, простятся прежние грехи».",
            "Quranın nazil edildiyi ay. «Kim iman edərək və savabını Allahdan umaraq Ramazan orucunu tutsa, keçmiş günahları bağışlanar».",
            "Kur'an'ın indirildiği ay. “Kim inanarak ve sevabını Allah'tan umarak Ramazan orucunu tutarsa, geçmiş günahları bağışlanır.”",
            Source("Al-Baqarah 2:185; al-Bukhari 38, Muslim 760", "Аль-Бакара 2:185; аль-Бухари, 38; Муслим, 760", "Bəqərə 2:185; Buxari, 38; Müslim, 760", "Bakara 2:185; Buhari, 38; Müslim, 760"),
            arabic: "شَهْرُ رَمَضَان"
        ) { d, _ in d.month == 9 },
        SacredDay(
            "tasua", "Tasu'a (9 Muharram)", "Тасу‘а (9 мухаррама)", "Tasua (9 Məhərrəm)", "Tasua (9 Muharrem)",
            "The Prophet ﷺ intended to fast the ninth together with Ashura.",
            "Пророк ﷺ собирался поститься девятого числа вместе с Ашурой.",
            "Peyğəmbər ﷺ Aşura ilə birlikdə doqquzuncu günü də oruc tutmağa niyyət etmişdi.",
            "Peygamber ﷺ Aşure ile birlikte dokuzuncu günü de oruç tutmaya niyet etmişti.",
            Source("Muslim 1134", "Муслим, 1134", "Müslim, 1134", "Müslim, 1134"),
            fast: true,
            arabic: "تَاسُوعَاء"
        ) { d, _ in d.month == 1 && d.day == 9 },
        SacredDay(
            "ashura", "Ashura (10 Muharram)", "Ашура (10 мухаррама)", "Aşura (10 Məhərrəm)", "Aşure (10 Muharrem)",
            "Fasting it expiates the sins of the past year.",
            "Пост в этот день искупает грехи прошлого года.",
            "Bu günün orucu keçən ilin günahlarına kəffarə olur.",
            "Bu günün orucu geçmiş yılın günahlarına kefaret olur.",
            Source("Muslim 1162", "Муслим, 1162", "Müslim, 1162", "Müslim, 1162"),
            fast: true,
            arabic: "عَاشُورَاء"
        ) { d, _ in d.month == 1 && d.day == 10 },
        SacredDay(
            "shawwal-six", "Six days of Shawwal", "Шесть дней шавваля", "Şəvvalın altı günü", "Şevval'in altı günü",
            "“Whoever fasts Ramadan and follows it with six days of Shawwal, it is as if he fasted the whole year.”",
            "«Кто постился в Рамадан, а затем добавил к нему шесть дней шавваля, тот словно постился весь год».",
            "«Kim Ramazan orucunu tutub, ardınca Şəvvaldan altı gün də oruc tutsa, sanki bütün ili oruc tutmuş olar».",
            "“Kim Ramazan orucunu tutar, ardından Şevval'den altı gün daha oruç tutarsa, bütün yılı oruçlu geçirmiş gibi olur.”",
            Source("Muslim 1164", "Муслим, 1164", "Müslim, 1164", "Müslim, 1164"),
            fast: true, firstDayOnly: true,
            arabic: "سِتٌّ مِنْ شَوَّال"
        ) { d, _ in d.month == 10 && d.day >= 2 },
        SacredDay(
            "muharram", "Muharram, the month of Allah", "Мухаррам — месяц Аллаха", "Məhərrəm — Allahın ayı", "Muharrem, Allah'ın ayı",
            "“The best fasting after Ramadan is in Allah's month, Muharram.”",
            "«Лучший пост после Рамадана — в месяц Аллаха мухаррам».",
            "«Ramazandan sonra ən fəzilətli oruc Allahın ayı Məhərrəmdə tutulan orucdur».",
            "“Ramazan'dan sonra en faziletli oruç, Allah'ın ayı Muharrem'de tutulan oruçtur.”",
            Source("Muslim 1163", "Муслим, 1163", "Müslim, 1163", "Müslim, 1163"),
            arabic: "شَهْرُ اللَّهِ الْمُحَرَّم"
        ) { d, _ in d.month == 1 },
        SacredDay(
            "white-days", "The white days", "Белые дни", "Ağ günlər", "Beyaz günler",
            "Fasting three days every month is like fasting all year; the Prophet ﷺ named the 13th, 14th and 15th.",
            "Пост трёх дней каждого месяца подобен посту весь год; Пророк ﷺ назвал 13-е, 14-е и 15-е числа.",
            "Hər ay üç gün oruc tutmaq bütün ili oruc tutmaq kimidir; Peyğəmbər ﷺ ayın 13, 14 və 15-ci günlərini göstərdi.",
            "Her ay üç gün oruç tutmak, bütün yılı oruçlu geçirmek gibidir; Peygamber ﷺ ayın 13, 14 ve 15. günlerini belirtti.",
            Source("al-Bukhari 1981, Muslim 721; at-Tirmidhi 761, hasan (al-Albani)", "аль-Бухари, 1981; Муслим, 721; ат-Тирмизи, 761, хасан (аль-Албани)", "Buxari, 1981; Müslim, 721; Tirmizi, 761, həsən (Albani)", "Buhari, 1981; Müslim, 721; Tirmizi, 761, hasen (Elbani)"),
            fast: true, firstDayOnly: true,
            arabic: "الْأَيَّامُ الْبِيض"
        ) { d, _ in (13...15).contains(d.day) && d.month != 9 && d.month != 12 },
        SacredDay(
            "monday-thursday", "Monday and Thursday", "Понедельник и четверг", "Bazar ertəsi və cümə axşamı", "Pazartesi ve perşembe",
            "“Deeds are presented on Monday and Thursday, and I love that my deeds are presented while I am fasting.”",
            "«Деяния представляются в понедельник и четверг, и я люблю, чтобы мои деяния представлялись, когда я пощусь».",
            "«Əməllər bazar ertəsi və cümə axşamı təqdim olunur, mən də əməllərimin oruclu olduğum halda təqdim olunmasını sevirəm».",
            "“Ameller pazartesi ve perşembe günleri arz olunur. Ben de amelimin oruçlu iken arz olunmasını severim.”",
            Source("at-Tirmidhi 747; sahih (al-Albani)", "ат-Тирмизи, 747; достоверный (аль-Албани)", "Tirmizi, 747; səhih (Albani)", "Tirmizi, 747; sahih (Elbani)"),
            fast: true, weekly: true,
            arabic: "الِاثْنَيْن وَالْخَمِيس"
        ) { d, w in (w == monday || w == thursday) && d.month != 9 },
        SacredDay(
            "friday", "Friday", "Пятница", "Cümə", "Cuma",
            "Send many blessings upon the Prophet ﷺ, and read Surat al-Kahf.",
            "Почаще благословляй Пророка ﷺ и прочитай суру «Аль-Кахф».",
            "Peyğəmbərə ﷺ çoxlu salavat göndər və Kəhf surəsini oxu.",
            "Peygamber'e ﷺ çokça salavat getir ve Kehf suresini oku.",
            Source("Abu Dawud 1047; al-Hakim — both sahih (al-Albani, Sahih al-Jami' 6470)", "Абу Дауд, 1047; аль-Хаким — оба достоверны (аль-Албани, «Сахих аль-джами‘», 6470)", "Əbu Davud, 1047; Hakim — hər ikisi səhih (Albani, «Səhihul-Cami», 6470)", "Ebu Davud, 1047; Hâkim — ikisi de sahih (Elbani, Sahîhu'l-Câmi', 6470)"),
            weekly: true,
            arabic: "يَوْمُ الْجُمُعَة"
        ) { _, w in w == friday },
    ]

    /// Monday = 0 … Sunday = 6, like QuietPeriod.
    private static func weekday(_ date: Date, calendar: Calendar) -> Int { Days.mondayIndex(date, calendar: calendar) }

    /// The special days that `date` falls on, most important first. Weekly ones only if `weekly`.
    static func on(_ date: Date, offsetDays: Int, weekly: Bool = true, calendar: Calendar = .current) -> [SacredDay] {
        let hijri = Hijri.of(date, offsetDays: offsetDays, calendar: calendar)
        let w = weekday(date, calendar: calendar)
        let days = all.filter { $0.matches(hijri, w) && (weekly || !$0.weekly) }
        // No recommended fast on a day when fasting isn't allowed (e.g. a Monday that is Eid).
        return days.contains { $0.noFasting } ? days.filter { !$0.fast } : days
    }

    /// The recommended fast tomorrow, if any (for the evening reminder). Mondays and Thursdays only with
    /// `mondayThursday` on (Settings → Islamic calendar).
    static func fastTomorrow(offsetDays: Int, mondayThursday: Bool, now: Date = Date(),
                             calendar: Calendar = .current) -> SacredDay? {
        guard let tomorrow = calendar.date(byAdding: .day, value: 1, to: now) else { return nil }
        let today = on(now, offsetDays: offsetDays, calendar: calendar)
        return on(tomorrow, offsetDays: offsetDays, calendar: calendar).first { day in
            day.fast && (!day.weekly || mondayThursday) && !(day.firstDayOnly && today.contains { $0.id == day.id })
        }
    }

    /// The next special days (one per period), starting today, for the main screen. Each with days from today.
    static func upcoming(offsetDays: Int, count: Int, now: Date = Date(),
                         calendar: Calendar = .current) -> [(day: SacredDay, daysFromToday: Int)] {
        var result: [(day: SacredDay, daysFromToday: Int)] = []
        var seen = Set<String>()
        for i in 0..<400 {
            guard let date = calendar.date(byAdding: .day, value: i, to: now) else { continue }
            for day in on(date, offsetDays: offsetDays, weekly: false, calendar: calendar) {
                if seen.contains(day.id) { continue }
                seen.insert(day.id)
                result.append((day, i))
            }
            if result.count >= count { break }
        }
        return Array(result.prefix(count))
    }

    /// A zikr that suits today (takbir, the Arafah dua, the 'afw dua), or nil.
    static func specialZikr(offsetDays: Int, now: Date = Date(),
                            calendar: Calendar = .current) -> (zikr: Zikr, virtue: Virtue)? {
        let date = Hijri.of(now, offsetDays: offsetDays, calendar: calendar)
        if date.month == 12 && date.day == 9 { return Bool.random() ? (arafahDua, arafahVirtue) : (takbir, takbirVirtue) }
        if date.month == 12 && (1...13).contains(date.day) { return (takbir, takbirVirtue) }
        if date.month == 10 && date.day == 1 { return (takbir, takbirVirtue) }
        if date.month == 9 && date.day >= 21 { return (afwDua, afwVirtue) }
        return nil
    }

    static let specialZikrs = [takbir, arafahDua, afwDua]
    static let specialVirtues = [takbirVirtue, arafahVirtue, afwVirtue]

    static func virtueOf(_ zikrID: String) -> Virtue? {
        specialZikrs.firstIndex { $0.id == zikrID }.map { specialVirtues[$0] }
    }
}

/// Why these are times for dua (My duas, and their reminders). Shown with each time and in its notification.
enum DuaTimeTexts {
    static let lastThird = Virtue(
        "“Our Lord, blessed and exalted is He, descends every night to the lowest heaven when the last third of the night remains, and says: Who is calling upon Me, that I may answer him? Who is asking of Me, that I may give him? Who is seeking My forgiveness, that I may forgive him?”",
        "«Каждую ночь, когда остаётся последняя треть ночи, наш Господь, благословен Он и превознесён, спускается к ближнему небу и говорит: „Кто взывает ко Мне, чтобы Я ответил ему? Кто просит Меня, чтобы Я дал ему? Кто просит у Меня прощения, чтобы Я простил его?“»",
        "«Rəbbimiz — mübarək və uca olan — hər gecə, gecənin son üçdə biri qalanda dünya səmasına enir və buyurur: „Kim Mənə dua edir ki, ona cavab verim? Kim Məndən istəyir ki, ona verim? Kim Məndən bağışlanma diləyir ki, onu bağışlayım?“»",
        "“Tebareke ve Teâlâ olan Rabbimiz her gece, gecenin son üçte biri kaldığında dünya semasına iner ve şöyle buyurur: ‘Kim Bana dua eder ki duasını kabul edeyim? Kim Benden ister ki ona vereyim? Kim Benden bağışlanma diler ki onu bağışlayayım?’”",
        Source("al-Bukhari 1145, Muslim 758", "аль-Бухари, 1145; Муслим, 758", "Buxari, 1145; Müslim, 758", "Buhari, 1145; Müslim, 758")
    )
    static let friday = Virtue(
        "“On Friday there is an hour in which no Muslim asks Allah for anything but He gives it to him; so seek it in the last hour after ‘Asr.”",
        "«В пятницу есть час, когда любой мусульманин, попросивший Аллаха о чём-либо, непременно получит это, так ищите же его в последний час после ‘асра».",
        "«Cümə günü elə bir saat var ki, müsəlman o saatda Allahdan nə istəsə, Allah ona verər. Onu əsrdən sonrakı son saatda axtarın».",
        "“Cuma gününde bir saat vardır ki, Müslüman o saatte Allah'tan ne isterse Allah ona verir. Onu ikindiden sonraki son saatte arayın.”",
        Source("Abu Dawud 1048; sahih (al-Albani). The hour itself: al-Bukhari 935, Muslim 852", "Абу Дауд, 1048; достоверный (аль-Албани). О самом часе: аль-Бухари, 935; Муслим, 852", "Əbu Davud, 1048; səhih (Albani). Saatın özü haqqında: Buxari, 935; Müslim, 852", "Ebu Davud, 1048; sahih (Elbani). Saatin kendisi: Buhari, 935; Müslim, 852")
    )
    static let adhan = Virtue(
        "“A dua made between the adhan and the iqamah is not turned away.”",
        "«Мольба, произнесённая между азаном и икамой, не отвергается».",
        "«Azanla iqamə arasında edilən dua rədd olunmur».",
        "“Ezan ile kamet arasında yapılan dua geri çevrilmez.”",
        Source("Abu Dawud 521, at-Tirmidhi 212; sahih (al-Albani)", "Абу Дауд, 521; ат-Тирмизи, 212; достоверный (аль-Албани)", "Əbu Davud, 521; Tirmizi, 212; səhih (Albani)", "Ebu Davud, 521; Tirmizi, 212; sahih (Elbani)")
    )
}

/// Duas from the Qur'an and the sunnah that can be added to My duas with one tap.
enum SuggestedDuas {
    static let list: [Dhikr] = [
        Dhikr(
            "dua-2-201", "رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ",
            "Rabbana atina fid-dunya hasanatan wa fil-akhirati hasanatan wa qina 'adhaban-nar",
            "Our Lord, give us good in this world and good in the Hereafter, and protect us from the punishment of the Fire.",
            "Господь наш! Одари нас в этом мире добром и в Последней жизни добром, и защити нас от мучений в Огне.",
            "Ey Rəbbimiz, bizə dünyada da, axirətdə də gözəl nemətlər ver, bizi cəhənnəm əzabından qoru!",
            "Rabbimiz! Bize dünyada iyiyi, ahirette de iyiyi ver, bizi ateşin azabından koru.",
            repeat: 1,
            virtue: Virtue(
                "The dua the Prophet ﷺ made most often (Anas).",
                "Мольба, которую Пророк ﷺ произносил чаще всего (Анас).",
                "Peyğəmbərin ﷺ ən çox etdiyi dua (Ənəs).",
                "Peygamber'in ﷺ en çok yaptığı dua (Enes).",
                Source("Al-Baqarah 2:201; al-Bukhari 6389, Muslim 2690", "Аль-Бакара 2:201; аль-Бухари, 6389; Муслим, 2690", "Bəqərə 2:201; Buxari, 6389; Müslim, 2690", "Bakara 2:201; Buhari, 6389; Müslim, 2690")
            )
        ),
        Dhikr(
            "dua-7-23", "رَبَّنَا ظَلَمْنَا أَنْفُسَنَا وَإِنْ لَمْ تَغْفِرْ لَنَا وَتَرْحَمْنَا لَنَكُونَنَّ مِنَ الْخَاسِرِينَ",
            "Rabbana dhalamna anfusana wa in lam taghfir lana wa tarhamna lanakunanna minal-khasirin",
            "Our Lord, we have wronged ourselves, and if You do not forgive us and have mercy on us, we will surely be among the losers.",
            "Господь наш! Мы поступили несправедливо по отношению к самим себе. Если Ты не простишь нас и не помилуешь, то мы непременно окажемся среди потерпевших убыток.",
            "Ey Rəbbimiz! Biz özümüzə zülm etdik. Əgər bizi bağışlamasan, rəhm etməsən, biz, şübhəsiz ki, ziyana uğrayanlardan olarıq!",
            "Rabbimiz! Kendimize yazık ettik; bizi bağışlamaz ve bize merhamet etmezsen biz kaybedenlerden oluruz.",
            repeat: 1,
            virtue: Virtue("The dua of Adam and Hawwa.", "Мольба Адама и Хаввы.", "Adəm ilə Həvvanın duası.", "Âdem ile Havva'nın duası.", Source("Al-A'raf 7:23", "Аль-А'раф 7:23", "Əraf 7:23", "A'raf 7:23"))
        ),
        Dhikr(
            "dua-3-8", "رَبَّنَا لَا تُزِغْ قُلُوبَنَا بَعْدَ إِذْ هَدَيْتَنَا وَهَبْ لَنَا مِنْ لَدُنْكَ رَحْمَةً إِنَّكَ أَنْتَ الْوَهَّابُ",
            "Rabbana la tuzigh qulubana ba'da idh hadaytana wa hab lana min ladunka rahmah, innaka antal-wahhab",
            "Our Lord, do not let our hearts deviate after You have guided us, and grant us mercy from Yourself. Indeed, You are the Bestower.",
            "Господь наш! Не уклоняй наши сердца после того, как Ты наставил нас на прямой путь, и даруй нам милость от Тебя, ведь Ты — Дарующий.",
            "Ey Rəbbimiz! Bizi doğru yola yönəltdikdən sonra ürəklərimizə şəkk-şübhə salma! Bizə Öz tərəfindən bir mərhəmət bəxş et, çünki Sən, həqiqətən, bəxş edənsən!",
            "Rabbimiz! Bizi doğru yola erdirdikten sonra kalblerimizi eğriltme, katından bize rahmet bağışla; şüphesiz Sen sonsuz bağışta bulunansın.",
            repeat: 1,
            virtue: Virtue("The dua of those firm in knowledge.", "Мольба утверждённых в знании.", "Elmdə dərin olanların duası.", "İlimde derinleşmiş olanların duası.", Source("Al 'Imran 3:8", "Аль Имран 3:8", "Ali-İmran 3:8", "Âl-i İmran 3:8"))
        ),
        Dhikr(
            "dua-20-114", "رَبِّ زِدْنِي عِلْمًا", "Rabbi zidni 'ilma",
            "My Lord, increase me in knowledge.", "Господи! Приумножь мои знания.", "Ey Rəbbim! Mənim elmimi artır!", "Rabbim! İlmimi artır.",
            repeat: 1,
            virtue: Virtue("Allah told His Prophet ﷺ to ask for this.", "Аллах повелел Своему Пророку ﷺ просить об этом.", "Allah Öz Peyğəmbərinə ﷺ bunu istəməyi əmr etdi.", "Allah, Peygamber'ine ﷺ bunu istemesini emretti.", Source("Ta-Ha 20:114", "Та Ха 20:114", "Taha 20:114", "Taha 20:114"))
        ),
        Dhikr(
            "dua-25-74", "رَبَّنَا هَبْ لَنَا مِنْ أَزْوَاجِنَا وَذُرِّيَّاتِنَا قُرَّةَ أَعْيُنٍ وَاجْعَلْنَا لِلْمُتَّقِينَ إِمَامًا",
            "Rabbana hab lana min azwajina wa dhurriyyatina qurrata a'yunin waj'alna lil-muttaqina imama",
            "Our Lord, grant us from our spouses and children what will comfort our eyes, and make us an example for the righteous.",
            "Господь наш! Даруй нам в наших супругах и потомках усладу для очей и сделай нас образцом для богобоязненных.",
            "Ey Rəbbimiz, bizə zövcələrimizdən və uşaqlarımızdan gözümüzün işığı olacaq övladlar ehsan buyur və bizi müttəqilərə imam et!",
            "Rabbimiz! Bize eşlerimizden ve çocuklarımızdan gözümüzün aydınlığı olacak insanlar ihsan et ve bizi, Allah'a karşı gelmekten sakınanlara önder yap.",
            repeat: 1,
            virtue: Virtue("The dua of the servants of the Most Merciful.", "Мольба рабов Милостивого.", "Rəhmanın bəndələrinin duası.", "Rahman'ın kullarının duası.", Source("Al-Furqan 25:74", "Аль-Фуркан 25:74", "Furqan 25:74", "Furkan 25:74"))
        ),
        Dhikr(
            "dua-huda", "اللَّهُمَّ إِنِّي أَسْأَلُكَ الْهُدَى وَالتُّقَى وَالْعَفَافَ وَالْغِنَى",
            "Allahumma inni as'alukal-huda wat-tuqa wal-'afafa wal-ghina",
            "O Allah, I ask You for guidance, piety, chastity and self-sufficiency.",
            "О Аллах, поистине, я прошу Тебя о верном руководстве, богобоязненности, целомудрии и достатке.",
            "Allahım! Səndən hidayət, təqva, iffət və ehtiyacsızlıq diləyirəm.",
            "Allah'ım! Senden hidayet, takva, iffet ve gönül zenginliği dilerim.",
            repeat: 1,
            virtue: Virtue("A dua the Prophet ﷺ used to make.", "Мольба, с которой обращался Пророк ﷺ.", "Peyğəmbərin ﷺ etdiyi bir dua.", "Peygamber'in ﷺ yaptığı bir dua.", Source("Muslim 2721", "Муслим, 2721", "Müslim, 2721", "Müslim, 2721"))
        ),
    ]
}
