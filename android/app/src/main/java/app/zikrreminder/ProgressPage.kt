package app.zikrreminder

import android.app.AlertDialog
import android.content.ContextWrapper
import android.content.res.ColorStateList
import android.graphics.Color
import android.graphics.drawable.GradientDrawable
import android.graphics.drawable.RippleDrawable
import android.text.TextUtils
import android.view.Gravity
import android.view.View
import android.widget.ScrollView
import java.text.NumberFormat
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale

/**
 * Progress: today, days this month and all time; this month as a garden (a leaf for each day with zikr,
 * gold at the goal); the last 7 or 30 days; and the coming days of the Islamic calendar.
 */
class ProgressPage(private val host: MainActivity) : ContextWrapper(host), Page {
    private val store get() = host.store
    private val content = vertical()
    private val scroll = ScrollView(host).apply {
        isVerticalScrollBarEnabled = false
        clipToPadding = false
        addView(content)
    }
    override val view: View get() = scroll
    private var showMonth = false

    /** Shows the last 7 or 30 days in the history card (the 30-day widget opens Progress on 30). */
    fun showHistory(days: Int) {
        showMonth = days == 30
        render(animate = false)
    }

    private val dark get() = Palette.isDark(this)
    private val bright get() = if (dark) blend(Palette.accent(this), Color.WHITE, 0.22f) else Palette.accent(this)
    private val locale get() = Locale(store.translationLanguage.code)

    override fun applyInsets(top: Int, bottom: Int) {
        content.setPadding(dp(20), top + dp(16), dp(20), bottom + dp(4))
    }

    override fun onShow() = render(animate = true)
    override fun onStoreChanged() = render(animate = false)

    private fun render(animate: Boolean) {
        val y = scroll.scrollY
        content.removeAllViews()
        content.addView(display(store.s.tabProgress, 34f).lp(top = 6, start = 2))
        addStats()
        addGarden(animate)
        addHistory()
        addCalendar()
        scroll.post { scroll.scrollTo(0, y) }
        if (animate) for (i in 0 until content.childCount) content.getChildAt(i).enter(delay = 45L * i.coerceAtMost(8))
    }

    private fun addStats() {
        val s = store.s
        val (active, days) = store.monthConsistency
        val row = horizontal().lp(top = 16)
        val all = listOf(
            "${store.todayCount}" to s.statToday,
            "$active/$days" to s.statThisMonth,
            NumberFormat.getIntegerInstance(locale).format(store.totalCount) to s.statAllTime,
        )
        all.forEachIndexed { i, (value, name) ->
            row.addView(vertical().apply {
                background = glass(20)
                setPadding(dp(14), dp(14), dp(10), dp(12))
                addView(display(value, 27f, if (dark) blend(Palette.text(context), Palette.goldShape(context), 0.35f) else Palette.text(context)).apply {
                    maxLines = 1
                    setAutoSizeTextTypeUniformWithConfiguration(14, 27, 1, android.util.TypedValue.COMPLEX_UNIT_SP)
                })
                addView(label(name, 11.5f, Palette.secondary(context)).apply { maxLines = 2 }.lp(top = 6))
            }.lp(width = 0, weight = 1f, start = if (i > 0) 4 else 0, end = if (i < all.lastIndex) 4 else 0))
        }
        content.addView(row)
    }

    private fun addGarden(animate: Boolean) {
        val s = store.s
        val (active, days) = store.monthConsistency
        val month = SimpleDateFormat("LLLL", locale).format(Date()).replaceFirstChar { it.titlecase(locale) }
        val c = Calendar.getInstance()
        val garden = MonthGarden(this).apply {
            counts = store.thisMonthCounts()
            daysInMonth = c.getActualMaximum(Calendar.DAY_OF_MONTH)
            firstWeekday = QuietPeriod.mondayIndex(Calendar.getInstance().apply { set(Calendar.DAY_OF_MONTH, 1) })
            goal = store.dailyGoal
            weekdayLabels = s.weekdaysShort.map { it.take(2) }
        }
        content.addView(card().apply {
            setPadding(dp(14), dp(16), dp(14), dp(14))
            val header = horizontal()
            header.addView(display(month, 23f).lp(width = 0, weight = 1f, start = 4))
            header.addView(label(s.daysOf(active, days), 12.5f, bright, bold = true).lp(width = WRAP, end = 4))
            addView(header)
            addView(garden.lp(top = 12))
            val legend = horizontal().apply { gravity = Gravity.CENTER }
            legend.addView(legendItem(Palette.goldShape(context), filled = true, s.legendGoal))
            legend.addView(legendItem(Palette.leaf(context), filled = true, s.legendSome).lp(width = WRAP, start = 16))
            legend.addView(legendItem(if (dark) Color.argb(80, 255, 255, 255) else Palette.divider(context), filled = false, s.legendMissed).lp(width = WRAP, start = 16))
            addView(legend.lp(top = 10))
        }.lp(top = 14))
        if (animate) garden.growIn()
    }

    private fun legendItem(color: Int, filled: Boolean, name: String): View = horizontal().apply {
        addView(View(context).apply {
            background = GradientDrawable().apply {
                shape = GradientDrawable.OVAL
                if (filled) setColor(color) else setStroke(dp(1) * 3 / 2, color)
            }
        }.lp(width = dp(9), height = dp(9)))
        addView(label(name, 11.5f, Palette.secondary(context)).lp(width = WRAP, start = 6))
    }

    private fun addHistory() {
        val s = store.s
        val days = if (showMonth) 30 else 7
        val values = store.lastDays(days)
        content.addView(card().apply {
            setPadding(dp(16), dp(14), dp(16), dp(14))
            val header = horizontal()
            header.addView(display(s.history, 23f).lp(width = 0, weight = 1f, start = 2))
            header.addView(segmented(listOf(null to s.last7, null to s.last30), if (showMonth) 1 else 0, heightDp = 32) {
                showMonth = it == 1
                render(animate = false)
            }.lp(width = dp(170)))
            addView(header)
            val labels = (days - 1 downTo 0).map { ago ->
                val day = Calendar.getInstance().apply { add(Calendar.DAY_OF_YEAR, -ago) }
                if (showMonth) {
                    if (ago % 5 == 0) "${day.get(Calendar.DAY_OF_MONTH)}" else ""
                } else {
                    s.weekdaysShort[QuietPeriod.mondayIndex(day)].take(2)
                }
            }
            addView(BarChart(context).apply {
                this.values = values
                goal = store.dailyGoal
                this.labels = labels
                goalLabel = s.goalLine(store.dailyGoal)
            }.lp(top = 14, height = dp(140)))
            addView(label(s.averagePerDay(values.sum() / days), 12.5f, Palette.secondary(context)).lp(top = 8, start = 2))
        }.lp(top = 14))
    }

    private fun addCalendar() {
        val s = store.s
        val language = store.translationLanguage
        val upcoming = IslamicCalendarDays.upcoming(store, 3)
        if (upcoming.isEmpty()) return
        content.addView(caps(s.islamicCalendar).lp(top = 24, start = 4))
        content.addView(card().apply {
            val icons = listOf(R.drawable.ic_ui_moon, R.drawable.ic_ui_cal, R.drawable.ic_ui_spark)
            upcoming.forEachIndexed { i, (day, inDays) ->
                if (i > 0) addView(divider())
                val today = inDays == 0
                addView(horizontal().apply {
                    setPadding(dp(16), dp(14), dp(16), dp(14))
                    background = RippleDrawable(ColorStateList.valueOf(Color.argb(40, 255, 255, 255)), null, android.graphics.drawable.ColorDrawable(Color.WHITE))
                    addView(iconTile(icons[i % icons.size], 38, 19))
                    val texts = vertical()
                    texts.addView(label(day.name(language), 15f, if (today) bright else Palette.text(context), bold = true))
                    if (today) texts.addView(label(day.note(language), 12.5f, Palette.secondary(context)).apply {
                        maxLines = 3
                        ellipsize = TextUtils.TruncateAt.END
                    }.lp(top = 2))
                    addView(texts.lp(width = 0, weight = 1f, start = 12, end = 8))
                    addView(label(s.inDays(inDays), 12f, bright, bold = true).apply {
                        background = GradientDrawable().apply { cornerRadius = dp(99).toFloat(); setColor(withAlpha(Palette.accent(context), 0.12f)) }
                        setPadding(dp(10), dp(5), dp(10), dp(5))
                    }.lp(width = WRAP))
                    setOnClickListener { showDay(day) }
                })
            }
        }.lp(top = 10))
    }

    private fun showDay(day: SacredDay) {
        val language = store.translationLanguage
        AlertDialog.Builder(host)
            .setTitle(day.name(language))
            .setMessage("${day.note(language)}\n\n${day.source.text(language)}")
            .setPositiveButton("OK", null)
            .show()
    }
}
