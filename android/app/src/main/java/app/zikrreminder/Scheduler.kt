package app.zikrreminder

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import java.util.Calendar

/**
 * Schedules the next reminder with AlarmManager, so it fires even when the app is closed.
 * There's only ever one reminder alarm; scheduling again replaces it.
 */
object Scheduler {

    /**
     * Next reminder one interval from now (or one interval after a pause ends).
     * If that lands in quiet hours, it moves to one interval after the quiet hours end.
     */
    fun reschedule(context: Context, store: Store) {
        val now = System.currentTimeMillis()
        val paused = store.pausedUntil
        if (paused == Store.PAUSED_FOREVER) {
            cancel(context, store)
            return
        }
        var at = maxOf(now, paused) + store.nextIntervalMillis()
        for (i in 0 until 6) {
            val quietEnd = store.quietEnd(at) ?: break
            at = quietEnd + store.nextIntervalMillis()
        }
        store.nextDue = at
        setAlarm(context, store)
    }

    /** No reminder now in the phone's current state (locked or in use): keeps the due time, looks again later. */
    fun recheck(context: Context, store: Store) {
        if (store.pausedUntil == Store.PAUSED_FOREVER || store.nextDue == 0L) return
        setAlarm(context, store)
    }

    /**
     * When the alarm fires. Without a locked interval: when the next reminder is due ([Store.nextDue]). With one,
     * also when one is allowed while locked, and at the faster of the two paces in between, since the phone may
     * be locked or unlocked meanwhile. No extra checks in a pause or quiet hours: nextDue is already after them.
     */
    private fun nextCheck(store: Store): Long {
        val now = System.currentTimeMillis()
        val due = store.nextDue
        if (store.lockedGapMillis() == 0L) return due
        var at = now + minOf(store.lockedGapMillis(), store.nextIntervalMillis())
        store.lockedDue(now).takeIf { it > now }?.let { at = minOf(at, it) }
        if (due > now) at = minOf(at, due)
        if (at < due && (at < store.pausedUntil || store.quietEnd(at) != null)) at = due
        return at
    }

    /** At app start, after a restart or an update: keeps a still-valid alarm time, otherwise reschedules. */
    fun ensureScheduled(context: Context, store: Store) {
        val now = System.currentTimeMillis()
        val due = store.nextDue
        when {
            store.pausedUntil == Store.PAUSED_FOREVER -> cancel(context, store)
            !store.isPaused && due > now && store.quietEnd(due) == null -> setAlarm(context, store)
            else -> reschedule(context, store)
        }
        Events.schedule(context, store)
    }

    private fun setAlarm(context: Context, store: Store) {
        val at = nextCheck(store)
        exact(context, at, broadcast(context, 0, ReminderReceiver.ACTION_ALARM))
        // Due but the phone was locked: once it's in use, the reminder comes at the next check.
        if (store.nextDue <= System.currentTimeMillis()) store.nextDue = at
        Widgets.updateAll(context) // they show the next reminder time
    }

    private fun cancel(context: Context, store: Store) {
        context.getSystemService(AlarmManager::class.java).cancel(broadcast(context, 0, ReminderReceiver.ACTION_ALARM))
        store.nextDue = 0L
        Widgets.updateAll(context)
    }

    fun exact(context: Context, at: Long, intent: PendingIntent) {
        val alarms = context.getSystemService(AlarmManager::class.java)
        if (Build.VERSION.SDK_INT >= 31 && !alarms.canScheduleExactAlarms()) {
            alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, intent) // may be a little late
        } else {
            alarms.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, intent)
        }
    }

    fun broadcast(context: Context, requestCode: Int, action: String): PendingIntent = PendingIntent.getBroadcast(
        context, requestCode,
        Intent(context, ReminderReceiver::class.java).setAction(action),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )
}

/**
 * Prayer and adhkar events: the azan, pausing for namaz, the tasbih reminder after it, the morning/evening adhkar
 * reminders, the evening fasting reminder, the wird reminder and the times for dua. One alarm for the next event; when it
 * fires, every event that's due is handled and the following one is scheduled.
 */
object Events {
    enum class Type { ADHAN, PRAYER, TASBIH, MORNING, EVENING, FAST, WIRD, DUA }

    /** [prayer] for prayer events; [dua] and its window's [end] for the times for dua. */
    data class Event(val time: Long, val type: Type, val prayer: Int = -1, val dua: DuaTime? = null, val end: Long = 0L)

    private const val HOUR = 3_600_000L

    private fun prayerTimes(store: Store, dayStart: Long): LongArray? =
        if (store.hasLocation) {
            PrayerTimes.forDay(store.prayerLat, store.prayerLon, dayStart + 12 * HOUR, store.prayerMethod, store.asrHanafi)
        } else null

    /** True if the adhkar follow the prayer times (the setting is on and a location is set). */
    fun adhkarFollowPrayer(store: Store) = store.adhkarAfterPrayer && store.hasLocation

    /** The morning and evening adhkar reminder times (ms) on the day starting at [dayStart]. */
    fun adhkarTimes(store: Store, dayStart: Long, times: LongArray? = prayerTimes(store, dayStart)): Pair<Long, Long> {
        if (store.adhkarAfterPrayer && times != null) {
            return times[PrayerTimes.FAJR] + store.morningAfterFajr * 60_000L to times[PrayerTimes.ASR] + store.eveningAfterAsr * 60_000L
        }
        return dayStart + store.morningMinute * 60_000L to dayStart + store.eveningMinute * 60_000L
    }

    /** If [time] falls in quiet hours, their end, as long as that's before [limit]; otherwise [time] itself. */
    private fun afterQuiet(store: Store, time: Long, limit: Long): Long {
        val end = store.quietEnd(time) ?: return time
        return if (end < limit) end else time
    }

    /** All events from the start of yesterday until the end of tomorrow. */
    private fun upcoming(store: Store, now: Long): List<Event> {
        val list = mutableListOf<Event>()
        for (day in -1..1) {
            val dayStart = QuietPeriod.at(now, day, 0)
            val dayEnd = QuietPeriod.at(now, day + 1, 0) - 60_000L
            val times = prayerTimes(store, dayStart)
            if (times != null) {
                val delay = (if (store.namazPauseMinutes > 0) store.namazPauseMinutes else 15) * 60_000L
                val adhan = store.adhanPrayers
                for (p in PrayerTimes.PRAYERS) {
                    if (p in adhan) list += Event(times[p], Type.ADHAN, p)
                    if (store.namazPauseMinutes > 0) list += Event(times[p], Type.PRAYER, p)
                    if (store.tasbihAfterPrayer) list += Event(times[p] + delay, Type.TASBIH, p)
                }
            }
            if (store.adhkarEnabled) {
                // A reminder that lands in quiet hours (e.g. Asr during work) moves to when they end, while it's
                // still the time for those adhkar (before Dhuhr / Isha).
                val (morning, evening) = adhkarTimes(store, dayStart, times)
                list += Event(afterQuiet(store, morning, times?.get(PrayerTimes.DHUHR) ?: (dayStart + 12 * HOUR)), Type.MORNING)
                list += Event(afterQuiet(store, evening, times?.get(PrayerTimes.ISHA) ?: dayEnd), Type.EVENING)
            }
            if (store.fastingReminders) {
                val at = dayStart + store.calendarMinute * 60_000L
                if (IslamicCalendarDays.fastTomorrow(store, at) != null) list += Event(afterQuiet(store, at, dayEnd), Type.FAST)
            }
            if (store.wirdReminder) {
                list += Event(afterQuiet(store, dayStart + store.wirdMinute * 60_000L, dayEnd), Type.WIRD)
            }
        }
        // Times for dua (they cover yesterday to tomorrow themselves). After an adhan, a few minutes later.
        for (w in DuaTimes.windows(store, now)) {
            if (!w.time.enabled(store)) continue
            val at = if (w.time == DuaTime.ADHAN) w.start + DuaTimes.AFTER_ADHAN else w.start
            list += Event(at, Type.DUA, w.prayer, w.time, w.end)
        }
        return list.sortedBy { it.time }
    }

    fun schedule(context: Context, store: Store) {
        val now = System.currentTimeMillis()
        if (store.lastEventAt == 0L) store.lastEventAt = now // don't fire events from before the app was set up
        val intent = Scheduler.broadcast(context, 2, ReminderReceiver.ACTION_EVENT)
        val next = upcoming(store, now).firstOrNull { it.time > now && it.time > store.lastEventAt }
        if (next == null) {
            context.getSystemService(AlarmManager::class.java).cancel(intent)
        } else {
            Scheduler.exact(context, next.time, intent)
        }
    }

    /** Called when the event alarm fires. */
    fun handleDue(context: Context, store: Store) {
        val now = System.currentTimeMillis()
        val due = upcoming(store, now).filter { it.time > store.lastEventAt && it.time <= now + 30_000 }
        for (event in due) {
            if (now - event.time < 30 * 60_000) handle(context, store, event) // skip stale ones (e.g. phone was off)
        }
        store.lastEventAt = maxOf(now, due.maxOfOrNull { it.time } ?: now)
        schedule(context, store)
    }

    private fun handle(context: Context, store: Store, event: Event) {
        val quiet = store.quietEnd(System.currentTimeMillis()) != null
        when (event.type) {
            // The azan ignores quiet hours (Fajr is often in them); the phone's own silent mode keeps it quiet.
            // Not when it's late, e.g. the phone was off at the prayer time.
            Type.ADHAN -> if (System.currentTimeMillis() - event.time < 5 * 60_000L) Adhan.show(context, store, event.prayer)
            Type.PRAYER -> {
                if (store.pausedUntil != Store.PAUSED_FOREVER) {
                    store.pausedUntil = maxOf(store.pausedUntil, event.time + store.namazPauseMinutes * 60_000L)
                    Scheduler.reschedule(context, store)
                }
            }
            Type.TASBIH -> if (!quiet) Notifier.showTasbihReminder(context, store, event.prayer)
            Type.MORNING -> if (!quiet) Notifier.showAdhkar(context, store, evening = false)
            Type.EVENING -> if (!quiet) Notifier.showAdhkar(context, store, evening = true)
            Type.FAST -> if (!quiet) IslamicCalendarDays.fastTomorrow(store)?.let { Notifier.showFast(context, store, it) }
            Type.WIRD -> if (!quiet && store.wirdDone < Wird.list.size) Notifier.showWird(context, store)
            // The last third of the night always comes quietly. The Friday hour comes quietly in quiet hours (it's
            // often in work hours); after an adhan, nothing in quiet hours.
            Type.DUA -> when (event.dua) {
                DuaTime.LAST_THIRD -> Notifier.showDuaTime(context, store, event.dua, event.prayer, event.end, quiet = true)
                DuaTime.FRIDAY -> Notifier.showDuaTime(context, store, event.dua, event.prayer, event.end, quiet = quiet)
                DuaTime.ADHAN -> if (!quiet) Notifier.showDuaTime(context, store, event.dua, event.prayer, event.end, quiet = false)
                null -> {}
            }
        }
    }

    /** Minutes after midnight of today's morning and evening adhkar reminders. */
    private fun todayMinutes(store: Store): Triple<Int, Int, LongArray?> {
        val dayStart = QuietPeriod.at(System.currentTimeMillis(), 0, 0)
        val times = prayerTimes(store, dayStart)
        val (m, e) = adhkarTimes(store, dayStart, times)
        return Triple(((m - dayStart) / 60_000L).toInt(), ((e - dayStart) / 60_000L).toInt(), times?.let { t -> LongArray(t.size) { (t[it] - dayStart) / 60_000L } })
    }

    /**
     * When the morning adhkar become "current": from Fajr when they follow the prayer times,
     * otherwise 2 hours before their reminder. Minutes after midnight.
     */
    fun morningStart(store: Store): Int {
        val (m, _, times) = todayMinutes(store)
        return if (store.adhkarAfterPrayer && times != null) times[PrayerTimes.FAJR].toInt() else m - 120
    }

    /** From Asr when they follow the prayer times, otherwise halfway between the two reminders. */
    fun eveningStart(store: Store): Int {
        val (m, e, times) = todayMinutes(store)
        return if (store.adhkarAfterPrayer && times != null) times[PrayerTimes.ASR].toInt() else (m + e) / 2
    }

    /** True in the evening half of the day (for opening the right adhkar list). */
    fun isEvening(store: Store): Boolean {
        val c = Calendar.getInstance()
        val minute = c.get(Calendar.HOUR_OF_DAY) * 60 + c.get(Calendar.MINUTE)
        return minute >= eveningStart(store) || minute < morningStart(store)
    }
}
