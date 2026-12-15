package app.zikrreminder

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.res.ColorStateList
import android.graphics.Typeface
import android.os.Build
import android.text.SpannableString
import android.text.Spanned
import android.text.format.DateFormat
import android.text.style.StyleSpan
import android.util.SizeF
import android.widget.RemoteViews
import java.util.Calendar
import java.util.Date

/** Every home-screen widget shares the same data, so any update request redraws all of them. */
abstract class BaseWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) = Widgets.updateAll(context)
    override fun onDisabled(context: Context) = Widgets.updateAll(context) // stops the refresh alarm when none are left
}

/** Draws all widgets and keeps them current: on every change, and at prayer times, midnight, etc. */
object Widgets {
    /** All widgets, in the order Settings lists them (and Strings.widgets names them). */
    enum class Kind(val cls: Class<out AppWidgetProvider>) {
        ZIKR(ZikrWidget::class.java),
        TASBIH(TasbihWidget::class.java),
        PRAYER(PrayerWidget::class.java),
        TIMES(TimesWidget::class.java),
        DONE(DoneWidget::class.java),
        ADHKAR(AdhkarWidget::class.java),
        PROGRESS(ProgressWidget::class.java),
        WEEK(WeekWidget::class.java),
        MONTH(MonthWidget::class.java),
        STATUS(StatusWidget::class.java),
    }

    private fun views(kind: Kind, context: Context, store: Store): RemoteViews = when (kind) {
        Kind.ZIKR -> ZikrWidget.views(context, store)
        Kind.TASBIH -> TasbihWidget.views(context, store)
        Kind.PRAYER -> PrayerWidget.views(context, store)
        Kind.TIMES -> TimesWidget.views(context, store)
        Kind.DONE -> DoneWidget.views(context, store)
        Kind.ADHKAR -> AdhkarWidget.views(context, store)
        Kind.PROGRESS -> ProgressWidget.views(context, store)
        Kind.WEEK -> WeekWidget.views(context, store)
        Kind.MONTH -> MonthWidget.views(context, store)
        Kind.STATUS -> StatusWidget.views(context, store)
    }

    fun updateAll(context: Context) {
        PauseTile.requestUpdate(context)
        val manager = AppWidgetManager.getInstance(context) ?: return
        val store = Store(context)
        var any = false
        for (kind in Kind.entries) {
            val ids = manager.getAppWidgetIds(ComponentName(context, kind.cls))
            if (ids.isEmpty()) continue
            any = true
            manager.updateAppWidget(ids, views(kind, context, store))
        }
        scheduleRefresh(context, store, any)
    }

    /**
     * Widgets can't redraw themselves, so one alarm wakes them at the next moment something changes
     * on its own: a prayer time, midnight, morning/evening adhkar switching, quiet hours or a pause ending.
     * It doesn't wake the phone; if the screen is off it runs when the screen comes back on.
     */
    private fun scheduleRefresh(context: Context, store: Store, any: Boolean) {
        val alarms = context.getSystemService(AlarmManager::class.java)
        val intent = Scheduler.broadcast(context, 3, ReminderReceiver.ACTION_REFRESH)
        if (!any) {
            alarms.cancel(intent)
            return
        }
        val now = System.currentTimeMillis()
        val times = mutableListOf(QuietPeriod.at(now, 1, 0))
        for (day in 0..1) {
            if (store.hasLocation) {
                val t = PrayerTimes.forDay(store.prayerLat, store.prayerLon, QuietPeriod.at(now, day, 12 * 60), store.prayerMethod, store.asrHanafi)
                times += t.toList() // the prayers, and sunrise (when Fajr's time ends)
            }
            times += QuietPeriod.at(now, day, Events.eveningStart(store))
            times += QuietPeriod.at(now, day, Events.morningStart(store))
        }
        store.quietEnd(now)?.let { times += it }
        if (store.pausedUntil > now && store.pausedUntil != Store.PAUSED_FOREVER) times += store.pausedUntil
        val next = times.filter { it > now + 1_000 }.minOrNull() ?: return
        val at = next + 1_000
        if (Build.VERSION.SDK_INT >= 31 && !alarms.canScheduleExactAlarms()) {
            alarms.set(AlarmManager.RTC, at, intent)
        } else {
            alarms.setExact(AlarmManager.RTC, at, intent)
        }
    }

    /** ("Next at", "18:05"), ("Paused until", "15:30"), ("Quiet until", "17:00"), or ("", "Paused"). */
    fun statusParts(context: Context, store: Store): Pair<String, String> {
        val s = store.s
        val now = System.currentTimeMillis()
        val paused = store.pausedUntil
        val format = DateFormat.getTimeFormat(context)
        fun time(t: Long) = format.format(Date(t))
        val quietEnd = store.quietEnd(now)
        return when {
            paused == Store.PAUSED_FOREVER -> "" to s.paused
            paused > now -> s.pausedUntilLabel to time(paused)
            quietEnd != null -> s.quietUntilLabel to time(quietEnd)
            store.nextDue > 0 -> s.nextAtLabel to time(store.nextDue)
            else -> "" to ""
        }
    }

    /** "Next at 18:05" (short, for the quick panel) or "Next reminder at 18:05" (the main screen). */
    fun status(context: Context, store: Store, short: Boolean): String {
        if (short) return statusParts(context, store).toList().filter { it.isNotEmpty() }.joinToString(" ")
        val s = store.s
        val now = System.currentTimeMillis()
        val paused = store.pausedUntil
        val format = DateFormat.getTimeFormat(context)
        fun time(t: Long) = format.format(Date(t))
        val quietEnd = store.quietEnd(now)
        return when {
            paused == Store.PAUSED_FOREVER -> s.paused
            paused > now -> s.pausedUntil(time(paused))
            quietEnd != null -> s.quietUntil(time(quietEnd))
            store.nextDue > 0 -> s.nextAt(time(store.nextDue))
            else -> ""
        }
    }

    /** Android 12+ picks the layout that fits the widget's current size; older versions get [large]. */
    fun responsive(small: RemoteViews, smallSize: SizeF, large: RemoteViews, largeSize: SizeF): RemoteViews =
        if (Build.VERSION.SDK_INT >= 31) RemoteViews(mapOf(smallSize to small, largeSize to large)) else large

    fun broadcast(context: Context, action: String): PendingIntent = Notifier.receiverIntent(context, action)

    fun open(context: Context, requestCode: Int, intent: Intent): PendingIntent = PendingIntent.getActivity(
        context, requestCode, intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    fun openApp(context: Context) = open(context, 6, Intent(context, MainActivity::class.java))

    // MARK: Theme colours
    // The home screen draws widgets, so colours are sent as (light, dark) pairs and the home screen picks one
    // by its own dark mode (Android 12+). The Night theme sends its dark colours for both. Before Android 12,
    // widgets keep the layouts' default Sage colours.

    private fun themePair(context: Context): Pair<ThemeColors, ThemeColors> {
        val theme = Store(context).appTheme
        return Themes.colors(theme, theme.alwaysDark) to Themes.colors(theme, true)
    }

    /** A widget layout, recoloured for the chosen theme (see WidgetRoles, generated from the layouts). */
    fun inflate(context: Context, layout: Int): RemoteViews {
        val views = RemoteViews(context.packageName, layout)
        if (Build.VERSION.SDK_INT < 31) return views
        val (light, dark) = themePair(context)
        for ((id, role) in WidgetRoles.byLayout[layout].orEmpty()) {
            when (role) {
                WidgetRoles.Role.TEXT -> views.setColorInt(id, "setTextColor", light.text, dark.text)
                WidgetRoles.Role.SECONDARY -> views.setColorInt(id, "setTextColor", light.secondary, dark.secondary)
                WidgetRoles.Role.ACCENT -> views.setColorInt(id, "setTextColor", light.accent, dark.accent)
                WidgetRoles.Role.GOLD -> views.setColorInt(id, "setTextColor", light.gold, dark.gold)
                WidgetRoles.Role.ICON_ACCENT -> views.setColorInt(id, "setColorFilter", light.accent, dark.accent)
                WidgetRoles.Role.ICON_SECONDARY -> views.setColorInt(id, "setColorFilter", light.secondary, dark.secondary)
                WidgetRoles.Role.RING -> {
                    tint(views, id, "setProgressTintList", light.accent, dark.accent)
                    tint(views, id, "setProgressBackgroundTintList", light.soft, dark.soft)
                }
                WidgetRoles.Role.CARD -> tint(views, id, "setBackgroundTintList", light.card, dark.card)
                WidgetRoles.Role.FILL -> tint(views, id, "setBackgroundTintList", light.fill, dark.fill)
            }
        }
        return views
    }

    private fun tint(views: RemoteViews, id: Int, method: String, light: Int, dark: Int) =
        views.setColorStateList(id, method, ColorStateList.valueOf(light), ColorStateList.valueOf(dark))

    /** Theme-coloured text (lighter in dark mode), e.g. today in the 7-day and 30-day widgets. */
    fun accentText(context: Context, views: RemoteViews, id: Int) {
        if (Build.VERSION.SDK_INT < 31) return views.setTextColor(id, Palette.green(context))
        val (light, dark) = themePair(context)
        views.setColorInt(id, "setTextColor", light.accent, dark.accent)
    }

    /** Gold text for completed things. */
    fun goldText(context: Context, views: RemoteViews, id: Int) {
        if (Build.VERSION.SDK_INT < 31) return
        val (light, dark) = themePair(context)
        views.setColorInt(id, "setTextColor", light.gold, dark.gold)
    }

    /** A ring (or bar) that turns gold when complete, like the rings inside the app. */
    fun goldRing(context: Context, views: RemoteViews, id: Int) {
        if (Build.VERSION.SDK_INT < 31) return
        val (light, dark) = themePair(context)
        tint(views, id, "setProgressTintList", light.gold, dark.gold)
    }

    /**
     * A bar for a day below the goal, in the theme's leaf colour: in the themes whose accent is itself gold, it keeps
     * those days apart from the gold ones, as on the Progress page.
     */
    fun leafBar(context: Context, views: RemoteViews, id: Int) {
        if (Build.VERSION.SDK_INT < 31) return
        val (light, dark) = themePair(context)
        tint(views, id, "setProgressTintList", light.leaf ?: light.accent, dark.leaf ?: dark.accent)
    }

    /** A highlight behind a view: solid theme colour ([soft] = false) or the soft one. */
    fun highlight(context: Context, views: RemoteViews, id: Int, soft: Boolean) {
        views.setInt(id, "setBackgroundResource", if (soft) R.drawable.widget_pill_soft else R.drawable.widget_pill_green)
        if (Build.VERSION.SDK_INT < 31) return
        val (light, dark) = themePair(context)
        if (soft) tint(views, id, "setBackgroundTintList", light.soft, dark.soft)
        else tint(views, id, "setBackgroundTintList", light.fill, dark.fill)
    }

    /** An outline around a view, in a lighter shade of [highlight]'s colour: the quieter of the two. */
    fun outline(context: Context, views: RemoteViews, id: Int) {
        views.setInt(id, "setBackgroundResource", R.drawable.widget_pill_outline)
        if (Build.VERSION.SDK_INT < 31) return
        val (light, dark) = themePair(context)
        tint(views, id, "setBackgroundTintList", blend(light.fill, light.text, 0.35f), blend(dark.fill, dark.text, 0.35f))
    }

    /**
     * Removes a [highlight] or [outline]. The home screen applies each update on top of the widget it's already
     * showing, so a highlight from an earlier update (e.g. on the previous prayer) stays unless it's cleared.
     */
    fun clearHighlight(views: RemoteViews, id: Int) = views.setInt(id, "setBackgroundResource", 0)

    fun bold(text: String): CharSequence = SpannableString(text).apply {
        setSpan(StyleSpan(Typeface.BOLD), 0, length, Spanned.SPAN_EXCLUSIVE_EXCLUSIVE)
    }
}

/** 1×1: a round Готово button with today's count. */
class DoneWidget : BaseWidget() {
    companion object {
        fun views(context: Context, store: Store) = Widgets.inflate(context, R.layout.widget_done).apply {
            val s = store.s
            setTextViewText(R.id.done_count, "${store.todayCount}")
            setTextViewText(R.id.done_label, if (store.reminderPending) "${s.done} •" else s.done)
            setOnClickPendingIntent(R.id.done_root, Widgets.broadcast(context, ReminderReceiver.ACTION_WIDGET_DONE))
        }
    }
}

/** 2×1: when the next reminder comes, with a pause / resume button. */
class StatusWidget : BaseWidget() {
    companion object {
        fun views(context: Context, store: Store) = Widgets.inflate(context, R.layout.widget_status).apply {
            val s = store.s
            val (label, value) = Widgets.statusParts(context, store)
            setTextViewText(R.id.status_title, label.ifEmpty { s.sectionReminders })
            setTextViewText(R.id.status_text, value.ifEmpty { "—" })
            if (store.isPaused) {
                setImageViewResource(R.id.status_button, R.drawable.ic_play)
                setContentDescription(R.id.status_button, s.resume)
                setOnClickPendingIntent(R.id.status_button, Widgets.broadcast(context, ReminderReceiver.ACTION_RESUME))
            } else {
                setImageViewResource(R.id.status_button, R.drawable.ic_pause)
                setContentDescription(R.id.status_button, s.pause)
                setOnClickPendingIntent(
                    R.id.status_button,
                    Widgets.open(context, 10, Intent(context, ActionActivity::class.java).setAction(ActionActivity.ACTION_PAUSE)),
                )
            }
            setOnClickPendingIntent(R.id.status_root, Widgets.openApp(context))
        }
    }
}

/** 4×1: morning adhkar in the morning, evening adhkar in the evening, and how many are read today. */
class AdhkarWidget : BaseWidget() {
    companion object {
        fun views(context: Context, store: Store) = Widgets.inflate(context, R.layout.widget_adhkar).apply {
            val s = store.s
            val evening = Events.isEvening(store)
            val list = Adhkar.list(evening)
            val progress = store.adhkarProgress(evening)
            val done = list.count { (progress[it.id] ?: 0) >= it.repeat }
            val complete = done == list.size
            setTextViewText(R.id.adhkar_icon, if (evening) "🌙" else "☀️")
            setTextViewText(R.id.adhkar_title, if (evening) s.eveningAdhkar else s.morningAdhkar)
            setTextViewText(R.id.adhkar_status, if (complete) "✓" else s.ofGoal(done, list.size))
            if (complete) Widgets.goldText(context, this, R.id.adhkar_status)
            setProgressBar(R.id.adhkar_progress, list.size, done, false)
            val intent = MainActivity.adhkar(context, evening = evening)
            setOnClickPendingIntent(R.id.adhkar_root, Widgets.open(context, if (evening) 9 else 8, intent))
        }
    }
}

/** 2×2: a ring towards the daily goal, and how many days this month had zikr. */
class ProgressWidget : BaseWidget() {
    companion object {
        fun views(context: Context, store: Store): RemoteViews {
            val small = fill(context, store, Widgets.inflate(context, R.layout.widget_progress_small), large = false)
            val large = fill(context, store, Widgets.inflate(context, R.layout.widget_progress), large = true)
            return Widgets.responsive(small, SizeF(100f, 100f), large, SizeF(130f, 170f))
        }

        private fun fill(context: Context, store: Store, views: RemoteViews, large: Boolean) = views.apply {
            val s = store.s
            val count = store.todayCount
            val goal = store.dailyGoal
            setTextViewText(R.id.progress_count, "$count")
            setTextViewText(R.id.progress_goal, "/ $goal")
            setProgressBar(R.id.progress_ring, goal, count.coerceAtMost(goal), false)
            if (count >= goal) Widgets.goldRing(context, this, R.id.progress_ring)
            if (large) {
                setTextViewText(R.id.progress_title, s.todayTitle)
                val (active, days) = store.monthConsistency
                setTextViewText(R.id.progress_streak, if (count >= goal) s.goalReached else "🌿 " + s.daysOf(active, days))
                if (count >= goal) Widgets.goldText(context, this, R.id.progress_streak)
            }
            setOnClickPendingIntent(R.id.progress_root, Widgets.openApp(context))
        }
    }
}

/** 4×2: a bar for each of the last 7 days, today on the right. */
class WeekWidget : BaseWidget() {
    companion object {
        private val BARS = listOf(R.id.week_bar0, R.id.week_bar1, R.id.week_bar2, R.id.week_bar3, R.id.week_bar4, R.id.week_bar5, R.id.week_bar6)
        private val VALUES = listOf(R.id.week_value0, R.id.week_value1, R.id.week_value2, R.id.week_value3, R.id.week_value4, R.id.week_value5, R.id.week_value6)
        private val DAYS = listOf(R.id.week_day0, R.id.week_day1, R.id.week_day2, R.id.week_day3, R.id.week_day4, R.id.week_day5, R.id.week_day6)

        fun views(context: Context, store: Store) = Widgets.inflate(context, R.layout.widget_week).apply {
            val s = store.s
            val values = store.lastDays(7)
            val max = maxOf(store.dailyGoal, values.max(), 1)
            setTextViewText(R.id.week_title, "${s.history} · ${s.last7}")
            setTextViewText(R.id.week_average, s.averagePerDay(values.sum() / 7))
            for (i in 0 until 7) {
                val day = Calendar.getInstance().apply { add(Calendar.DAY_OF_YEAR, i - 6) }
                val name = s.weekdaysShort[QuietPeriod.mondayIndex(day)]
                setProgressBar(BARS[i], max, values[i], false)
                setTextViewText(VALUES[i], if (values[i] > 0) "${values[i]}" else "")
                if (i == 6) {
                    setTextViewText(DAYS[i], Widgets.bold(name))
                    Widgets.accentText(context, this, DAYS[i])
                } else {
                    setTextViewText(DAYS[i], name)
                }
            }
            setOnClickPendingIntent(R.id.week_root, Widgets.openApp(context))
        }
    }
}

/**
 * 4×2: a bar for each of the last 30 days, today on the right. Days that reached the goal are gold, as on the
 * Progress page, and the goal itself is a dashed line across the bars.
 */
class MonthWidget : BaseWidget() {
    companion object {
        private const val DAYS = 30
        private val BARS = listOf(
            R.id.month_bar0, R.id.month_bar1, R.id.month_bar2, R.id.month_bar3, R.id.month_bar4, R.id.month_bar5,
            R.id.month_bar6, R.id.month_bar7, R.id.month_bar8, R.id.month_bar9, R.id.month_bar10, R.id.month_bar11,
            R.id.month_bar12, R.id.month_bar13, R.id.month_bar14, R.id.month_bar15, R.id.month_bar16, R.id.month_bar17,
            R.id.month_bar18, R.id.month_bar19, R.id.month_bar20, R.id.month_bar21, R.id.month_bar22, R.id.month_bar23,
            R.id.month_bar24, R.id.month_bar25, R.id.month_bar26, R.id.month_bar27, R.id.month_bar28, R.id.month_bar29,
        )
        /** Under the last bar of each five: the 5th, 10th … 30th day (today). */
        private val LABELS = listOf(R.id.month_day0, R.id.month_day1, R.id.month_day2, R.id.month_day3, R.id.month_day4, R.id.month_day5)

        fun views(context: Context, store: Store) = Widgets.inflate(context, R.layout.widget_month).apply {
            val s = store.s
            val values = store.lastDays(DAYS)
            val goal = store.dailyGoal
            val top = maxOf(goal, values.max(), 1)
            setTextViewText(R.id.month_title, "${s.history} · ${s.last30}")
            setTextViewText(R.id.month_average, s.averagePerDay(values.sum() / DAYS))
            values.forEachIndexed { i, value ->
                setProgressBar(BARS[i], top, value, false)
                if (value >= goal) Widgets.goldRing(context, this, BARS[i]) else Widgets.leafBar(context, this, BARS[i])
            }
            setProgressBar(R.id.month_goal, top, goal, false)
            Widgets.goldRing(context, this, R.id.month_goal)
            LABELS.forEachIndexed { k, id ->
                val daysAgo = (DAYS - 1) - (5 * k + 4)
                val day = Calendar.getInstance().apply { add(Calendar.DAY_OF_YEAR, -daysAgo) }.get(Calendar.DAY_OF_MONTH)
                if (daysAgo == 0) {
                    setTextViewText(id, Widgets.bold("$day"))
                    Widgets.accentText(context, this, id)
                } else {
                    setTextViewText(id, "$day")
                }
            }
            setOnClickPendingIntent(R.id.month_root, Widgets.open(context, 11, MainActivity.progress(context, days = DAYS)))
        }
    }
}
