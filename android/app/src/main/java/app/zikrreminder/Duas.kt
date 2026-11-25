package app.zikrreminder

import android.app.Activity
import android.app.AlertDialog
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.content.res.ColorStateList
import android.graphics.Color
import android.graphics.drawable.RippleDrawable
import android.os.Bundle
import android.text.InputType
import android.text.format.DateFormat
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.EditText
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.Toast
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale
import java.util.UUID

/*
 * My duas: the duas you want to make, kept on the phone, and the times when dua is answered (the last third of
 * the night, the last hour of Friday, between the adhan and the iqamah), worked out from the prayer times.
 * A gentle notification can come at each time (Settings → Times for dua); it opens this list.
 */

/** One of your duas. [answeredAt] > 0 once you've marked it answered. [from] is a suggested dua's id. */
data class Dua(
    val id: String,
    val text: String,
    val arabic: String = "",
    val from: String = "",
    val createdAt: Long = System.currentTimeMillis(),
    val answeredAt: Long = 0L,
) {
    val answered: Boolean get() = answeredAt > 0L

    fun toJson(): JSONObject = JSONObject()
        .put("id", id).put("text", text).put("arabic", arabic).put("from", from)
        .put("createdAt", createdAt).put("answeredAt", answeredAt)

    companion object {
        fun fromJson(o: JSONObject): Dua? {
            val id = o.optString("id").ifEmpty { return null }
            return Dua(id, o.optString("text"), o.optString("arabic"), o.optString("from"), o.optLong("createdAt"), o.optLong("answeredAt"))
        }
    }
}

enum class DuaTime { LAST_THIRD, FRIDAY, ADHAN;
    val virtue: Virtue get() = when (this) {
        LAST_THIRD -> DuaTimeTexts.LAST_THIRD
        FRIDAY -> DuaTimeTexts.FRIDAY
        ADHAN -> DuaTimeTexts.ADHAN
    }
    val icon: Int get() = when (this) {
        LAST_THIRD -> R.drawable.ic_ui_moon
        FRIDAY -> R.drawable.ic_ui_sunset
        ADHAN -> R.drawable.ic_ui_bell
    }
    fun enabled(store: Store) = when (this) {
        LAST_THIRD -> store.duaLastThird
        FRIDAY -> store.duaFriday
        ADHAN -> store.duaAdhan
    }
}

/** A time for dua from [start] to [end] (ms). [prayer] is the prayer of an adhan. */
data class DuaWindow(val time: DuaTime, val start: Long, val end: Long, val prayer: Int = -1) {
    fun contains(now: Long) = now in start until end
}

object DuaTimes {
    private const val MINUTE = 60_000L
    /** The adhan's notification waits a few minutes, so it doesn't come on top of the azan. */
    const val AFTER_ADHAN = 4 * MINUTE
    /** Iqamah times differ by mosque; this is how long "now" lasts after an adhan. */
    private const val UNTIL_IQAMAH = 20 * MINUTE

    private fun times(store: Store, dayStart: Long) =
        PrayerTimes.forDay(store.prayerLat, store.prayerLon, dayStart + 12 * 60 * MINUTE, store.prayerMethod, store.asrHanafi)

    /**
     * Every time for dua from the start of yesterday to the end of tomorrow, and the Friday hour up to a week ahead,
     * by start time. The night is from Maghrib to Fajr; its last third ends at Fajr. Empty without a location.
     */
    fun windows(store: Store, now: Long = System.currentTimeMillis()): List<DuaWindow> {
        if (!store.hasLocation) return emptyList()
        val list = mutableListOf<DuaWindow>()
        for (day in -1..7) {
            val dayStart = QuietPeriod.at(now, day, 0)
            val friday = Calendar.getInstance().apply { timeInMillis = dayStart }.get(Calendar.DAY_OF_WEEK) == Calendar.FRIDAY
            if (day > 1 && !friday) continue
            val t = times(store, dayStart)
            if (friday) list += DuaWindow(DuaTime.FRIDAY, t[PrayerTimes.MAGHRIB] - 60 * MINUTE, t[PrayerTimes.MAGHRIB])
            if (day > 1) continue
            val next = times(store, QuietPeriod.at(now, day + 1, 0))
            val night = next[PrayerTimes.FAJR] - t[PrayerTimes.MAGHRIB]
            if (night > 0) list += DuaWindow(DuaTime.LAST_THIRD, next[PrayerTimes.FAJR] - night / 3, next[PrayerTimes.FAJR])
            for (p in PrayerTimes.PRAYERS) list += DuaWindow(DuaTime.ADHAN, t[p], t[p] + UNTIL_IQAMAH, p)
        }
        return list.sortedBy { it.start }
    }

    /**
     * What Today and My duas show: the time for dua now, or else the next one. The adhan only counts when its
     * reminder is on (otherwise it would always be the next one).
     */
    fun nowOrNext(store: Store, now: Long = System.currentTimeMillis()): DuaWindow? {
        val list = windows(store, now).filter { it.time != DuaTime.ADHAN || store.duaAdhan }
        return list.firstOrNull { it.contains(now) } ?: list.firstOrNull { it.start > now }
    }

    /** The next window of each kind (or the current one), for the list of times. */
    fun upcomingByKind(store: Store, now: Long = System.currentTimeMillis()): Map<DuaTime, DuaWindow> {
        val list = windows(store, now)
        return DuaTime.entries.mapNotNull { kind -> list.firstOrNull { it.time == kind && it.end > now }?.let { kind to it } }.toMap()
    }

    /** "5:40" (or "5:40 AM"), as the phone shows times. */
    fun clock(context: Context, store: Store, time: Long): String =
        SimpleDateFormat(if (DateFormat.is24HourFormat(context)) "H:mm" else "h:mm a", Locale(store.translationLanguage.code)).format(Date(time))

    /** "03:12 – 05:40" (or from [w]'s start only, with [startOnly]), with the weekday in front when it's more than 20 hours away. */
    fun format(context: Context, store: Store, w: DuaWindow, now: Long = System.currentTimeMillis(), startOnly: Boolean = false): String {
        val locale = Locale(store.translationLanguage.code)
        val range = if (startOnly) clock(context, store, w.start) else "${clock(context, store, w.start)} – ${clock(context, store, w.end)}"
        val soon = w.start - now < 20 * 60 * MINUTE
        return if (soon) range else "${SimpleDateFormat("EEE", locale).format(Date(w.start)).replaceFirstChar { it.titlecase(locale) }}, $range"
    }

    fun name(s: Strings, w: DuaWindow): String =
        if (w.time == DuaTime.ADHAN && w.prayer >= 0) "${s.duaTimeName(w.time)} · ${s.prayerNames[w.prayer]}" else s.duaTimeName(w.time)
}

/** True if [text] has Arabic letters (then it's shown in Amiri, right to left). */
fun hasArabic(text: String) = text.any { it in '؀'..'ۿ' || it in 'ݐ'..'ݿ' || it in 'ﭐ'..'﷿' || it in 'ﹰ'..'﻿' }

/**
 * My duas: the times for dua (now, or when they come next) with why, your duas to make in them (tap to edit,
 * mark answered, share), the answered ones, and duas from the Qur'an and sunnah to add with one tap.
 */
class DuaActivity : Activity() {
    companion object {
        /** The time a notification came for (a DuaTime name): shown on top. */
        const val EXTRA_TIME = "time"
        /** "Add dua" on Today or in Settings: the Add form opens straight away. */
        const val EXTRA_ADD = "add"

        fun intent(context: Context, time: DuaTime? = null, add: Boolean = false): Intent =
            Intent(context, DuaActivity::class.java).apply {
                time?.let { putExtra(EXTRA_TIME, it.name) }
                if (add) putExtra(EXTRA_ADD, true)
            }
    }

    private lateinit var store: Store
    private lateinit var content: LinearLayout
    private val onChange = SharedPreferences.OnSharedPreferenceChangeListener { _, _ -> render() }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        store = Store(this)
        content = setUpPage()
        content.setPadding(content.paddingLeft, content.paddingTop, content.paddingRight, dp(104)) // room for Add
        addButton()
        // "Add dua": the form straight away, over the list the new dua will join.
        if (savedInstanceState == null) addIfAsked(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        render()
        addIfAsked(intent)
    }

    private fun addIfAsked(intent: Intent) {
        if (intent.getBooleanExtra(EXTRA_ADD, false)) content.post { edit(null) }
    }

    override fun onResume() {
        super.onResume()
        store.addListener(onChange)
        render()
    }

    override fun onPause() {
        store.removeListener(onChange)
        super.onPause()
    }

    /** "Add dua" stays at the bottom of the screen while the list scrolls under it. */
    private fun addButton() {
        val root = content.parent.parent as FrameLayout
        val button = pillButton(store.s.addDua, primary = true) { edit(null) }.apply { elevation = dp(8).toFloat() }
        val params = FrameLayout.LayoutParams(FrameLayout.LayoutParams.MATCH_PARENT, FrameLayout.LayoutParams.WRAP_CONTENT, Gravity.BOTTOM)
        params.setMargins(dp(18), 0, dp(18), dp(14))
        root.addView(button, params)
        button.setOnApplyWindowInsetsListener { view, insets ->
            @Suppress("DEPRECATION")
            (view.layoutParams as FrameLayout.LayoutParams).bottomMargin = insets.systemWindowInsetBottom + dp(14)
            view.requestLayout()
            insets
        }
    }

    private val dark get() = Palette.isDark(this)
    private val bright get() = if (dark) blend(Palette.accent(this), Color.WHITE, 0.22f) else Palette.accent(this)

    private fun render() {
        val s = store.s
        val language = store.translationLanguage
        val scrollY = (content.parent as? ScrollView)?.scrollY ?: 0
        content.removeAllViews()

        content.addView(label(s.back, 16f, Palette.accent(this), bold = true).apply {
            setPadding(dp(8), dp(12), dp(8), dp(4))
            setOnClickListener { finish() }
        }.lp(top = 8, width = WRAP))
        content.addView(pageTitle(s.myDuas).lp(top = 4, start = 8))
        content.addView(label(s.duasIntro, 15f, Palette.secondary(this)).lp(start = 8, end = 8))

        // The time for dua that a notification came for, or the one now: its hadith, large.
        val now = System.currentTimeMillis()
        val asked = intent.getStringExtra(EXTRA_TIME)?.let { runCatching { DuaTime.valueOf(it) }.getOrNull() }
        val current = DuaTimes.windows(store, now).firstOrNull { it.contains(now) && (asked == null || it.time == asked) }
            ?.takeIf { asked != null || it.time != DuaTime.ADHAN || store.duaAdhan }
        if (current != null) content.addView(nowCard(current))

        // The times.
        content.addView(sectionTitle(s.timesForDua, R.drawable.ic_ui_clock))
        content.addView(card().apply {
            if (!store.hasLocation) {
                addView(settingRow(s.duaNeedsLocationTitle, s.duaNeedsLocation) {
                    startActivity(MainActivity.settings(this@DuaActivity, SettingsSection.PRAYER))
                })
                return@apply
            }
            val windows = DuaTimes.upcomingByKind(store, now)
            DuaTime.entries.forEachIndexed { i, kind ->
                if (i > 0) addView(divider())
                addView(timeRow(kind, windows[kind], now))
            }
            addView(divider())
            addView(settingRow(s.duaReminders, reminderSummary()) {
                startActivity(MainActivity.settings(this@DuaActivity, SettingsSection.DUA))
            })
        })

        // Your duas.
        val all = store.duas
        val open = all.filter { !it.answered }
        content.addView(sectionTitle(s.myDuas, R.drawable.ic_ui_dua))
        if (open.isEmpty()) {
            content.addView(card().apply {
                setPadding(dp(20), dp(16), dp(20), dp(16))
                addView(label(s.duaEmpty, 15f, Palette.secondary(context)).apply { setLineSpacing(0f, 1.12f) })
            })
        }
        open.forEach { content.addView(duaCard(it)) }

        val answered = all.filter { it.answered }.sortedByDescending { it.answeredAt }
        if (answered.isNotEmpty()) {
            content.addView(sectionTitle(s.duasAnswered, R.drawable.ic_ui_check))
            answered.forEach { content.addView(duaCard(it)) }
        }

        // Duas from the Qur'an and sunnah.
        content.addView(sectionTitle(s.suggestedDuas, R.drawable.ic_ui_book))
        content.addView(label(s.suggestedDuasHint, 13.5f, Palette.secondary(this)).lp(start = 8, end = 8, top = 2))
        val have = all.map { it.from }.toSet()
        SuggestedDuas.list.forEach { d -> content.addView(suggestionCard(d, d.id in have, language)) }

        content.post { (content.parent as? ScrollView)?.scrollTo(0, scrollY) }
    }

    /** The time for dua now: its name, until when, and its hadith. */
    private fun nowCard(w: DuaWindow): View {
        val s = store.s
        val language = store.translationLanguage
        return card().apply {
            background = glass(24, highlight = true)
            setPadding(dp(20), dp(16), dp(20), dp(18))
            val top = horizontal()
            top.addView(iconTile(w.time.icon, 36, 18))
            top.addView(vertical().apply {
                addView(label(DuaTimes.name(s, w), 16f, bold = true))
                addView(label(s.duaUntil(DuaTimes.clock(context, store, w.end)), 13f, bright, bold = true).lp(top = 2))
            }.lp(width = 0, weight = 1f, start = 12))
            top.addView(badge(s.badgeNow, filled = true))
            addView(top)
            addView(label(w.time.virtue.text(language), 14.5f).apply { setLineSpacing(0f, 1.12f) }.lp(top = 12))
            addView(label(w.time.virtue.source.text(language), 11.5f, Palette.secondary(context)).lp(top = 6))
        }
    }

    /** One time for dua: when it comes next (or "now"), with its hadith a tap away. */
    private fun timeRow(kind: DuaTime, w: DuaWindow?, now: Long): View {
        val s = store.s
        val language = store.translationLanguage
        val isNow = w?.contains(now) == true
        return horizontal().apply {
            setPadding(dp(16), dp(13), dp(14), dp(13))
            background = ripple()
            addView(iconTile(kind.icon, 36, 18, background = Palette.accentTint(context, if (isNow) 0.24f else 0.13f)))
            addView(vertical().apply {
                addView(label(s.duaTimeName(kind), 15.5f))
                val whenText = when {
                    w == null -> ""
                    kind == DuaTime.ADHAN -> s.duaAdhanNext(s.prayerNames[w.prayer], DuaTimes.format(context, store, w, now, startOnly = true))
                    else -> DuaTimes.format(context, store, w, now)
                }
                if (whenText.isNotEmpty()) addView(label(whenText, 13.5f, if (isNow) bright else Palette.secondary(context), bold = isNow).lp(top = 2))
            }.lp(width = 0, weight = 1f, start = 12, end = 8))
            if (isNow) addView(badge(s.badgeNow, filled = true))
            else addView(icon(R.drawable.ic_ui_right, 16, Palette.secondary(context)).apply { alpha = 0.7f })
            setOnClickListener {
                AlertDialog.Builder(this@DuaActivity)
                    .setTitle(s.duaTimeName(kind))
                    .setMessage("${kind.virtue.text(language)}\n\n${kind.virtue.source.text(language)}\n\n${s.duaTimeWhen(kind)}")
                    .setPositiveButton("OK", null)
                    .show()
            }
        }
    }

    private fun reminderSummary(): String {
        val s = store.s
        val on = DuaTime.entries.filter { it.enabled(store) }.map { s.duaTimeShort(it) }
        return if (on.isEmpty()) s.off else on.joinToString(" · ").replaceFirstChar { it.titlecase(store.translationLanguage.locale) }
    }

    /** A dua of yours: tap to edit or mark answered; share it as a picture. */
    private fun duaCard(dua: Dua): View {
        val s = store.s
        val language = store.translationLanguage
        val from = SuggestedDuas.list.firstOrNull { it.id == dua.from }
        return card().apply {
            setPadding(dp(20), dp(14), dp(12), dp(14))
            if (dua.answered) alpha = 0.78f
            val row = horizontal().apply { gravity = Gravity.TOP }
            val texts = vertical()
            if (dua.arabic.isNotEmpty()) texts.addView(arabic(dua.arabic, 20f, center = false))
            if (dua.text.isNotEmpty()) {
                texts.addView(
                    (if (hasArabic(dua.text) && dua.arabic.isEmpty()) arabic(dua.text, 22f, center = false) else label(dua.text, 15.5f).apply { setLineSpacing(0f, 1.12f) })
                        .lp(top = if (dua.arabic.isNotEmpty()) 6 else 2),
                )
            }
            from?.virtue?.let { texts.addView(label(it.source.text(language), 11.5f, Palette.secondary(context)).lp(top = 6)) }
            if (dua.answered) {
                texts.addView(label("✓  ${s.answeredOn(SimpleDateFormat("d MMMM yyyy", Locale(language.code)).format(Date(dua.answeredAt)))}", 12.5f, Palette.gold(context), bold = true).lp(top = 8))
            }
            row.addView(texts.lp(width = 0, weight = 1f, end = 6))
            row.addView(shareButton {
                // Your dua is in the language you wrote it in: no choice of language.
                ShareCard.share(this@DuaActivity, listOf(language)) { l ->
                    ShareCard.Content(
                        arabic = dua.arabic.ifEmpty { if (hasArabic(dua.text)) dua.text else "" },
                        meaning = if (hasArabic(dua.text) && dua.arabic.isEmpty()) "" else dua.text,
                        source = from?.virtue?.source?.text(l),
                    )
                }
            })
            addView(row)
            foreground = ripple()
            setOnClickListener { edit(dua) }
        }
    }

    /** A suggested dua: Arabic, transliteration, meaning and source; + adds it to your duas. */
    private fun suggestionCard(d: Dhikr, added: Boolean, language: TranslationLanguage): View {
        val s = store.s
        return card().apply {
            setPadding(dp(20), dp(14), dp(12), dp(14))
            val row = horizontal().apply { gravity = Gravity.TOP }
            val texts = vertical()
            texts.addView(arabic(d.arabic, 20f, center = false))
            texts.addView(label(d.transliteration, 13f, Palette.secondary(context)).apply {
                setTypeface(typeface, android.graphics.Typeface.ITALIC)
            }.lp(top = 6))
            texts.addView(label(d.meaning(language), 14.5f).apply { setLineSpacing(0f, 1.1f) }.lp(top = 4))
            d.virtue?.let {
                texts.addView(label("${it.text(language)} — ${it.source.text(language)}", 11.5f, Palette.secondary(context)).lp(top = 6))
            }
            row.addView(texts.lp(width = 0, weight = 1f, end = 6))
            val actions = vertical().apply { gravity = Gravity.CENTER_HORIZONTAL }
            actions.addView(smallButton(if (added) R.drawable.ic_ui_check else R.drawable.ic_ui_plus, if (added) s.duaAdded else s.add, glow = !added) {
                if (added) return@smallButton
                store.saveDua(Dua(UUID.randomUUID().toString(), d.meaning(language), d.arabic, from = d.id))
                Toast.makeText(context, s.duaAdded, Toast.LENGTH_SHORT).show()
            })
            actions.addView(shareButton {
                ShareCard.share(this@DuaActivity) { l ->
                    ShareCard.Content(d.arabic, d.transliteration, d.meaning(l), d.virtue?.text(l), d.virtue?.source?.text(l))
                }
            }.lp(width = WRAP, top = 6))
            row.addView(actions.lp(width = WRAP))
            addView(row)
        }
    }

    private fun shareButton(onClick: () -> Unit): View = smallButton(R.drawable.ic_ui_share, store.s.share, glow = false, onClick = onClick)

    private fun smallButton(res: Int, description: String, glow: Boolean, onClick: () -> Unit): View = FrameLayout(this).apply {
        val fill = if (glow) buttonFill(20) else ghostFill(20)
        background = RippleDrawable(ColorStateList.valueOf(Color.argb(50, 255, 255, 255)), fill, null)
        addView(icon(res, 17, if (glow) Palette.onButton(context) else Palette.accent(context)).flp(dp(17), dp(17), Gravity.CENTER))
        contentDescription = description
        isClickable = true
        setOnClickListener { onClick() }
        layoutParams = LinearLayout.LayoutParams(dp(40), dp(40))
    }

    /** Adds a dua (null) or edits one: its words, Arabic if any, answered, delete. */
    private fun edit(existing: Dua?) {
        val s = store.s
        val form = vertical().apply { setPadding(dp(24), dp(4), dp(24), dp(8)) }
        form.addView(label(s.duaText, 13f, Palette.secondary(this)).lp(top = 12))
        val text = EditText(this).apply {
            setText(existing?.text ?: "")
            hint = s.duaTextHint
            setHintTextColor(withAlpha(Palette.secondary(context), 0.5f))
            inputType = InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_FLAG_CAP_SENTENCES or InputType.TYPE_TEXT_FLAG_MULTI_LINE
            minLines = 2
            maxLines = 8
        }
        form.addView(text)
        form.addView(label(s.duaArabic, 13f, Palette.secondary(this)).lp(top = 12))
        val arabicField = EditText(this).apply {
            setText(existing?.arabic ?: "")
            hint = "رَبِّ زِدْنِي عِلْمًا"
            setHintTextColor(withAlpha(Palette.secondary(context), 0.5f))
            inputType = InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_FLAG_MULTI_LINE
            textSize = 22f * ArabicFont.SCALE
            typeface = arabicFace
            textDirection = View.TEXT_DIRECTION_RTL
            textAlignment = View.TEXT_ALIGNMENT_GRAVITY
            gravity = Gravity.RIGHT or Gravity.CENTER_VERTICAL
            maxLines = 6
        }
        form.addView(arabicField)
        var answered = existing?.answered == true
        if (existing != null) {
            form.addView(switchRow(s.duaAnsweredSwitch, answered, s.duaAnsweredHint) { answered = it }.apply {
                setPadding(0, dp(12), 0, dp(4))
            })
        }

        val dialog = AlertDialog.Builder(this)
            .setTitle(if (existing == null) s.addDua.removePrefix("+").trim() else s.editDua)
            .setView(ScrollView(this).apply { addView(form) })
            .setPositiveButton(if (existing == null) s.add else s.save, null)
            .setNegativeButton(s.cancel, null)
            .apply { if (existing != null) setNeutralButton(s.delete, null) }
            .create()
        dialog.setOnShowListener {
            dialog.getButton(AlertDialog.BUTTON_POSITIVE).setOnClickListener {
                val words = text.text.toString().trim()
                val arabicText = arabicField.text.toString().trim()
                if (words.isEmpty() && arabicText.isEmpty()) {
                    text.error = s.duaFormError
                    return@setOnClickListener
                }
                val base = existing ?: Dua(UUID.randomUUID().toString(), "")
                val answeredAt = when {
                    !answered -> 0L
                    base.answeredAt > 0L -> base.answeredAt
                    else -> System.currentTimeMillis()
                }
                store.saveDua(base.copy(text = words, arabic = arabicText, answeredAt = answeredAt))
                dialog.dismiss()
            }
            if (existing != null) {
                dialog.getButton(AlertDialog.BUTTON_NEUTRAL).setOnClickListener {
                    AlertDialog.Builder(this)
                        .setMessage(s.duaDeleteMessage)
                        .setPositiveButton(s.delete) { _, _ -> store.deleteDua(existing.id); dialog.dismiss() }
                        .setNegativeButton(s.cancel, null)
                        .show()
                }
            }
        }
        dialog.window?.setSoftInputMode(WindowManager.LayoutParams.SOFT_INPUT_STATE_VISIBLE)
        dialog.show()
    }
}
