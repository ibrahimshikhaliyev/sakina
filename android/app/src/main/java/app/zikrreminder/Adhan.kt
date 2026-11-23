package app.zikrreminder

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.graphics.drawable.Icon
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.media.RingtoneManager
import android.net.Uri

/**
 * The azan at prayer times (Settings → Prayer times → Azan).
 *
 * It plays as the sound of a notification ("Azan · Dhuhr", with a Stop button), so it needs no service and
 * stops as soon as the notification is dismissed or tapped. By default it follows the phone's sound mode (on
 * silent or Do Not Disturb the phone stays quiet); "Even on silent" plays it like an alarm instead.
 *
 * The built-in recording is "Beautiful adhan" by Adam-synagda, from Wikimedia Commons, dedicated to the public
 * domain (CC0 1.0): https://commons.wikimedia.org/wiki/File:Beautiful_adhan.ogg. It is the usual azan, without
 * the words for Fajr, so Fajr can have its own sound chosen on the phone.
 */
object Adhan {
    private const val NOTIFICATION_ID = 10
    private const val CHANNEL_PREFIX = "adhan_"

    fun builtIn(context: Context): Uri = Uri.parse("android.resource://${context.packageName}/${R.raw.adhan}")

    /** The sound for [prayer]: Fajr's own if one is chosen, otherwise the chosen one, otherwise the built-in azan. */
    fun soundFor(context: Context, store: Store, prayer: Int): Uri {
        val chosen = if (prayer == PrayerTimes.FAJR && store.adhanFajrSound.isNotEmpty()) store.adhanFajrSound else store.adhanSound
        return if (chosen.isEmpty()) builtIn(context) else Uri.parse(chosen)
    }

    /** The name of a sound chosen on the phone, as the phone calls it. */
    fun soundName(context: Context, uri: Uri): String =
        runCatching { RingtoneManager.getRingtone(context, uri)?.getTitle(context) }.getOrNull().orEmpty()

    // MARK: At prayer time

    fun show(context: Context, store: Store, prayer: Int) {
        val s = store.s
        val name = s.prayerNames.getOrElse(prayer) { "" }
        val open = PendingIntent.getActivity(
            context, 11, MainActivity.intent(context, Tab.TODAY).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val stop = Notifier.receiverIntent(context, ReminderReceiver.ACTION_STOP_ADHAN)
        val notification = Notification.Builder(context, channel(context, store, soundFor(context, store, prayer)))
            .setSmallIcon(R.drawable.ic_notification)
            .setColor(Palette.green(context))
            .setContentTitle(s.adhanTitle(name))
            .setContentText(s.adhanText(name))
            .setCategory(if (store.adhanThroughSilent) Notification.CATEGORY_ALARM else Notification.CATEGORY_REMINDER)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setContentIntent(open)
            .setAutoCancel(true) // tapping it opens the app and stops the azan
            .setTimeoutAfter(15 * 60_000L)
            .addAction(Notification.Action.Builder(Icon.createWithResource(context, R.drawable.ic_notification), s.stop, stop).build())
            .build()
        try {
            manager(context).notify(NOTIFICATION_ID, notification)
        } catch (e: SecurityException) {
            // Notifications aren't allowed; the main screen shows how to turn them on.
        }
    }

    /** Stops the azan (the notification's Stop button). */
    fun stop(context: Context) = manager(context).cancel(NOTIFICATION_ID)

    // MARK: Channels

    private fun channelId(store: Store, sound: Uri) =
        CHANNEL_PREFIX + (if (store.adhanThroughSilent) "alarm_" else "") + Integer.toHexString(sound.toString().hashCode())

    /**
     * A notification channel's sound can't change once it exists, so each sound (and silent-mode choice) has a
     * channel of its own. Creating it again only updates its name (after a language change).
     */
    private fun channel(context: Context, store: Store, sound: Uri): String {
        val id = channelId(store, sound)
        val s = store.s
        manager(context).createNotificationChannel(NotificationChannel(id, s.channelAdhan, NotificationManager.IMPORTANCE_HIGH).apply {
            description = s.channelAdhanHint
            setSound(
                sound,
                AudioAttributes.Builder()
                    .setUsage(if (store.adhanThroughSilent) AudioAttributes.USAGE_ALARM else AudioAttributes.USAGE_NOTIFICATION)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build(),
            )
            enableVibration(true)
            vibrationPattern = longArrayOf(0, 300, 200, 300)
            lockscreenVisibility = Notification.VISIBILITY_PUBLIC
        })
        return id
    }

    /** After the sound or silent-mode choice changes: removes the channels no prayer uses any more. */
    fun tidyChannels(context: Context, store: Store) {
        val keep = PrayerTimes.PRAYERS.map { channelId(store, soundFor(context, store, it)) }.toSet()
        val manager = manager(context)
        manager.notificationChannels
            .filter { it.id.startsWith(CHANNEL_PREFIX) && it.id !in keep }
            .forEach { manager.deleteNotificationChannel(it.id) }
    }

    // MARK: Listening in Settings

    private var player: MediaPlayer? = null
    val previewing: Boolean get() = player != null

    /** Plays [uri] once (Settings → Listen); [onEnd] when it finishes or fails. */
    fun preview(context: Context, uri: Uri, onEnd: () -> Unit) {
        stopPreview()
        val p = MediaPlayer()
        player = p
        try {
            p.setAudioAttributes(
                AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_MEDIA).setContentType(AudioAttributes.CONTENT_TYPE_SPEECH).build(),
            )
            p.setDataSource(context, uri)
            p.setOnPreparedListener { it.start() }
            p.setOnCompletionListener { stopPreview(); onEnd() }
            p.setOnErrorListener { _, _, _ -> stopPreview(); onEnd(); true }
            p.prepareAsync()
        } catch (e: Exception) {
            stopPreview()
            onEnd()
        }
    }

    fun stopPreview() {
        val p = player ?: return
        player = null
        runCatching { p.stop() }
        p.release()
    }

    private fun manager(context: Context) = context.getSystemService(NotificationManager::class.java)
}
