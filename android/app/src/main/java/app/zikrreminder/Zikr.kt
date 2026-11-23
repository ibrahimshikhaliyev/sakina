package app.zikrreminder

import org.json.JSONObject
import java.util.UUID

/** The app's language: the whole interface plus each zikr's meaning. */
enum class TranslationLanguage(val code: String, val displayName: String) {
    ENGLISH("en", "English"),
    RUSSIAN("ru", "Русский");

    /** All interface text in this language. */
    val s: Strings
        get() = when (this) {
            ENGLISH -> En
            RUSSIAN -> Ru
        }

    companion object {
        fun fromCode(code: String?): TranslationLanguage? = entries.firstOrNull { it.code == code }
    }
}

/**
 * One zikr. Built-in zikr have fixed ids starting with "builtin."; zikr you add get a random UUID.
 * Saved as the same JSON as the Mac app (id, arabic, transliteration, english, russian).
 */
data class Zikr(
    val id: String = UUID.randomUUID().toString(),
    val arabic: String,
    val transliteration: String,
    val english: String,
    val russian: String,
) {
    val isBuiltIn: Boolean get() = id.startsWith("builtin.")

    /** The meaning in the chosen language, or in the other language if that one is empty. */
    fun meaning(language: TranslationLanguage): String {
        val (preferred, fallback) = when (language) {
            TranslationLanguage.ENGLISH -> english to russian
            TranslationLanguage.RUSSIAN -> russian to english
        }
        return preferred.ifEmpty { fallback }
    }

    fun toJson(): JSONObject = JSONObject()
        .put("id", id)
        .put("arabic", arabic)
        .put("transliteration", transliteration)
        .put("english", english)
        .put("russian", russian)

    companion object {
        fun fromJson(json: JSONObject) = Zikr(
            id = json.getString("id"),
            arabic = json.optString("arabic"),
            transliteration = json.optString("transliteration"),
            english = json.optString("english"),
            russian = json.optString("russian"),
        )
    }
}

object ZikrLibrary {
    /** The zikr that come with the app (same ids and text as the Mac app). */
    val builtIn: List<Zikr> = listOf(
        Zikr("builtin.subhanallah", "سُبْحَانَ اللَّهِ", "SubhanAllah",
            "Glory be to Allah", "Пречист Аллах"),
        Zikr("builtin.alhamdulillah", "الْحَمْدُ لِلَّهِ", "Alhamdulillah",
            "All praise is due to Allah", "Хвала Аллаху"),
        Zikr("builtin.allahu-akbar", "اللَّهُ أَكْبَرُ", "Allahu Akbar",
            "Allah is the Greatest", "Аллах Велик"),
        Zikr("builtin.la-ilaha-illallah", "لَا إِلَٰهَ إِلَّا اللَّهُ", "La ilaha illallah",
            "There is no god but Allah", "Нет божества, кроме Аллаха"),
        Zikr("builtin.astaghfirullah", "أَسْتَغْفِرُ اللَّهَ", "Astaghfirullah",
            "I seek forgiveness from Allah", "Прошу прощения у Аллаха"),
        Zikr("builtin.subhanallahi-wa-bihamdihi", "سُبْحَانَ اللَّهِ وَبِحَمْدِهِ", "SubhanAllahi wa bihamdihi",
            "Glory be to Allah and praise be to Him", "Пречист Аллах и хвала Ему"),
        Zikr("builtin.subhanallahil-azim", "سُبْحَانَ اللَّهِ الْعَظِيمِ", "SubhanAllahil-Azim",
            "Glory be to Allah, the Magnificent", "Пречист Аллах Великий"),
        Zikr("builtin.la-hawla", "لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ", "La hawla wa la quwwata illa billah",
            "There is no power nor strength except with Allah", "Нет силы и мощи ни у кого, кроме Аллаха"),
        Zikr("builtin.salawat", "اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ", "Allahumma salli 'ala Muhammad",
            "O Allah, send blessings upon Muhammad", "О Аллах, благослови Мухаммада"),
        Zikr("builtin.hasbunallah", "حَسْبُنَا اللَّهُ وَنِعْمَ الْوَكِيلُ", "Hasbunallahu wa ni'mal wakil",
            "Allah is sufficient for us, and He is the best Disposer of affairs",
            "Нам достаточно Аллаха, и как прекрасен Он как Попечитель"),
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
