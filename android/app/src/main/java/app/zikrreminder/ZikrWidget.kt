package app.zikrreminder

import android.content.Context
import android.widget.RemoteViews

/** Home screen widget: the current zikr, today's count / goal, and a big Готово button. */
class ZikrWidget : BaseWidget() {
    companion object {
        fun views(context: Context, store: Store): RemoteViews {
            val language = store.translationLanguage
            val s = language.s
            val zikr = store.findZikr(store.lastZikrId) ?: ZikrLibrary.builtIn.first()
            val details = listOfNotNull(
                zikr.transliteration.takeIf { it.isNotEmpty() && zikr.arabic.isNotEmpty() },
                zikr.meaning(language).takeIf { it.isNotEmpty() },
            ).joinToString(" · ")

            val views = Widgets.inflate(context, R.layout.widget)
            views.setTextViewText(R.id.widget_count, s.todayOfGoal(store.todayCount, store.dailyGoal))
            views.setTextViewText(R.id.widget_arabic, zikr.arabic.ifEmpty { zikr.transliteration })
            views.setTextViewText(R.id.widget_meaning, details)
            views.setTextViewText(R.id.widget_done, if (store.reminderPending) "${s.done}  •" else s.done)
            views.setOnClickPendingIntent(
                R.id.widget_done, Notifier.receiverIntent(context, ReminderReceiver.ACTION_WIDGET_DONE),
            )
            views.setOnClickPendingIntent(R.id.widget_root, Widgets.openApp(context))
            return views
        }
    }
}
