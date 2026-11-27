package app.zikrreminder

import android.content.Context
import android.content.SharedPreferences
import org.json.JSONArray
import org.json.JSONObject
import java.util.Calendar
import java.util.Locale
import kotlin.random.Random

enum class AlertStyle { SOUND, VIBRATE, SILENT }

/**
 * A daily period with no reminders, e.g. work 08:00–17:00 on weekdays.
 * [days] is a bit mask, Monday = bit 0 … Sunday = bit 6. [start]/[end] are minutes after midnight;
 * if end < start the period runs overnight and belongs to the day it starts.
 */
data class QuietPeriod(val enabled: Boolean, val days: Int, val start: Int, val end: Int) {
    fun isDayOn(mondayIndex: Int) = (days and (1 shl ((mondayIndex + 7) % 7))) != 0

    fun encode() = "${if (enabled) 1 else 0},$days,$start,$end"

    /** If [time] is inside this period, the moment it ends; otherwise null. */
    fun endIfInside(time: Long): Long? {
        if (!enabled || days == 0 || start == end) return null
        val cal = Calendar.getInstance().apply { timeInMillis = time }
        val minute = cal.get(Calendar.HOUR_OF_DAY) * 60 + cal.get(Calendar.MINUTE)
        val today = mondayIndex(cal)
        return if (start < end) {
            if (isDayOn(today) && minute >= start && minute < end) at(time, 0, end) else null
        } else when {
            isDayOn(today) && minute >= start -> at(time, 1, end)
            isDayOn(today - 1) && minute < end -> at(time, 0, end)
            else -> null
        }
    }

    companion object {
        fun decode(text: String?, fallback: QuietPeriod): QuietPeriod {
            val parts = text?.split(",")?.mapNotNull { it.toIntOrNull() } ?: return fallback
            if (parts.size != 4) return fallback
            return QuietPeriod(parts[0] == 1, parts[1], parts[2], parts[3])
        }

        fun mondayIndex(cal: Calendar) = (cal.get(Calendar.DAY_OF_WEEK) + 5) % 7

        /** Local time [daysAhead] days after the day of [time], at [minute] after midnight. */
        fun at(time: Long, daysAhead: Int, minute: Int): Long = Calendar.getInstance().apply {
            timeInMillis = time
            set(Calendar.HOUR_OF_DAY, 0); set(Calendar.MINUTE, 0); set(Calendar.SECOND, 0); set(Calendar.MILLISECOND, 0)
            add(Calendar.DAY_OF_YEAR, daysAhead)
            add(Calendar.MINUTE, minute)
        }.timeInMillis

        val DEFAULT_WORK = QuietPeriod(true, 0b0011111, 8 * 60, 17 * 60) // Mon–Fri 08:00–17:00
        val DEFAULT_SLEEP = QuietPeriod(true, 0b1111111, 23 * 60, 6 * 60) // every night 23:00–06:00
    }
}

/** Settings, counts, history and your own zikr, saved on the phone in SharedPreferences. */
class Store(context: Context) {
    private val prefs: SharedPreferences =
        context.applicationContext.getSharedPreferences("zikr", Context.MODE_PRIVATE)

    fun addListener(listener: SharedPreferences.OnSharedPreferenceChangeListener) =
        prefs.registerOnSharedPreferenceChangeListener(listener)

    fun removeListener(listener: SharedPreferences.OnSharedPreferenceChangeListener) =
        prefs.unregisterOnSharedPreferenceChangeListener(listener)

    private fun putInt(key: String, value: Int) = prefs.edit().putInt(key, value).apply()
    private fun putBool(key: String, value: Boolean) = prefs.edit().putBoolean(key, value).apply()
    private fun putString(key: String, value: String?) = prefs.edit().putString(key, value).apply()
    private fun putLong(key: String, value: Long) = prefs.edit().putLong(key, value).apply()

    // MARK: Language

    /** Defaults to the phone's language when the app has it (Russian, Azerbaijani, Turkish), otherwise English. */
    var translationLanguage: TranslationLanguage
        get() = TranslationLanguage.fromCode(prefs.getString(KEY_LANGUAGE, null))
            ?: TranslationLanguage.fromCode(Locale.getDefault().language) ?: TranslationLanguage.ENGLISH
        set(value) = putString(KEY_LANGUAGE, value.code)

    /** Interface text in the chosen language. */
    val s: Strings get() = translationLanguage.s

    /** Colour theme (Settings → Appearance). Night & Gold is the default. */
    var appTheme: AppTheme
        get() = prefs.getString(KEY_THEME, null)?.let { runCatching { AppTheme.valueOf(it) }.getOrNull() } ?: AppTheme.NIGHT
        set(value) = putString(KEY_THEME, value.name)

    /**
     * Once, when the Night & Gold design arrived: switch to the Night theme, whatever was chosen before.
     * Another theme can still be picked in Settings → Appearance afterwards. True if it switched.
     */
    fun adoptNightGoldOnce(): Boolean {
        if (prefs.getBoolean(KEY_NIGHT_GOLD, false)) return false
        val switched = appTheme != AppTheme.NIGHT
        prefs.edit().putBoolean(KEY_NIGHT_GOLD, true).putString(KEY_THEME, AppTheme.NIGHT.name).commit()
        return switched
    }

    // MARK: Reminder settings

    var intervalMinutes: Int
        get() = prefs.getInt(KEY_INTERVAL, 1).coerceAtLeast(1)
        set(value) = putInt(KEY_INTERVAL, value)

    /** Random 5–15 minutes between reminders instead of [intervalMinutes]. */
    var randomInterval: Boolean
        get() = prefs.getBoolean(KEY_RANDOM, false)
        set(value) = putBool(KEY_RANDOM, value)

    /** The wait before the next reminder: ×2 or ×3 while the fatigue guard has backed off. */
    fun nextIntervalMillis(): Long {
        val base = if (randomInterval) Random.nextLong(5, 16) * 60_000L else intervalMinutes * 60_000L
        return base * (1 + fatigueLevel)
    }

    /**
     * The interval while the phone is locked (homework, work, time with family), longer or shorter than the
     * usual one. 0 = the usual interval. Until it's chosen: 30 minutes if the usual interval is shorter, otherwise
     * the usual one, so it never brings more reminders by itself.
     */
    var lockedIntervalMinutes: Int
        get() = if (prefs.contains(KEY_LOCKED_INTERVAL)) prefs.getInt(KEY_LOCKED_INTERVAL, 0).coerceAtLeast(0)
        else if (randomInterval || intervalMinutes < 30) 30 else 0
        set(value) = putInt(KEY_LOCKED_INTERVAL, value)

    /** The time between reminders while the phone is locked (×2 or ×3 like the usual one), or 0 for the usual. */
    fun lockedGapMillis(): Long = lockedIntervalMinutes * 60_000L * (1 + fatigueLevel)

    /** When a reminder is next allowed while the phone is locked: one locked interval after the last one. */
    fun lockedDue(now: Long): Long = minOf(lastReminderAt, now) + lockedGapMillis()

    // MARK: Fatigue guard

    /** Remind less often after several unanswered reminders in a row (Settings → Reminders). */
    var lessWhenBusy: Boolean
        get() = prefs.getBoolean(KEY_LESS_WHEN_BUSY, true)
        set(value) {
            putBool(KEY_LESS_WHEN_BUSY, value)
            if (!value) resetFatigue()
        }

    /** 0 = normal, 1 = intervals ×2, 2 = ×3. Starts at 0 every day. */
    val fatigueLevel: Int
        get() = if (lessWhenBusy && prefs.getString(KEY_FATIGUE_DAY, null) == dayKey()) prefs.getInt(KEY_FATIGUE_LEVEL, 0) else 0

    /**
     * A reminder went unanswered (skipped, swiped away or replaced by the next one).
     * Three in a row: remind half as often; three more: a third as often. Returns true if it just backed off.
     */
    fun noteUnanswered(): Boolean {
        if (!lessWhenBusy) return false
        val today = prefs.getString(KEY_FATIGUE_DAY, null) == dayKey()
        var level = if (today) prefs.getInt(KEY_FATIGUE_LEVEL, 0) else 0
        var missed = (if (today) prefs.getInt(KEY_FATIGUE_MISSED, 0) else 0) + 1
        var backedOff = false
        if (missed >= FATIGUE_STEP && level < FATIGUE_MAX) {
            level++
            missed = 0
            backedOff = true
        }
        prefs.edit().putString(KEY_FATIGUE_DAY, dayKey()).putInt(KEY_FATIGUE_LEVEL, level).putInt(KEY_FATIGUE_MISSED, missed).apply()
        return backedOff
    }

    /** Готово: back to normal straight away. */
    fun resetFatigue() {
        prefs.edit().putString(KEY_FATIGUE_DAY, dayKey()).putInt(KEY_FATIGUE_LEVEL, 0).putInt(KEY_FATIGUE_MISSED, 0).apply()
    }

    // MARK: Virtues and special days

    /** A rotating virtue (hadith or verse, with its source) under each reminder. */
    var showVirtues: Boolean
        get() = prefs.getBoolean(KEY_SHOW_VIRTUES, true)
        set(value) = putBool(KEY_SHOW_VIRTUES, value)

    /** The share sheet's last choices: a story (9:16) rather than a post, and the Arabic alone. */
    var shareStory: Boolean
        get() = prefs.getBoolean(KEY_SHARE_STORY, false)
        set(value) = putBool(KEY_SHARE_STORY, value)

    var shareArabicOnly: Boolean
        get() = prefs.getBoolean(KEY_SHARE_ARABIC_ONLY, false)
        set(value) = putBool(KEY_SHARE_ARABIC_ONLY, value)

    /** Key of the virtue on the current reminder (see Virtues.key), so the card shows the same one. */
    var lastVirtueKey: String?
        get() = prefs.getString(KEY_LAST_VIRTUE, null)
        set(value) = putString(KEY_LAST_VIRTUE, value)

    /** Takbir in Dhul Hijjah, the Arafah dua, the 'afw dua in Ramadan's last ten. */
    var specialZikr: Boolean
        get() = prefs.getBoolean(KEY_SPECIAL_ZIKR, true)
        set(value) = putBool(KEY_SPECIAL_ZIKR, value)

    /** Days added to the calculated Hijri date (−2…+2) to match local moon sighting. */
    var hijriOffset: Int
        get() = prefs.getInt(KEY_HIJRI_OFFSET, 0).coerceIn(-2, 2)
        set(value) = putInt(KEY_HIJRI_OFFSET, value.coerceIn(-2, 2))

    /** The evening before a recommended fast (Arafah, Ashura, white days…). */
    var fastingReminders: Boolean
        get() = prefs.getBoolean(KEY_FASTING, true)
        set(value) = putBool(KEY_FASTING, value)

    /** Also before Mondays and Thursdays. */
    var mondayThursday: Boolean
        get() = prefs.getBoolean(KEY_MON_THU, false)
        set(value) = putBool(KEY_MON_THU, value)

    /** Minute of the day for the fasting reminder. */
    var calendarMinute: Int
        get() = prefs.getInt(KEY_CALENDAR_MINUTE, 20 * 60)
        set(value) = putInt(KEY_CALENDAR_MINUTE, value)

    /** Sound / vibration only / silent. Migrates the old on/off "Sound" setting. */
    var alertStyle: AlertStyle
        get() = prefs.getString(KEY_ALERT, null)?.let { runCatching { AlertStyle.valueOf(it) }.getOrNull() }
            ?: if (prefs.getBoolean(KEY_SOUND, true)) AlertStyle.SOUND else AlertStyle.SILENT
        set(value) = putString(KEY_ALERT, value.name)

    /** Keep the reminder at the top of the screen until it's answered (while the phone is in use). */
    var stayOnScreen: Boolean
        get() = prefs.getBoolean(KEY_STAY_ON_SCREEN, true)
        set(value) = putBool(KEY_STAY_ON_SCREEN, value)

    /** Готово on the reminder card works only after 2 seconds, so it can't become an automatic tap. */
    var mindfulDone: Boolean
        get() = prefs.getBoolean(KEY_MINDFUL, false)
        set(value) = putBool(KEY_MINDFUL, value)

    /**
     * Count reminders later: a reminder shows and goes by itself and needs no answer. Each one that came waits
     * ([waitingReminders]) until Today asks "Did you say them?".
     */
    var answerLater: Boolean
        get() = prefs.getBoolean(KEY_ANSWER_LATER, false)
        set(value) = putBool(KEY_ANSWER_LATER, value)

    var fridaySalawat: Boolean
        get() = prefs.getBoolean(KEY_FRIDAY, true)
        set(value) = putBool(KEY_FRIDAY, value)

    var dailyGoal: Int
        get() = prefs.getInt(KEY_GOAL, 100).coerceAtLeast(1)
        set(value) = putInt(KEY_GOAL, value)

    // MARK: Quiet hours

    var quietWork: QuietPeriod
        get() = QuietPeriod.decode(prefs.getString(KEY_QUIET_WORK, null), QuietPeriod.DEFAULT_WORK)
        set(value) = putString(KEY_QUIET_WORK, value.encode())

    var quietSleep: QuietPeriod
        get() = QuietPeriod.decode(prefs.getString(KEY_QUIET_SLEEP, null), QuietPeriod.DEFAULT_SLEEP)
        set(value) = putString(KEY_QUIET_SLEEP, value.encode())

    /** If [time] is inside quiet hours, when they end (the later end if periods overlap). */
    fun quietEnd(time: Long): Long? =
        listOfNotNull(quietWork.endIfInside(time), quietSleep.endIfInside(time)).maxOrNull()

    // MARK: Schedule state

    /** 0 = running. [PAUSED_FOREVER] = paused until resumed. Otherwise paused until that time (ms). */
    var pausedUntil: Long
        get() = prefs.getLong(KEY_PAUSED_UNTIL, 0L)
        set(value) = putLong(KEY_PAUSED_UNTIL, value)

    val isPaused: Boolean get() = pausedUntil > System.currentTimeMillis()

    /** When the next reminder is due (ms), or 0 if none is scheduled. */
    var nextDue: Long
        get() = prefs.getLong(KEY_NEXT_DUE, 0L)
        set(value) = putLong(KEY_NEXT_DUE, value)

    /** When the last reminder was shown (ms); the locked interval counts from it. */
    var lastReminderAt: Long
        get() = prefs.getLong(KEY_LAST_REMINDER, 0L)
        set(value) = putLong(KEY_LAST_REMINDER, value)

    var lastZikrId: String?
        get() = prefs.getString(KEY_LAST_ZIKR, null)
        set(value) = putString(KEY_LAST_ZIKR, value)

    /** True while a reminder is waiting for Готово or Skip, so one reminder can't be counted twice. */
    var reminderPending: Boolean
        get() = prefs.getBoolean(KEY_PENDING, false)
        set(value) {
            prefs.edit().putBoolean(KEY_PENDING, value).commit()
        }

    /** Time of the last prayer/adhkar event that was handled (see Events). */
    var lastEventAt: Long
        get() = prefs.getLong(KEY_LAST_EVENT, 0L)
        set(value) = putLong(KEY_LAST_EVENT, value)

    /** The Mac link was removed: forgets what it saved (the Mac's address and last answer), once. */
    fun forgetMacLink() {
        val old = listOf("macQuiet", "macManualHost", "macCachedHost", "macStatusJson", "macStatusAt")
        if (old.none { prefs.contains(it) }) return
        prefs.edit().apply { old.forEach { remove(it) } }.apply()
    }

    // MARK: Prayer times

    var prayerLat: Double
        get() = java.lang.Double.longBitsToDouble(prefs.getLong(KEY_LAT, java.lang.Double.doubleToRawLongBits(Double.NaN)))
        set(value) = putLong(KEY_LAT, java.lang.Double.doubleToRawLongBits(value))

    var prayerLon: Double
        get() = java.lang.Double.longBitsToDouble(prefs.getLong(KEY_LON, java.lang.Double.doubleToRawLongBits(Double.NaN)))
        set(value) = putLong(KEY_LON, java.lang.Double.doubleToRawLongBits(value))

    var placeName: String
        get() = prefs.getString(KEY_PLACE, "") ?: ""
        set(value) = putString(KEY_PLACE, value)

    val hasLocation: Boolean get() = !prayerLat.isNaN() && !prayerLon.isNaN()

    var prayerMethod: PrayerMethod
        get() = prefs.getString(KEY_METHOD, null)?.let { runCatching { PrayerMethod.valueOf(it) }.getOrNull() }
            ?: PrayerMethod.MWL
        set(value) = putString(KEY_METHOD, value.name)

    var asrHanafi: Boolean
        get() = prefs.getBoolean(KEY_ASR_HANAFI, false)
        set(value) = putBool(KEY_ASR_HANAFI, value)

    /** Minutes to pause reminders from the start of each prayer; 0 = don't pause. */
    var namazPauseMinutes: Int
        get() = prefs.getInt(KEY_NAMAZ_PAUSE, 20)
        set(value) = putInt(KEY_NAMAZ_PAUSE, value)

    var tasbihAfterPrayer: Boolean
        get() = prefs.getBoolean(KEY_TASBIH_AFTER, true)
        set(value) = putBool(KEY_TASBIH_AFTER, value)

    // MARK: Azan

    /** The prayers (PrayerTimes.FAJR…ISHA) at which the azan plays. All five unless changed. */
    var adhanPrayers: Set<Int>
        get() = prefs.getString(KEY_ADHAN_PRAYERS, null)?.split(',')?.mapNotNull { it.toIntOrNull() }?.toSet()
            ?: PrayerTimes.PRAYERS.toSet()
        set(value) = putString(KEY_ADHAN_PRAYERS, value.sorted().joinToString(","))

    /** A sound chosen on the phone for the azan (a content URI), or "" for the built-in recording. */
    var adhanSound: String
        get() = prefs.getString(KEY_ADHAN_SOUND, "") ?: ""
        set(value) = putString(KEY_ADHAN_SOUND, value)

    var adhanSoundName: String
        get() = prefs.getString(KEY_ADHAN_SOUND_NAME, "") ?: ""
        set(value) = putString(KEY_ADHAN_SOUND_NAME, value)

    /** A sound for Fajr only (e.g. a Fajr azan saved on the phone), or "" for the same as the others. */
    var adhanFajrSound: String
        get() = prefs.getString(KEY_ADHAN_FAJR_SOUND, "") ?: ""
        set(value) = putString(KEY_ADHAN_FAJR_SOUND, value)

    var adhanFajrSoundName: String
        get() = prefs.getString(KEY_ADHAN_FAJR_SOUND_NAME, "") ?: ""
        set(value) = putString(KEY_ADHAN_FAJR_SOUND_NAME, value)

    /** Play the azan like an alarm, even when the phone is on silent. Off: the phone's sound mode decides. */
    var adhanThroughSilent: Boolean
        get() = prefs.getBoolean(KEY_ADHAN_THROUGH_SILENT, false)
        set(value) = putBool(KEY_ADHAN_THROUGH_SILENT, value)

    // MARK: Adhkar

    var adhkarEnabled: Boolean
        get() = prefs.getBoolean(KEY_ADHKAR, true)
        set(value) = putBool(KEY_ADHKAR, value)

    var morningMinute: Int
        get() = prefs.getInt(KEY_MORNING, 7 * 60)
        set(value) = putInt(KEY_MORNING, value)

    var eveningMinute: Int
        get() = prefs.getInt(KEY_EVENING, 17 * 60 + 30)
        set(value) = putInt(KEY_EVENING, value)

    /** Remind of the adhkar a little after Fajr and Asr (needs a location), instead of at fixed times. */
    var adhkarAfterPrayer: Boolean
        get() = prefs.getBoolean(KEY_ADHKAR_AFTER_PRAYER, true)
        set(value) = putBool(KEY_ADHKAR_AFTER_PRAYER, value)

    /** Minutes after Fajr / Asr. */
    var morningAfterFajr: Int
        get() = prefs.getInt(KEY_AFTER_FAJR, 30)
        set(value) = putInt(KEY_AFTER_FAJR, value)

    var eveningAfterAsr: Int
        get() = prefs.getInt(KEY_AFTER_ASR, 30)
        set(value) = putInt(KEY_AFTER_ASR, value)

    /**
     * How many times each dhikr has been said today, per list (morning, evening, wird, before sleep).
     * Saved as {"day": "2026-11-20", "sets": {"m": {id: n}, "e": {…}}}; a new day starts empty.
     */
    fun progress(set: AdhkarSet): MutableMap<String, Int> {
        val o = runCatching { JSONObject(prefs.getString(KEY_ADHKAR_PROGRESS, null) ?: "{}") }.getOrDefault(JSONObject())
        val counts = if (o.has("key")) { // before v2.3 only one list was kept
            if (o.optString("key") == "adhkar-${set.code}-${dayKey()}") o.optJSONObject("counts") else null
        } else if (o.optString("day") == dayKey()) {
            o.optJSONObject("sets")?.optJSONObject(set.code)
        } else null
        counts ?: return mutableMapOf()
        return counts.keys().asSequence().associateWith { counts.optInt(it) }.toMutableMap()
    }

    fun saveProgress(set: AdhkarSet, progress: Map<String, Int>) {
        val sets = JSONObject()
        for (other in AdhkarSet.entries) {
            val map = if (other == set) progress else progress(other)
            if (map.isEmpty()) continue
            val counts = JSONObject()
            map.forEach { (id, n) -> counts.put(id, n) }
            sets.put(other.code, counts)
        }
        putString(KEY_ADHKAR_PROGRESS, JSONObject().put("day", dayKey()).put("sets", sets).toString())
    }

    fun adhkarProgress(evening: Boolean) = progress(if (evening) AdhkarSet.EVENING else AdhkarSet.MORNING)

    /**
     * Today's count for a wird item: said in the wird plus in the morning and evening adhkar (the same words
     * said in the adhkar are said that day too), at most its target.
     */
    fun wirdSaid(d: Dhikr): Int {
        val total = listOf(AdhkarSet.WIRD, AdhkarSet.MORNING, AdhkarSet.EVENING).sumOf { progress(it)[d.id] ?: 0 }
        return total.coerceAtMost(d.repeat)
    }

    val wirdDone: Int get() = Wird.list.count { wirdSaid(it) >= it.repeat }

    /** A reminder in the evening if the wird isn't finished. */
    var wirdReminder: Boolean
        get() = prefs.getBoolean(KEY_WIRD_REMINDER, true)
        set(value) = putBool(KEY_WIRD_REMINDER, value)

    var wirdMinute: Int
        get() = prefs.getInt(KEY_WIRD_MINUTE, 21 * 60)
        set(value) = putInt(KEY_WIRD_MINUTE, value)

    // MARK: Sunnah moments

    /** Leaving and coming home, recognised by the home Wi-Fi. */
    var momentHome: Boolean
        get() = prefs.getBoolean(KEY_MOMENT_HOME, false)
        set(value) = putBool(KEY_MOMENT_HOME, value)

    var homeWifi: String
        get() = prefs.getString(KEY_HOME_WIFI, "") ?: ""
        set(value) = putString(KEY_HOME_WIFI, value)

    /** Whether the phone was last seen on the home Wi-Fi, and when it joined / left it. */
    var atHome: Boolean
        get() = prefs.getBoolean(KEY_AT_HOME, false)
        set(value) = putBool(KEY_AT_HOME, value)

    var homeJoinedAt: Long
        get() = prefs.getLong(KEY_HOME_JOINED, 0L)
        set(value) = putLong(KEY_HOME_JOINED, value)

    var homeLeftAt: Long
        get() = prefs.getLong(KEY_HOME_LEFT, 0L)
        set(value) = putLong(KEY_HOME_LEFT, value)

    /** Getting into the car, recognised by its Bluetooth. */
    var momentCar: Boolean
        get() = prefs.getBoolean(KEY_MOMENT_CAR, false)
        set(value) = putBool(KEY_MOMENT_CAR, value)

    var carAddress: String
        get() = prefs.getString(KEY_CAR_ADDRESS, "") ?: ""
        set(value) = putString(KEY_CAR_ADDRESS, value)

    var carName: String
        get() = prefs.getString(KEY_CAR_NAME, "") ?: ""
        set(value) = putString(KEY_CAR_NAME, value)

    var lastCarAt: Long
        get() = prefs.getLong(KEY_LAST_CAR, 0L)
        set(value) = putLong(KEY_LAST_CAR, value)

    /** Before sleep: when the phone goes on charge in the evening. */
    var momentBedtime: Boolean
        get() = prefs.getBoolean(KEY_MOMENT_BEDTIME, true)
        set(value) = putBool(KEY_MOMENT_BEDTIME, value)

    /** From this minute of the day (until 04:00). */
    var bedtimeMinute: Int
        get() = prefs.getInt(KEY_BEDTIME_MINUTE, 21 * 60 + 30)
        set(value) = putInt(KEY_BEDTIME_MINUTE, value)

    /** The night (day key of its evening) the bedtime reminder was last shown. */
    var lastBedtimeNight: String
        get() = prefs.getString(KEY_LAST_BEDTIME, "") ?: ""
        set(value) = putString(KEY_LAST_BEDTIME, value)

    // MARK: Pause before apps

    var appPause: Boolean
        get() = prefs.getBoolean(KEY_APP_PAUSE, false)
        set(value) = putBool(KEY_APP_PAUSE, value)

    /** Package names of the apps to pause before. */
    var pauseApps: Set<String>
        get() = prefs.getStringSet(KEY_PAUSE_APPS, emptySet())!!.toSet()
        set(value) = prefs.edit().putStringSet(KEY_PAUSE_APPS, HashSet(value)).apply()

    /** How many times the zikr is said (tapped) on the pause screen before its choices appear. */
    var pauseZikrTimes: Int
        get() = prefs.getInt(KEY_PAUSE_TIMES, 5)
        set(value) = putInt(KEY_PAUSE_TIMES, value)

    // MARK: Animations

    /** The day the daily goal was celebrated (once a day). */
    var celebratedDay: String
        get() = prefs.getString(KEY_CELEBRATED, "") ?: ""
        set(value) = putString(KEY_CELEBRATED, value)

    /** Adhkar one at a time (tap anywhere, moves on by itself) instead of a list of cards. */
    var adhkarFlow: Boolean
        get() = prefs.getBoolean(KEY_ADHKAR_FLOW, true)
        set(value) = putBool(KEY_ADHKAR_FLOW, value)

    // MARK: Tasbih

    var tasbihAkbarFirst: Boolean
        get() = prefs.getBoolean(KEY_TASBIH_ORDER, false)
        set(value) = putBool(KEY_TASBIH_ORDER, value)

    /** Free count target; 0 = no target. */
    var tasbihFreeTarget: Int
        get() = prefs.getInt(KEY_TASBIH_TARGET, 33)
        set(value) = putInt(KEY_TASBIH_TARGET, value)

    /** The tasbih widget: step (3 = finished), count within the step, and when it was last tapped. */
    var widgetTasbihStep: Int
        get() = prefs.getInt(KEY_WIDGET_TASBIH_STEP, 0)
        set(value) = putInt(KEY_WIDGET_TASBIH_STEP, value)

    var widgetTasbihCount: Int
        get() = prefs.getInt(KEY_WIDGET_TASBIH_COUNT, 0)
        set(value) = putInt(KEY_WIDGET_TASBIH_COUNT, value)

    var widgetTasbihAt: Long
        get() = prefs.getLong(KEY_WIDGET_TASBIH_AT, 0L)
        set(value) = putLong(KEY_WIDGET_TASBIH_AT, value)

    // MARK: My duas and times for dua

    /** Your duas, oldest first (answered ones included; they show in their own list). */
    val duas: List<Dua>
        get() {
            val array = runCatching { JSONArray(prefs.getString(KEY_DUAS, null) ?: "[]") }.getOrDefault(JSONArray())
            return (0 until array.length()).mapNotNull { array.optJSONObject(it)?.let(Dua::fromJson) }
        }

    /** Adds [dua], or replaces the one with its id. */
    fun saveDua(dua: Dua) {
        val list = duas.toMutableList()
        val i = list.indexOfFirst { it.id == dua.id }
        if (i >= 0) list[i] = dua else list += dua
        putString(KEY_DUAS, JSONArray().apply { list.forEach { put(it.toJson()) } }.toString())
    }

    fun deleteDua(id: String) {
        putString(KEY_DUAS, JSONArray().apply { duas.filter { it.id != id }.forEach { put(it.toJson()) } }.toString())
    }

    /** A quiet notification when the last third of the night begins (for those up for tahajjud). */
    var duaLastThird: Boolean
        get() = prefs.getBoolean(KEY_DUA_THIRD, false)
        set(value) = putBool(KEY_DUA_THIRD, value)

    /** A notification an hour before Maghrib on Fridays. */
    var duaFriday: Boolean
        get() = prefs.getBoolean(KEY_DUA_FRIDAY, true)
        set(value) = putBool(KEY_DUA_FRIDAY, value)

    /** A notification after each adhan: the time until the iqamah. */
    var duaAdhan: Boolean
        get() = prefs.getBoolean(KEY_DUA_ADHAN, false)
        set(value) = putBool(KEY_DUA_ADHAN, value)

    // MARK: Zikr list

    /** Zikr you added, in the order you added them. */
    val customZikrs: List<Zikr>
        get() {
            val json = prefs.getString(KEY_CUSTOM, null) ?: return emptyList()
            return parseZikrJson(json) ?: emptyList()
        }

    /** Ids of zikr (built-in or your own) that are unticked, so they don't appear. */
    val disabledIds: Set<String>
        get() = prefs.getStringSet(KEY_DISABLED, emptySet())!!.toSet()

    val allZikrs: List<Zikr> get() = ZikrLibrary.builtIn + customZikrs

    /** A zikr by id, including the special-day ones (takbir…) that aren't in the list. */
    fun findZikr(id: String?): Zikr? =
        id?.let { i -> allZikrs.firstOrNull { it.id == i } ?: IslamicCalendarDays.specialZikrs.firstOrNull { it.id == i } }

    fun isEnabled(zikr: Zikr): Boolean = zikr.id !in disabledIds

    val enabledCount: Int
        get() {
            val disabled = disabledIds
            return allZikrs.count { it.id !in disabled }
        }

    /** The zikr reminders choose from. Never empty. */
    val activeZikrs: List<Zikr>
        get() {
            val disabled = disabledIds
            return allZikrs.filter { it.id !in disabled }.ifEmpty { ZikrLibrary.builtIn }
        }

    /** Turns a zikr on or off. The last zikr that's on can't be turned off. */
    fun setEnabled(zikr: Zikr, enabled: Boolean) {
        val disabled = disabledIds.toMutableSet()
        if (enabled) {
            disabled.remove(zikr.id)
        } else {
            if (!isEnabled(zikr) || enabledCount <= 1) return
            disabled.add(zikr.id)
        }
        saveDisabled(disabled)
    }

    /** Adds a new zikr, or updates one you added before (matched by id). */
    fun saveZikr(zikr: Zikr) {
        val list = customZikrs.toMutableList()
        val index = list.indexOfFirst { it.id == zikr.id }
        if (index >= 0) list[index] = zikr else list.add(zikr)
        saveCustom(list)
    }

    fun deleteZikr(zikr: Zikr) {
        saveCustom(customZikrs.filterNot { it.id == zikr.id })
        var disabled = disabledIds - zikr.id
        if (allZikrs.none { it.id !in disabled }) disabled = emptySet() // never leave nothing ticked
        saveDisabled(disabled)
    }

    /** Your own zikr as JSON (same format as the Mac app's export). */
    fun exportJson(): String {
        val array = JSONArray()
        customZikrs.forEach { array.put(it.toJson()) }
        return array.toString(2)
    }

    /** Adds zikr from an exported file, skipping ids you already have. Returns how many were added, or null if unreadable. */
    fun importJson(json: String): Int? {
        val incoming = parseZikrJson(json) ?: return null
        val existing = allZikrs.map { it.id }.toMutableSet()
        val list = customZikrs.toMutableList()
        var added = 0
        for (zikr in incoming) {
            if (zikr.id in existing || (zikr.arabic.isEmpty() && zikr.transliteration.isEmpty())) continue
            list.add(zikr)
            existing.add(zikr.id)
            added++
        }
        if (added > 0) saveCustom(list)
        return added
    }

    private fun parseZikrJson(json: String): List<Zikr>? = try {
        val array = JSONArray(json.trim())
        List(array.length()) { Zikr.fromJson(array.getJSONObject(it)) }
    } catch (e: Exception) {
        null
    }

    private fun saveCustom(list: List<Zikr>) {
        val array = JSONArray()
        list.forEach { array.put(it.toJson()) }
        putString(KEY_CUSTOM, array.toString())
    }

    private fun saveDisabled(ids: Set<String>) {
        prefs.edit().putStringSet(KEY_DISABLED, HashSet(ids)).apply()
    }

    // MARK: Counts and history

    /** Zikr completed today; starts again from 0 on a new day. */
    val todayCount: Int
        get() = if (prefs.getString(KEY_TODAY_KEY, null) == dayKey()) prefs.getInt(KEY_TODAY_COUNT, 0) else 0

    val totalCount: Int get() = prefs.getInt(KEY_TOTAL, 0)

    /** Records one completed zikr and returns the new count for today. */
    fun recordDone(): Int {
        val today = todayCount + 1
        val history = historyMap()
        history[dayKey()] = today
        prefs.edit()
            .putString(KEY_TODAY_KEY, dayKey())
            .putInt(KEY_TODAY_COUNT, today)
            .putInt(KEY_TOTAL, totalCount + 1)
            .putString(KEY_HISTORY, trimmed(history).toString())
            .commit()
        return today
    }

    // MARK: Reminders waiting to be counted (Count reminders later)

    /** A reminder that came and hasn't been answered: when it came and which zikr it showed. */
    class WaitingReminder(val time: Long, val zikr: String)

    /** The reminders that came since the last answer, oldest first. Only today's and yesterday's: older ones are let go. */
    val waitingReminders: List<WaitingReminder>
        get() {
            val array = runCatching { JSONArray(prefs.getString(KEY_WAITING, null) ?: "[]") }.getOrDefault(JSONArray())
            val oldest = Calendar.getInstance().apply {
                add(Calendar.DAY_OF_YEAR, -1)
                set(Calendar.HOUR_OF_DAY, 0); set(Calendar.MINUTE, 0); set(Calendar.SECOND, 0); set(Calendar.MILLISECOND, 0)
            }.timeInMillis
            return (0 until array.length()).mapNotNull { array.optJSONObject(it) }
                .map { WaitingReminder(it.optLong("t"), it.optString("z")) }
                .filter { it.time >= oldest }
                .sortedBy { it.time }
        }

    private fun waitingJson(list: List<WaitingReminder>): String =
        JSONArray().apply { list.forEach { put(JSONObject().put("t", it.time).put("z", it.zikr)) } }.toString()

    /** A reminder was shown at [time] and waits to be asked about. */
    fun addWaiting(time: Long, zikr: String) =
        putString(KEY_WAITING, waitingJson(waitingReminders.filter { it.time != time } + WaitingReminder(time, zikr)))

    /** The reminder shown at [time] was answered by itself (Done or Skip on its notification, its card or the widget). */
    fun removeWaiting(time: Long) {
        val waiting = waitingReminders
        if (waiting.any { it.time == time }) putString(KEY_WAITING, waitingJson(waiting.filter { it.time != time }))
    }

    /**
     * "Yes, count them": counts the latest [count] of the waiting reminders, each on the day it came, and lets the
     * rest go. Returns the new count for today.
     */
    fun confirmWaiting(count: Int): Int {
        val said = waitingReminders.takeLast(count.coerceAtLeast(0))
        val history = historyMap()
        var today = todayCount
        for (reminder in said) {
            val day = dayKeyAt(reminder.time)
            history[day] = (history[day] ?: 0) + 1
            if (day == dayKey()) today++
        }
        prefs.edit()
            .putString(KEY_TODAY_KEY, dayKey())
            .putInt(KEY_TODAY_COUNT, today)
            .putInt(KEY_TOTAL, totalCount + said.size)
            .putString(KEY_HISTORY, trimmed(history).toString())
            .remove(KEY_WAITING)
            .commit()
        return today
    }

    /** "No, skip": none of them are counted. */
    fun skipWaiting() = prefs.edit().remove(KEY_WAITING).apply()

    /** Takes back one zikr counted by mistake (tasbih counter's −1). */
    fun undoDone() {
        val today = todayCount
        if (today <= 0) return
        val history = historyMap()
        history[dayKey()] = today - 1
        prefs.edit()
            .putString(KEY_TODAY_KEY, dayKey())
            .putInt(KEY_TODAY_COUNT, today - 1)
            .putInt(KEY_TOTAL, (totalCount - 1).coerceAtLeast(0))
            .putString(KEY_HISTORY, trimmed(history).toString())
            .commit()
    }

    /** Counts per day (day key → count). Today's entry is seeded from the old counter if missing. */
    private fun historyMap(): MutableMap<String, Int> {
        val o = runCatching { JSONObject(prefs.getString(KEY_HISTORY, null) ?: "{}") }.getOrDefault(JSONObject())
        val map = o.keys().asSequence().associateWith { o.optInt(it) }.toMutableMap()
        val today = todayCount
        if (today > 0 && (map[dayKey()] ?: 0) < today) map[dayKey()] = today
        return map
    }

    private fun trimmed(map: Map<String, Int>): JSONObject {
        val keep = (0 until 400).map { dayKey(daysAgo = it) }.toSet()
        val o = JSONObject()
        map.filterKeys { it in keep }.forEach { (k, v) -> o.put(k, v) }
        return o
    }

    /** Counts for each day of this month so far (index 0 = the 1st). */
    fun thisMonthCounts(): List<Int> {
        val map = historyMap()
        val today = Calendar.getInstance().get(Calendar.DAY_OF_MONTH)
        return (1..today).map { map[dayKey(daysAgo = today - it)] ?: 0 }
    }

    /** The last [n] days' counts, oldest first, ending today. */
    fun lastDays(n: Int): List<Int> {
        val map = historyMap()
        return (n - 1 downTo 0).map { map[dayKey(daysAgo = it)] ?: 0 }
    }

    /**
     * (days this month with at least one zikr, days of the month so far). Forgiving on purpose: a missed day
     * costs one day, not everything (unlike a streak), and every month is a fresh start.
     */
    val monthConsistency: Pair<Int, Int>
        get() {
            val map = historyMap()
            val daysSoFar = Calendar.getInstance().get(Calendar.DAY_OF_MONTH)
            val active = (0 until daysSoFar).count { (map[dayKey(daysAgo = it)] ?: 0) > 0 }
            return active to daysSoFar
        }

    /** Did zikr before, but none yesterday or today: show a gentle welcome back, never a "lost streak". */
    val isReturning: Boolean
        get() {
            val map = historyMap()
            return totalCount > 0 && (map[dayKey()] ?: 0) == 0 && (map[dayKey(daysAgo = 1)] ?: 0) == 0
        }

    // MARK: Feature tour and daily tips (Tour.kt)

    /** The welcome tour was shown (or the app was used before it existed, so it's not needed). */
    var tourSeen: Boolean
        get() = prefs.getBoolean(KEY_TOUR_SEEN, false)
        set(value) = putBool(KEY_TOUR_SEEN, value)

    /**
     * True if the welcome tour should open: on the very first start only. Call before anything is scheduled:
     * a scheduled reminder means the app was used before, and those people go straight to the daily tips.
     */
    fun wantsTour(): Boolean {
        if (!prefs.contains(KEY_TOUR_SEEN)) tourSeen = prefs.contains(KEY_NEXT_DUE)
        return !tourSeen
    }

    /** The day the welcome tour was shown: no tip that day. */
    var tourDay: String?
        get() = prefs.getString(KEY_TOUR_DAY, null)
        set(value) = putString(KEY_TOUR_DAY, value)

    /** The current tip (index into Features.tips), the day it was first shown, and the day it was closed. */
    var tipIndex: Int
        get() = prefs.getInt(KEY_TIP_INDEX, 0)
        set(value) = putInt(KEY_TIP_INDEX, value)
    var tipDay: String?
        get() = prefs.getString(KEY_TIP_DAY, null)
        set(value) = putString(KEY_TIP_DAY, value)
    var tipClosedDay: String?
        get() = prefs.getString(KEY_TIP_CLOSED, null)
        set(value) = putString(KEY_TIP_CLOSED, value)

    companion object {
        const val PAUSED_FOREVER = Long.MAX_VALUE
        private const val KEY_TOUR_SEEN = "tourSeen"
        private const val KEY_TOUR_DAY = "tourDay"
        private const val KEY_TIP_INDEX = "tipIndex"
        private const val KEY_TIP_DAY = "tipDay"
        private const val KEY_TIP_CLOSED = "tipClosedDay"

        /** Same format as the Mac app: "2026-11-20" style, not zero-padded. */
        fun dayKey(daysAgo: Int = 0): String {
            val c = Calendar.getInstance()
            c.add(Calendar.DAY_OF_YEAR, -daysAgo)
            return "${c.get(Calendar.YEAR)}-${c.get(Calendar.MONTH) + 1}-${c.get(Calendar.DAY_OF_MONTH)}"
        }

        /** The day key of the day [time] (ms) falls on. */
        fun dayKeyAt(time: Long): String {
            val c = Calendar.getInstance().apply { timeInMillis = time }
            return "${c.get(Calendar.YEAR)}-${c.get(Calendar.MONTH) + 1}-${c.get(Calendar.DAY_OF_MONTH)}"
        }

        private const val KEY_INTERVAL = "intervalMinutes"
        private const val KEY_RANDOM = "randomInterval"
        private const val KEY_LOCKED_INTERVAL = "lockedIntervalMinutes"
        private const val KEY_LAST_REMINDER = "lastReminderAt"
        private const val KEY_SOUND = "soundEnabled"
        private const val KEY_ALERT = "alertStyle"
        private const val KEY_LANGUAGE = "translationLanguage"
        private const val KEY_THEME = "appTheme"
        private const val KEY_NIGHT_GOLD = "nightGoldAdopted"
        private const val KEY_STAY_ON_SCREEN = "stayOnScreen"
        private const val KEY_FRIDAY = "fridaySalawat"
        private const val KEY_MINDFUL = "mindfulDone"
        private const val KEY_ANSWER_LATER = "answerLater"
        private const val KEY_WAITING = "waitingReminders"
        private const val KEY_ADHKAR_FLOW = "adhkarFlow"
        private const val KEY_GOAL = "dailyGoal"
        private const val KEY_QUIET_WORK = "quietWork"
        private const val KEY_QUIET_SLEEP = "quietSleep"
        private const val KEY_PENDING = "reminderPending"
        private const val KEY_PAUSED_UNTIL = "pausedUntil"
        private const val KEY_NEXT_DUE = "nextDue"
        private const val KEY_LAST_ZIKR = "lastZikrId"
        private const val KEY_LAST_EVENT = "lastEventAt"
        private const val KEY_LAT = "prayerLat"
        private const val KEY_LON = "prayerLon"
        private const val KEY_PLACE = "placeName"
        private const val KEY_METHOD = "prayerMethod"
        private const val KEY_ASR_HANAFI = "asrHanafi"
        private const val KEY_NAMAZ_PAUSE = "namazPauseMinutes"
        private const val KEY_TASBIH_AFTER = "tasbihAfterPrayer"
        private const val KEY_ADHAN_PRAYERS = "adhanPrayers"
        private const val KEY_ADHAN_SOUND = "adhanSound"
        private const val KEY_ADHAN_SOUND_NAME = "adhanSoundName"
        private const val KEY_ADHAN_FAJR_SOUND = "adhanFajrSound"
        private const val KEY_ADHAN_FAJR_SOUND_NAME = "adhanFajrSoundName"
        private const val KEY_ADHAN_THROUGH_SILENT = "adhanThroughSilent"
        private const val KEY_ADHKAR = "adhkarEnabled"
        private const val KEY_MORNING = "adhkarMorning"
        private const val KEY_EVENING = "adhkarEvening"
        private const val KEY_ADHKAR_PROGRESS = "adhkarProgress"
        private const val KEY_TASBIH_ORDER = "tasbihAkbarFirst"
        private const val KEY_TASBIH_TARGET = "tasbihFreeTarget"
        private const val KEY_WIDGET_TASBIH_STEP = "widgetTasbihStep"
        private const val KEY_WIDGET_TASBIH_COUNT = "widgetTasbihCount"
        private const val KEY_WIDGET_TASBIH_AT = "widgetTasbihAt"
        private const val KEY_CUSTOM = "customZikrs"
        private const val KEY_DISABLED = "disabledZikrIDs"
        private const val KEY_TODAY_COUNT = "todayCount"
        private const val KEY_TODAY_KEY = "todayKey"
        private const val KEY_TOTAL = "totalCount"
        private const val KEY_HISTORY = "history"
        private const val KEY_LESS_WHEN_BUSY = "lessWhenBusy"
        private const val KEY_FATIGUE_DAY = "fatigueDay"
        private const val KEY_FATIGUE_LEVEL = "fatigueLevel"
        private const val KEY_FATIGUE_MISSED = "fatigueMissed"
        private const val KEY_SHOW_VIRTUES = "showVirtues"
        private const val KEY_LAST_VIRTUE = "lastVirtueKey"
        private const val KEY_SPECIAL_ZIKR = "specialZikr"
        private const val KEY_HIJRI_OFFSET = "hijriOffset"
        private const val KEY_FASTING = "fastingReminders"
        private const val KEY_MON_THU = "mondayThursday"
        private const val KEY_CALENDAR_MINUTE = "calendarMinute"
        private const val KEY_ADHKAR_AFTER_PRAYER = "adhkarAfterPrayer"
        private const val KEY_AFTER_FAJR = "morningAfterFajr"
        private const val KEY_AFTER_ASR = "eveningAfterAsr"
        private const val KEY_WIRD_REMINDER = "wirdReminder"
        private const val KEY_WIRD_MINUTE = "wirdMinute"
        private const val KEY_MOMENT_HOME = "momentHome"
        private const val KEY_HOME_WIFI = "homeWifi"
        private const val KEY_AT_HOME = "atHome"
        private const val KEY_HOME_JOINED = "homeJoinedAt"
        private const val KEY_HOME_LEFT = "homeLeftAt"
        private const val KEY_MOMENT_CAR = "momentCar"
        private const val KEY_CAR_ADDRESS = "carAddress"
        private const val KEY_CAR_NAME = "carName"
        private const val KEY_LAST_CAR = "lastCarAt"
        private const val KEY_MOMENT_BEDTIME = "momentBedtime"
        private const val KEY_BEDTIME_MINUTE = "bedtimeMinute"
        private const val KEY_LAST_BEDTIME = "lastBedtimeNight"
        private const val KEY_APP_PAUSE = "appPause"
        private const val KEY_PAUSE_APPS = "pauseApps"
        private const val KEY_PAUSE_TIMES = "pauseZikrTimes"
        private const val KEY_CELEBRATED = "celebratedDay"
        private const val KEY_DUAS = "duas"
        private const val KEY_DUA_THIRD = "duaLastThird"
        private const val KEY_DUA_FRIDAY = "duaFriday"
        private const val KEY_DUA_ADHAN = "duaAdhan"
        private const val KEY_SHARE_STORY = "shareStory"
        private const val KEY_SHARE_ARABIC_ONLY = "shareArabicOnly"

        /** Fatigue guard: unanswered reminders in a row before backing off, and the most it backs off. */
        const val FATIGUE_STEP = 3
        const val FATIGUE_MAX = 2
    }
}
