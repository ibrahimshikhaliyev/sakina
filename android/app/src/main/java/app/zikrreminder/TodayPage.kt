package app.zikrreminder

import android.animation.ValueAnimator
import android.app.AlertDialog
import android.app.NotificationManager
import android.content.ContextWrapper
import android.content.Intent
import android.content.res.ColorStateList
import android.graphics.Color
import android.graphics.drawable.GradientDrawable
import android.graphics.drawable.RippleDrawable
import android.net.Uri
import android.os.PowerManager
import android.provider.Settings
import android.text.TextUtils
import android.text.format.DateFormat
import android.util.TypedValue
import android.view.Gravity
import android.view.View
import android.view.animation.PathInterpolator
import android.widget.FrameLayout
import android.widget.ScrollView
import java.text.NumberFormat
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import kotlin.math.roundToInt

/**
 * Today: the Hijri date, today's zikr in a glowing ring, the next reminder with Remind me now and Pause,
 * prayer times, today's adhkar as tiles, the zikr list and My duas (each with + to add one), and the next special day.
 */
/** How long Today's ring shows the times left after a tap, before going back to today's count. */
private const val LEFT_SHOWN_MS = 4_000L
/** How long the ring's number takes to roll to the times left, and back. */
private const val ROLL_MS = 300L

class TodayPage(private val host: MainActivity) : ContextWrapper(host), Page {
    private val store get() = host.store
    private val content = vertical()
    private val scroll = ScrollView(host).apply {
        isVerticalScrollBarEnabled = false
        clipToPadding = false
        addView(content)
    }
    override val view: View get() = scroll

    /** The count the ring showed last, so a change animates from there. */
    private var shownCount = -1
    private var rendering = false

    /** Gold text: a little lighter in the dark so it glows. */
    private val bright get() = if (Palette.isDark(this)) blend(Palette.accent(this), Color.WHITE, 0.22f) else Palette.accent(this)

    override fun applyInsets(top: Int, bottom: Int) {
        content.setPadding(dp(20), top + dp(16), dp(20), bottom + dp(4))
    }

    override fun onShow() = render(animate = true)
    override fun onStoreChanged() = render(animate = false)

    private fun render(animate: Boolean) {
        if (rendering) return // saving inside render (the goal's celebration) calls back here
        rendering = true
        val y = scroll.scrollY
        content.removeAllViews()
        addHeader()
        addWaiting()
        addHero(animate)
        addReminderCard()
        addNotices()
        addTip()
        addPrayers()
        addAdhkarTiles()
        addLists()
        addComingUp()
        addQuote()
        scroll.post { scroll.scrollTo(0, y) }
        if (animate) for (i in 0 until content.childCount) content.getChildAt(i).enter(delay = 45L * i.coerceAtMost(10))
        rendering = false
    }

    private val locale get() = Locale(store.translationLanguage.code)

    // MARK: Header: the special day or weekday, the Hijri date, the moon.

    private fun addHeader() {
        val s = store.s
        val language = store.translationLanguage
        val now = Date()
        val date = Hijri.today(store)
        val special = IslamicCalendarDays.on(System.currentTimeMillis(), store.hijriOffset).firstOrNull()
        val weekday = SimpleDateFormat("EEEE", locale).format(now).replaceFirstChar { it.titlecase(locale) }
        val dayMonth = SimpleDateFormat("d MMMM", locale).format(now)

        val texts = vertical()
        texts.addView(caps(special?.name(language) ?: weekday, Palette.accent(this), 11.5f).apply {
            maxLines = 1
            ellipsize = TextUtils.TruncateAt.END
        })
        texts.addView(display("${date.day} ${Hijri.monthName(date.month, language)}", 31f).lp(top = 7))
        texts.addView(label("${s.hijriYear(date.year)} · ${if (special != null) "$weekday, " else ""}$dayMonth", 13.5f, Palette.secondary(this)).lp(top = 7))
        if (special != null) texts.setOnClickListener { showDay(special) }

        val row = horizontal().apply { gravity = Gravity.TOP }
        // Tonight's moon shines in the sky behind (NightSky); in the light themes, where the sky has none, it's here.
        row.addView(texts.lp(width = 0, weight = 1f, end = 12))
        if (!Palette.isDark(this)) row.addView(FrameLayout(this).apply {
            background = GradientDrawable().apply {
                shape = GradientDrawable.OVAL
                gradientType = GradientDrawable.RADIAL_GRADIENT
                gradientRadius = dpf(28f)
                colors = intArrayOf(withAlpha(Palette.goldShape(context), 0.18f), Color.TRANSPARENT)
            }
            addView(MoonView(context, date.day).flp(dp(30), dp(30), Gravity.CENTER))
        }.lp(width = dp(56), height = dp(56)))
        content.addView(row.lp(top = 4))
    }

    // MARK: "5 reminders came. Did you say them?" (Settings → Reminders → Count reminders later)

    /** "Only some of them": how many to count (null: all). */
    private var someWaiting: Int? = null

    /**
     * The reminders that came and weren't answered, asked about all at once: count all of them, only some, or none.
     * With Count reminders later nobody has to tap a reminder when it comes.
     */
    private fun addWaiting() {
        val waiting = store.waitingReminders
        if (waiting.isEmpty()) {
            someWaiting = null
            return
        }
        val s = store.s
        val total = waiting.size
        val count = (someWaiting ?: total).coerceIn(1, total)
        val card = card().apply {
            background = glass(24, highlight = true)
            setPadding(dp(18), dp(16), dp(18), dp(16))
        }
        val row = horizontal().apply { gravity = Gravity.TOP }
        row.addView(iconTile(R.drawable.ic_ui_bell, 42, 20))
        val texts = vertical()
        texts.addView(label(s.waitingTitle(total), 16.5f, bold = true))
        texts.addView(label(waitingNames(waiting), 13f, Palette.secondary(this)).apply {
            maxLines = 2
            ellipsize = TextUtils.TruncateAt.END
        }.lp(top = 3))
        row.addView(texts.lp(width = 0, weight = 1f, start = 12))
        card.addView(row)
        card.addView(display(s.waitingQuestion(total), 22f, bright).lp(top = 14))

        if (someWaiting != null) {
            fun step(icon: Int, name: String, to: Int) = circleButton(icon, name, 44) {
                someWaiting = to
                render(animate = false)
            }.apply {
                isEnabled = to != count
                alpha = if (isEnabled) 1f else 0.4f
            }
            val stepper = horizontal().apply { gravity = Gravity.CENTER_VERTICAL }
            stepper.addView(step(R.drawable.ic_ui_minus, "−1", (count - 1).coerceAtLeast(1)))
            stepper.addView(display("$count", 30f).apply {
                gravity = Gravity.CENTER
                minWidth = dp(64)
            }.lp(width = WRAP))
            stepper.addView(step(R.drawable.ic_ui_plus, "+1", (count + 1).coerceAtMost(total)))
            card.addView(stepper.lp(top = 12))
        }

        card.addView(pillButton(s.waitingYes(count), primary = true) {
            someWaiting = null
            vibrate(40)
            ReminderActions.confirmWaiting(host, count)
        }.lp(top = 14))
        card.addView(pillButton(s.waitingNo, primary = false) {
            someWaiting = null
            ReminderActions.skipWaiting(host)
        }.lp(top = 8))
        if (total > 1 && someWaiting == null) {
            card.addView(label(s.waitingSome, 13.5f, bright, bold = true).apply {
                setPadding(0, dp(8), dp(12), dp(8))
                setOnClickListener {
                    someWaiting = total - 1
                    render(animate = false)
                }
            }.lp(top = 6, width = WRAP))
        }
        card.addView(label(s.waitingHint, 12.5f, Palette.secondary(this)).lp(top = 6))
        content.addView(card.lp(top = 18))
    }

    /** The zikr that came, each once, the latest first: "SubhanAllah · Alhamdulillah · …". */
    private fun waitingNames(waiting: List<Store.WaitingReminder>): String {
        val names = waiting.asReversed().map { it.zikr }.distinct()
            .mapNotNull { id -> store.findZikr(id)?.let { it.transliteration.ifEmpty { it.arabic } } }
        return names.take(3).joinToString(" · ") + if (names.size > 3) " …" else ""
    }

    // MARK: Today's zikr

    private fun addHero(animate: Boolean) {
        val s = store.s
        val count = store.todayCount
        val goal = store.dailyGoal
        val hero = FrameLayout(this).apply {
            background = glass(28)
            clipToOutline = true
        }
        hero.addView(View(this).apply {
            background = GradientDrawable().apply {
                shape = GradientDrawable.OVAL
                gradientType = GradientDrawable.RADIAL_GRADIENT
                gradientRadius = dpf(150f)
                colors = intArrayOf(withAlpha(Palette.accent(context), if (Palette.isDark(context)) 0.2f else 0.1f), Color.TRANSPARENT)
            }
        }, FrameLayout.LayoutParams(dp(300), dp(300), Gravity.CENTER_HORIZONTAL).apply { topMargin = -dp(80) })

        val column = vertical().apply {
            gravity = Gravity.CENTER_HORIZONTAL
            setPadding(dp(14), dp(20), dp(14), dp(14))
        }
        val ring = ProgressRing(this).apply {
            thickness = dpf(9f)
            capsSub = true
            progress = count / goal.toFloat()
            centerText = "$count"
            subText = s.ofGoalToday(goal)
        }
        column.addView(ring.lp(width = dp(196), height = dp(196)))
        var filling: ValueAnimator? = null
        if (animate || shownCount in 0 until count) {
            val from = if (animate) 0 else shownCount
            filling = ring.animateTo(count / goal.toFloat(), from / goal.toFloat(), count, from, duration = if (animate) 1000 else 450)
        }
        shownCount = count
        ring.contentDescription = "$count ${s.ofGoalToday(goal)}"
        // Tap the ring: today's number rolls up and away, and how many are left to the goal comes up from below
        // ("79 LEFT TO THE GOAL"), while the way still to go round the ring tints softly. It rolls back by itself
        // after a few seconds, or on a second tap. Once the goal is reached, "Goal reached" below says it all.
        if (count < goal) {
            ring.backText = "${goal - count}"
            ring.backSub = s.leftToGoal
            var showingLeft = false
            var rolling: ValueAnimator? = null
            fun show(left: Boolean) {
                showingLeft = left
                ring.contentDescription = if (left) "${goal - count} ${s.leftToGoal}" else "$count ${s.ofGoalToday(goal)}"
                rolling?.cancel()
                val to = if (left) 1f else 0f
                if (!animationsOn) { ring.roll = to; return }
                // From wherever it is, so a tap mid-roll just turns it round.
                rolling = ValueAnimator.ofFloat(ring.roll, to).apply {
                    duration = ROLL_MS
                    interpolator = PathInterpolator(0.3f, 0.9f, 0.35f, 1f)
                    addUpdateListener { ring.roll = it.animatedValue as Float }
                    start()
                }
            }
            val home = Runnable { show(false) }
            ring.setOnClickListener {
                filling?.end() // still counting up: finish now, so it doesn't write over the number
                filling = null
                ring.removeCallbacks(home)
                show(!showingLeft)
                if (showingLeft) ring.postDelayed(home, LEFT_SHOWN_MS)
            }
        }
        if (count >= goal) {
            column.addView(horizontal().apply {
                background = GradientDrawable().apply {
                    cornerRadius = dp(99).toFloat()
                    setColor(withAlpha(Palette.accent(context), 0.1f))
                    setStroke(dp(1), withAlpha(Palette.accent(context), 0.45f))
                }
                setPadding(dp(14), dp(7), dp(14), dp(7))
                addView(icon(R.drawable.ic_ui_check, 15, bright))
                addView(label(s.goalReached, 13f, bright, bold = true).lp(width = WRAP, start = 6))
            }.lp(width = WRAP, top = 8))
            if (store.celebratedDay != Store.dayKey()) {
                store.celebratedDay = Store.dayKey()
                ring.postDelayed({ Sparkles.burst(host, ring, gold = true) }, if (animate) 900 else 300)
            }
        }

        val (active, days) = store.monthConsistency
        val goalDays = store.thisMonthCounts().count { it >= goal }
        val stats = horizontal().lp(top = 16)
        stats.addView(stat(R.drawable.ic_ui_leaf, "$active/$days", s.statThisMonth).lp(width = 0, weight = 1f, end = 4))
        stats.addView(stat(R.drawable.ic_ui_target, "$goalDays", s.statGoalDays).lp(width = 0, weight = 1f, start = 4, end = 4))
        stats.addView(stat(R.drawable.ic_ui_spark, NumberFormat.getIntegerInstance(locale).format(store.totalCount), s.statAllTime).lp(width = 0, weight = 1f, start = 4))
        column.addView(stats)
        hero.addView(column, FrameLayout.LayoutParams(MATCH, WRAP))
        content.addView(hero.lp(top = 18))
    }

    private fun stat(res: Int, value: String, name: String): View = vertical().apply {
        gravity = Gravity.CENTER_HORIZONTAL
        setPadding(dp(4), dp(12), dp(4), dp(12))
        background = RippleDrawable(
            ColorStateList.valueOf(Color.argb(40, 255, 255, 255)),
            GradientDrawable().apply {
                cornerRadius = dp(18).toFloat()
                setColor(if (Palette.isDark(context)) Color.argb(10, 255, 255, 255) else Palette.greenSoft(context))
                setStroke(dp(1), Palette.hairline(context))
            }, null,
        )
        addView(icon(res, 18, Palette.accent(context)))
        addView(label(value, 17f, bold = true).apply { maxLines = 1 }.lp(width = WRAP, top = 5))
        addView(label(name, 11f, Palette.secondary(context)).apply { gravity = Gravity.CENTER; maxLines = 2 }.lp(width = WRAP, top = 1))
        setOnClickListener { host.show(Tab.PROGRESS) }
    }

    // MARK: Next reminder, Remind me now, Pause

    private fun addReminderCard() {
        val s = store.s
        val card = card().apply { setPadding(dp(16), dp(16), dp(16), dp(16)) }
        val (title, value) = Widgets.statusParts(this, store)
        if (value.isNotEmpty()) {
            val row = horizontal()
            row.addView(iconTile(if (store.isPaused) R.drawable.ic_ui_pause else R.drawable.ic_ui_bell, 42, 20))
            val texts = vertical()
            if (title.isNotEmpty()) texts.addView(label(title, 12.5f, Palette.secondary(this)))
            texts.addView(label(value, 22f, bold = true))
            row.addView(texts.lp(width = 0, weight = 1f, start = 12))
            card.addView(row)
        }
        if (store.fatigueLevel > 0) {
            card.addView(label("${s.fatigueNote} · ${s.remindAsUsual} ›", 13.5f, bright).apply {
                setPadding(0, dp(4), 0, dp(4))
                setOnClickListener { store.resetFatigue(); Scheduler.reschedule(host, store) }
            }.lp(top = 10))
        } else if (store.isReturning) {
            card.addView(label(s.welcomeBack, 13.5f, bright).lp(top = 10))
        }
        val buttons = horizontal().lp(top = if (card.childCount > 0) 14 else 0)
        buttons.addView(pillButton(s.remindNow, primary = true) { ReminderActions.remindNow(host) }.lp(width = 0, weight = 1f, end = 5))
        val second = if (store.isPaused) {
            pillButton(s.resume, primary = false) { ReminderActions.resume(host) }
        } else {
            pillButton(s.pause, primary = false) { ReminderActions.pauseDialog(host, store).show() }
        }
        buttons.addView(second.lp(width = 0, weight = 1f, start = 5))
        card.addView(buttons)
        content.addView(card.lp(top = 12))
    }

    private fun addNotices() {
        val s = store.s
        if (!getSystemService(NotificationManager::class.java).areNotificationsEnabled()) {
            content.addView(notice(s.notificationsOffTitle, s.notificationsOffBody, s.turnOn) {
                startActivity(Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).putExtra(Settings.EXTRA_APP_PACKAGE, packageName))
            })
        }
        if (store.stayOnScreen && !store.answerLater && !Notifier.canStayOnScreen(this)) {
            content.addView(notice(s.fullScreenTitle, s.fullScreenBody, s.allow) {
                try {
                    startActivity(Intent(Settings.ACTION_MANAGE_APP_USE_FULL_SCREEN_INTENT, Uri.parse("package:$packageName")))
                } catch (e: Exception) {
                    startActivity(Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).putExtra(Settings.EXTRA_APP_PACKAGE, packageName))
                }
            })
        }
        if (!getSystemService(PowerManager::class.java).isIgnoringBatteryOptimizations(packageName)) {
            content.addView(notice(s.batteryTitle, s.batteryBody, s.allow) {
                try {
                    startActivity(Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS, Uri.parse("package:$packageName")))
                } catch (e: Exception) {
                    startActivity(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS))
                }
            })
        }
    }

    /** "Did you know?": one feature a day (Tour.kt). × hides it until tomorrow; Try it opens where it's set up. */
    private fun addTip() {
        val tip = Tips.today(store) ?: return
        val s = store.s
        val card = card().apply { setPadding(dp(18), dp(10), dp(6), dp(16)) }
        val top = horizontal().apply { gravity = Gravity.CENTER_VERTICAL }
        top.addView(icon(R.drawable.ic_ui_spark, 14))
        top.addView(caps(s.tipLabel, Palette.accent(this)).lp(width = 0, weight = 1f, start = 8))
        top.addView(label("×", 24f, Palette.secondary(this)).apply {
            gravity = Gravity.CENTER
            contentDescription = s.tourClose
            setOnClickListener { Tips.close(store); render(animate = false) }
        }.lp(width = dp(44), height = dp(40)))
        card.addView(top)
        val row = horizontal()
        row.addView(iconTile(tip.icon, 42, 20))
        val texts = vertical()
        texts.addView(label(tip.title(s), 16f, bold = true))
        texts.addView(label(tip.body(s), 13.5f, Palette.secondary(this)).apply { setLineSpacing(0f, 1.1f) }.lp(top = 3))
        row.addView(texts.lp(width = 0, weight = 1f, start = 12, end = 12))
        card.addView(row.lp(top = 2))
        val bottom = horizontal().apply { gravity = Gravity.CENTER_VERTICAL }
        bottom.addView(pillButton(s.tipTry, primary = false) { Tips.close(store); tryIt(host, tip) }.lp(width = WRAP))
        bottom.addView(View(this).lp(width = 0, weight = 1f))
        bottom.addView(label(s.tipCount(store.tipIndex + 1, Features.tips.size), 12.5f, Palette.secondary(this)).lp(width = WRAP, end = 12))
        card.addView(bottom.lp(top = 12))
        content.addView(card.lp(top = 12))
    }

    private fun notice(title: String, body: String, button: String, onClick: () -> Unit): View = card().apply {
        background = glass(24, highlight = true)
        setPadding(dp(20), dp(16), dp(20), dp(16))
        addView(label(title, 16f, bold = true))
        addView(label(body, 13.5f, Palette.secondary(context)).lp(top = 4))
        addView(pillButton(button, primary = true, onClick = onClick).lp(top = 12, width = WRAP))
    }

    // MARK: Prayer times

    private fun addPrayers() {
        val s = store.s
        val times = PrayerTimes.today(store)
        if (times == null) {
            content.addView(card().apply {
                addView(settingRow(s.setUpPrayer, s.setUpPrayerHint) { host.show(Tab.SETTINGS) })
            })
            return
        }
        val now = System.currentTimeMillis()
        val next = PrayerTimes.PRAYERS.firstOrNull { times[it] > now }
        val header = horizontal().lp(top = 24, start = 4, end = 4)
        header.addView(caps("${s.prayerTimes} · ${store.placeName}").apply {
            maxLines = 1
            ellipsize = TextUtils.TruncateAt.END
        }.lp(width = 0, weight = 1f, end = 8))
        if (next != null) {
            val minutes = ((times[next] - now + 59_999) / 60_000).toInt()
            header.addView(label("${s.prayerNames[next]} ${s.inTime(s.durationShort(minutes))}", 12.5f, bright, bold = true).lp(width = WRAP))
        }
        content.addView(header)

        val format = SimpleDateFormat(if (DateFormat.is24HourFormat(this)) "H:mm" else "h:mm", Locale.getDefault())
        val grid = horizontal().apply {
            background = RippleDrawable(ColorStateList.valueOf(Color.argb(30, 255, 255, 255)), glass(22), null)
            setPadding(dp(6), dp(8), dp(6), dp(8))
            setOnClickListener { host.show(Tab.SETTINGS) }
        }
        val icons = listOf(R.drawable.ic_prayer_fajr, R.drawable.ic_prayer_sunrise, R.drawable.ic_prayer_dhuhr, R.drawable.ic_prayer_asr, R.drawable.ic_prayer_maghrib, R.drawable.ic_prayer_isha)
        for (i in listOf(PrayerTimes.FAJR, PrayerTimes.SUNRISE, PrayerTimes.DHUHR, PrayerTimes.ASR, PrayerTimes.MAGHRIB, PrayerTimes.ISHA)) {
            val highlight = i == next
            val color = when {
                highlight -> bright
                i == PrayerTimes.SUNRISE -> Palette.secondary(this)
                else -> Palette.text(this)
            }
            grid.addView(vertical().apply {
                gravity = Gravity.CENTER_HORIZONTAL
                setPadding(0, dp(9), 0, dp(9))
                if (highlight) background = glass(14, highlight = true)
                addView(icon(icons[i], 18, if (highlight) bright else Palette.secondary(context)))
                addView(label(s.prayerNames[i], 10.5f, if (highlight) bright else Palette.secondary(context), bold = true).apply {
                    gravity = Gravity.CENTER
                    maxLines = 1
                    setAutoSizeTextTypeUniformWithConfiguration(7, 11, 1, TypedValue.COMPLEX_UNIT_SP)
                }.lp(top = 5))
                addView(label(format.format(Date(times[i])), 13.5f, color, bold = true).apply {
                    gravity = Gravity.CENTER
                    maxLines = 1
                    setAutoSizeTextTypeUniformWithConfiguration(9, 14, 1, TypedValue.COMPLEX_UNIT_SP)
                }.lp(top = 2))
            }.lp(width = 0, weight = 1f, start = 1, end = 1))
        }
        content.addView(grid.lp(top = 10))

        // The Qibla: its direction from here, and the compass.
        val bearing = Qibla.bearing(store.prayerLat, store.prayerLon).roundToInt()
        val km = Qibla.distanceKm(store.prayerLat, store.prayerLon).roundToInt()
        content.addView(horizontal().apply {
            background = RippleDrawable(ColorStateList.valueOf(Color.argb(40, 255, 255, 255)), glass(20), null)
            setPadding(dp(16), dp(14), dp(16), dp(14))
            addView(iconTile(R.drawable.ic_ui_compass, 38, 19))
            addView(vertical().apply {
                addView(label(s.qibla, 14.5f, bold = true))
                addView(label(s.qiblaSummary(bearing, km), 12.5f, Palette.secondary(context)).lp(top = 2))
            }.lp(width = 0, weight = 1f, start = 12, end = 8))
            addView(icon(R.drawable.ic_ui_right, 16, Palette.secondary(context)).apply { alpha = 0.7f })
            contentDescription = "${s.qibla}, ${s.qiblaSummary(bearing, km)}"
            setOnClickListener { startActivity(Intent(this@TodayPage, QiblaActivity::class.java)) }
        }.lp(top = 10))
    }

    // MARK: Today's adhkar

    private fun addAdhkarTiles() {
        content.addView(caps(store.s.todaysAdhkar).lp(top = 24, start = 4))
        val now = if (Events.isEvening(store)) AdhkarSet.EVENING else AdhkarSet.MORNING
        listOf(AdhkarSet.MORNING, AdhkarSet.EVENING, AdhkarSet.WIRD, AdhkarSet.SLEEP).chunked(2).forEach { pair ->
            val row = horizontal().apply { gravity = Gravity.TOP }
            pair.forEachIndexed { j, set ->
                row.addView(tile(set, set == now).lp(width = 0, weight = 1f, start = if (j == 1) 5 else 0, end = if (j == 0) 5 else 0))
            }
            content.addView(row.lp(top = 10))
        }
    }

    private fun doneOf(set: AdhkarSet): Pair<Int, Int> {
        if (set == AdhkarSet.WIRD) return store.wirdDone to Wird.list.size
        val list = set.list()
        val progress = store.progress(set)
        return list.count { (progress[it.id] ?: 0) >= it.repeat } to list.size
    }

    private fun tile(set: AdhkarSet, isNowSet: Boolean): View {
        val s = store.s
        val (done, total) = doneOf(set)
        val complete = done == total
        val now = isNowSet && !complete
        val (res, title) = when (set) {
            AdhkarSet.MORNING -> R.drawable.ic_ui_sunrise to s.morningAdhkar
            AdhkarSet.EVENING -> R.drawable.ic_ui_sunset to s.eveningAdhkar
            AdhkarSet.WIRD -> R.drawable.ic_ui_spark to s.wird
            else -> R.drawable.ic_ui_moon to s.sleepAdhkar
        }
        return vertical().apply {
            background = RippleDrawable(ColorStateList.valueOf(Color.argb(40, 255, 255, 255)), glass(22, highlight = now), null)
            setPadding(dp(14), dp(14), dp(14), dp(14))
            val top = horizontal()
            top.addView(iconTile(res, 36, 18))
            top.addView(View(context).lp(width = 0, weight = 1f))
            when {
                complete -> top.addView(badge(s.done, filled = false))
                now -> top.addView(badge(s.badgeNow, filled = true))
            }
            addView(top)
            addView(label(title, 15f, bold = true).apply {
                maxLines = 1
                ellipsize = TextUtils.TruncateAt.END
            }.lp(top = 12))
            addView(label(s.ofGoal(done, total), 12.5f, Palette.secondary(context)).lp(top = 2))
            addView(thinBar(done / total.toFloat()).lp(top = 12, height = dp(4)))
            contentDescription = "$title, ${s.ofGoal(done, total)}"
            setOnClickListener { host.openAdhkar(set) }
        }
    }

    // MARK: Zikr list and My duas

    /**
     * The zikr list and My duas, each a tap from its list and with + to add one straight away. My duas shows the
     * time for dua now (highlighted) or the next one.
     */
    private fun addLists() {
        val s = store.s
        content.addView(listCard(
            R.drawable.ic_ui_beads, s.zikrList, s.zikrInReminders(store.enabledCount, store.allZikrs.size),
            now = false, addLabel = s.addZikr,
            open = { startActivity(Intent(this, ZikrListActivity::class.java)) },
            add = { startActivity(Intent(this, ZikrListActivity::class.java).putExtra(ZikrListActivity.EXTRA_ADD, true)) },
        ).lp(top = 12))

        val now = System.currentTimeMillis()
        val w = DuaTimes.nowOrNext(store, now)
        val isNow = w?.contains(now) == true
        val open = store.duas.count { !it.answered }
        val sub = when {
            w == null -> if (store.hasLocation) s.duaCount(open) else s.duaNeedsLocationShort
            isNow -> s.duaNow(DuaTimes.name(s, w), DuaTimes.clock(this, store, w.end))
            else -> s.duaNext(DuaTimes.name(s, w), DuaTimes.format(this, store, w, now, startOnly = true))
        }
        content.addView(listCard(
            R.drawable.ic_ui_dua, if (open > 0) "${s.myDuas} · $open" else s.myDuas, sub,
            now = isNow, addLabel = s.addDua,
            open = { startActivity(DuaActivity.intent(this)) },
            add = { startActivity(DuaActivity.intent(this, add = true)) },
        ).lp(top = 10))
    }

    /** A glass row that opens a list, with a round + that adds to it. [now] lights it up with a Now badge. */
    private fun listCard(res: Int, title: String, sub: String, now: Boolean, addLabel: String, open: () -> Unit, add: () -> Unit): View {
        val s = store.s
        return horizontal().apply {
            background = RippleDrawable(ColorStateList.valueOf(Color.argb(40, 255, 255, 255)), glass(20, highlight = now), null)
            setPadding(dp(16), dp(14), dp(12), dp(14))
            addView(iconTile(res, 38, 19))
            addView(vertical().apply {
                addView(horizontal().apply {
                    addView(label(title, 14.5f, bold = true).apply {
                        maxLines = 1
                        ellipsize = TextUtils.TruncateAt.END
                    }.lp(width = WRAP))
                    if (now) addView(badge(s.badgeNow, filled = true).lp(width = WRAP, start = 8))
                })
                addView(label(sub, 12.5f, if (now) bright else Palette.secondary(context), bold = now).apply {
                    maxLines = 2
                    ellipsize = TextUtils.TruncateAt.END
                }.lp(top = 2))
            }.lp(width = 0, weight = 1f, start = 12, end = 8))
            val plus = addLabel.removePrefix("+").trim()
            addView(FrameLayout(context).apply {
                background = RippleDrawable(ColorStateList.valueOf(Color.argb(50, 255, 255, 255)), ghostFill(20, highlight = true), null)
                addView(icon(R.drawable.ic_ui_plus, 18, bright).flp(dp(18), dp(18), Gravity.CENTER))
                contentDescription = plus
                setOnClickListener { add() }
            }.lp(width = dp(40), height = dp(40)))
            contentDescription = "$title, $sub"
            setOnClickListener { open() }
        }
    }

    // MARK: The next special day, and the verse

    private fun addComingUp() {
        val s = store.s
        val language = store.translationLanguage
        val (day, inDays) = IslamicCalendarDays.upcoming(store, 1).firstOrNull() ?: return
        val row = horizontal().apply {
            background = RippleDrawable(ColorStateList.valueOf(Color.argb(40, 255, 255, 255)), glass(20), null)
            setPadding(dp(16), dp(14), dp(16), dp(14))
            setOnClickListener { showDay(day) }
        }
        row.addView(iconTile(R.drawable.ic_ui_cal, 38, 19))
        val texts = vertical()
        texts.addView(label(day.name(language), 14.5f, bold = true))
        if (inDays == 0) texts.addView(label(day.note(language), 12.5f, Palette.secondary(this)).apply {
            maxLines = 2
            ellipsize = TextUtils.TruncateAt.END
        }.lp(top = 2))
        row.addView(texts.lp(width = 0, weight = 1f, start = 12, end = 8))
        row.addView(label(s.inDays(inDays), 13f, bright, bold = true).lp(width = WRAP))
        content.addView(row.lp(top = 12))
    }

    private fun addQuote() {
        content.addView(arabic("أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ", 22f, withAlpha(Palette.accent(this), 0.85f)).lp(top = 22))
        content.addView(label(store.s.quote, 12f, Palette.secondary(this)).apply {
            gravity = Gravity.CENTER
        }.lp(top = 4, start = 12, end = 12))
    }

    private fun showDay(day: SacredDay) {
        val language = store.translationLanguage
        AlertDialog.Builder(host)
            .setTitle(day.name(language))
            .setMessage("${day.note(language)}\n\n${day.source.text(language)}")
            .setPositiveButton("OK", null)
            .setNeutralButton(store.s.share) { _, _ -> share(day) }
            .show()
    }

    /** The special day as a picture to send (ShareCard): its Arabic name, its name, what the sunnah is and why. */
    private fun share(day: SacredDay) {
        ShareCard.share(host) { language ->
            ShareCard.Content(
                arabic = day.arabic,
                meaning = day.name(language),
                note = day.note(language),
                source = day.source.text(language),
            )
        }
    }
}
