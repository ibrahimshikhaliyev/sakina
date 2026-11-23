package app.zikrreminder

import android.content.Context
import android.util.SizeF
import android.widget.RemoteViews

/** The tasbih after namaz, in the order chosen in the counter: 33 · 33 · 34. */
fun afterNamazSteps(store: Store): List<Pair<Zikr, Int>> {
    val subhan = ZikrLibrary.builtIn[0]
    val hamd = ZikrLibrary.builtIn[1]
    val akbar = ZikrLibrary.builtIn[2]
    return if (store.tasbihAkbarFirst) listOf(akbar to 34, hamd to 33, subhan to 33)
    else listOf(subhan to 33, hamd to 33, akbar to 34)
}

/**
 * 2×2 tasbih on the home screen: every tap counts one (and towards today), with a buzz;
 * a longer buzz at the end of each 33. ↺ starts again, and so does leaving it for 30 minutes.
 */
class TasbihWidget : BaseWidget() {
    companion object {
        private const val STALE_MS = 30 * 60_000L

        /** (step, count in that step). step == number of steps means finished. */
        private fun state(store: Store): Pair<Int, Int> =
            if (System.currentTimeMillis() - store.widgetTasbihAt > STALE_MS) 0 to 0
            else store.widgetTasbihStep to store.widgetTasbihCount

        fun tap(context: Context) {
            val store = Store(context)
            val steps = afterNamazSteps(store)
            var (step, count) = state(store)
            if (step >= steps.size) { // finished: this tap starts a new round
                step = 0
                count = 0
                context.vibrate(20)
            } else {
                count++
                store.recordDone()
                if (count >= steps[step].second) {
                    step++
                    count = 0
                    context.vibrate(300)
                } else {
                    context.vibrate(20)
                }
            }
            save(store, step, count)
            Widgets.updateAll(context)
        }

        fun reset(context: Context) {
            save(Store(context), 0, 0)
            Widgets.updateAll(context)
        }

        private fun save(store: Store, step: Int, count: Int) {
            store.widgetTasbihStep = step
            store.widgetTasbihCount = count
            store.widgetTasbihAt = System.currentTimeMillis()
        }

        fun views(context: Context, store: Store): RemoteViews {
            val small = fill(context, store, Widgets.inflate(context, R.layout.widget_tasbih_small), large = false)
            val large = fill(context, store, Widgets.inflate(context, R.layout.widget_tasbih), large = true)
            return Widgets.responsive(small, SizeF(100f, 100f), large, SizeF(130f, 175f))
        }

        private fun fill(context: Context, store: Store, views: RemoteViews, large: Boolean) = views.apply {
            val s = store.s
            val steps = afterNamazSteps(store)
            val (step, count) = state(store)
            if (step >= steps.size) {
                setTextViewText(R.id.tasbih_step, "✓")
                setTextViewText(R.id.tasbih_name, if (large) "" else s.done) // large shows the full message instead
                setTextViewText(R.id.tasbih_count, "${steps.sumOf { it.second }}")
                setTextViewText(R.id.tasbih_target, "")
                setProgressBar(R.id.tasbih_ring, 1, 1, false)
                Widgets.goldRing(context, this, R.id.tasbih_ring)
                if (large) setTextViewText(R.id.tasbih_arabic, s.tasbihComplete)
            } else {
                val (zikr, target) = steps[step]
                setTextViewText(R.id.tasbih_step, "${step + 1} / ${steps.size}")
                setTextViewText(R.id.tasbih_name, zikr.transliteration)
                setTextViewText(R.id.tasbih_count, "$count")
                setTextViewText(R.id.tasbih_target, "/ $target")
                setProgressBar(R.id.tasbih_ring, target, count, false)
                if (large) setTextViewText(R.id.tasbih_arabic, zikr.arabic)
            }
            setContentDescription(R.id.tasbih_reset, s.reset)
            setOnClickPendingIntent(R.id.tasbih_root, Widgets.broadcast(context, ReminderReceiver.ACTION_TASBIH_TAP))
            setOnClickPendingIntent(R.id.tasbih_reset, Widgets.broadcast(context, ReminderReceiver.ACTION_TASBIH_RESET))
        }
    }
}
