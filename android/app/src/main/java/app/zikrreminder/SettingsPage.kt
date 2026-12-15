package app.zikrreminder

import android.Manifest
import android.app.Activity
import android.app.AlertDialog
import android.app.StatusBarManager
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.res.Configuration
import android.graphics.drawable.GradientDrawable
import android.graphics.drawable.Icon
import android.graphics.drawable.LayerDrawable
import android.view.View
import android.view.WindowManager
import android.app.TimePickerDialog
import android.content.ContextWrapper
import android.content.Intent
import android.content.pm.PackageManager
import android.location.Geocoder
import android.location.LocationManager
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import android.text.Editable
import android.text.InputFilter
import android.text.InputType
import android.text.TextWatcher
import android.text.format.DateFormat
import android.widget.EditText
import android.widget.ScrollView
import android.widget.Toast
import java.util.Calendar
import java.util.Locale
import kotlin.concurrent.thread

/** All settings, grouped in glass cards: the Settings tab of the main screen. */
class SettingsPage(private val host: MainActivity) : ContextWrapper(host), Page {
    private val store: Store get() = host.store
    private val content = vertical()
    private val scroll = ScrollView(host).apply {
        isVerticalScrollBarEnabled = false
        clipToPadding = false
        addView(content)
    }
    override val view: View get() = scroll

    private val intervalChoices = listOf(1, 2, 5, 10, 15, 30, 60)
    private val lockedChoices = listOf(15, 20, 30, 45, 60, 90, 120)

    private var padTop = 0
    private val sections = mutableMapOf<SettingsSection, View>()
    private var revealing: SettingsSection? = null

    private companion object {
        const val REQUEST_HOME_FINE = 10
        const val REQUEST_HOME_BACKGROUND = 11
        const val REQUEST_CAR = 12
        const val REQUEST_ADHAN_SOUND = 13
        const val REQUEST_ADHAN_FAJR_SOUND = 14
        const val MAX_GOAL = 100_000 // the most a typed daily goal can be, as on the Mac
    }

    override fun applyInsets(top: Int, bottom: Int) {
        padTop = top
        content.setPadding(dp(18), top + dp(12), dp(18), bottom + dp(4))
    }

    override fun onShow() {
        render()
        val need = awaiting
        val fromAppInfo = awaitingAppInfo
        awaiting = null
        awaitingAppInfo = false
        if (need != null && store.appPause) { // back from Android's settings: the next permission, or start
            if (need.missing(this) && !fromAppInfo) blocked(need) else setUpAppPause()
        }
    }

    override fun onStoreChanged() = render()

    override fun onHide() {
        Adhan.stopPreview()
        Widgets.updateAll(this) // goal, location, language… all show on widgets
        AppPause.update(this) // the chosen apps show in its notification
    }

    private fun render() {
        val s = store.s
        val scrollY = scroll.scrollY
        content.removeAllViews()
        content.addView(pageTitle(s.settings).lp(top = 6, start = 2))

        // Zikr list: first, so the zikr in reminders are easy to see and to add to
        content.addView(sectionTitle(s.zikrList, R.drawable.ic_ui_beads))
        content.addView(card().apply {
            addView(settingRow(zikrPreview(), s.zikrInReminders(store.enabledCount, store.allZikrs.size)) { openZikrList(add = false) })
            addView(pillButton(s.addZikr, primary = true) { openZikrList(add = true) }.lp(start = 16, end = 16, bottom = 16))
        })

        // My duas: next to the zikr list, as easy to add to
        content.addView(sectionTitle(s.myDuas, R.drawable.ic_ui_dua))
        content.addView(card().apply {
            val open = store.duas.filter { !it.answered }
            addView(settingRow(duaPreview(open), s.duaCount(open.size)) { startActivity(DuaActivity.intent(this@SettingsPage)) })
            addView(pillButton(s.addDua, primary = true) { startActivity(DuaActivity.intent(this@SettingsPage, add = true)) }
                .lp(start = 16, end = 16, bottom = 16))
        })

        // Reminders
        content.addView(sectionTitle(s.sectionReminders, R.drawable.ic_ui_bell))
        content.addView(card().apply {
            addView(settingRow(s.interval, if (store.randomInterval) s.randomInterval else s.intervalValue(store.intervalMinutes)) { chooseInterval() })
            addView(divider())
            addView(settingRow(s.lockedInterval, lockedName(store.lockedIntervalMinutes)) { chooseLockedInterval() })
            addView(divider())
            addView(settingRow(s.alert, alertName(store.alertStyle)) { chooseAlert() })
            addView(divider())
            addView(switchRow(s.answerLater, store.answerLater, s.answerLaterHint) { store.answerLater = it })
            addView(divider())
            if (!store.answerLater) { // a reminder that goes by itself doesn't wait on screen
                addView(switchRow(s.stayOnScreen, store.stayOnScreen, s.stayOnScreenHint) { store.stayOnScreen = it })
                addView(divider())
            }
            addView(switchRow(s.mindfulDone, store.mindfulDone, s.mindfulDoneHint) { store.mindfulDone = it })
            addView(divider())
            addView(switchRow(s.fridaySalawat, store.fridaySalawat, s.fridaySalawatHint) { store.fridaySalawat = it })
            addView(divider())
            addView(switchRow(s.showVirtues, store.showVirtues, s.showVirtuesHint) { store.showVirtues = it })
            addView(divider())
            addView(switchRow(s.lessWhenBusy, store.lessWhenBusy, s.lessWhenBusyHint) { store.lessWhenBusy = it })
        })

        // Quiet hours
        content.addView(sectionTitle(s.sectionQuiet, R.drawable.ic_ui_moon))
        content.addView(card().apply {
            addView(label(s.quietHint, 14f, Palette.secondary(context)).apply { setPadding(dp(20), dp(14), dp(20), dp(4)) })
            addView(switchRow(s.quietWork, store.quietWork.enabled, describe(store.quietWork)) {
                store.quietWork = store.quietWork.copy(enabled = it); Scheduler.reschedule(this@SettingsPage, store)
            })
            addView(settingRow(s.changeHours, describe(store.quietWork)) { editPeriod(work = true) })
            addView(divider())
            addView(switchRow(s.quietSleep, store.quietSleep.enabled, describe(store.quietSleep)) {
                store.quietSleep = store.quietSleep.copy(enabled = it); Scheduler.reschedule(this@SettingsPage, store)
            })
            addView(settingRow(s.changeHours, describe(store.quietSleep)) { editPeriod(work = false) })
        })

        // Goal
        content.addView(sectionTitle(s.sectionGoal, R.drawable.ic_ui_target))
        content.addView(card().apply {
            addView(settingRow(s.dailyGoal, s.zikrCount(store.dailyGoal)) { chooseGoal() })
        })

        // Prayer times
        content.addView(section(SettingsSection.PRAYER, s.sectionPrayer, R.drawable.ic_ui_sun))
        content.addView(card().apply {
            addView(settingRow(s.location, if (store.hasLocation) store.placeName else s.locationNotSet) { chooseLocation() })
            addView(divider())
            addView(settingRow(s.method, store.prayerMethod.displayName(store.translationLanguage)) { chooseMethod() })
            addView(divider())
            addView(settingRow(s.asr, if (store.asrHanafi) s.asrHanafi else s.asrStandard) { chooseAsr() })
            addView(divider())
            addView(settingRow(s.pauseForNamaz, if (store.namazPauseMinutes > 0) s.minutes(store.namazPauseMinutes) else s.off) { choosePause() })
            addView(divider())
            addView(switchRow(s.tasbihAfterNamaz, store.tasbihAfterPrayer, s.tasbihAfterNamazHint) {
                store.tasbihAfterPrayer = it; Events.schedule(this@SettingsPage, store)
            })
            // Azan
            val adhan = store.adhanPrayers
            addView(divider())
            addView(settingRow(s.adhan, adhanSummary()) { chooseAdhanPrayers() })
            if (adhan.isNotEmpty()) {
                if (!store.hasLocation) {
                    addView(label(s.adhanNeedsLocation, 14f, Palette.secondary(context)).apply { setPadding(dp(20), 0, dp(20), dp(10)) })
                }
                addView(divider())
                addView(settingRow(s.adhanSound, store.adhanSoundName.ifEmpty { s.adhanBuiltIn }) { chooseAdhanSound(fajr = false) })
                if (PrayerTimes.FAJR in adhan) {
                    addView(divider())
                    addView(settingRow(s.adhanFajrSound, store.adhanFajrSoundName.ifEmpty { s.adhanSameAsOthers }) { chooseAdhanSound(fajr = true) })
                    if (store.adhanFajrSound.isEmpty() && store.adhanSound.isEmpty()) {
                        addView(label(s.adhanFajrHint, 13.5f, Palette.secondary(context)).apply { setPadding(dp(18), 0, dp(18), dp(12)) })
                    }
                }
                addView(divider())
                addView(switchRow(s.adhanThroughSilent, store.adhanThroughSilent, s.adhanThroughSilentHint) {
                    store.adhanThroughSilent = it; Adhan.tidyChannels(this@SettingsPage, store)
                })
                addView(divider())
                addView(listenRow())
            }
        })

        // Adhkar and wird
        content.addView(sectionTitle(s.sectionAdhkar, R.drawable.ic_ui_book))
        content.addView(card().apply {
            addView(switchRow(s.adhkarReminders, store.adhkarEnabled) {
                store.adhkarEnabled = it; Events.schedule(this@SettingsPage, store)
            })
            addView(divider())
            addView(settingRow(s.adhkarTiming, if (store.adhkarAfterPrayer) s.adhkarAfterPrayer else s.adhkarFixed) { chooseAdhkarTiming() })
            if (store.adhkarAfterPrayer) {
                if (!store.hasLocation) {
                    addView(label(s.adhkarNeedsLocation, 14f, Palette.secondary(context)).apply { setPadding(dp(20), 0, dp(20), dp(10)) })
                }
                addView(divider())
                addView(settingRow(s.morning, s.afterFajr(store.morningAfterFajr)) { chooseAfterPrayer(morning = true) })
                addView(divider())
                addView(settingRow(s.evening, s.afterAsr(store.eveningAfterAsr)) { chooseAfterPrayer(morning = false) })
            } else {
                addView(divider())
                addView(settingRow(s.morning, time(store.morningMinute)) { pickTime(store.morningMinute) { m -> store.morningMinute = m; Events.schedule(this@SettingsPage, store) } })
                addView(divider())
                addView(settingRow(s.evening, time(store.eveningMinute)) { pickTime(store.eveningMinute) { m -> store.eveningMinute = m; Events.schedule(this@SettingsPage, store) } })
            }
            addView(divider())
            addView(switchRow(s.wirdReminder, store.wirdReminder, s.wirdReminderHint(time(store.wirdMinute))) {
                store.wirdReminder = it; Events.schedule(this@SettingsPage, store)
            })
            if (store.wirdReminder) {
                addView(settingRow(s.reminderTime, time(store.wirdMinute)) {
                    pickTime(store.wirdMinute) { m -> store.wirdMinute = m; Events.schedule(this@SettingsPage, store) }
                })
            }
        })

        // Sunnah moments
        content.addView(section(SettingsSection.MOMENTS, s.sectionMoments, R.drawable.ic_ui_leaf))
        content.addView(card().apply {
            addView(label(s.momentsHint, 14f, Palette.secondary(context)).apply { setPadding(dp(20), dp(14), dp(20), dp(4)) })
            val homeReady = store.momentHome && store.homeWifi.isNotEmpty() && MomentWatch.hasHomePermission(context)
            addView(switchRow(s.momentHome, homeReady, if (homeReady) s.homeWifiIs(store.homeWifi) else s.momentHomeHint) { on ->
                if (on) setUpHome() else { store.momentHome = false; MomentWatch.setUp(this@SettingsPage) }
            })
            if (homeReady) addView(settingRow(s.homeWifiChange, store.homeWifi) { setUpHome() })
            addView(divider())
            val carReady = store.momentCar && store.carAddress.isNotEmpty() && MomentWatch.hasCarPermission(context)
            addView(switchRow(s.momentCar, carReady, if (carReady) s.carIs(store.carName) else s.momentCarHint) { on ->
                if (on) chooseCar() else store.momentCar = false
            })
            addView(divider())
            addView(switchRow(s.momentBedtime, store.momentBedtime, s.momentBedtimeHint(time(store.bedtimeMinute))) {
                store.momentBedtime = it; MomentWatch.setUp(this@SettingsPage)
            })
            if (store.momentBedtime) addView(settingRow(s.bedtimeFrom, time(store.bedtimeMinute)) { chooseBedtime() })
        })

        // Times for dua (My duas is at the top, next to the zikr list)
        content.addView(section(SettingsSection.DUA, s.timesForDua, R.drawable.ic_ui_clock))
        content.addView(card().apply {
            if (!store.hasLocation) {
                addView(label(s.duaNeedsLocation, 13f, Palette.secondary(context)).apply { setPadding(dp(20), dp(12), dp(20), dp(2)) })
            }
            fun duaSwitch(time: DuaTime, hint: String, set: (Boolean) -> Unit) =
                switchRow(s.duaTimeName(time), time.enabled(store), hint) { set(it); Events.schedule(this@SettingsPage, store) }
            addView(duaSwitch(DuaTime.FRIDAY, s.duaFridayHint) { store.duaFriday = it })
            addView(divider())
            addView(duaSwitch(DuaTime.LAST_THIRD, s.duaLastThirdHint) { store.duaLastThird = it })
            addView(divider())
            addView(duaSwitch(DuaTime.ADHAN, s.duaAdhanHint) { store.duaAdhan = it })
        })

        // Islamic calendar
        content.addView(section(SettingsSection.CALENDAR, s.sectionCalendar, R.drawable.ic_ui_cal))
        content.addView(card().apply {
            val language = store.translationLanguage
            addView(settingRow(s.hijriAdjust, "${s.daysOffset(store.hijriOffset)} · ${Hijri.format(Hijri.today(store), language)}") { chooseHijriOffset() })
            addView(label(s.hijriAdjustHint, 13f, Palette.secondary(context)).apply { setPadding(dp(20), 0, dp(20), dp(12)) })
            addView(divider())
            addView(switchRow(s.fastingReminders, store.fastingReminders, s.fastingRemindersHint(time(store.calendarMinute))) {
                store.fastingReminders = it; Events.schedule(this@SettingsPage, store)
            })
            if (store.fastingReminders) {
                addView(switchRow(s.mondayThursday, store.mondayThursday, s.mondayThursdayHint) {
                    store.mondayThursday = it; Events.schedule(this@SettingsPage, store)
                })
                addView(settingRow(s.reminderTime, time(store.calendarMinute)) {
                    pickTime(store.calendarMinute) { m -> store.calendarMinute = m; Events.schedule(this@SettingsPage, store) }
                })
            }
            addView(divider())
            addView(switchRow(s.specialZikr, store.specialZikr, s.specialZikrHint) { store.specialZikr = it })
        })

        // Pause before apps
        content.addView(section(SettingsSection.APP_PAUSE, s.sectionAppPause, R.drawable.ic_ui_pause))
        content.addView(card().apply {
            val ready = AppPause.ready(context)
            addView(switchRow(s.appPause, store.appPause && ready && store.pauseApps.isNotEmpty(), s.appPauseHint) { on ->
                if (on) {
                    store.appPause = true
                    if (store.pauseApps.isEmpty()) chooseApps() else setUpAppPause()
                } else {
                    store.appPause = false
                    AppPause.update(this@SettingsPage)
                }
            })
            addView(divider())
            addView(settingRow(s.appPauseApps, pauseAppsText()) { chooseApps() })
            addView(divider())
            addView(settingRow(s.appPauseTimes, s.timesCount(store.pauseZikrTimes)) { choosePauseTimes() })
            if (store.appPause && !ready) {
                addView(divider())
                addView(settingRow(s.appPauseSetupTitle, s.appPauseSetupShort) { setUpAppPause() })
            } else if (store.appPause && store.pauseApps.isNotEmpty() && AppPause.notificationShown(context)) {
                addView(divider())
                addView(settingRow(s.appPauseHideNotif, s.appPauseHideNotifHint) { hidePauseNotification() })
            }
        })

        // Widgets and shortcuts
        content.addView(section(SettingsSection.WIDGETS, s.sectionWidgets, R.drawable.ic_ui_grid))
        content.addView(card().apply {
            Widgets.Kind.entries.forEachIndexed { i, kind ->
                if (i > 0) addView(divider())
                val (name, hint) = s.widgets[i]
                addView(settingRow(name, hint) { addWidget(kind) })
            }
            if (Build.VERSION.SDK_INT >= 33) {
                addView(divider())
                addView(settingRow(s.tileAdd, s.tileAddHint) { addTile() })
            }
        })
        content.addView(label(s.widgetsHint, 13f, Palette.secondary(this)).lp(top = 8, start = 20, end = 20))

        // Appearance
        content.addView(sectionTitle(s.sectionAppearance, R.drawable.ic_ui_palette))
        content.addView(card().apply {
            setPadding(dp(12), dp(16), dp(12), dp(16))
            // Two rows of four: light or dark with the phone, then always dark.
            AppTheme.entries.chunked(4).forEachIndexed { i, themes ->
                val row = horizontal()
                for (theme in themes) row.addView(themeSwatch(theme).lp(width = 0, weight = 1f))
                addView(row.lp(top = if (i > 0) 10 else 0))
            }
            addView(label(s.themeHint(store.appTheme), 14f, Palette.secondary(context)).apply {
                gravity = android.view.Gravity.CENTER
            }.lp(top = 12, start = 8, end = 8))
        })

        // Language
        content.addView(sectionTitle(s.language, R.drawable.ic_ui_globe))
        content.addView(card().apply {
            addView(settingRow(s.language, store.translationLanguage.displayName) { chooseLanguage() })
        })

        // The feature tour, again whenever wanted
        content.addView(sectionTitle(s.featuresSection, R.drawable.ic_ui_spark))
        content.addView(card().apply {
            val count = Features.welcome.size + Features.tips.size
            addView(settingRow(s.featuresRow, s.featuresRowHint(count)) {
                startActivity(TourActivity.intent(this@SettingsPage, all = true))
            })
        })

        // At the foot of the page: the mark, the name, the motto and the version.
        content.addView(vertical().apply {
            gravity = android.view.Gravity.CENTER_HORIZONTAL
            addView(android.widget.ImageView(context).apply {
                setImageResource(R.drawable.ic_launcher_monochrome)
                imageTintList = android.content.res.ColorStateList.valueOf(Palette.gold(context))
                importantForAccessibility = View.IMPORTANT_FOR_ACCESSIBILITY_NO
            }.lp(width = dp(76), height = dp(76)))
            addView(display("Sakina", 26f, Palette.gold(context)).lp(width = WRAP, top = -14))
            addView(label(s.motto, 14.5f, Palette.secondary(context)).apply {
                gravity = android.view.Gravity.CENTER
            }.lp(width = WRAP, top = 6))
            appVersion()?.let { version ->
                addView(label(s.versionLine(version), 12.5f, Palette.secondary(context)).lp(width = WRAP, top = 10))
            }
        }.lp(top = 40, bottom = 8))

        // Back where it was, or at the section a tip's Try it asked for.
        val target = revealing?.let { sections[it] }
        revealing = null
        if (target == null) content.post { scroll.scrollTo(0, scrollY) }
        else target.addOnLayoutChangeListener(object : View.OnLayoutChangeListener {
            override fun onLayoutChange(v: View, l: Int, t: Int, r: Int, b: Int, ol: Int, ot: Int, or: Int, ob: Int) {
                v.removeOnLayoutChangeListener(this)
                scroll.smoothScrollTo(0, (v.top - padTop - dp(8)).coerceAtLeast(0))
            }
        })
    }

    /** The app's version name ("2.3"), or null if Android won't say. */
    private fun appVersion(): String? = runCatching {
        val info = if (Build.VERSION.SDK_INT >= 33) packageManager.getPackageInfo(packageName, PackageManager.PackageInfoFlags.of(0))
        else @Suppress("DEPRECATION") packageManager.getPackageInfo(packageName, 0)
        info.versionName
    }.getOrNull()

    /** A section heading that a tip's Try it can scroll to. */
    private fun section(key: SettingsSection, title: String, icon: Int): View =
        sectionTitle(title, icon).also { sections[key] = it }

    /** The next time this page is drawn, it scrolls to [section] (MainActivity shows the page right after). */
    fun reveal(section: SettingsSection) {
        revealing = section
    }

    // MARK: Helpers

    private fun time(minute: Int): String {
        val c = Calendar.getInstance().apply { set(Calendar.HOUR_OF_DAY, minute / 60); set(Calendar.MINUTE, minute % 60) }
        return DateFormat.getTimeFormat(this).format(c.time)
    }

    private fun describe(p: QuietPeriod): String {
        val s = store.s
        val days = when (p.days) {
            0b1111111 -> s.everyDay
            0b0011111 -> s.weekdays
            else -> (0..6).filter { p.isDayOn(it) }.joinToString(", ") { s.weekdaysShort[it] }
        }
        return "$days · ${time(p.start)}–${time(p.end)}"
    }

    private fun alertName(style: AlertStyle) = when (style) {
        AlertStyle.SOUND -> store.s.alertSound
        AlertStyle.VIBRATE -> store.s.alertVibrate
        AlertStyle.SILENT -> store.s.alertSilent
    }

    private fun pickTime(minute: Int, onPicked: (Int) -> Unit) {
        TimePickerDialog(host, { _, h, m -> onPicked(h * 60 + m) }, minute / 60, minute % 60, DateFormat.is24HourFormat(this)).show()
    }

    private fun choose(title: String, items: List<String>, selected: Int, onChosen: (Int) -> Unit) {
        AlertDialog.Builder(host)
            .setTitle(title)
            .setSingleChoiceItems(items.toTypedArray(), selected) { d, which -> onChosen(which); d.dismiss() }
            .setNegativeButton(store.s.cancel, null)
            .setOnDismissListener { render() }
            .show()
    }

    // MARK: Choices

    private fun chooseInterval() {
        val s = store.s
        val items = intervalChoices.map { s.intervalValue(it) } + s.randomInterval
        val selected = if (store.randomInterval) items.lastIndex else intervalChoices.indexOf(store.intervalMinutes)
        choose(s.interval, items, selected) { which ->
            if (which == items.lastIndex) store.randomInterval = true
            else { store.randomInterval = false; store.intervalMinutes = intervalChoices[which] }
            Scheduler.reschedule(this, store)
        }
    }

    /** The ticked zikr by name, your own first: "Alhamdulillah · Allahu Akbar · La ilaha illallah …". */
    private fun zikrPreview(): String {
        val names = (store.customZikrs + ZikrLibrary.builtIn).filter { store.isEnabled(it) }
            .map { it.transliteration.ifEmpty { it.arabic } }
        return names.take(3).joinToString(" · ") + if (names.size > 3) " …" else ""
    }

    /** The first of your duas, cut to a line, or "My duas" when there are none yet. */
    private fun duaPreview(open: List<Dua>): String {
        val first = open.firstOrNull() ?: return store.s.myDuas
        val words = first.text.ifEmpty { first.arabic }.replace(Regex("\\s+"), " ").trim()
        return if (words.length > 44) words.take(42).trimEnd() + " …" else words
    }

    /** The zikr list; with [add], its Add form opens straight away. */
    private fun openZikrList(add: Boolean) =
        startActivity(Intent(this, ZikrListActivity::class.java).putExtra(ZikrListActivity.EXTRA_ADD, add))

    private fun lockedName(minutes: Int) = if (minutes == 0) store.s.lockedSame else store.s.intervalValue(minutes)

    /** As usual, or its own interval while the phone is locked (more or less often than usual). */
    private fun chooseLockedInterval() {
        val minutes = listOf(0) + lockedChoices
        choose(store.s.lockedInterval, minutes.map { lockedName(it) }, minutes.indexOf(store.lockedIntervalMinutes).coerceAtLeast(0)) {
            store.lockedIntervalMinutes = minutes[it]
            Scheduler.recheck(this, store) // the alarm's next check depends on it
        }
    }

    private fun chooseAlert() {
        val styles = AlertStyle.entries
        choose(store.s.alert, styles.map { alertName(it) }, styles.indexOf(store.alertStyle)) { store.alertStyle = styles[it] }
    }

    /** The usual goals, the user's own number if it's another one, and "Your own number…" to type any. */
    private fun chooseGoal() {
        val s = store.s
        val current = store.dailyGoal
        val goals = (listOf(33, 50, 100, 200, 300, 500, 1000) + current).distinct().sorted()
        choose(s.dailyGoal, goals.map { s.zikrCount(it) } + s.goalCustom, goals.indexOf(current)) {
            if (it == goals.size) enterGoal() else setGoal(goals[it])
        }
    }

    private fun setGoal(goal: Int) {
        store.dailyGoal = goal
        Widgets.updateAll(this)
    }

    /** Any daily goal from 1 to [MAX_GOAL], typed in. Save stays off while the number isn't one of those. */
    private fun enterGoal() {
        val s = store.s
        fun valid(text: CharSequence) = text.toString().toIntOrNull()?.takeIf { it in 1..MAX_GOAL }
        val field = EditText(this).apply {
            inputType = InputType.TYPE_CLASS_NUMBER
            filters = arrayOf(InputFilter.LengthFilter(MAX_GOAL.toString().length))
            isSingleLine = true
            setText("${store.dailyGoal}")
            selectAll()
        }
        val box = vertical().apply {
            setPadding(dp(24), dp(8), dp(24), 0)
            addView(field)
        }
        val dialog = AlertDialog.Builder(host)
            .setTitle(s.dailyGoal)
            .setMessage(s.goalCustomHint)
            .setView(box)
            .setPositiveButton(s.save) { _, _ -> valid(field.text)?.let { setGoal(it) } }
            .setNegativeButton(s.cancel, null)
            .setOnDismissListener { render() }
            .create()
        dialog.window?.setSoftInputMode(WindowManager.LayoutParams.SOFT_INPUT_STATE_ALWAYS_VISIBLE)
        dialog.show()
        val save = dialog.getButton(AlertDialog.BUTTON_POSITIVE)
        field.addTextChangedListener(object : TextWatcher {
            override fun beforeTextChanged(text: CharSequence, start: Int, count: Int, after: Int) {}
            override fun onTextChanged(text: CharSequence, start: Int, before: Int, count: Int) {}
            override fun afterTextChanged(text: Editable) { save.isEnabled = valid(text) != null }
        })
        field.requestFocus()
    }

    private fun editPeriod(work: Boolean) {
        val s = store.s
        val period = if (work) store.quietWork else store.quietSleep
        fun save(p: QuietPeriod) {
            if (work) store.quietWork = p else store.quietSleep = p
            Scheduler.reschedule(this, store)
        }
        val items = arrayOf("${s.start}: ${time(period.start)}", "${s.end}: ${time(period.end)}", "${s.daysTitle}: ${describe(period).substringBefore(" · ")}")
        AlertDialog.Builder(host)
            .setTitle(if (work) s.quietWork else s.quietSleep)
            .setItems(items) { _, which ->
                when (which) {
                    0 -> pickTime(period.start) { save(period.copy(start = it)) }
                    1 -> pickTime(period.end) { save(period.copy(end = it)) }
                    else -> {
                        val checked = BooleanArray(7) { period.isDayOn(it) }
                        AlertDialog.Builder(host)
                            .setTitle(s.daysTitle)
                            .setMultiChoiceItems(s.weekdaysShort.toTypedArray(), checked) { _, i, on -> checked[i] = on }
                            .setPositiveButton(s.save) { _, _ ->
                                val mask = (0..6).filter { checked[it] }.fold(0) { acc, i -> acc or (1 shl i) }
                                save(period.copy(days = mask))
                            }
                            .setNegativeButton(s.cancel, null)
                            .show()
                    }
                }
            }
            .setNegativeButton(s.cancel, null)
            .show()
    }

    private fun chooseMethod() {
        val methods = PrayerMethod.entries
        choose(store.s.method, methods.map { it.displayName(store.translationLanguage) }, methods.indexOf(store.prayerMethod)) {
            store.prayerMethod = methods[it]
            Events.schedule(this, store)
        }
    }

    private fun chooseAsr() {
        val s = store.s
        choose(s.asr, listOf(s.asrStandard, s.asrHanafi), if (store.asrHanafi) 1 else 0) {
            store.asrHanafi = it == 1
            Events.schedule(this, store)
        }
    }

    /** How many times to say the zikr on the pause before an app. */
    private fun choosePauseTimes() {
        val s = store.s
        val options = listOf(1, 3, 5, 10, 33)
        choose(s.appPauseTimes, options.map { s.timesCount(it) }, options.indexOf(store.pauseZikrTimes).coerceAtLeast(0)) {
            store.pauseZikrTimes = options[it]
        }
    }

    private fun choosePause() {
        val s = store.s
        val options = listOf(0, 10, 15, 20, 30, 45)
        choose(s.pauseForNamaz, options.map { if (it == 0) s.off else s.minutes(it) }, options.indexOf(store.namazPauseMinutes).coerceAtLeast(0)) {
            store.namazPauseMinutes = options[it]
            Events.schedule(this, store)
        }
    }

    private fun chooseLanguage() {
        val languages = TranslationLanguage.entries
        choose(store.s.language, languages.map { it.displayName }, languages.indexOf(store.translationLanguage)) {
            store.translationLanguage = languages[it]
            Notifier.createChannels(this) // channel names in the new language
            Widgets.updateAll(this)
            Shortcuts.update(this)
            host.recreate() // the tab names and every screen in the new language
        }
    }

    // MARK: Appearance

    /** A circle in the theme's colours (as it looks in the current light/dark mode) with its name. */
    private fun themeSwatch(theme: AppTheme): View {
        val dark = theme.alwaysDark ||
            (resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK) == Configuration.UI_MODE_NIGHT_YES
        val colors = Themes.colors(theme, dark)
        val selected = theme == store.appTheme
        val circle = View(this).apply {
            // Outer: the theme's card colour; inner: its fill colour; the dot: its buttons (gold where they're
            // the fill colour). The selected one gets a ring.
            val outer = GradientDrawable().apply {
                shape = GradientDrawable.OVAL
                setColor(colors.card)
                setStroke(dp(if (selected) 3 else 1), if (selected) Palette.accent(context) else Palette.divider(context))
            }
            val inner = GradientDrawable().apply { shape = GradientDrawable.OVAL; setColor(colors.fill) }
            val gold = GradientDrawable().apply { shape = GradientDrawable.OVAL; setColor(if (colors.button != colors.fill) colors.button else colors.gold) }
            background = LayerDrawable(arrayOf(outer, inner, gold)).apply {
                setLayerInset(1, dp(13), dp(13), dp(13), dp(13))
                setLayerInset(2, dp(35), dp(13), dp(13), dp(35))
            }
        }
        return vertical().apply {
            gravity = android.view.Gravity.CENTER_HORIZONTAL
            setPadding(0, dp(4), 0, dp(4))
            background = ripple()
            addView(circle.lp(width = dp(56), height = dp(56)))
            addView(label(theme.displayName(store.translationLanguage), 14f, if (selected) Palette.accent(context) else Palette.text(context), bold = selected)
                .lp(top = 8, width = WRAP))
            contentDescription = theme.displayName(store.translationLanguage)
            setOnClickListener { chooseTheme(theme) }
        }
    }

    private fun chooseTheme(theme: AppTheme) {
        if (theme == store.appTheme) return
        val wasDark = store.appTheme.alwaysDark
        store.appTheme = theme
        Widgets.updateAll(this)
        if (wasDark != theme.alwaysDark) {
            Themes.applyNightMode(this, theme) // Android recreates the screens in the new light/dark mode
        }
        host.recreate()
    }

    // MARK: Widgets

    /** Asks the home screen to add the widget (One UI shows "Add to Home screen"). */
    private fun addWidget(kind: Widgets.Kind) {
        val manager = AppWidgetManager.getInstance(this)
        if (manager.isRequestPinAppWidgetSupported) {
            manager.requestPinAppWidget(ComponentName(this, kind.cls), null, null)
        } else {
            AlertDialog.Builder(host).setMessage(store.s.widgetsManual).setPositiveButton("OK", null).show()
        }
    }

    private fun addTile() {
        if (Build.VERSION.SDK_INT < 33) return
        getSystemService(StatusBarManager::class.java).requestAddTileService(
            ComponentName(this, PauseTile::class.java), store.s.tileLabel,
            Icon.createWithResource(this, R.drawable.ic_notification), mainExecutor,
        ) { }
    }

    // MARK: Adhkar timing

    private fun chooseAdhkarTiming() {
        val s = store.s
        choose(s.adhkarTiming, listOf(s.adhkarAfterPrayer, s.adhkarFixed), if (store.adhkarAfterPrayer) 0 else 1) {
            store.adhkarAfterPrayer = it == 0
            Events.schedule(this, store)
        }
    }

    private fun chooseAfterPrayer(morning: Boolean) {
        val s = store.s
        val options = listOf(0, 15, 30, 45, 60, 90)
        val current = if (morning) store.morningAfterFajr else store.eveningAfterAsr
        choose(if (morning) s.morning else s.evening, options.map { if (morning) s.afterFajr(it) else s.afterAsr(it) }, options.indexOf(current)) {
            if (morning) store.morningAfterFajr = options[it] else store.eveningAfterAsr = options[it]
            Events.schedule(this, store)
        }
    }

    // MARK: Sunnah moments

    /** Home Wi-Fi: explain, ask for location (then "all the time"), then save the Wi-Fi the phone is on. */
    private fun setUpHome() {
        val s = store.s
        if (checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) != PackageManager.PERMISSION_GRANTED) {
            AlertDialog.Builder(host)
                .setTitle(s.momentHome)
                .setMessage(s.homePermissionBody)
                .setPositiveButton(s.proceed) { _, _ ->
                    host.requestPermissions(arrayOf(Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION), REQUEST_HOME_FINE)
                }
                .setNegativeButton(s.cancel, null)
                .setOnDismissListener { render() }
                .show()
            return
        }
        if (Build.VERSION.SDK_INT >= 29 &&
            checkSelfPermission(Manifest.permission.ACCESS_BACKGROUND_LOCATION) != PackageManager.PERMISSION_GRANTED
        ) {
            AlertDialog.Builder(host)
                .setTitle(s.momentHome)
                .setMessage(s.homeBackgroundBody)
                .setPositiveButton(s.proceed) { _, _ -> host.requestPermissions(arrayOf(Manifest.permission.ACCESS_BACKGROUND_LOCATION), REQUEST_HOME_BACKGROUND) }
                .setNegativeButton(s.cancel, null)
                .setOnDismissListener { render() }
                .show()
            return
        }
        val wifi = MomentWatch.currentWifi(this)
        if (wifi == null) {
            AlertDialog.Builder(host).setTitle(s.momentHome).setMessage(s.homeNoWifi).setPositiveButton("OK", null)
                .setOnDismissListener { render() }.show()
            return
        }
        AlertDialog.Builder(host)
            .setTitle(s.momentHome)
            .setMessage(s.homeConfirm(wifi))
            .setPositiveButton(s.save) { _, _ ->
                store.homeWifi = wifi
                store.momentHome = true
                store.atHome = true
                store.homeJoinedAt = System.currentTimeMillis()
                MomentWatch.setUp(this)
            }
            .setNegativeButton(s.cancel, null)
            .setOnDismissListener { render() }
            .show()
    }

    private fun chooseCar() {
        val s = store.s
        if (!MomentWatch.hasCarPermission(this)) {
            host.requestPermissions(arrayOf(Manifest.permission.BLUETOOTH_CONNECT), REQUEST_CAR)
            return
        }
        val devices = MomentWatch.pairedDevices(this)
        if (devices.isEmpty()) {
            Toast.makeText(this, s.noBluetoothDevices, Toast.LENGTH_LONG).show()
            render()
            return
        }
        choose(s.chooseCar, devices.map { it.first }, devices.indexOfFirst { it.second == store.carAddress }) {
            store.carName = devices[it].first
            store.carAddress = devices[it].second
            store.momentCar = true
        }
    }

    private fun chooseBedtime() {
        val minutes = (40..47).map { it * 30 } // 20:00 … 23:30
        choose(store.s.bedtimeFrom, minutes.map { time(it) }, minutes.indexOf(store.bedtimeMinute)) {
            store.bedtimeMinute = minutes[it]
            store.lastBedtimeNight = ""
            MomentWatch.setUp(this)
        }
    }

    // MARK: Islamic calendar

    private fun chooseHijriOffset() {
        val s = store.s
        val offsets = listOf(-2, -1, 0, 1, 2)
        val now = System.currentTimeMillis()
        choose(s.hijriAdjust, offsets.map { "${s.daysOffset(it)} · ${Hijri.format(Hijri.of(now, it), store.translationLanguage)}" }, offsets.indexOf(store.hijriOffset)) {
            store.hijriOffset = offsets[it]
            Events.schedule(this, store)
            Widgets.updateAll(this)
        }
    }

    // MARK: Pause before apps

    private fun pauseAppsText(): String {
        val apps = store.pauseApps
        if (apps.isEmpty()) return store.s.appPauseNone
        return apps.map { AppPause.appName(this, it) }.sortedBy { it.lowercase() }.joinToString(", ")
    }

    private fun chooseApps() {
        val s = store.s
        val apps = AppPause.launcherApps(this)
        val chosen = store.pauseApps
        val checked = BooleanArray(apps.size) { apps[it].second in chosen }
        AlertDialog.Builder(host)
            .setTitle(s.appPauseApps)
            .setMultiChoiceItems(apps.map { it.first }.toTypedArray(), checked) { _, i, on -> checked[i] = on }
            .setPositiveButton(s.save) { _, _ ->
                store.pauseApps = apps.filterIndexed { i, _ -> checked[i] }.map { it.second }.toSet()
                if (store.pauseApps.isNotEmpty()) {
                    store.appPause = true
                    setUpAppPause()
                } else {
                    AppPause.update(this)
                }
            }
            .setNegativeButton(s.cancel, null)
            .setOnDismissListener { render() }
            .show()
    }

    /** The two permissions Pause before apps needs, each with its own page in Android's settings. */
    private enum class Need {
        USAGE, OVERLAY;

        fun missing(context: Context) = if (this == USAGE) !AppPause.hasUsageAccess(context) else !AppPause.canShowOnTop(context)

        fun intent(context: Context) = Intent(
            if (this == USAGE) android.provider.Settings.ACTION_USAGE_ACCESS_SETTINGS else android.provider.Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
            android.net.Uri.parse("package:${context.packageName}"),
        )
    }

    /** Set while the user is away in Android's settings; when they come back, onShow carries on. */
    private var awaiting: Need? = null
    /** Away in App info (e.g. allowing restricted settings): when back, offer the permission's page again. */
    private var awaitingAppInfo = false

    /** Opens [need]'s page in Android's settings (or App info if this phone has no such page). */
    private fun openPermission(need: Need) {
        awaiting = need
        awaitingAppInfo = false
        runCatching { startActivity(need.intent(this)) }.onFailure { openAppInfo(need) }
    }

    private fun openAppInfo(need: Need) {
        awaiting = need
        awaitingAppInfo = true
        startActivity(Intent(android.provider.Settings.ACTION_APPLICATION_DETAILS_SETTINGS, android.net.Uri.parse("package:$packageName")))
    }

    /**
     * Two permissions, one at a time: Usage access (which app opened), then Display over other apps (to show the
     * pause on top). Each opens Android's settings page; when the user comes back, onShow continues.
     */
    private fun setUpAppPause() {
        val s = store.s
        val need = Need.entries.firstOrNull { it.missing(this) } ?: return AppPause.update(this)
        AlertDialog.Builder(host)
            .setTitle(s.sectionAppPause)
            .setMessage(if (need == Need.USAGE) s.appPauseUsageBody else s.appPauseOverlayBody)
            .setPositiveButton(s.openSettings) { _, _ -> openPermission(need) }
            .setNeutralButton(s.appInfo) { _, _ -> openAppInfo(need) }
            .setNegativeButton(s.cancel, null)
            .show()
    }

    /** Android shows a notification while the pause watches; only the user can turn it off, on Android's page for it. */
    private fun hidePauseNotification() {
        val s = store.s
        AlertDialog.Builder(host)
            .setTitle(s.appPauseHideNotif)
            .setMessage(s.appPauseHideNotifBody)
            .setPositiveButton(s.openSettings) { _, _ ->
                runCatching { startActivity(AppPause.notificationSettings(this)) }.onFailure {
                    startActivity(Intent(android.provider.Settings.ACTION_APP_NOTIFICATION_SETTINGS).putExtra(android.provider.Settings.EXTRA_APP_PACKAGE, packageName))
                }
            }
            .setNegativeButton(s.cancel, null)
            .show()
    }

    /**
     * Came back and the permission is still off. On Android 13+ (and Samsung's One UI), apps installed from a file
     * can't get Usage access or Display over other apps until "Allow restricted settings" is turned on in App info:
     * the switch is greyed out and says "Restricted setting" / "App was denied access".
     */
    private fun blocked(need: Need) {
        val s = store.s
        AlertDialog.Builder(host)
            .setTitle(s.appPauseBlockedTitle)
            .setMessage(s.appPauseBlocked(if (need == Need.USAGE) s.usageAccessName else s.overlayName))
            .setPositiveButton(s.appInfo) { _, _ -> openAppInfo(need) }
            .setNeutralButton(s.tryAgain) { _, _ -> openPermission(need) }
            .setNegativeButton(s.cancel, null)
            .show()
    }

    // MARK: Azan

    /** "All five prayers", "Fajr, Maghrib" or "Off". */
    private fun adhanSummary(): String {
        val s = store.s
        val on = store.adhanPrayers
        return when {
            on.isEmpty() -> s.off
            on.containsAll(PrayerTimes.PRAYERS) -> s.adhanAllPrayers
            else -> PrayerTimes.PRAYERS.filter { it in on }.joinToString(", ") { s.prayerNames[it] }
        }
    }

    private fun chooseAdhanPrayers() {
        val s = store.s
        val prayers = PrayerTimes.PRAYERS
        val checked = prayers.map { it in store.adhanPrayers }.toBooleanArray()
        AlertDialog.Builder(host)
            .setTitle(s.adhanPrayersTitle)
            .setMultiChoiceItems(prayers.map { s.prayerNames[it] }.toTypedArray(), checked) { _, which, on -> checked[which] = on }
            .setPositiveButton(s.save) { _, _ ->
                store.adhanPrayers = prayers.filterIndexed { i, _ -> checked[i] }.toSet()
                Events.schedule(this, store)
            }
            .setNegativeButton(s.cancel, null)
            .setOnDismissListener { render() }
            .show()
    }

    /** The built-in azan (or, for Fajr, the same as the others), or a sound chosen with the phone's sound picker. */
    private fun chooseAdhanSound(fajr: Boolean) {
        val s = store.s
        val chosen = if (fajr) store.adhanFajrSound else store.adhanSound
        val items = listOf(if (fajr) s.adhanSameAsOthers else s.adhanBuiltIn, s.adhanFromPhone)
        choose(if (fajr) s.adhanFajrSound else s.adhanSound, items, if (chosen.isEmpty()) 0 else 1) { which ->
            if (which == 0) {
                setAdhanSound(fajr, "", "")
                return@choose
            }
            val picker = Intent(RingtoneManager.ACTION_RINGTONE_PICKER)
                .putExtra(RingtoneManager.EXTRA_RINGTONE_TYPE, RingtoneManager.TYPE_ALL)
                .putExtra(RingtoneManager.EXTRA_RINGTONE_TITLE, if (fajr) s.adhanFajrSound else s.adhanSound)
                .putExtra(RingtoneManager.EXTRA_RINGTONE_SHOW_SILENT, false)
                .putExtra(RingtoneManager.EXTRA_RINGTONE_SHOW_DEFAULT, false)
                .putExtra(RingtoneManager.EXTRA_RINGTONE_EXISTING_URI, chosen.takeIf { it.isNotEmpty() }?.let { Uri.parse(it) })
            runCatching { host.startActivityForResult(picker, if (fajr) REQUEST_ADHAN_FAJR_SOUND else REQUEST_ADHAN_SOUND) }
        }
    }

    private fun setAdhanSound(fajr: Boolean, uri: String, name: String) {
        if (fajr) { store.adhanFajrSound = uri; store.adhanFajrSoundName = name } else { store.adhanSound = uri; store.adhanSoundName = name }
        Adhan.stopPreview()
        Adhan.tidyChannels(this, store)
        render()
    }

    /** The phone's sound picker answered (see MainActivity.onActivityResult). */
    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != REQUEST_ADHAN_SOUND && requestCode != REQUEST_ADHAN_FAJR_SOUND) return
        if (resultCode != Activity.RESULT_OK || data == null) return
        val uri = if (Build.VERSION.SDK_INT >= 33) {
            data.getParcelableExtra(RingtoneManager.EXTRA_RINGTONE_PICKED_URI, Uri::class.java)
        } else {
            @Suppress("DEPRECATION") data.getParcelableExtra(RingtoneManager.EXTRA_RINGTONE_PICKED_URI)
        } ?: return
        setAdhanSound(requestCode == REQUEST_ADHAN_FAJR_SOUND, uri.toString(), Adhan.soundName(this, uri))
    }

    /** Listen to the azan as it will sound at Dhuhr (▶ / ‖). */
    private fun listenRow(): View {
        val playIcon = icon(if (Adhan.previewing) R.drawable.ic_ui_pause else R.drawable.ic_ui_play, 18, Palette.accent(this))
        return horizontal().apply {
            setPadding(dp(18), dp(15), dp(18), dp(15))
            background = ripple()
            addView(label(store.s.adhanListen, 15.5f).lp(width = 0, weight = 1f, end = 10))
            addView(playIcon)
            setOnClickListener {
                if (Adhan.previewing) {
                    Adhan.stopPreview()
                    playIcon.setImageResource(R.drawable.ic_ui_play)
                } else {
                    playIcon.setImageResource(R.drawable.ic_ui_pause)
                    Adhan.preview(context, Adhan.soundFor(context, store, PrayerTimes.DHUHR)) {
                        playIcon.setImageResource(R.drawable.ic_ui_play)
                    }
                }
            }
        }
    }

    // MARK: Location

    private fun chooseLocation() {
        val s = store.s
        AlertDialog.Builder(host)
            .setTitle(s.location)
            .setItems(arrayOf(s.useMyLocation, s.enterCoordinates)) { _, which ->
                if (which == 0) useMyLocation() else enterCoordinates()
            }
            .setNegativeButton(s.cancel, null)
            .show()
    }

    private fun useMyLocation() {
        if (checkSelfPermission(Manifest.permission.ACCESS_COARSE_LOCATION) != PackageManager.PERMISSION_GRANTED) {
            host.requestPermissions(arrayOf(Manifest.permission.ACCESS_COARSE_LOCATION), 2)
            return
        }
        val lm = getSystemService(LocationManager::class.java)
        val providers = lm.getProviders(true)
        @Suppress("MissingPermission")
        val last = providers.mapNotNull { runCatching { lm.getLastKnownLocation(it) }.getOrNull() }.maxByOrNull { it.time }
        if (last != null) {
            applyLocation(last.latitude, last.longitude)
        } else if (Build.VERSION.SDK_INT >= 30 && providers.isNotEmpty()) {
            val provider = if (LocationManager.NETWORK_PROVIDER in providers) LocationManager.NETWORK_PROVIDER else providers.first()
            @Suppress("MissingPermission")
            lm.getCurrentLocation(provider, null, mainExecutor) { location ->
                if (location != null) applyLocation(location.latitude, location.longitude)
                else Toast.makeText(this, store.s.locationFailed, Toast.LENGTH_LONG).show()
            }
        } else {
            Toast.makeText(this, store.s.locationFailed, Toast.LENGTH_LONG).show()
        }
    }

    fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        val granted = grantResults.isNotEmpty() && grantResults.all { it == PackageManager.PERMISSION_GRANTED }
        when (requestCode) {
            2 -> if (granted) useMyLocation() else Toast.makeText(this, store.s.locationFailed, Toast.LENGTH_LONG).show()
            REQUEST_HOME_FINE, REQUEST_HOME_BACKGROUND -> if (granted) setUpHome() else permissionMissing()
            REQUEST_CAR -> if (granted) chooseCar() else permissionMissing()
        }
    }

    private fun permissionMissing() {
        Toast.makeText(this, store.s.permissionMissing, Toast.LENGTH_LONG).show()
        render()
    }

    private fun applyLocation(lat: Double, lon: Double) {
        store.prayerLat = lat
        store.prayerLon = lon
        store.placeName = String.format(Locale.US, "%.3f, %.3f", lat, lon)
        Events.schedule(this, store)
        thread {
            @Suppress("DEPRECATION")
            val name = runCatching {
                Geocoder(this, Locale(store.translationLanguage.code)).getFromLocation(lat, lon, 1)?.firstOrNull()
                    ?.let { it.locality ?: it.subAdminArea ?: it.adminArea }
            }.getOrNull()
            if (!name.isNullOrBlank()) host.runOnUiThread { store.placeName = name }
        }
    }

    private fun enterCoordinates() {
        val s = store.s
        fun field(hint: String, value: Double) = EditText(this).apply {
            this.hint = hint
            if (!value.isNaN()) setText(value.toString())
            inputType = InputType.TYPE_CLASS_NUMBER or InputType.TYPE_NUMBER_FLAG_DECIMAL or InputType.TYPE_NUMBER_FLAG_SIGNED
            isSingleLine = true
        }
        val lat = field(s.latitude, store.prayerLat)
        val lon = field(s.longitude, store.prayerLon)
        val box = vertical().apply {
            setPadding(dp(24), dp(8), dp(24), 0)
            addView(lat)
            addView(lon)
        }
        AlertDialog.Builder(host)
            .setTitle(s.enterCoordinates)
            .setView(box)
            .setPositiveButton(s.save) { _, _ ->
                val la = lat.text.toString().replace(',', '.').toDoubleOrNull()
                val lo = lon.text.toString().replace(',', '.').toDoubleOrNull()
                if (la != null && lo != null && la in -90.0..90.0 && lo in -180.0..180.0) applyLocation(la, lo)
                else Toast.makeText(this, s.locationFailed, Toast.LENGTH_LONG).show()
            }
            .setNegativeButton(s.cancel, null)
            .show()
    }
}
