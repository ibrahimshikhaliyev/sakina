package app.zikrreminder

import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.os.Build
import android.os.SystemClock
import android.text.format.DateFormat
import android.util.SizeF
import android.view.View
import android.widget.RemoteViews
import java.util.Date

/** 4×1: the next prayer and a live countdown. Taller (4×2) it also shows all of the day's times. */
class PrayerWidget : BaseWidget() {
    companion object {
        private val COLUMNS = listOf(
            Triple(R.id.prayer_col0, R.id.prayer_name0, R.id.prayer_time0),
            Triple(R.id.prayer_col1, R.id.prayer_name1, R.id.prayer_time1),
            Triple(R.id.prayer_col2, R.id.prayer_name2, R.id.prayer_time2),
            Triple(R.id.prayer_col3, R.id.prayer_name3, R.id.prayer_time3),
            Triple(R.id.prayer_col4, R.id.prayer_name4, R.id.prayer_time4),
            Triple(R.id.prayer_col5, R.id.prayer_name5, R.id.prayer_time5),
        )

        /** Today's times and the next prayer; after Isha, tomorrow's times and Fajr. Needs a location. */
        fun nextPrayer(store: Store, now: Long): Pair<LongArray, Int> {
            fun day(daysAhead: Int) = PrayerTimes.forDay(
                store.prayerLat, store.prayerLon, QuietPeriod.at(now, daysAhead, 12 * 60), store.prayerMethod, store.asrHanafi,
            )
            val today = day(0)
            val next = PrayerTimes.PRAYERS.firstOrNull { today[it] > now }
            return if (next != null) today to next else day(1) to PrayerTimes.FAJR
        }

        /**
         * The prayer whose time it is now, given [nextPrayer]'s answer: Fajr until sunrise, none from sunrise
         * until Zuhr, then each prayer until the next one begins, and Isha until Fajr.
         */
        fun currentPrayer(times: LongArray, next: Int, now: Long): Int? = when (next) {
            PrayerTimes.FAJR -> PrayerTimes.ISHA
            PrayerTimes.DHUHR -> if (now < times[PrayerTimes.SUNRISE]) PrayerTimes.FAJR else null
            else -> PrayerTimes.PRAYERS[PrayerTimes.PRAYERS.indexOf(next) - 1]
        }

        fun views(context: Context, store: Store): RemoteViews {
            val small = fill(context, store, Widgets.inflate(context, R.layout.widget_prayer), large = false)
            val large = fill(context, store, Widgets.inflate(context, R.layout.widget_prayer_full), large = true)
            return Widgets.responsive(small, SizeF(180f, 40f), large, SizeF(180f, 115f))
        }

        private fun fill(context: Context, store: Store, views: RemoteViews, large: Boolean) = views.apply {
            val s = store.s
            if (!store.hasLocation) {
                setTextViewText(R.id.prayer_label, s.prayerTimes)
                setTextViewText(R.id.prayer_name, s.setUpPrayer)
                setTextViewText(R.id.prayer_time, "")
                setViewVisibility(R.id.prayer_countdown, View.GONE)
                if (large) setViewVisibility(R.id.prayer_row, View.GONE)
                setOnClickPendingIntent(R.id.prayer_root, Widgets.open(context, 7, MainActivity.intent(context, Tab.SETTINGS)))
                return@apply
            }
            val now = System.currentTimeMillis()
            val (times, next) = nextPrayer(store, now)
            val format = DateFormat.getTimeFormat(context)
            setTextViewText(R.id.prayer_label, listOf(s.nextPrayer, store.placeName).filter { it.isNotEmpty() }.joinToString(" · "))
            setTextViewText(R.id.prayer_name, s.prayerNames[next])
            setTextViewText(R.id.prayer_time, format.format(Date(times[next])))
            setViewVisibility(R.id.prayer_countdown, View.VISIBLE)
            setChronometer(R.id.prayer_countdown, SystemClock.elapsedRealtime() + (times[next] - now), s.inTime("%s"), true)
            setChronometerCountDown(R.id.prayer_countdown, true)
            if (large) {
                COLUMNS.forEachIndexed { i, (column, name, time) ->
                    setTextViewText(name, s.prayerNames[i])
                    val text = format.format(Date(times[i]))
                    if (i == next) {
                        Widgets.highlight(context, this, column, soft = true)
                        setTextViewText(name, Widgets.bold(s.prayerNames[i]))
                        Widgets.accentText(context, this, name)
                        setTextViewText(time, Widgets.bold(text))
                        Widgets.accentText(context, this, time)
                    } else {
                        Widgets.clearHighlight(this, column)
                        setTextViewText(time, text)
                        // Android 12+ gets these colours back from inflate(); older versions keep the last ones set.
                        if (Build.VERSION.SDK_INT < 31) {
                            setTextColor(name, context.getColor(R.color.widget_secondary))
                            setTextColor(time, context.getColor(if (i == PrayerTimes.SUNRISE) R.color.widget_secondary else R.color.widget_text))
                        }
                    }
                }
            }
            setOnClickPendingIntent(R.id.prayer_root, Widgets.openApp(context))
        }
    }
}

/** 4×1: all six times in a row, each with an icon. The current prayer is a solid pill; the next one is outlined. */
class TimesWidget : BaseWidget() {
    companion object {
        private val NAMES = listOf(R.id.times_name0, R.id.times_name1, R.id.times_name2, R.id.times_name3, R.id.times_name4, R.id.times_name5)
        private val ICONS = listOf(R.id.times_icon0, R.id.times_icon1, R.id.times_icon2, R.id.times_icon3, R.id.times_icon4, R.id.times_icon5)
        private val TIMES = listOf(R.id.times_time0, R.id.times_time1, R.id.times_time2, R.id.times_time3, R.id.times_time4, R.id.times_time5)
        private val COLUMNS = listOf(R.id.times_col0, R.id.times_col1, R.id.times_col2, R.id.times_col3, R.id.times_col4, R.id.times_col5)

        fun views(context: Context, store: Store) = Widgets.inflate(context, R.layout.widget_times).apply {
            val s = store.s
            if (!store.hasLocation) {
                setViewVisibility(R.id.times_row, View.GONE)
                setViewVisibility(R.id.times_empty, View.VISIBLE)
                setTextViewText(R.id.times_empty, s.setUpPrayer)
                setOnClickPendingIntent(R.id.times_root, Widgets.open(context, 7, MainActivity.intent(context, Tab.SETTINGS)))
                return@apply
            }
            val now = System.currentTimeMillis()
            val (times, next) = PrayerWidget.nextPrayer(store, now)
            val current = PrayerWidget.currentPrayer(times, next, now)
            val format = DateFormat.getTimeFormat(context)
            for (i in 0 until 6) {
                setTextViewText(NAMES[i], s.prayerNames[i])
                setTextViewText(TIMES[i], format.format(Date(times[i])))
                if (i == current) {
                    Widgets.highlight(context, this, COLUMNS[i], soft = false)
                    setTextViewText(NAMES[i], Widgets.bold(s.prayerNames[i]))
                    setTextColor(NAMES[i], Color.WHITE)
                    setTextColor(TIMES[i], Color.WHITE)
                    setInt(ICONS[i], "setColorFilter", Color.WHITE)
                } else {
                    if (i == next) Widgets.outline(context, this, COLUMNS[i]) else Widgets.clearHighlight(this, COLUMNS[i])
                    // Android 12+ gets these colours back from inflate(); older versions keep the white from an earlier highlight.
                    if (Build.VERSION.SDK_INT < 31) {
                        val dim = i == PrayerTimes.SUNRISE
                        val text = context.getColor(if (dim) R.color.widget_secondary else R.color.widget_text)
                        setTextColor(NAMES[i], text)
                        setTextColor(TIMES[i], text)
                        setInt(ICONS[i], "setColorFilter", context.getColor(if (dim) R.color.widget_secondary else R.color.zikr_accent))
                    }
                }
            }
            setOnClickPendingIntent(R.id.times_root, Widgets.openApp(context))
        }
    }
}
