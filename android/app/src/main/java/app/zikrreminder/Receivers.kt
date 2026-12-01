package app.zikrreminder

import android.app.AlertDialog
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** What Готово and Skip do, wherever they're pressed (notification, its body, the card or the widget). */
object ReminderActions {
    fun done(context: Context) {
        val store = Store(context)
        if (!store.reminderPending) { // already answered (e.g. tapped twice)
            Notifier.cancel(context)
            return
        }
        store.reminderPending = false
        store.removeWaiting(store.lastReminderAt) // answered here, so Today doesn't ask about this one
        store.resetFatigue()
        val count = store.recordDone()
        Notifier.showDone(context, store, count)
        Scheduler.reschedule(context, store)
    }

    fun skip(context: Context) {
        val store = Store(context)
        if (store.reminderPending) {
            store.noteUnanswered() // skipped or swiped away: maybe busy
            store.removeWaiting(store.lastReminderAt)
        }
        store.reminderPending = false
        Notifier.cancel(context)
        Scheduler.reschedule(context, store)
    }

    /** Today's "Yes, count them": counts the latest [count] of the reminders that came and lets the rest go. */
    fun confirmWaiting(context: Context, count: Int) {
        val store = Store(context)
        val backedOff = store.fatigueLevel > 0
        store.confirmWaiting(count)
        answeredWaiting(context, store)
        if (backedOff) { // like any Готово, it brings the usual pace back
            store.resetFatigue()
            Scheduler.reschedule(context, store)
        }
    }

    /** Today's "No, skip": none of the reminders that came are counted. */
    fun skipWaiting(context: Context) {
        val store = Store(context)
        store.skipWaiting()
        answeredWaiting(context, store)
    }

    /** The reminders that came are answered, the one still in the notification panel too. */
    private fun answeredWaiting(context: Context, store: Store) {
        store.reminderPending = false
        Notifier.cancel(context)
    }

    /** The widget's Готово: answers the waiting reminder, or simply counts one zikr. */
    fun widgetDone(context: Context) {
        val store = Store(context)
        context.vibrate(20)
        if (store.reminderPending) {
            done(context)
        } else {
            store.recordDone()
            store.lastZikrId = ZikrLibrary.pick(store).id // show the next zikr on the widget
            Widgets.updateAll(context)
        }
    }

    fun remindNow(context: Context) {
        val store = Store(context)
        store.pausedUntil = 0L
        Notifier.showReminder(context, store)
        Scheduler.reschedule(context, store)
    }

    /** [until] is a time, or Store.PAUSED_FOREVER. */
    fun pause(context: Context, until: Long) {
        val store = Store(context)
        store.pausedUntil = until
        store.reminderPending = false
        Notifier.cancel(context)
        Scheduler.reschedule(context, store)
    }

    fun resume(context: Context) {
        val store = Store(context)
        store.pausedUntil = 0L
        Scheduler.reschedule(context, store)
    }

    /** 30 minutes / 1 hour / until I resume. Used by the main screen, the widget and the quick panel button. */
    fun pauseDialog(context: Context, store: Store, onChosen: () -> Unit = {}): AlertDialog {
        val s = store.s
        return AlertDialog.Builder(context)
            .setTitle(s.pauseTitle)
            .setItems(arrayOf(s.pause30, s.pause60, s.pauseForever)) { _, which ->
                val now = System.currentTimeMillis()
                pause(
                    context,
                    when (which) {
                        0 -> now + 30 * 60_000L
                        1 -> now + 60 * 60_000L
                        else -> Store.PAUSED_FOREVER
                    },
                )
                onChosen()
            }
            .setNegativeButton(s.cancel, null)
            .create()
    }
}

/** Handles the alarms, and Готово / Skip from the notification and widget. */
class ReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            ACTION_ALARM -> onAlarm(context, Store(context))
            ACTION_EVENT -> Events.handleDue(context, Store(context))
            ACTION_DONE -> ReminderActions.done(context)
            ACTION_SKIP -> ReminderActions.skip(context)
            ACTION_WIDGET_DONE -> ReminderActions.widgetDone(context)
            ACTION_TASBIH_TAP -> TasbihWidget.tap(context)
            ACTION_TASBIH_RESET -> TasbihWidget.reset(context)
            ACTION_RESUME -> ReminderActions.resume(context)
            ACTION_REFRESH -> Widgets.updateAll(context)
            ACTION_MOMENT_DONE -> {
                Store(context).recordDone()
                Notifier.cancelMoment(context)
                Widgets.updateAll(context)
            }
            ACTION_LEAVE_CHECK -> MomentWatch.confirmLeft(context)
            ACTION_WIFI -> MomentWatch.onWifi(context)
            ACTION_STOP_ADHAN -> Adhan.stop(context)
        }
    }

    private fun onAlarm(context: Context, store: Store) {
        val now = System.currentTimeMillis()
        val paused = store.pausedUntil
        if (paused == Store.PAUSED_FOREVER) return
        if (paused > now || store.quietEnd(now) != null) {
            Scheduler.reschedule(context, store)
            return
        }
        if (paused != 0L) store.pausedUntil = 0L // a pause has ended

        // With a locked interval, the phone's state now decides: in use, the usual interval; locked (homework, work,
        // time with family), the locked one. Not due in this state: look again later (Scheduler.nextCheck).
        if (store.lockedGapMillis() > 0) {
            val due = if (Notifier.isPhoneInUse(context)) store.nextDue else store.lockedDue(now)
            if (now < due - 30_000L) {
                Scheduler.recheck(context, store)
                return
            }
        }

        // The last reminder is still waiting: it was ignored. Several in a row and the fatigue guard backs off.
        // Not with Count reminders later: there, leaving a reminder alone is the normal thing to do.
        if (store.reminderPending && !store.answerLater) store.noteUnanswered()
        Notifier.showReminder(context, store)
        // If this one is ignored, the next alarm replaces it with a fresh reminder.
        Scheduler.reschedule(context, store)
    }

    companion object {
        const val ACTION_ALARM = "app.zikrreminder.action.ALARM"
        const val ACTION_EVENT = "app.zikrreminder.action.EVENT"
        const val ACTION_DONE = "app.zikrreminder.action.DONE"
        const val ACTION_SKIP = "app.zikrreminder.action.SKIP"
        const val ACTION_WIDGET_DONE = "app.zikrreminder.action.WIDGET_DONE"
        const val ACTION_TASBIH_TAP = "app.zikrreminder.action.TASBIH_TAP"
        const val ACTION_TASBIH_RESET = "app.zikrreminder.action.TASBIH_RESET"
        const val ACTION_RESUME = "app.zikrreminder.action.RESUME"
        const val ACTION_REFRESH = "app.zikrreminder.action.WIDGET_REFRESH"
        const val ACTION_MOMENT_DONE = "app.zikrreminder.action.MOMENT_DONE"
        const val ACTION_LEAVE_CHECK = "app.zikrreminder.action.LEAVE_CHECK"
        const val ACTION_WIFI = "app.zikrreminder.action.WIFI"
        const val ACTION_STOP_ADHAN = "app.zikrreminder.action.STOP_ADHAN"
    }
}

/** Starts reminders again after the phone restarts, the app is updated, or the clock changes. */
class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        Notifier.createChannels(context)
        Scheduler.ensureScheduled(context, Store(context))
        Widgets.updateAll(context)
        Shortcuts.update(context)
        MomentWatch.setUp(context) // Wi-Fi watching and the bedtime job don't survive a restart
        AppPause.update(context)
    }
}
