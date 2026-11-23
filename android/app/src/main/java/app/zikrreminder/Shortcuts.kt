package app.zikrreminder

import android.app.Activity
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.ShortcutInfo
import android.content.pm.ShortcutManager
import android.graphics.drawable.Icon
import android.os.Build
import android.os.Bundle
import android.service.quicksettings.Tile
import android.service.quicksettings.TileService
import android.view.ContextThemeWrapper

/** Touch and hold the app icon: Tasbih, morning / evening adhkar, Remind me now. In the app's own language. */
object Shortcuts {
    fun update(context: Context) {
        val manager = context.getSystemService(ShortcutManager::class.java) ?: return
        val s = Store(context).s
        fun shortcut(id: String, label: String, icon: Int, intent: Intent, rank: Int) =
            ShortcutInfo.Builder(context, id)
                .setShortLabel(label)
                .setLongLabel(label)
                .setIcon(Icon.createWithResource(context, icon))
                .setIntent(if (intent.action == null) intent.setAction(Intent.ACTION_VIEW) else intent)
                .setRank(rank)
                .build()
        val list = listOf(
            shortcut("tasbih", s.tasbih, R.drawable.ic_shortcut_tasbih, MainActivity.intent(context, Tab.TASBIH), 0),
            shortcut("morning", s.morningAdhkar, R.drawable.ic_shortcut_morning, MainActivity.adhkar(context, evening = false), 1),
            shortcut("evening", s.eveningAdhkar, R.drawable.ic_shortcut_evening, MainActivity.adhkar(context, evening = true), 2),
            shortcut(
                "remind", s.remindNow, R.drawable.ic_shortcut_remind,
                Intent(context, ActionActivity::class.java).setAction(ActionActivity.ACTION_REMIND), 3,
            ),
        )
        runCatching { manager.dynamicShortcuts = list } // rate-limited in the background; it's retried next time
    }
}

/** Has no screen of its own: shows the pause choices, or opens a reminder card right away, then closes. */
class ActionActivity : Activity() {
    companion object {
        const val ACTION_PAUSE = "app.zikrreminder.action.PAUSE"
        const val ACTION_REMIND = "app.zikrreminder.action.REMIND_NOW"
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val store = Store(this)
        when (intent.action) {
            ACTION_REMIND -> {
                // The big card (not a pop-up): the shortcut menu closes and Готово is one tap away.
                store.pausedUntil = 0L
                Notifier.nextReminder(store)
                Scheduler.reschedule(this, store)
                startActivity(Intent(this, ReminderActivity::class.java))
                finish()
            }
            ACTION_PAUSE -> if (store.isPaused) {
                ReminderActions.resume(this)
                finish()
            } else {
                ReminderActions.pauseDialog(this, store).apply { setOnDismissListener { finish() } }.show()
            }
            else -> finish()
        }
    }
}

/**
 * The button in the quick panel (swipe down from the top): on while reminders run, with when the next
 * one comes underneath. Tap to pause (30 min / 1 hour / until resumed); tap again to resume.
 */
class PauseTile : TileService() {
    companion object {
        fun requestUpdate(context: Context) {
            runCatching { requestListeningState(context, ComponentName(context, PauseTile::class.java)) }
        }
    }

    override fun onStartListening() = refresh()

    override fun onClick() {
        val store = Store(this)
        if (store.isPaused) {
            ReminderActions.resume(this)
            refresh()
        } else {
            showDialog(ReminderActions.pauseDialog(ContextThemeWrapper(this, R.style.Theme_Zikr), store) { refresh() })
        }
    }

    private fun refresh() {
        val tile = qsTile ?: return
        val store = Store(this)
        tile.label = store.s.tileLabel
        tile.state = if (store.isPaused) Tile.STATE_INACTIVE else Tile.STATE_ACTIVE
        if (Build.VERSION.SDK_INT >= 29) tile.subtitle = Widgets.status(this, store, short = true)
        tile.icon = Icon.createWithResource(this, R.drawable.ic_notification)
        tile.updateTile()
    }
}
