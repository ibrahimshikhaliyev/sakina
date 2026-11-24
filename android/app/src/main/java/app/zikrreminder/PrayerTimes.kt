package app.zikrreminder

import java.util.Calendar
import java.util.TimeZone
import kotlin.math.abs
import kotlin.math.acos
import kotlin.math.asin
import kotlin.math.atan
import kotlin.math.atan2
import kotlin.math.cos
import kotlin.math.floor
import kotlin.math.roundToLong
import kotlin.math.sin
import kotlin.math.tan

/**
 * Calculation methods. Angles are the sun's depression below the horizon for Fajr / Isha
 * (and Maghrib where a method uses an angle instead of sunset).
 */
enum class PrayerMethod(
    val fajrAngle: Double,
    val ishaAngle: Double?,
    val ishaMinutesAfterMaghrib: Int?,
    val maghribAngle: Double?,
    val english: String,
    val russian: String,
    val azerbaijani: String,
    val turkish: String,
) {
    MWL(18.0, 17.0, null, null, "Muslim World League", "Всемирная исламская лига", "Dünya Müsəlman Liqası", "Dünya Müslüman Birliği"),
    RUSSIA(16.0, 15.0, null, null, "Russia (Spiritual Administration of Muslims)", "Россия (Духовное управление мусульман)",
        "Rusiya (Müsəlmanların Dini İdarəsi)", "Rusya (Müslümanlar Dini İdaresi)"),
    TURKEY(18.0, 17.0, null, null, "Turkey (Diyanet)", "Турция (Диянет)", "Türkiyə (Diyanət)", "Türkiye (Diyanet)"),
    ISNA(15.0, 15.0, null, null, "North America (ISNA)", "Северная Америка (ISNA)", "Şimali Amerika (ISNA)", "Kuzey Amerika (ISNA)"),
    EGYPT(19.5, 17.5, null, null, "Egypt", "Египет", "Misir", "Mısır"),
    MAKKAH(18.5, null, 90, null, "Umm al-Qura, Makkah", "Умм аль-Кура, Мекка", "Ümmül-Qura, Məkkə", "Ümmü'l-Kurâ, Mekke"),
    KARACHI(18.0, 18.0, null, null, "Karachi", "Карачи", "Karaçi", "Karaçi"),
    TEHRAN(17.7, 14.0, null, 4.5, "Tehran", "Тегеран", "Tehran", "Tahran"),
    JAFARI(16.0, 14.0, null, 4.0, "Shia Ithna-Ashari (Jafari)", "Шиитский (Джафари)", "Şiə İsna-əşəri (Cəfəri)", "Şii İsnaaşeri (Caferi)");

    fun displayName(language: TranslationLanguage) = language.pick(english, russian, azerbaijani, turkish)
}

/**
 * Prayer times from latitude/longitude, using the well-known PrayTimes.org formulas
 * (sun declination and equation of time), with the "angle-based" rule for high latitudes.
 * Everything is calculated on the phone; no internet is needed.
 */
object PrayerTimes {
    const val FAJR = 0
    const val SUNRISE = 1
    const val DHUHR = 2
    const val ASR = 3
    const val MAGHRIB = 4
    const val ISHA = 5

    /** The five prayers (not sunrise). */
    val PRAYERS = listOf(FAJR, DHUHR, ASR, MAGHRIB, ISHA)

    private fun dsin(d: Double) = sin(Math.toRadians(d))
    private fun dcos(d: Double) = cos(Math.toRadians(d))
    private fun dtan(d: Double) = tan(Math.toRadians(d))
    private fun darcsin(x: Double) = Math.toDegrees(asin(x))
    private fun darccos(x: Double) = Math.toDegrees(acos(x))
    private fun darctan2(y: Double, x: Double) = Math.toDegrees(atan2(y, x))
    private fun darccot(x: Double) = Math.toDegrees(atan(1 / x))
    private fun fix(a: Double, b: Double): Double {
        val r = a - b * floor(a / b)
        return if (r < 0) r + b else r
    }
    private fun fixAngle(a: Double) = fix(a, 360.0)
    private fun fixHour(a: Double) = fix(a, 24.0)

    private fun julian(year: Int, month: Int, day: Int): Double {
        var y = year
        var m = month
        if (m <= 2) { y -= 1; m += 12 }
        val a = floor(y / 100.0)
        val b = 2 - a + floor(a / 4)
        return floor(365.25 * (y + 4716)) + floor(30.6001 * (m + 1)) + day + b - 1524.5
    }

    /** Sun declination and equation of time for a Julian date. */
    private fun sun(jd: Double): Pair<Double, Double> {
        val d = jd - 2451545.0
        val g = fixAngle(357.529 + 0.98560028 * d)
        val q = fixAngle(280.459 + 0.98564736 * d)
        val l = fixAngle(q + 1.915 * dsin(g) + 0.020 * dsin(2 * g))
        val e = 23.439 - 0.00000036 * d
        val ra = darctan2(dcos(e) * dsin(l), dcos(l)) / 15
        val equation = q / 15 - fixHour(ra)
        val declination = darcsin(dsin(e) * dsin(l))
        return declination to equation
    }

    /**
     * Times for the local day that contains [dayMillis], as epoch milliseconds, indexed by
     * [FAJR], [SUNRISE], [DHUHR], [ASR], [MAGHRIB], [ISHA].
     */
    fun forDay(lat: Double, lng: Double, dayMillis: Long, method: PrayerMethod, hanafi: Boolean): LongArray {
        val cal = Calendar.getInstance().apply { timeInMillis = dayMillis }
        val midnight = QuietPeriod.at(dayMillis, 0, 0)
        val jDate = julian(cal.get(Calendar.YEAR), cal.get(Calendar.MONTH) + 1, cal.get(Calendar.DAY_OF_MONTH)) - lng / (15 * 24.0)
        val timezone = TimeZone.getDefault().getOffset(midnight + 12 * 3_600_000L) / 3_600_000.0

        fun midDay(t: Double) = fixHour(12 - sun(jDate + t).second)
        fun sunAngleTime(angle: Double, t: Double, beforeNoon: Boolean): Double {
            val decl = sun(jDate + t).first
            val x = (-dsin(angle) - dsin(decl) * dsin(lat)) / (dcos(decl) * dcos(lat))
            if (x < -1 || x > 1) return Double.NaN // the sun never reaches this angle today
            val diff = darccos(x) / 15
            return midDay(t) + if (beforeNoon) -diff else diff
        }
        fun asrTime(factor: Double, t: Double): Double {
            val decl = sun(jDate + t).first
            return sunAngleTime(-darccot(factor + dtan(abs(lat - decl))), t, beforeNoon = false)
        }

        val riseSet = 0.833
        // First guesses in hours, converted to a fraction of the day.
        var fajr = sunAngleTime(method.fajrAngle, 5 / 24.0, true)
        var sunrise = sunAngleTime(riseSet, 6 / 24.0, true)
        var dhuhr = midDay(12 / 24.0)
        var asr = asrTime(if (hanafi) 2.0 else 1.0, 13 / 24.0)
        var sunset = sunAngleTime(riseSet, 18 / 24.0, false)
        var maghrib = method.maghribAngle?.let { sunAngleTime(it, 18 / 24.0, false) } ?: sunset
        var isha = method.ishaAngle?.let { sunAngleTime(it, 18 / 24.0, false) } ?: Double.NaN

        // From solar time to local clock time.
        val adjust = timezone - lng / 15
        fajr += adjust; sunrise += adjust; dhuhr += adjust; asr += adjust
        sunset += adjust; maghrib += adjust; isha += adjust

        // High latitudes: if twilight never ends (or lasts too long), use a portion of the night.
        val night = fixHour(sunrise - sunset)
        fun highLat(time: Double, base: Double, angle: Double, beforeBase: Boolean): Double {
            val portion = angle / 60.0 * night
            val diff = if (beforeBase) fixHour(base - time) else fixHour(time - base)
            return if (time.isNaN() || diff > portion) base + if (beforeBase) -portion else portion else time
        }
        fajr = highLat(fajr, sunrise, method.fajrAngle, true)
        method.ishaAngle?.let { isha = highLat(isha, sunset, it, false) }
        method.maghribAngle?.let { maghrib = highLat(maghrib, sunset, it, false) }
        method.ishaMinutesAfterMaghrib?.let { isha = maghrib + it / 60.0 }

        return doubleArrayOf(fajr, sunrise, dhuhr, asr, maghrib, isha)
            .map { midnight + (it * 60).roundToLong() * 60_000L }
            .toLongArray()
    }

    /** Today's times for the saved location, or null if no location is set. */
    fun today(store: Store, now: Long = System.currentTimeMillis()): LongArray? =
        if (store.hasLocation) forDay(store.prayerLat, store.prayerLon, now, store.prayerMethod, store.asrHanafi) else null
}
