package app.zikrreminder

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.graphics.drawable.ColorDrawable
import android.os.Bundle
import android.view.Gravity
import android.view.View
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView

/*
 * Showing what the app can do, without nagging:
 * - A welcome tour of 3 cards, once, on the very first start (people who used the app before never see it).
 * - Then one "Did you know?" tip a day on Today, from the day after the tour: × hides it for the day, features
 *   already in use are skipped, and after the last one there are no more.
 * - Settings → Feature tour shows all of them again, whenever wanted.
 * Nothing here asks for a permission: "Try it" only opens the right part of Settings.
 */

/** The parts of Settings a tip can open. */
enum class SettingsSection { PRAYER, MOMENTS, DUA, CALENDAR, APP_PAUSE, WIDGETS }

/** One card of the tour, or one tip. "Try it" opens [section] or [tab]; tips skip it once [inUse]. */
class Feature(
    val icon: Int,
    val title: (Strings) -> String,
    val body: (Strings) -> String,
    val section: SettingsSection? = null,
    val tab: Tab? = null,
    val inUse: (Store) -> Boolean = { false },
) {
    val canTry: Boolean get() = section != null || tab != null
}

object Features {
    /** The welcome tour: what a reminder is, how the app treats your day, where things are. */
    val welcome = listOf(
        Feature(R.drawable.ic_ui_bell, { it.tourReminderTitle }, { it.tourReminderBody }),
        Feature(R.drawable.ic_ui_moon, { it.tourDayTitle }, { it.tourDayBody }),
        Feature(R.drawable.ic_ui_beads, { it.tourAppTitle }, { s -> s.tourAppBody(Tab.entries.map { it.label(s) }) }),
    )

    /** The daily tips, most unusual first. */
    val tips = listOf(
        Feature(R.drawable.ic_ui_pause, { it.tipAppPauseTitle }, { it.tipAppPauseBody },
            section = SettingsSection.APP_PAUSE, inUse = { it.appPause }),
        Feature(R.drawable.ic_ui_leaf, { it.tipMomentsTitle }, { it.tipMomentsBody },
            section = SettingsSection.MOMENTS, inUse = { it.momentHome || it.momentCar || it.momentBedtime }),
        Feature(R.drawable.ic_ui_book, { it.tipAdhkarTitle }, { it.tipAdhkarBody }, tab = Tab.ADHKAR),
        Feature(R.drawable.ic_ui_sun, { it.tipPrayerTitle }, { it.tipPrayerBody },
            section = SettingsSection.PRAYER, inUse = { it.hasLocation }),
        Feature(R.drawable.ic_ui_cal, { it.tipCalendarTitle }, { it.tipCalendarBody },
            section = SettingsSection.CALENDAR, inUse = { it.fastingReminders }),
        Feature(R.drawable.ic_ui_grid, { it.tipWidgetsTitle }, { it.tipWidgetsBody }, section = SettingsSection.WIDGETS),
        Feature(R.drawable.ic_ui_dua, { it.tipDuaTitle }, { it.tipDuaBody },
            section = SettingsSection.DUA, inUse = { it.duas.isNotEmpty() }),
    )
}

object Tips {
    /**
     * Today's tip, or null. One a day (the next one each new day Today is opened), none on the day of the tour,
     * skipping features already in use. Hidden for the rest of the day once closed or tried.
     */
    fun today(store: Store): Feature? {
        if (!store.tourSeen) return null
        val today = Store.dayKey()
        if (store.tourDay == today) return null
        if (store.tipDay != today) {
            var i = store.tipIndex + if (store.tipDay != null) 1 else 0
            while (i < Features.tips.size && Features.tips[i].inUse(store)) i++
            store.tipIndex = i
            store.tipDay = today
        }
        val tip = Features.tips.getOrNull(store.tipIndex) ?: return null
        return if (store.tipClosedDay == today || tip.inUse(store)) null else tip
    }

    /** × or Try it: gone for today; the next one tomorrow. */
    fun close(store: Store) {
        store.tipClosedDay = Store.dayKey()
    }
}

/**
 * The welcome tour (first start) or every card (from Settings, with Try it), like the adhkar one by one: tap or
 * swipe the card, segments on top, Skip always there. Counts as seen as soon as it opens, so it never comes back.
 */
class TourActivity : Activity() {
    companion object {
        private const val EXTRA_ALL = "all"

        fun intent(context: Context, all: Boolean): Intent = Intent(context, TourActivity::class.java).putExtra(EXTRA_ALL, all)
    }

    private lateinit var store: Store
    private lateinit var cards: List<Feature>
    private var all = false
    private var index = 0
    private lateinit var segments: Segments
    private lateinit var card: SwipeCard
    private lateinit var body: LinearLayout
    private lateinit var next: TextView

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        store = Store(this)
        all = intent.getBooleanExtra(EXTRA_ALL, false)
        cards = if (all) Features.welcome + Features.tips else Features.welcome
        if (savedInstanceState == null) {
            store.tourSeen = true
            if (!all) store.tourDay = Store.dayKey() // tips start tomorrow
        }
        index = (savedInstanceState?.getInt("index") ?: 0).coerceIn(0, cards.lastIndex)
        build()
        bind()
    }

    override fun onSaveInstanceState(outState: Bundle) {
        super.onSaveInstanceState(outState)
        outState.putInt("index", index)
    }

    private fun build() {
        val s = store.s
        val column = vertical()
        val root = GlassRoot(this).apply { addView(column, FrameLayout.LayoutParams(MATCH, MATCH)) }
        setContentView(root)
        window.setBackgroundDrawable(ColorDrawable(Palette.page(this)))
        window.edgeToEdge(root)
        window.systemBarsFor(this)
        column.setOnApplyWindowInsetsListener { view, insets ->
            @Suppress("DEPRECATION")
            view.setPadding(dp(18), insets.systemWindowInsetTop + dp(8), dp(18), insets.systemWindowInsetBottom + dp(16))
            insets
        }

        // Segments, and Skip (Close when opened from Settings).
        val top = horizontal().apply { gravity = Gravity.CENTER_VERTICAL }
        segments = Segments(this) { i -> if (i != index) go(i, if (i > index) 1 else -1) }
        top.addView(segments.lp(width = 0, weight = 1f, height = dp(14)))
        top.addView(label(if (all) s.tourClose else s.skip, 15f, Palette.secondary(this), bold = true).apply {
            setPadding(dp(14), dp(10), dp(4), dp(10))
            setOnClickListener { finish() }
        }.lp(width = WRAP, start = 8))
        column.addView(top)

        // The card, with two faint cards behind it like a stack.
        val stack = FrameLayout(this)
        stack.addView(View(this).apply { background = glass(28); alpha = 0.35f }, FrameLayout.LayoutParams(MATCH, MATCH).apply { setMargins(dp(22), dp(22), dp(22), 0) })
        stack.addView(View(this).apply { background = glass(28); alpha = 0.6f }, FrameLayout.LayoutParams(MATCH, MATCH).apply { setMargins(dp(11), dp(11), dp(11), dp(6)) })
        card = SwipeCard(this).apply {
            background = glass(28, accentEdge = true)
            clipToOutline = true
            elevation = dpf(10f)
            onTap = { forward() }
            onSwipe = { dir -> go(index + dir, dir, flown = true) }
            canSwipe = { dir -> index + dir in cards.indices }
        }
        body = vertical().apply {
            gravity = Gravity.CENTER
            setPadding(dp(26), dp(24), dp(26), dp(24))
        }
        card.addView(ScrollView(this).apply {
            isVerticalScrollBarEnabled = false
            isFillViewport = true
            addView(body)
        }, FrameLayout.LayoutParams(MATCH, MATCH))
        stack.addView(card, FrameLayout.LayoutParams(MATCH, MATCH).apply { bottomMargin = dp(12) })
        column.addView(stack.lp(top = 14, height = 0, weight = 1f))

        next = pillButton("", primary = true) { forward() }
        column.addView(next.lp(top = 12))
    }

    /** Fills the card with the current feature. */
    private fun bind() {
        val s = store.s
        val feature = cards[index]
        val isTip = index >= Features.welcome.size
        body.removeAllViews()
        body.addView(iconTile(feature.icon, 76, 36).lp(width = dp(76), height = dp(76)))
        body.addView(caps(if (isTip) s.tipLabel else s.tourLabel, Palette.accent(this)).apply {
            gravity = Gravity.CENTER
        }.lp(top = 24))
        body.addView(display(feature.title(s), 28f).apply {
            gravity = Gravity.CENTER
            setLineSpacing(0f, 1.05f)
        }.lp(top = 10))
        body.addView(label(feature.body(s), 15.5f, Palette.secondary(this)).apply {
            gravity = Gravity.CENTER
            setLineSpacing(0f, 1.2f)
        }.lp(top = 14))
        if (all && feature.canTry) {
            body.addView(pillButton(s.tipTry, primary = false) { tryIt(this, feature); finish() }.lp(top = 22, width = WRAP))
        }
        segments.fills = cards.indices.map { if (it <= index) 1f else 0f }
        segments.current = index
        next.text = when {
            index < cards.lastIndex -> s.tourNext
            all -> s.done
            else -> s.tourStart
        }
    }

    private fun forward() {
        if (index < cards.lastIndex) go(index + 1, 1) else finish()
    }

    /** Goes to card [i]: the current one flies off (unless it was already swiped away), the new one comes in. */
    private fun go(i: Int, dir: Int, flown: Boolean = false) {
        if (i !in cards.indices) return
        val show = { index = i; bind(); card.enterFrom(dir) }
        if (flown) show() else card.flyOff(dir, show)
    }
}

/** Try it: opens the feature's part of Settings, or its tab. */
fun tryIt(context: Context, feature: Feature) {
    if (context is MainActivity) {
        feature.section?.let { context.openSettings(it) } ?: feature.tab?.let { context.show(it) }
    } else {
        val intent = feature.section?.let { MainActivity.settings(context, it) }
            ?: feature.tab?.let { MainActivity.intent(context, it) } ?: return
        context.startActivity(intent)
    }
}
