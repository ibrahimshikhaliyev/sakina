package app.zikrreminder

import org.json.JSONObject
import java.util.Locale
import java.util.UUID

/** The app's language: the whole interface plus each zikr's meaning. */
enum class TranslationLanguage(val code: String, val displayName: String) {
    ENGLISH("en", "English"),
    RUSSIAN("ru", "Русский"),
    AZERBAIJANI("az", "Azərbaycanca"),
    TURKISH("tr", "Türkçe");

    /** All interface text in this language. */
    val s: Strings
        get() = when (this) {
            ENGLISH -> En
            RUSSIAN -> Ru
            AZERBAIJANI -> Az
            TURKISH -> Tr
        }

    /** For dates, numbers and upper case (Turkish and Azerbaijani i → İ). */
    val locale: Locale get() = Locale.forLanguageTag(code)

    /** The text in this language, from one given per language. */
    fun <T> pick(english: T, russian: T, azerbaijani: T, turkish: T): T = when (this) {
        ENGLISH -> english
        RUSSIAN -> russian
        AZERBAIJANI -> azerbaijani
        TURKISH -> turkish
    }

    /** Where to look when a text you typed has no version in this language: the closest language first. */
    val fallbacks: List<TranslationLanguage>
        get() = when (this) {
            ENGLISH -> listOf(ENGLISH, RUSSIAN, TURKISH, AZERBAIJANI)
            RUSSIAN -> listOf(RUSSIAN, ENGLISH, AZERBAIJANI, TURKISH)
            AZERBAIJANI -> listOf(AZERBAIJANI, TURKISH, ENGLISH, RUSSIAN)
            TURKISH -> listOf(TURKISH, AZERBAIJANI, ENGLISH, RUSSIAN)
        }

    companion object {
        fun fromCode(code: String?): TranslationLanguage? = entries.firstOrNull { it.code == code }
    }
}

/**
 * One zikr. Built-in zikr have fixed ids starting with "builtin."; zikr you add get a random UUID.
 * Saved as the same JSON as the Mac app (id, arabic, transliteration, english, russian), plus azerbaijani and
 * turkish, which the Mac app ignores.
 */
data class Zikr(
    val id: String = UUID.randomUUID().toString(),
    val arabic: String,
    val transliteration: String,
    val english: String,
    val russian: String,
    val azerbaijani: String,
    val turkish: String,
) {
    val isBuiltIn: Boolean get() = id.startsWith("builtin.")

    /** The meaning typed for [language] (may be empty). */
    fun meaningOnly(language: TranslationLanguage): String = language.pick(english, russian, azerbaijani, turkish)

    /** The languages it has a meaning in (all four for built-in zikr, those you typed for yours), or all if none. */
    val languages: List<TranslationLanguage>
        get() = TranslationLanguage.entries.filter { meaningOnly(it).isNotEmpty() }.ifEmpty { TranslationLanguage.entries }

    /** The meaning in the chosen language, or in the closest language that has one. */
    fun meaning(language: TranslationLanguage): String =
        language.fallbacks.firstNotNullOfOrNull { meaningOnly(it).ifEmpty { null } } ?: ""

    fun toJson(): JSONObject = JSONObject()
        .put("id", id)
        .put("arabic", arabic)
        .put("transliteration", transliteration)
        .put("english", english)
        .put("russian", russian)
        .put("azerbaijani", azerbaijani)
        .put("turkish", turkish)

    companion object {
        fun fromJson(json: JSONObject) = Zikr(
            id = json.getString("id"),
            arabic = json.optString("arabic"),
            transliteration = json.optString("transliteration"),
            english = json.optString("english"),
            russian = json.optString("russian"),
            azerbaijani = json.optString("azerbaijani"),
            turkish = json.optString("turkish"),
        )
    }
}

object ZikrLibrary {
    /** The zikr that come with the app (same ids and text as the Mac app; the Mac app has no Azerbaijani or Turkish). */
    val builtIn: List<Zikr> = listOf(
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
    )

    const val SALAWAT_ID = "builtin.salawat"

    /** A random zikr from [pool], never the same one twice in a row. */
    fun random(pool: List<Zikr>, excludingId: String?): Zikr =
        pool.filter { it.id != excludingId }.randomOrNull() ?: pool.firstOrNull() ?: builtIn.first()

    /**
     * The next reminder's zikr. On special days (takbir in Dhul Hijjah…) and on Fridays (salawat), if enabled,
     * that zikr comes up about half the time.
     */
    fun pick(store: Store): Zikr {
        if (store.specialZikr) {
            val special = IslamicCalendarDays.specialZikr(store)?.first
            if (special != null && store.lastZikrId != special.id && kotlin.random.Random.nextBoolean()) return special
        }
        val pool = store.activeZikrs
        val salawat = pool.firstOrNull { it.id == SALAWAT_ID }
        val isFriday = java.util.Calendar.getInstance().get(java.util.Calendar.DAY_OF_WEEK) == java.util.Calendar.FRIDAY
        if (store.fridaySalawat && isFriday && salawat != null && store.lastZikrId != SALAWAT_ID &&
            kotlin.random.Random.nextBoolean()
        ) {
            return salawat
        }
        return random(pool, store.lastZikrId)
    }
}
