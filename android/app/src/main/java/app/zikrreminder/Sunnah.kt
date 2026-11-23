package app.zikrreminder

import android.icu.util.IslamicCalendar
import java.util.Calendar

/*
 * Religious texts added in v2.3: virtues shown on reminders, the daily wird, sunnah moments, the
 * before-sleep adhkar and the Islamic calendar.
 *
 * Only the Qur'an, Sahih al-Bukhari and Sahih Muslim, or hadith graded sahih/hasan by Shaykh al-Albani,
 * as collected in Hisn al-Muslim. Nothing for days that have no established sunnah (15 Sha'ban, Rajab,
 * Mawlid, Isra and Mi'raj). Every text and source is listed in docs/SOURCES.md for review.
 * The Mac app (Sources/Sunnah.swift) has the same virtues and calendar; keep them in sync.
 */

/** Where a text comes from, as shown under it. */
class Source(val english: String, val russian: String) {
    fun text(language: TranslationLanguage) = if (language == TranslationLanguage.RUSSIAN) russian else english
}

/** A short virtue or explanation, with its source. */
class Virtue(val english: String, val russian: String, val source: Source) {
    fun text(language: TranslationLanguage) = if (language == TranslationLanguage.RUSSIAN) russian else english
}

private object Src {
    val BUKHARI_6405_MUSLIM_2691 = Source("al-Bukhari 6405, Muslim 2691", "аль-Бухари, 6405; Муслим, 2691")
    val BUKHARI_6403_MUSLIM_2691 = Source("al-Bukhari 3293, 6403; Muslim 2691", "аль-Бухари, 3293, 6403; Муслим, 2691")
    val MUSLIM_2698 = Source("Muslim 2698", "Муслим, 2698")
    val MUSLIM_2702 = Source("Muslim 2702", "Муслим, 2702")
    val MUSLIM_223 = Source("Muslim 223", "Муслим, 223")
    val MUSLIM_2137 = Source("Muslim 2137", "Муслим, 2137")
    val MUSLIM_2695 = Source("Muslim 2695", "Муслим, 2695")
    val MUSLIM_2731 = Source("Muslim 2731", "Муслим, 2731")
    val MUSLIM_2734 = Source("Muslim 2734", "Муслим, 2734")
    val MUSLIM_408 = Source("Muslim 408", "Муслим, 408")
    val MUSLIM_2676 = Source("Muslim 2676", "Муслим, 2676")
    val BUKHARI_6307 = Source("al-Bukhari 6307", "аль-Бухари, 6307")
    val BUKHARI_6406_MUSLIM_2694 = Source("al-Bukhari 6406, Muslim 2694", "аль-Бухари, 6406; Муслим, 2694")
    val BUKHARI_6384_MUSLIM_2704 = Source("al-Bukhari 6384, Muslim 2704", "аль-Бухари, 6384; Муслим, 2704")
    val BUKHARI_4563 = Source("al-Bukhari 4563", "аль-Бухари, 4563")
    val BUKHARI_6407 = Source("al-Bukhari 6407", "аль-Бухари, 6407")
    val BUKHARI_7405_MUSLIM_2675 = Source("al-Bukhari 7405, Muslim 2675", "аль-Бухари, 7405; Муслим, 2675")
    val TIRMIDHI_3383 = Source("at-Tirmidhi 3383; hasan (al-Albani)", "ат-Тирмизи, 3383; хасан (аль-Албани)")
    val TIRMIDHI_3464 = Source("at-Tirmidhi 3464; sahih (al-Albani)", "ат-Тирмизи, 3464; достоверный (аль-Албани)")
    val TIRMIDHI_3375 = Source("at-Tirmidhi 3375; sahih (al-Albani)", "ат-Тирмизи, 3375; достоверный (аль-Албани)")
    val ABU_DAWUD_1047 = Source("Abu Dawud 1047; sahih (al-Albani)", "Абу Дауд, 1047; достоверный (аль-Албани)")
    val QURAN_2_152 = Source("Al-Baqarah 2:152", "Аль-Бакара 2:152")
    val QURAN_13_28 = Source("Ar-Ra'd 13:28", "Ар-Ра'д 13:28")
    val QURAN_14_7 = Source("Ibrahim 14:7", "Ибрахим 14:7")
    val QURAN_33_41 = Source("Al-Ahzab 33:41–42", "Аль-Ахзаб 33:41–42")
    val QURAN_33_56 = Source("Al-Ahzab 33:56", "Аль-Ахзаб 33:56")
    val QURAN_47_19 = Source("Muhammad 47:19", "Мухаммад 47:19")
    val QURAN_56_74 = Source("Al-Waqi'ah 56:74", "Аль-Ваки'а 56:74")
    val QURAN_65_3 = Source("At-Talaq 65:3", "Ат-Таляк 65:3")
    val QURAN_71_10 = Source("Nuh 71:10–12", "Нух 71:10–12")
}

/** Virtues shown on reminders, so a familiar zikr keeps its meaning. They rotate; never the same twice in a row. */
object Virtues {
    private val FOUR_WORDS = Virtue(
        "“The most beloved words to Allah are four: SubhanAllah, Alhamdulillah, La ilaha illallah and Allahu akbar. It does not matter which you begin with.”",
        "«Самых любимых Аллахом слов четыре: „Субхана-Ллах“, „аль-хамду ли-Ллях“, „ля иляха илля-Ллах“ и „Аллаху акбар“. Неважно, с какого из них ты начнёшь».",
        Src.MUSLIM_2137,
    )
    private val SUN_RISES_OVER = Virtue(
        "“Saying SubhanAllah, Alhamdulillah, La ilaha illallah and Allahu akbar is more beloved to me than everything the sun rises over.”",
        "«Сказать „Субхана-Ллах, валь-хамду ли-Ллях, ва ля иляха илля-Ллах, ва-Ллаху акбар“ для меня любимее всего, над чем восходит солнце».",
        Src.MUSLIM_2695,
    )
    private val FILLS_SCALE = Virtue(
        "“Alhamdulillah fills the Scale, and SubhanAllah and Alhamdulillah fill what is between the heavens and the earth.”",
        "«„Аль-хамду ли-Ллях“ наполняет весы, а „Субхана-Ллах“ и „аль-хамду ли-Ллях“ наполняют то, что между небесами и землёй».",
        Src.MUSLIM_223,
    )

    val byZikr: Map<String, List<Virtue>> = mapOf(
        "builtin.subhanallah" to listOf(
            Virtue(
                "“Is any of you unable to earn a thousand good deeds every day? He glorifies Allah a hundred times, and a thousand good deeds are written for him or a thousand sins are wiped away.”",
                "«Разве не способен кто-нибудь из вас приобретать каждый день по тысяче благих дел? Пусть он сто раз скажет „Субхана-Ллах“, и ему запишется тысяча благих дел или с него будет снята тысяча грехов».",
                Src.MUSLIM_2698,
            ),
            FILLS_SCALE, FOUR_WORDS,
        ),
        "builtin.alhamdulillah" to listOf(
            FILLS_SCALE,
            Virtue(
                "“Allah is pleased with His servant who eats and praises Him for it, and drinks and praises Him for it.”",
                "«Поистине, Аллах доволен Своим рабом, который, поев, восхваляет Его за это и, попив, восхваляет Его за это».",
                Src.MUSLIM_2734,
            ),
            Virtue("“If you are grateful, I will surely give you more.”", "«Если вы будете благодарны, Я непременно дам вам ещё больше».", Src.QURAN_14_7),
        ),
        "builtin.allahu-akbar" to listOf(FOUR_WORDS, SUN_RISES_OVER),
        "builtin.la-ilaha-illallah" to listOf(
            Virtue("“The best remembrance is La ilaha illallah.”", "«Лучший зикр — „ля иляха илля-Ллах“».", Src.TIRMIDHI_3383),
            Virtue(
                "“Know that there is no god but Allah, and ask forgiveness for your sin.”",
                "«Знай же, что нет божества, кроме Аллаха, и проси прощения за свой грех».",
                Src.QURAN_47_19,
            ),
            FOUR_WORDS,
        ),
        "builtin.astaghfirullah" to listOf(
            Virtue(
                "“By Allah, I ask Allah's forgiveness and turn to Him in repentance more than seventy times a day.”",
                "«Клянусь Аллахом, поистине, я прошу у Аллаха прощения и приношу Ему покаяние более семидесяти раз в день».",
                Src.BUKHARI_6307,
            ),
            Virtue(
                "“Ask forgiveness of your Lord. Indeed, He is ever a Perpetual Forgiver. He will send rain from the sky upon you in abundance and give you increase in wealth and children.”",
                "«Просите прощения у вашего Господа, ибо Он — Прощающий. Он пошлёт вам с неба обильные дожди, поможет вам имуществом и сыновьями».",
                Src.QURAN_71_10,
            ),
        ),
        "builtin.subhanallahi-wa-bihamdihi" to listOf(
            Virtue(
                "“Whoever says ‘SubhanAllahi wa bihamdihi’ a hundred times a day, his sins are wiped away, even if they were like the foam of the sea.”",
                "«Тому, кто сто раз в день скажет „Субхана-Ллахи ва би-хамдихи“, простятся его грехи, даже если их было столько, сколько пены в море».",
                Src.BUKHARI_6405_MUSLIM_2691,
            ),
            Virtue(
                "“The most beloved words to Allah: SubhanAllahi wa bihamdihi.”",
                "«Самые любимые Аллахом слова: „Субхана-Ллахи ва би-хамдихи“».",
                Src.MUSLIM_2731,
            ),
        ),
        "builtin.subhanallahil-azim" to listOf(
            Virtue(
                "“Two words, light on the tongue, heavy on the Scale, beloved to the Most Merciful: SubhanAllahi wa bihamdihi, SubhanAllahil-'Azim.”",
                "«Два слова, лёгкие для языка, тяжёлые на весах и любимые Милостивым: „Субхана-Ллахи ва би-хамдихи, Субхана-Ллахиль-‘Азым“».",
                Src.BUKHARI_6406_MUSLIM_2694,
            ),
            Virtue(
                "“Whoever says ‘SubhanAllahil-'Azim wa bihamdihi’, a palm tree is planted for him in Paradise.”",
                "«Тому, кто скажет „Субхана-Ллахиль-‘Азыми ва би-хамдихи“, будет посажена пальма в Раю».",
                Src.TIRMIDHI_3464,
            ),
            Virtue("“So glorify the name of your Lord, the Most Great.”", "«Прославляй же имя твоего Господа Великого!»", Src.QURAN_56_74),
        ),
        "builtin.la-hawla" to listOf(
            Virtue(
                "“Shall I not tell you of a treasure from the treasures of Paradise? La hawla wa la quwwata illa billah.”",
                "«Не указать ли тебе на одно из сокровищ Рая? Это „ля хауля ва ля куввата илля би-Ллях“».",
                Src.BUKHARI_6384_MUSLIM_2704,
            ),
        ),
        "builtin.salawat" to listOf(
            Virtue(
                "“Whoever sends one blessing upon me, Allah sends ten blessings upon him.”",
                "«Тому, кто благословит меня один раз, Аллах воздаст за это десятикратно».",
                Src.MUSLIM_408,
            ),
            Virtue(
                "“Allah and His angels send blessings upon the Prophet. O you who believe, send blessings upon him and greet him with peace.”",
                "«Воистину, Аллах и Его ангелы благословляют Пророка. О те, которые уверовали! Благословляйте его и приветствуйте миром».",
                Src.QURAN_33_56,
            ),
            Virtue(
                "“Send many blessings upon me on Friday, for your blessings are shown to me.”",
                "«Почаще благословляйте меня в пятницу, ибо ваши благословения представляются мне».",
                Src.ABU_DAWUD_1047,
            ),
        ),
        "builtin.hasbunallah" to listOf(
            Virtue(
                "Ibrahim said “Hasbunallahu wa ni'mal wakil” when he was thrown into the fire, and Muhammad ﷺ said it when told: “The people have gathered against you.”",
                "„Хасбуна-Ллаху ва ни‘маль-вакиль“ сказал Ибрахим, когда его бросили в огонь, и это же сказал Мухаммад ﷺ, когда ему сказали: «Люди собрались против вас».",
                Src.BUKHARI_4563,
            ),
            Virtue("“Whoever relies upon Allah, He is sufficient for him.”", "«Тому, кто уповает на Аллаха, достаточно Его».", Src.QURAN_65_3),
        ),
    )

    /** For any zikr, including your own. */
    val general: List<Virtue> = listOf(
        Virtue("“Remember Me; I will remember you.”", "«Поминайте Меня, и Я буду помнить о вас».", Src.QURAN_2_152),
        Virtue("“Verily, in the remembrance of Allah do hearts find rest.”", "«Воистину, сердца успокаиваются при поминании Аллаха».", Src.QURAN_13_28),
        Virtue(
            "“The one who remembers his Lord and the one who does not are like the living and the dead.”",
            "«Тот, кто поминает своего Господа, и тот, кто не поминает Его, подобны живому и мёртвому».",
            Src.BUKHARI_6407,
        ),
        Virtue(
            "Allah says: “I am with My servant when he remembers Me. If he remembers Me to himself, I remember him to Myself; if he remembers Me in a gathering, I remember him in a better gathering.”",
            "Аллах говорит: «Я — с Моим рабом, когда он поминает Меня. Если он помянет Меня про себя, Я помяну его про Себя, а если помянет Меня среди людей, Я помяну его среди тех, кто лучше их».",
            Src.BUKHARI_7405_MUSLIM_2675,
        ),
        Virtue(
            "“Let your tongue stay moist with the remembrance of Allah.”",
            "«Пусть твой язык не перестаёт быть влажным от поминания Аллаха».",
            Src.TIRMIDHI_3375,
        ),
        Virtue(
            "“The mufarridun have gone ahead.” They asked: who are they? He said: “The men and women who remember Allah much.”",
            "«Муфарридун опередили всех». Его спросили: «А кто такие муфарридун?» Он ответил: «Мужчины и женщины, которые часто поминают Аллаха».",
            Src.MUSLIM_2676,
        ),
        Virtue(
            "“O you who believe, remember Allah with much remembrance, and glorify Him morning and evening.”",
            "«О те, которые уверовали! Поминайте Аллаха многократно и прославляйте Его утром и перед закатом».",
            Src.QURAN_33_41,
        ),
    )

    /** All virtues that fit [zikrId], its own first. */
    fun forZikr(zikrId: String): List<Virtue> = (byZikr[zikrId] ?: emptyList()) + general

    /** A virtue for [zikrId]: its own about two times in three, otherwise a general one. Not the one with [lastKey] again. */
    fun pick(zikrId: String, lastKey: String?): Virtue {
        val own = byZikr[zikrId].orEmpty().filter { key(it) != lastKey }
        val other = general.filter { key(it) != lastKey }
        return if (own.isNotEmpty() && (other.isEmpty() || kotlin.random.Random.nextInt(3) < 2)) own.random() else other.random()
    }

    /** A short stable key, to avoid showing the same virtue twice in a row. */
    fun key(v: Virtue) = v.source.english + "|" + v.english.take(24)

    /** The virtue for a reminder: a special-day zikr has its own; others rotate. */
    fun forReminder(zikr: Zikr, lastKey: String?): Virtue = IslamicCalendarDays.virtueOf(zikr.id) ?: pick(zikr.id, lastKey)

    /** The virtue with this key (the one on the current reminder), or null. */
    fun byKey(key: String?): Virtue? =
        key?.let { k -> (byZikr.values.flatten() + general + IslamicCalendarDays.specialVirtues).firstOrNull { key(it) == k } }
}

/** Daily sunnah counts, each with a clear number in an authentic hadith. Same ids as the adhkar, so they add up. */
object Wird {
    val list: List<Dhikr> = listOf(
        Dhikr(
            "wird-subhanallah", "سُبْحَانَ اللَّهِ", "SubhanAllah",
            "Glory be to Allah", "Пречист Аллах", repeat = 100,
            virtue = Virtue(
                "“Is any of you unable to earn a thousand good deeds every day? He glorifies Allah a hundred times, and a thousand good deeds are written for him or a thousand sins are wiped away.”",
                "«Разве не способен кто-нибудь из вас приобретать каждый день по тысяче благих дел? Пусть он сто раз скажет „Субхана-Ллах“, и ему запишется тысяча благих дел или с него будет снята тысяча грехов».",
                Src.MUSLIM_2698,
            ),
        ),
        Dhikr(
            "subhanallahi-wa-bihamdihi", "سُبْحَانَ اللَّهِ وَبِحَمْدِهِ", "SubhanAllahi wa bihamdihi",
            "Glory be to Allah and praise be to Him", "Пречист Аллах и хвала Ему", repeat = 100,
            virtue = Virtue(
                "“Whoever says it a hundred times a day, his sins are wiped away, even if they were like the foam of the sea.”",
                "«Тому, кто скажет это сто раз в день, простятся его грехи, даже если их было столько, сколько пены в море».",
                Src.BUKHARI_6405_MUSLIM_2691,
            ),
        ),
        Dhikr(
            "la-ilaha-wahdahu",
            "لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ",
            "La ilaha illallahu wahdahu la sharika lah, lahul-mulku wa lahul-hamd, wa huwa 'ala kulli shay'in qadir",
            "There is no god but Allah alone, with no partner. His is the dominion and His is the praise, and He has power over all things.",
            "Нет божества, кроме одного лишь Аллаха, у Которого нет сотоварища. Ему принадлежит владычество, Ему хвала, и Он всё может.",
            repeat = 100,
            virtue = Virtue(
                "“Whoever says it a hundred times a day: it equals freeing ten slaves, a hundred good deeds are written for him, a hundred sins are wiped away, and it protects him from Shaytan that day until evening.”",
                "«Кто скажет это сто раз в день, получит награду, равную освобождению десяти рабов; ему запишется сто благих дел, с него снимется сто грехов, и это будет защитой от шайтана в тот день до вечера».",
                Src.BUKHARI_6403_MUSLIM_2691,
            ),
        ),
        Dhikr(
            "astaghfirullah-wa-atubu", "أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ", "Astaghfirullaha wa atubu ilayh",
            "I seek Allah's forgiveness and turn to Him in repentance.", "Прошу прощения у Аллаха и приношу Ему покаяние.", repeat = 100,
            virtue = Virtue(
                "“O people, turn to Allah in repentance, for I turn to Him a hundred times a day.”",
                "«О люди, приносите покаяние Аллаху, ибо, поистине, я приношу Ему покаяние сто раз в день».",
                Src.MUSLIM_2702,
            ),
        ),
    )
}

/** What to say at moments the phone can notice: leaving and coming home, getting into the car, going to bed. */
object Moments {
    val leavingHome = Dhikr(
        "moment-leaving", "بِسْمِ اللَّهِ، تَوَكَّلْتُ عَلَى اللَّهِ، وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ",
        "Bismillah, tawakkaltu 'alallah, wa la hawla wa la quwwata illa billah",
        "In the name of Allah, I put my trust in Allah, and there is no power nor strength except with Allah.",
        "С именем Аллаха, уповаю на Аллаха, и нет силы и мощи ни у кого, кроме Аллаха.",
        repeat = 1,
        virtue = Virtue(
            "Whoever says this when leaving home, it is said to him: “You are guided, you are sufficed and you are protected,” and Shaytan turns away from him.",
            "Тому, кто скажет это, выходя из дома, говорится: «Ты наставлен на прямой путь, избавлен от забот и защищён», и шайтан отходит от него.",
            Source("Abu Dawud 5095, at-Tirmidhi 3426; sahih (al-Albani)", "Абу Дауд, 5095; ат-Тирмизи, 3426; достоверный (аль-Албани)"),
        ),
    )

    val comingHome = Dhikr(
        "moment-arriving", "بِسْمِ اللَّهِ\nالسَّلَامُ عَلَيْكُمْ",
        "Bismillah. As-salamu 'alaykum",
        "In the name of Allah. Peace be upon you — say it to those at home.",
        "С именем Аллаха. Мир вам — приветствуй домашних.",
        repeat = 1,
        virtue = Virtue(
            "“When a man enters his house and remembers Allah as he enters and when he eats, Shaytan says: there is no place for you to stay and no dinner.” And greet one another when you enter houses (an-Nur 24:61).",
            "«Когда человек входит в свой дом и поминает Аллаха при входе и во время еды, шайтан говорит: „Нет вам ни ночлега, ни ужина“». И приветствуйте друг друга, входя в дома (ан-Нур 24:61).",
            Source("Muslim 2018; An-Nur 24:61", "Муслим, 2018; Ан-Нур 24:61"),
        ),
    )

    val riding = Dhikr(
        "moment-riding",
        "بِسْمِ اللَّهِ، الْحَمْدُ لِلَّهِ، سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَٰذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ، وَإِنَّا إِلَىٰ رَبِّنَا لَمُنْقَلِبُونَ، الْحَمْدُ لِلَّهِ، الْحَمْدُ لِلَّهِ، الْحَمْدُ لِلَّهِ، اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، سُبْحَانَكَ اللَّهُمَّ إِنِّي ظَلَمْتُ نَفْسِي فَاغْفِرْ لِي، فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ",
        "Bismillah. Alhamdulillah. Subhanal-ladhi sakhkhara lana hadha wa ma kunna lahu muqrinin, wa inna ila rabbina lamunqalibun. Alhamdulillah, alhamdulillah, alhamdulillah. Allahu akbar, Allahu akbar, Allahu akbar. Subhanakallahumma inni dhalamtu nafsi faghfir li, fa-innahu la yaghfirudh-dhunuba illa ant.",
        "In the name of Allah. Praise be to Allah. Glory be to Him who has subjected this to us, and we could never have done it by ourselves, and to our Lord we will surely return. Praise be to Allah (3 times). Allah is the Greatest (3 times). Glory be to You, O Allah; I have wronged myself, so forgive me, for none forgives sins but You.",
        "С именем Аллаха. Хвала Аллаху. Пречист Тот, Кто подчинил нам это, ведь сами мы не смогли бы этого сделать, и, поистине, мы вернёмся к нашему Господу. Хвала Аллаху (3 раза). Аллах велик (3 раза). Пречист Ты, о Аллах! Поистине, я поступил несправедливо по отношению к самому себе, прости же меня, ибо никто не прощает грехов, кроме Тебя.",
        repeat = 1,
        virtue = Virtue(
            "Said by Ali when he mounted his riding animal; then he laughed and said the Prophet ﷺ had done the same, and said: “Your Lord marvels at His servant when he says ‘forgive me my sins’, knowing that none forgives sins but Him.” The verse is az-Zukhruf 43:13–14.",
            "Это сказал Али, садясь верхом, а потом засмеялся и сказал, что так делал Пророк ﷺ, который сказал: «Поистине, твой Господь удивляется Своему рабу, когда тот говорит: „Прости мне мои грехи“, — зная, что никто, кроме Него, не прощает грехов». Аят — аз-Зухруф 43:13–14.",
            Source("Abu Dawud 2602, at-Tirmidhi 3446; sahih (al-Albani)", "Абу Дауд, 2602; ат-Тирмизи, 3446; достоверный (аль-Албани)"),
        ),
    )
}

/** Before sleep, from the sunnah. Opened from the bedtime reminder or the main screen. */
object SleepAdhkar {
    private val TASBIH_FATIMA = Virtue(
        "The Prophet ﷺ taught Ali and Fatimah: when you go to bed, say SubhanAllah 33 times, Alhamdulillah 33 times and Allahu akbar 34 times — “that is better for you than a servant.”",
        "Пророк ﷺ научил Али и Фатиму: когда ляжете в постель, скажите „Субхана-Ллах“ 33 раза, „аль-хамду ли-Ллях“ 33 раза и „Аллаху акбар“ 34 раза — «это лучше для вас, чем слуга».",
        Source("al-Bukhari 6318, Muslim 2727", "аль-Бухари, 6318; Муслим, 2727"),
    )

    val list: List<Dhikr> by lazy {
        val kursi = Adhkar.byId("ayat-al-kursi")!!
        listOf(
            kursi.copy(
                virtue = Virtue(
                    "“When you go to bed, recite Ayat al-Kursi: a guardian from Allah will stay with you, and no devil will come near you until morning.”",
                    "«Когда ляжешь в постель, прочитай „Аят аль-Курси“: Аллах приставит к тебе хранителя, и шайтан не приблизится к тебе до утра».",
                    Source("al-Bukhari 5010", "аль-Бухари, 5010"),
                ),
            ),
            Dhikr(
                "baqarah-285-286",
                "آمَنَ الرَّسُولُ بِمَا أُنْزِلَ إِلَيْهِ مِنْ رَبِّهِ وَالْمُؤْمِنُونَ ۚ كُلٌّ آمَنَ بِاللَّهِ وَمَلَائِكَتِهِ وَكُتُبِهِ وَرُسُلِهِ لَا نُفَرِّقُ بَيْنَ أَحَدٍ مِنْ رُسُلِهِ ۚ وَقَالُوا سَمِعْنَا وَأَطَعْنَا ۖ غُفْرَانَكَ رَبَّنَا وَإِلَيْكَ الْمَصِيرُ ۝ لَا يُكَلِّفُ اللَّهُ نَفْسًا إِلَّا وُسْعَهَا ۚ لَهَا مَا كَسَبَتْ وَعَلَيْهَا مَا اكْتَسَبَتْ ۗ رَبَّنَا لَا تُؤَاخِذْنَا إِنْ نَسِينَا أَوْ أَخْطَأْنَا ۚ رَبَّنَا وَلَا تَحْمِلْ عَلَيْنَا إِصْرًا كَمَا حَمَلْتَهُ عَلَى الَّذِينَ مِنْ قَبْلِنَا ۚ رَبَّنَا وَلَا تُحَمِّلْنَا مَا لَا طَاقَةَ لَنَا بِهِ ۖ وَاعْفُ عَنَّا وَاغْفِرْ لَنَا وَارْحَمْنَا ۚ أَنْتَ مَوْلَانَا فَانْصُرْنَا عَلَى الْقَوْمِ الْكَافِرِينَ",
                "Amanar-rasulu bima unzila ilayhi mir-rabbihi wal-mu'minun. Kullun amana billahi wa mala'ikatihi wa kutubihi wa rusulih, la nufarriqu bayna ahadim-mir-rusulih. Wa qalu sami'na wa ata'na, ghufranaka rabbana wa ilaykal-masir. La yukallifullahu nafsan illa wus'aha, laha ma kasabat wa 'alayha maktasabat. Rabbana la tu'akhidhna in nasina aw akhta'na. Rabbana wa la tahmil 'alayna isran kama hamaltahu 'alal-ladhina min qablina. Rabbana wa la tuhammilna ma la taqata lana bih. Wa'fu 'anna, waghfir lana, warhamna. Anta mawlana fansurna 'alal-qawmil-kafirin.",
                "The Messenger has believed in what was revealed to him from his Lord, and so have the believers. All of them have believed in Allah, His angels, His books and His messengers: “We make no distinction between any of His messengers.” And they say: “We hear and we obey. Your forgiveness, our Lord, and to You is the final return.” Allah does not burden a soul beyond what it can bear. It gets the good it has earned, and bears the evil it has earned. “Our Lord, do not take us to task if we forget or make a mistake. Our Lord, do not place on us a burden like the one You placed on those before us. Our Lord, do not burden us with what we cannot bear. Pardon us, forgive us and have mercy on us. You are our Protector, so help us against the disbelieving people.” (Al-Baqarah 2:285–286)",
                "Посланник и верующие уверовали в то, что ниспослано ему от Господа. Все они уверовали в Аллаха, Его ангелов, Его Писания и Его посланников. Они говорят: «Мы не делаем различий между Его посланниками». Они говорят: «Слушаем и повинуемся! Прощения Твоего просим, Господь наш, и к Тебе предстоит прибытие». Аллах не возлагает на человека сверх его возможностей. Ему достанется то, что он приобрёл, и против него будет то, что он приобрёл. «Господь наш! Не наказывай нас, если мы забыли или ошиблись. Господь наш! Не возлагай на нас бремя, которое Ты возложил на наших предшественников. Господь наш! Не обременяй нас тем, что нам не по силам. Будь снисходителен к нам! Прости нас и помилуй! Ты — наш Покровитель. Помоги же нам одержать верх над неверующими людьми». (Аль-Бакара 2:285–286)",
                repeat = 1,
                virtue = Virtue(
                    "“Whoever recites the last two verses of Surat al-Baqarah at night, they will suffice him.”",
                    "«Тому, кто прочтёт ночью два последних аята суры „аль-Бакара“, их будет достаточно».",
                    Source("al-Bukhari 5009, Muslim 807", "аль-Бухари, 5009; Муслим, 807"),
                ),
            ),
            Dhikr(
                "three-quls",
                listOf("al-ikhlas", "al-falaq", "an-nas").joinToString("\n\n") { Adhkar.byId(it)!!.arabic },
                "Qul huwallahu ahad… · Qul a'udhu bi-rabbil-falaq… · Qul a'udhu bi-rabbin-nas…",
                "Cup your hands, blow into them lightly and recite Al-Ikhlas, Al-Falaq and An-Nas. Then wipe your hands over as much of your body as you can, starting with your head and face. Do this three times.",
                "Сложи ладони, слегка подуй в них и прочитай суры «Аль-Ихлас», «Аль-Фаляк» и «Ан-Нас». Затем оботри ладонями тело, сколько сможешь, начиная с головы и лица. Сделай так три раза.",
                repeat = 3,
                virtue = Virtue(
                    "What the Prophet ﷺ did every night when he went to bed.",
                    "Так Пророк ﷺ делал каждую ночь, ложась в постель.",
                    Source("al-Bukhari 5017", "аль-Бухари, 5017"),
                ),
            ),
            Dhikr("sleep-subhanallah", "سُبْحَانَ اللَّهِ", "SubhanAllah", "Glory be to Allah", "Пречист Аллах", repeat = 33, virtue = TASBIH_FATIMA),
            Dhikr("sleep-alhamdulillah", "الْحَمْدُ لِلَّهِ", "Alhamdulillah", "All praise is due to Allah", "Хвала Аллаху", repeat = 33, virtue = TASBIH_FATIMA),
            Dhikr("sleep-allahu-akbar", "اللَّهُ أَكْبَرُ", "Allahu akbar", "Allah is the Greatest", "Аллах велик", repeat = 34, virtue = TASBIH_FATIMA),
            Dhikr(
                "bismika-amutu", "بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا", "Bismika Allahumma amutu wa ahya",
                "In Your name, O Allah, I die and I live.", "С Твоим именем, о Аллах, я умираю и оживаю.",
                repeat = 1,
                virtue = Virtue(
                    "What the Prophet ﷺ said when he lay down to sleep.",
                    "Так говорил Пророк ﷺ, когда ложился спать.",
                    Source("al-Bukhari 6312, 6324", "аль-Бухари, 6312, 6324"),
                ),
            ),
        )
    }
}

/** A date in the Hijri (Umm al-Qura) calendar. [month] is 1 (Muharram) … 12 (Dhul Hijjah). */
data class HijriDate(val year: Int, val month: Int, val day: Int)

object Hijri {
    private val EN = listOf(
        "Muharram", "Safar", "Rabi' al-Awwal", "Rabi' al-Akhir", "Jumada al-Ula", "Jumada al-Akhirah",
        "Rajab", "Sha'ban", "Ramadan", "Shawwal", "Dhul Qa'dah", "Dhul Hijjah",
    )
    private val RU = listOf(
        "Мухаррам", "Сафар", "Раби аль-авваль", "Раби ас-сани", "Джумада аль-уля", "Джумада аль-ахира",
        "Раджаб", "Шаабан", "Рамадан", "Шавваль", "Зуль-када", "Зуль-хиджа",
    )

    /**
     * The Hijri date of [time]'s day. [offsetDays] (−2…+2, Settings) moves it to match local moon sighting,
     * since the Umm al-Qura calculation can differ by a day.
     */
    fun of(time: Long, offsetDays: Int): HijriDate {
        val c = IslamicCalendar()
        c.calculationType = IslamicCalendar.CalculationType.ISLAMIC_UMALQURA
        c.timeInMillis = time + offsetDays * 86_400_000L
        return HijriDate(c.get(IslamicCalendar.YEAR), c.get(IslamicCalendar.MONTH) + 1, c.get(IslamicCalendar.DAY_OF_MONTH))
    }

    fun today(store: Store) = of(System.currentTimeMillis(), store.hijriOffset)

    fun monthName(month: Int, language: TranslationLanguage) =
        (if (language == TranslationLanguage.RUSSIAN) RU else EN)[(month - 1).coerceIn(0, 11)]

    fun format(date: HijriDate, language: TranslationLanguage) =
        if (language == TranslationLanguage.RUSSIAN) "${date.day} ${monthName(date.month, language)} ${date.year} г. х."
        else "${date.day} ${monthName(date.month, language)} ${date.year} AH"
}

/** A special day or period in the Islamic year (or week). */
class SacredDay(
    val id: String,
    val english: String,
    val russian: String,
    /** What the sunnah is, with its virtue. */
    val noteEnglish: String,
    val noteRussian: String,
    val source: Source,
    /** A recommended fast: reminded the evening before (Settings → Islamic calendar). */
    val fast: Boolean = false,
    /** Days on which fasting is not allowed. */
    val noFasting: Boolean = false,
    /** Only for the "Mondays and Thursdays" setting. */
    val weekly: Boolean = false,
    /** For a run of days (white days, six of Shawwal): remind only before the first one. */
    val firstDayOnly: Boolean = false,
    val matches: (HijriDate, weekday: Int) -> Boolean,
) {
    fun name(language: TranslationLanguage) = if (language == TranslationLanguage.RUSSIAN) russian else english
    fun note(language: TranslationLanguage) = if (language == TranslationLanguage.RUSSIAN) noteRussian else noteEnglish
}

object IslamicCalendarDays {
    /** Shown on reminders during these days (about half the time). */
    val TAKBIR = Zikr(
        "special.takbir",
        "اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، لَا إِلَٰهَ إِلَّا اللَّهُ، وَاللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، وَلِلَّهِ الْحَمْدُ",
        "Allahu akbar, Allahu akbar, la ilaha illallah, wallahu akbar, Allahu akbar, wa lillahil-hamd",
        "Allah is the Greatest, Allah is the Greatest, there is no god but Allah; Allah is the Greatest, Allah is the Greatest, and all praise is for Allah.",
        "Аллах велик, Аллах велик, нет божества, кроме Аллаха; Аллах велик, Аллах велик, и хвала Аллаху.",
    )
    val TAKBIR_VIRTUE = Virtue(
        "The takbir of Ibn Mas'ud. In the ten days of Dhul Hijjah, Ibn Umar and Abu Hurayrah would go out to the market saying takbir, and the people said takbir with them.",
        "Такбир Ибн Мас‘уда. В десять дней зуль-хиджа Ибн Умар и Абу Хурайра выходили на рынок, произнося такбир, и люди произносили такбир вслед за ними.",
        Source(
            "Ibn Abi Shaybah, chain sahih (al-Albani, Irwa' al-Ghalil 3/125); al-Bukhari, Book of the Two Eids, before 969",
            "Ибн Аби Шейба, иснад достоверный (аль-Албани, «Ирва аль-галиль», 3/125); аль-Бухари, «Книга двух праздников», перед 969",
        ),
    )
    val ARAFAH_DUA = Zikr(
        "special.arafah",
        "لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ",
        "La ilaha illallahu wahdahu la sharika lah, lahul-mulku wa lahul-hamd, wa huwa 'ala kulli shay'in qadir",
        "There is no god but Allah alone, with no partner. His is the dominion and His is the praise, and He has power over all things.",
        "Нет божества, кроме одного лишь Аллаха, у Которого нет сотоварища. Ему принадлежит владычество, Ему хвала, и Он всё может.",
    )
    val ARAFAH_VIRTUE = Virtue(
        "“The best supplication is the supplication of the day of Arafah, and the best thing that I and the prophets before me have said is: La ilaha illallahu wahdahu la sharika lah…”",
        "«Лучшая мольба — мольба в день Арафа, и лучшее из того, что говорил я и пророки до меня: „Ля иляха илля-Ллаху вахдаху ля шарика лях…“».",
        Source("at-Tirmidhi 3585; hasan (al-Albani)", "ат-Тирмизи, 3585; хасан (аль-Албани)"),
    )
    val AFW_DUA = Zikr(
        "special.afw",
        "اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي",
        "Allahumma innaka 'afuwwun tuhibbul-'afwa fa'fu 'anni",
        "O Allah, You are Pardoning and You love to pardon, so pardon me.",
        "О Аллах, поистине, Ты — Прощающий, любишь прощать, так прости же меня.",
    )
    val AFW_VIRTUE = Virtue(
        "Aishah asked what to say if she knew which night is Laylat al-Qadr, and the Prophet ﷺ taught her this.",
        "Аиша спросила, что говорить, если она узнает, какая ночь — Ночь предопределения, и Пророк ﷺ научил её этим словам.",
        Source("at-Tirmidhi 3513, Ibn Majah 3850; sahih (al-Albani)", "ат-Тирмизи, 3513; Ибн Маджа, 3850; достоверный (аль-Албани)"),
    )

    private const val MONDAY = 0
    private const val THURSDAY = 3
    private const val FRIDAY = 4

    /** In order of importance: the first one that matches a day is its main one. */
    val all: List<SacredDay> = listOf(
        SacredDay(
            "arafah", "Day of Arafah", "День Арафа",
            "Fasting it expiates the sins of the past year and the coming year (for those not on Hajj). The best dua is on this day.",
            "Пост в этот день искупает грехи прошлого и будущего года (для тех, кто не в хадже). Лучшая мольба — в этот день.",
            Source("Muslim 1162; at-Tirmidhi 3585, hasan (al-Albani)", "Муслим, 1162; ат-Тирмизи, 3585, хасан (аль-Албани)"),
            fast = true,
        ) { d, _ -> d.month == 12 && d.day == 9 },
        SacredDay(
            "eid-adha", "Eid al-Adha", "Курбан-байрам",
            "Takbir, the Eid prayer and the sacrifice. No fasting on the day of Eid.",
            "Такбир, праздничная молитва и жертвоприношение. В день праздника не постятся.",
            Source("al-Bukhari 1990, Muslim 1137", "аль-Бухари, 1990; Муслим, 1137"),
            noFasting = true,
        ) { d, _ -> d.month == 12 && d.day == 10 },
        SacredDay(
            "tashriq", "Days of tashriq", "Дни ташрика",
            "“Days of eating, drinking and remembering Allah.” Takbir continues; no fasting.",
            "«Дни еды, питья и поминания Аллаха». Такбир продолжается; поститься нельзя.",
            Source("Muslim 1141", "Муслим, 1141"),
            noFasting = true,
        ) { d, _ -> d.month == 12 && d.day in 11..13 },
        SacredDay(
            "dhul-hijjah-ten", "The ten days of Dhul Hijjah", "Десять дней зуль-хиджа",
            "No days are better for good deeds than these. Say takbir often.",
            "Нет дней, в которые благие дела были бы лучше, чем в эти. Чаще произноси такбир.",
            Source("al-Bukhari 969 and the chapter before it", "аль-Бухари, 969, и глава перед ним"),
        ) { d, _ -> d.month == 12 && d.day in 1..8 },
        SacredDay(
            "eid-fitr", "Eid al-Fitr", "Ураза-байрам",
            "Takbir and the Eid prayer. No fasting on the day of Eid.",
            "Такбир и праздничная молитва. В день праздника не постятся.",
            Source("Al-Baqarah 2:185; al-Bukhari 1990, Muslim 1137", "Аль-Бакара 2:185; аль-Бухари, 1990; Муслим, 1137"),
            noFasting = true,
        ) { d, _ -> d.month == 10 && d.day == 1 },
        SacredDay(
            "ramadan-last-ten", "The last ten nights of Ramadan", "Последние десять ночей Рамадана",
            "Seek Laylat al-Qadr in the odd nights of the last ten. It is better than a thousand months.",
            "Ищите Ночь предопределения в нечётные ночи последней десятки. Она лучше тысячи месяцев.",
            Source("al-Bukhari 2017; Al-Qadr 97:3", "аль-Бухари, 2017; Аль-Кадр 97:3"),
        ) { d, _ -> d.month == 9 && d.day >= 21 },
        SacredDay(
            "ramadan", "Ramadan", "Рамадан",
            "The month in which the Qur'an was revealed. “Whoever fasts Ramadan out of faith and hoping for reward, his past sins are forgiven.”",
            "Месяц, в который был ниспослан Коран. «Тому, кто постился в Рамадан с верой и надеждой на награду, простятся прежние грехи».",
            Source("Al-Baqarah 2:185; al-Bukhari 38, Muslim 760", "Аль-Бакара 2:185; аль-Бухари, 38; Муслим, 760"),
        ) { d, _ -> d.month == 9 },
        SacredDay(
            "tasua", "Tasu'a (9 Muharram)", "Тасу‘а (9 мухаррама)",
            "The Prophet ﷺ intended to fast the ninth together with Ashura.",
            "Пророк ﷺ собирался поститься девятого числа вместе с Ашурой.",
            Source("Muslim 1134", "Муслим, 1134"),
            fast = true,
        ) { d, _ -> d.month == 1 && d.day == 9 },
        SacredDay(
            "ashura", "Ashura (10 Muharram)", "Ашура (10 мухаррама)",
            "Fasting it expiates the sins of the past year.",
            "Пост в этот день искупает грехи прошлого года.",
            Source("Muslim 1162", "Муслим, 1162"),
            fast = true,
        ) { d, _ -> d.month == 1 && d.day == 10 },
        SacredDay(
            "shawwal-six", "Six days of Shawwal", "Шесть дней шавваля",
            "“Whoever fasts Ramadan and follows it with six days of Shawwal, it is as if he fasted the whole year.”",
            "«Кто постился в Рамадан, а затем добавил к нему шесть дней шавваля, тот словно постился весь год».",
            Source("Muslim 1164", "Муслим, 1164"),
            fast = true, firstDayOnly = true,
        ) { d, _ -> d.month == 10 && d.day >= 2 },
        SacredDay(
            "muharram", "Muharram, the month of Allah", "Мухаррам — месяц Аллаха",
            "“The best fasting after Ramadan is in Allah's month, Muharram.”",
            "«Лучший пост после Рамадана — в месяц Аллаха мухаррам».",
            Source("Muslim 1163", "Муслим, 1163"),
        ) { d, _ -> d.month == 1 },
        SacredDay(
            "white-days", "The white days", "Белые дни",
            "Fasting three days every month is like fasting all year; the Prophet ﷺ named the 13th, 14th and 15th.",
            "Пост трёх дней каждого месяца подобен посту весь год; Пророк ﷺ назвал 13-е, 14-е и 15-е числа.",
            Source("al-Bukhari 1981, Muslim 721; at-Tirmidhi 761, hasan (al-Albani)", "аль-Бухари, 1981; Муслим, 721; ат-Тирмизи, 761, хасан (аль-Албани)"),
            fast = true, firstDayOnly = true,
        ) { d, _ -> d.day in 13..15 && d.month != 9 && d.month != 12 },
        SacredDay(
            "monday-thursday", "Monday and Thursday", "Понедельник и четверг",
            "“Deeds are presented on Monday and Thursday, and I love that my deeds are presented while I am fasting.”",
            "«Деяния представляются в понедельник и четверг, и я люблю, чтобы мои деяния представлялись, когда я пощусь».",
            Source("at-Tirmidhi 747; sahih (al-Albani)", "ат-Тирмизи, 747; достоверный (аль-Албани)"),
            fast = true, weekly = true,
        ) { d, w -> (w == MONDAY || w == THURSDAY) && d.month != 9 },
        SacredDay(
            "friday", "Friday", "Пятница",
            "Send many blessings upon the Prophet ﷺ, and read Surat al-Kahf.",
            "Почаще благословляй Пророка ﷺ и прочитай суру «Аль-Кахф».",
            Source("Abu Dawud 1047; al-Hakim — both sahih (al-Albani, Sahih al-Jami' 6470)", "Абу Дауд, 1047; аль-Хаким — оба достоверны (аль-Албани, «Сахих аль-джами‘», 6470)"),
            weekly = true,
        ) { _, w -> w == FRIDAY },
    )

    /** Monday = 0 … Sunday = 6, like QuietPeriod. */
    private fun weekday(time: Long) = QuietPeriod.mondayIndex(Calendar.getInstance().apply { timeInMillis = time })

    /** The special days that [time] falls on, most important first. Weekly ones only if [weekly]. */
    fun on(time: Long, offsetDays: Int, weekly: Boolean = true): List<SacredDay> {
        val date = Hijri.of(time, offsetDays)
        val w = weekday(time)
        val days = all.filter { it.matches(date, w) && (weekly || !it.weekly) }
        // No recommended fast on a day when fasting isn't allowed (e.g. a Monday that is Eid).
        return if (days.any { it.noFasting }) days.filter { !it.fast } else days
    }

    /** The recommended fast tomorrow, if any (for the evening reminder). */
    fun fastTomorrow(store: Store, now: Long = System.currentTimeMillis()): SacredDay? {
        val tomorrow = now + 86_400_000L
        val today = on(now, store.hijriOffset)
        return on(tomorrow, store.hijriOffset).firstOrNull {
            it.fast && (!it.weekly || store.mondayThursday) && !(it.firstDayOnly && it in today)
        }
    }

    /** The next special days (one per period), starting today, for the main screen. Each with days from today. */
    fun upcoming(store: Store, count: Int, now: Long = System.currentTimeMillis()): List<Pair<SacredDay, Int>> {
        val result = mutableListOf<Pair<SacredDay, Int>>()
        val seen = mutableSetOf<String>()
        for (i in 0 until 400) {
            for (day in on(now + i * 86_400_000L, store.hijriOffset, weekly = false)) {
                if (day.id in seen) continue
                seen += day.id
                result += day to i
            }
            if (result.size >= count) break
        }
        return result.take(count)
    }

    /** A zikr that suits today (takbir, the Arafah dua, the 'afw dua), or null. */
    fun specialZikr(store: Store, now: Long = System.currentTimeMillis()): Pair<Zikr, Virtue>? {
        val date = Hijri.of(now, store.hijriOffset)
        return when {
            date.month == 12 && date.day == 9 -> if (kotlin.random.Random.nextBoolean()) ARAFAH_DUA to ARAFAH_VIRTUE else TAKBIR to TAKBIR_VIRTUE
            date.month == 12 && date.day in 1..13 -> TAKBIR to TAKBIR_VIRTUE
            date.month == 10 && date.day == 1 -> TAKBIR to TAKBIR_VIRTUE
            date.month == 9 && date.day >= 21 -> AFW_DUA to AFW_VIRTUE
            else -> null
        }
    }

    val specialZikrs = listOf(TAKBIR, ARAFAH_DUA, AFW_DUA)
    val specialVirtues = listOf(TAKBIR_VIRTUE, ARAFAH_VIRTUE, AFW_VIRTUE)

    fun virtueOf(zikrId: String): Virtue? = specialZikrs.indexOfFirst { it.id == zikrId }.takeIf { it >= 0 }?.let { specialVirtues[it] }
}
