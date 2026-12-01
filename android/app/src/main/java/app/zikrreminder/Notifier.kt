package app.zikrreminder

import android.app.KeyguardManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.graphics.drawable.Icon
import android.os.Build
import android.os.PowerManager

/** The reminder notification (the phone's version of the Mac card), plus tasbih and adhkar reminders. */
object Notifier {
    private const val CHANNEL_SOUND = "zikr_reminders"
    private const val CHANNEL_VIBRATE = "zikr_reminders_vibrate"
    private const val CHANNEL_SILENT = "zikr_reminders_silent"
    private const val CHANNEL_OTHER = "zikr_other"
    /** The quiet, always-there notification of "Pause before apps" (a foreground service needs one). */
    const val CHANNEL_WATCH = "zikr_app_pause"
    private const val REMINDER_ID = 1
    private const val TASBIH_ID = 2
    private const val ADHKAR_ID = 3
    const val MOMENT_ID = 6
    private const val BEDTIME_ID = 7
    private const val FAST_ID = 8
    private const val WIRD_ID = 9
    private const val DUA_ID = 14
    /** Times for dua: a gentle pop-up with a short vibration and no sound, or (quiet) only in the panel. */
    private const val CHANNEL_DUA = "zikr_dua_times"
    private const val CHANNEL_DUA_QUIET = "zikr_dua_times_quiet"

    /** High importance, so reminders pop up at the top of the screen. Re-run to update names after a language change. */
    fun createChannels(context: Context) {
        val s = Store(context).s
        val sound = NotificationChannel(CHANNEL_SOUND, s.channelReminders, NotificationManager.IMPORTANCE_HIGH).apply {
            enableVibration(true)
        }
        val vibrate = NotificationChannel(CHANNEL_VIBRATE, s.channelVibrate, NotificationManager.IMPORTANCE_HIGH).apply {
            setSound(null, null)
            enableVibration(true)
        }
        val silent = NotificationChannel(CHANNEL_SILENT, s.channelSilent, NotificationManager.IMPORTANCE_HIGH).apply {
            setSound(null, null)
            enableVibration(false)
        }
        val other = NotificationChannel(CHANNEL_OTHER, s.channelOther, NotificationManager.IMPORTANCE_HIGH)
        val watch = NotificationChannel(CHANNEL_WATCH, s.sectionAppPause, NotificationManager.IMPORTANCE_MIN).apply {
            setShowBadge(false)
        }
        val dua = NotificationChannel(CHANNEL_DUA, s.channelDua, NotificationManager.IMPORTANCE_HIGH).apply {
            setSound(null, null)
            enableVibration(true)
            vibrationPattern = longArrayOf(0, 60, 120, 60)
        }
        val duaQuiet = NotificationChannel(CHANNEL_DUA_QUIET, s.channelDuaQuiet, NotificationManager.IMPORTANCE_LOW)
        manager(context).createNotificationChannels(listOf(sound, vibrate, silent, other, watch, dua, duaQuiet))
    }

    /** Count reminders later: how long a reminder stays in the panel while the phone is in use. */
    private const val GO_AFTER_MS = 30_000L

    private fun reminderChannel(store: Store) = when (store.alertStyle) {
        AlertStyle.SOUND -> CHANNEL_SOUND
        AlertStyle.VIBRATE -> CHANNEL_VIBRATE
        AlertStyle.SILENT -> CHANNEL_SILENT
    }

    /**
     * Chooses the next reminder's zikr and virtue and marks a reminder as waiting. The notification, the card
     * and the widgets all show this one (by store.lastZikrId / lastVirtueKey).
     */
    fun nextReminder(store: Store): Pair<Zikr, Virtue?> {
        val zikr = ZikrLibrary.pick(store)
        store.lastZikrId = zikr.id
        val virtue = if (store.showVirtues) Virtues.forReminder(zikr, store.lastVirtueKey) else null
        store.lastVirtueKey = virtue?.let { Virtues.key(it) }
        store.reminderPending = true
        store.lastReminderAt = System.currentTimeMillis()
        if (store.answerLater) store.addWaiting(store.lastReminderAt, zikr.id) // Today asks about it later
        return zikr to virtue
    }

    fun showReminder(context: Context, store: Store) {
        val (zikr, virtue) = nextReminder(store)

        val language = store.translationLanguage
        val s = language.s
        val title = zikr.arabic.ifEmpty { zikr.transliteration }
        val details = listOfNotNull(
            zikr.transliteration.takeIf { it.isNotEmpty() && zikr.arabic.isNotEmpty() },
            zikr.meaning(language).takeIf { it.isNotEmpty() },
        )
        // The virtue only in the expanded notification; the collapsed one stays short.
        val expanded = details + listOfNotNull(virtue?.let { "\n${it.text(language)} — ${it.source.text(language)}" })

        val builder = Notification.Builder(context, reminderChannel(store))
            .setSmallIcon(R.drawable.ic_notification)
            .setColor(Palette.green(context))
            .setContentTitle(title)
            .setContentText(details.joinToString(" · "))
            .setStyle(Notification.BigTextStyle().bigText(expanded.joinToString("\n")))
            .setSubText(s.todayOfGoal(store.todayCount, store.dailyGoal))
            .setCategory(Notification.CATEGORY_REMINDER)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
        // Count reminders later: the reminder needs no answer. Swiping it away only clears it, and Today asks later.
        val later = store.answerLater
        if (!later) builder.setDeleteIntent(receiverIntent(context, ReminderReceiver.ACTION_SKIP)) // swiped away = skip
        when {
            // Mindful Done: tapping opens the card, where Готово works after 2 seconds. No instant Готово button.
            store.mindfulDone -> builder.setContentIntent(activity(context, 1, ReminderActivity::class.java))
            // A tap opens Today, where "Did you say them?" waits. Готово on the notification still counts this one at once.
            later -> builder.setContentIntent(activity(context, 16, MainActivity.intent(context, Tab.TODAY)))
                .setAutoCancel(true)
                .addAction(action(context, s.done, receiverIntent(context, ReminderReceiver.ACTION_DONE)))
            else -> builder.setContentIntent(receiverIntent(context, ReminderReceiver.ACTION_DONE)) // tap anywhere = Готово
                .addAction(action(context, s.done, receiverIntent(context, ReminderReceiver.ACTION_DONE)))
        }
        builder.addAction(action(context, s.skip, receiverIntent(context, ReminderReceiver.ACTION_SKIP)))

        if (later) {
            // It shows and goes: no waiting at the top, and it leaves the panel by itself while the phone is in use.
            // On a locked phone it stays (nobody has seen it yet) until the next reminder takes its place.
            if (isPhoneInUse(context)) builder.setTimeoutAfter(GO_AFTER_MS)
        } else if (store.stayOnScreen && isPhoneInUse(context)) {
            // A full-screen intent makes the pop-up stay at the top until it's answered (like an incoming call).
            // Only while the phone is unlocked and in use, so it never turns the screen on.
            builder.setFullScreenIntent(activity(context, 1, ReminderActivity::class.java), true)
        }
        post(context, REMINDER_ID, builder.build())
        Widgets.updateAll(context)
    }

    /** Briefly shows "✓ Done · 13 / 100" in place of the reminder, then removes it. */
    fun showDone(context: Context, store: Store, count: Int) {
        val s = store.s
        val notification = Notification.Builder(context, CHANNEL_SILENT)
            .setSmallIcon(R.drawable.ic_notification)
            .setColor(Palette.green(context))
            .setContentTitle("✓ ${s.done}")
            .setContentText(s.todayOfGoal(count, store.dailyGoal))
            .setOnlyAlertOnce(true)
            .setTimeoutAfter(1500)
            .build()
        post(context, REMINDER_ID, notification)
        Widgets.updateAll(context)
    }

    fun showTasbihReminder(context: Context, store: Store, prayer: Int) {
        val s = store.s
        val open = activity(context, 3, MainActivity.intent(context, Tab.TASBIH))
        val notification = Notification.Builder(context, CHANNEL_OTHER)
            .setSmallIcon(R.drawable.ic_notification)
            .setColor(Palette.green(context))
            .setContentTitle("${s.tasbihNotifTitle} · ${s.prayerNames.getOrElse(prayer) { "" }}")
            .setContentText(s.tasbihNotifText)
            .setCategory(Notification.CATEGORY_REMINDER)
            .setContentIntent(open)
            .setAutoCancel(true)
            .addAction(action(context, s.openCounter, open))
            .build()
        post(context, TASBIH_ID, notification)
    }

    fun showAdhkar(context: Context, store: Store, evening: Boolean) {
        val s = store.s
        val intent = MainActivity.adhkar(context, evening = evening)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        val open = PendingIntent.getActivity(
            context, if (evening) 5 else 4, intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val notification = Notification.Builder(context, CHANNEL_OTHER)
            .setSmallIcon(R.drawable.ic_notification)
            .setColor(Palette.green(context))
            .setContentTitle(if (evening) s.eveningAdhkar else s.morningAdhkar)
            .setContentText(s.adhkarNotifText)
            .setCategory(Notification.CATEGORY_REMINDER)
            .setContentIntent(open)
            .setAutoCancel(true)
            .build()
        post(context, ADHKAR_ID, notification)
    }

    /** A sunnah moment: leaving or coming home, getting into the car. Tap to open it; Готово counts it. */
    fun showMoment(context: Context, store: Store, dhikr: Dhikr, title: String) {
        val language = store.translationLanguage
        val s = language.s
        val open = PendingIntent.getActivity(
            context, 10,
            MainActivity.adhkar(context, set = AdhkarSet.MOMENT, dhikr = dhikr.id)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val body = listOfNotNull(
            dhikr.arabic, dhikr.meaning(language),
            dhikr.virtue?.let { "\n${it.text(language)} — ${it.source.text(language)}" },
        ).joinToString("\n")
        val notification = Notification.Builder(context, CHANNEL_OTHER)
            .setSmallIcon(R.drawable.ic_notification)
            .setColor(Palette.green(context))
            .setContentTitle(title)
            .setContentText(dhikr.transliteration)
            .setStyle(Notification.BigTextStyle().bigText(body))
            .setCategory(Notification.CATEGORY_REMINDER)
            .setContentIntent(open)
            .setAutoCancel(true)
            .addAction(action(context, s.done, receiverIntent(context, ReminderReceiver.ACTION_MOMENT_DONE)))
            .build()
        post(context, MOMENT_ID, notification)
    }

    /** Before sleep: opens the sleep adhkar. */
    fun showBedtime(context: Context, store: Store) {
        val s = store.s
        val open = setIntent(context, 11, AdhkarSet.SLEEP)
        val notification = Notification.Builder(context, CHANNEL_OTHER)
            .setSmallIcon(R.drawable.ic_notification)
            .setColor(Palette.green(context))
            .setContentTitle(s.bedtimeTitle)
            .setContentText(s.bedtimeText)
            .setStyle(Notification.BigTextStyle().bigText("بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا\n${s.bedtimeText}"))
            .setCategory(Notification.CATEGORY_REMINDER)
            .setContentIntent(open)
            .setAutoCancel(true)
            .addAction(action(context, s.open, open))
            .build()
        post(context, BEDTIME_ID, notification)
    }

    /** The evening before a recommended fast. */
    fun showFast(context: Context, store: Store, day: SacredDay) {
        val language = store.translationLanguage
        val s = language.s
        val open = activity(context, 12, MainActivity::class.java)
        val notification = Notification.Builder(context, CHANNEL_OTHER)
            .setSmallIcon(R.drawable.ic_notification)
            .setColor(Palette.green(context))
            .setContentTitle(s.tomorrowIs(day.name(language)))
            .setContentText(day.note(language))
            .setStyle(Notification.BigTextStyle().bigText("${day.note(language)}\n${day.source.text(language)}"))
            .setCategory(Notification.CATEGORY_REMINDER)
            .setContentIntent(open)
            .setAutoCancel(true)
            .build()
        post(context, FAST_ID, notification)
    }

    /** In the evening, if the daily wird isn't finished. */
    fun showWird(context: Context, store: Store) {
        val s = store.s
        val open = setIntent(context, 13, AdhkarSet.WIRD)
        val notification = Notification.Builder(context, CHANNEL_OTHER)
            .setSmallIcon(R.drawable.ic_notification)
            .setColor(Palette.green(context))
            .setContentTitle(s.wird)
            .setContentText(s.wirdProgress(store.wirdDone, Wird.list.size))
            .setCategory(Notification.CATEGORY_REMINDER)
            .setContentIntent(open)
            .setAutoCancel(true)
            .build()
        post(context, WIRD_ID, notification)
    }

    /**
     * A time for dua has come: its name, why (the hadith) and the first of your duas. Opens My duas. It goes away by
     * itself when the time is over ([end]).
     */
    fun showDuaTime(context: Context, store: Store, time: DuaTime, prayer: Int, end: Long, quiet: Boolean) {
        val language = store.translationLanguage
        val s = language.s
        val open = activity(context, 15, DuaActivity.intent(context, time))
        val mine = store.duas.filter { !it.answered }
        val title = if (time == DuaTime.ADHAN && prayer >= 0) "${s.duaTimeName(time)} · ${s.prayerNames[prayer]}" else s.duaTimeName(time)
        val body = buildString {
            append(time.virtue.text(language))
            append("\n").append(time.virtue.source.text(language))
            if (mine.isNotEmpty()) append("\n\n").append(s.duaNotifYours(mine.size))
        }
        val builder = Notification.Builder(context, if (quiet) CHANNEL_DUA_QUIET else CHANNEL_DUA)
            .setSmallIcon(R.drawable.ic_notification)
            .setColor(Palette.green(context))
            .setContentTitle(title)
            .setContentText(s.duaNotifText(time))
            .setStyle(Notification.BigTextStyle().bigText(body))
            .setCategory(Notification.CATEGORY_REMINDER)
            .setContentIntent(open)
            .setAutoCancel(true)
            .addAction(action(context, s.myDuas, open))
        val left = end - System.currentTimeMillis()
        if (left > 60_000L) builder.setTimeoutAfter(left)
        post(context, DUA_ID, builder.build())
    }

    fun cancelMoment(context: Context) = manager(context).cancel(MOMENT_ID)

    private fun setIntent(context: Context, requestCode: Int, set: AdhkarSet): PendingIntent = PendingIntent.getActivity(
        context, requestCode,
        MainActivity.adhkar(context, set = set).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    fun cancel(context: Context) {
        manager(context).cancel(REMINDER_ID)
        Widgets.updateAll(context)
    }

    /** Android 14+ lets the user turn off "full screen notifications" per app. */
    fun canStayOnScreen(context: Context): Boolean =
        Build.VERSION.SDK_INT < 34 || manager(context).canUseFullScreenIntent()

    /** The screen is on and unlocked. Off, or on at the lock screen, counts as locked. */
    fun isPhoneInUse(context: Context): Boolean =
        context.getSystemService(PowerManager::class.java).isInteractive &&
            !context.getSystemService(KeyguardManager::class.java).isKeyguardLocked

    private fun post(context: Context, id: Int, notification: Notification) {
        try {
            manager(context).notify(id, notification)
        } catch (e: SecurityException) {
            // Notifications aren't allowed; the main screen shows how to turn them on.
        }
    }

    private fun manager(context: Context) = context.getSystemService(NotificationManager::class.java)

    private fun action(context: Context, label: String, intent: PendingIntent) =
        Notification.Action.Builder(Icon.createWithResource(context, R.drawable.ic_notification), label, intent).build()

    fun receiverIntent(context: Context, action: String): PendingIntent = PendingIntent.getBroadcast(
        context, action.hashCode(),
        Intent(context, ReminderReceiver::class.java).setAction(action),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    private fun activity(context: Context, requestCode: Int, cls: Class<*>): PendingIntent =
        activity(context, requestCode, Intent(context, cls))

    private fun activity(context: Context, requestCode: Int, intent: Intent): PendingIntent = PendingIntent.getActivity(
        context, requestCode,
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )
}
