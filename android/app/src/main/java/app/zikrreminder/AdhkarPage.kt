package app.zikrreminder

import android.content.ContextWrapper
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.Gravity
import android.view.View
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView

/**
 * Adhkar, counted one by one with progress kept for the day: morning or evening adhkar, the daily wird, the
 * adhkar before sleep, or one sunnah moment (opened from its notification).
 * One by one (default): a card per dhikr, like stories. Tap the card (or press a volume button) to count;
 * after the last repetition it moves on by itself. Swipe the card for the next or previous one.
 * As a list: every dhikr as a card; tap a card to count.
 */
class AdhkarPage(private val host: MainActivity) : ContextWrapper(host), Page {
    private companion object {
        const val ADVANCE_DELAY_MS = 700L
    }

    private val store get() = host.store
    private val root = FrameLayout(host)
    override val view: View get() = root
    private var padTop = 0
    private var padBottom = 0

    private var set = if (Events.isEvening(host.store)) AdhkarSet.EVENING else AdhkarSet.MORNING
    private var momentId: String? = null
    private var index = 0
    private var progress: MutableMap<String, Int> = host.store.progress(set)

    private val handler = Handler(Looper.getMainLooper())
    private var pendingAdvance: Runnable? = null

    // One by one: updated on every count.
    private var card: SwipeCard? = null
    private var cardBody: LinearLayout? = null
    private var segments: Segments? = null
    private var counter: ProgressRing? = null
    private var position: TextView? = null
    private var repeatLabel: TextView? = null
    private var hint: TextView? = null

    private val list: List<Dhikr>
        get() = if (set == AdhkarSet.MOMENT) set.list().filter { it.id == momentId }.ifEmpty { set.list().take(1) } else set.list()

    /** For the wird, what was said in the morning and evening adhkar counts too. */
    private fun said(d: Dhikr) = if (set == AdhkarSet.WIRD) store.wirdSaid(d) else progress[d.id] ?: 0
    private fun isDone(d: Dhikr) = said(d) >= d.repeat
    private fun doneCount() = list.count { isDone(it) }
    private val oneByOne get() = store.adhkarFlow || list.size == 1

    private val dark get() = Palette.isDark(this)
    private val bright get() = if (dark) blend(Palette.accent(this), Color.WHITE, 0.22f) else Palette.accent(this)

    init { index = firstUnfinished(0) }

    override val keepsScreenOn get() = true
    override val volumeCounts get() = oneByOne
    override fun onVolumeKey() = tap()

    override fun applyInsets(top: Int, bottom: Int) {
        val changed = top != padTop || bottom != padBottom
        padTop = top
        padBottom = bottom
        if (changed && root.childCount > 0) render()
    }

    /** Opens a list: [newSet], else morning or evening ([evening], else by the time of day); [dhikr] for a moment. */
    fun open(newSet: AdhkarSet?, evening: Boolean?, dhikr: String?) {
        cancelAdvance()
        set = newSet ?: when (evening) {
            true -> AdhkarSet.EVENING
            false -> AdhkarSet.MORNING
            null -> if (Events.isEvening(store)) AdhkarSet.EVENING else AdhkarSet.MORNING
        }
        momentId = dhikr
        progress = store.progress(set)
        index = firstUnfinished(0)
        if (root.childCount > 0) render()
    }

    override fun onShow() {
        progress = store.progress(set) // a new day, or counted elsewhere
        if (index !in list.indices) index = firstUnfinished(0)
        render()
    }

    override fun onHide() {
        cancelAdvance()
        Widgets.updateAll(this) // the adhkar widget shows progress
    }

    override fun save(out: Bundle) {
        out.putString("set", set.name)
        out.putInt("index", index)
        out.putString("moment", momentId)
    }

    override fun restore(state: Bundle) {
        state.getString("set")?.let { name -> runCatching { AdhkarSet.valueOf(name) }.getOrNull() }?.let { set = it }
        momentId = state.getString("moment")
        progress = store.progress(set)
        index = state.getInt("index").coerceIn(0, list.lastIndex)
    }

    /** The first dhikr from [from] onwards (wrapping round) that isn't finished; [from] if all are. */
    private fun firstUnfinished(from: Int): Int {
        val n = list.size
        return (0 until n).map { (from + it) % n }.firstOrNull { !isDone(list[it]) } ?: from.coerceIn(0, n - 1)
    }

    private fun title(): String {
        val s = store.s
        return when (set) {
            AdhkarSet.MOMENT -> when (list.first().id) {
                Moments.leavingHome.id -> s.momentLeavingTitle
                Moments.comingHome.id -> s.momentComingTitle
                else -> s.momentRidingTitle
            }
            else -> s.tabAdhkar
        }
    }

    private fun setName(): String {
        val s = store.s
        return when (set) {
            AdhkarSet.MORNING -> s.morningAdhkar
            AdhkarSet.EVENING -> s.eveningAdhkar
            AdhkarSet.WIRD -> s.wird
            AdhkarSet.SLEEP -> s.sleepAdhkar
            AdhkarSet.MOMENT -> title()
        }
    }

    private fun completeText(): String = if (set == AdhkarSet.WIRD) store.s.wirdComplete else store.s.adhkarComplete

    private fun render() {
        root.removeAllViews()
        card = null; cardBody = null; segments = null; counter = null; position = null; repeatLabel = null; hint = null
        if (oneByOne) renderOneByOne() else renderList()
    }

    /** The title, how far along, the list/cards switch, and the four lists to choose from. */
    private fun header(column: LinearLayout) {
        val s = store.s
        val row = horizontal()
        row.addView(display(title(), 34f).apply { maxLines = 2 }.lp(width = 0, weight = 1f, start = 2))
        if (oneByOne && list.size > 1) {
            position = label("", 13f, Palette.secondary(this), bold = true)
            row.addView(position!!.lp(width = WRAP))
        }
        if (list.size > 1) {
            row.addView(label(if (store.adhkarFlow) s.asList else s.oneByOne, 13f, bright, bold = true).apply {
                setPadding(dp(12), dp(10), dp(4), dp(10))
                setOnClickListener {
                    store.adhkarFlow = !store.adhkarFlow
                    cancelAdvance()
                    render()
                }
            }.lp(width = WRAP))
        }
        column.addView(row.lp(top = 6))
        if (set != AdhkarSet.MOMENT) {
            val sets = listOf(AdhkarSet.MORNING, AdhkarSet.EVENING, AdhkarSet.WIRD, AdhkarSet.SLEEP)
            val options = listOf(
                R.drawable.ic_ui_sunrise to s.morning, R.drawable.ic_ui_sunset to s.evening,
                R.drawable.ic_ui_spark to s.wirdShort, R.drawable.ic_ui_moon to s.sleepShort,
            ).map { (icon, name) -> icon as Int? to name }
            column.addView(segmented(options, sets.indexOf(set)) { open(sets[it], null, null) }.lp(top = 14))
        }
    }

    // MARK: One by one

    private fun renderOneByOne() {
        val s = store.s
        val column = vertical().apply { setPadding(dp(18), padTop + dp(12), dp(18), padBottom) }
        header(column)

        if (list.size > 1) {
            segments = Segments(this) { i -> if (i != index) go(i, if (i > index) 1 else -1) }.apply {
                contentDescription = setName()
            }
            column.addView(segments!!.lp(top = 14, height = dp(14)))
        }

        // The card, with two faint cards behind it like a stack.
        val stack = FrameLayout(this)
        stack.addView(View(this).apply { background = glass(28); alpha = 0.35f }, FrameLayout.LayoutParams(MATCH, MATCH).apply { setMargins(dp(22), dp(22), dp(22), 0) })
        stack.addView(View(this).apply { background = glass(28); alpha = 0.6f }, FrameLayout.LayoutParams(MATCH, MATCH).apply { setMargins(dp(11), dp(11), dp(11), dp(6)) })
        val swipe = SwipeCard(this).apply {
            background = glass(28, accentEdge = true)
            clipToOutline = true
            elevation = dpf(10f)
            onTap = { tap() }
            onSwipe = { dir -> go((index + dir + list.size) % list.size, dir, flown = true) }
            canSwipe = { list.size > 1 }
        }
        val body = vertical().apply { setPadding(dp(20), dp(20), dp(20), dp(18)) }
        swipe.addView(ScrollView(this).apply {
            isVerticalScrollBarEnabled = false
            addView(body)
        }, FrameLayout.LayoutParams(MATCH, MATCH))
        stack.addView(swipe, FrameLayout.LayoutParams(MATCH, MATCH).apply { bottomMargin = dp(12) })
        column.addView(stack.lp(top = 14, height = 0, weight = 1f))
        card = swipe
        cardBody = body

        // ‹ count ›
        val controls = horizontal().apply { gravity = Gravity.CENTER }
        val previous = circleButton(R.drawable.ic_ui_left, s.previous, 50) { go((index - 1 + list.size) % list.size, -1) }
        val next = circleButton(R.drawable.ic_ui_right, s.next, 50) { go((index + 1) % list.size, 1) }
        if (list.size == 1) { previous.visibility = View.INVISIBLE; next.visibility = View.INVISIBLE }
        val ring = ProgressRing(this).apply { thickness = dpf(4f) }
        val counterBox = FrameLayout(this).apply {
            background = glass(45) // a round glass pane (90 dp)
            elevation = dpf(6f)
            if (dark) { outlineSpotShadowColor = Palette.accent(context); outlineAmbientShadowColor = Palette.accent(context) }
            isClickable = true
            contentDescription = s.countOne
            setOnClickListener { tap() }
            addView(ring, FrameLayout.LayoutParams(MATCH, MATCH))
        }
        counter = ring
        controls.addView(previous)
        controls.addView(counterBox.lp(width = dp(90), height = dp(90), start = 26, end = 26))
        controls.addView(next)
        column.addView(controls.lp(top = 12))
        hint = label("", 12.5f, Palette.secondary(this)).apply { gravity = Gravity.CENTER }
        column.addView(hint!!.lp(top = 10, bottom = 2))

        root.addView(column, FrameLayout.LayoutParams(MATCH, MATCH))
        bindCard()
        refreshCounter()
    }

    /** Fills the card with the current dhikr. */
    private fun bindCard() {
        val body = cardBody ?: return
        val language = store.translationLanguage
        val dhikr = list[index]
        body.removeAllViews()

        val top = horizontal()
        top.addView(caps(setName(), Palette.accent(this), 11f).apply { maxLines = 1 }.lp(width = 0, weight = 1f, end = 8))
        repeatLabel = label("", 12.5f, Palette.secondary(this), bold = true)
        top.addView(repeatLabel!!.lp(width = WRAP))
        val share = circleButton(R.drawable.ic_ui_share, store.s.share, 36) { share(dhikr) }
        top.addView(share.lp(width = dp(36), height = dp(36), start = 8))
        card?.noTap = share
        body.addView(top)

        val size = when {
            dhikr.arabic.length > 400 -> 21f
            dhikr.arabic.length > 160 -> 23f
            dhikr.arabic.length > 60 -> 27f
            else -> 34f
        }
        body.addView(arabic(dhikr.arabic, size, if (dark) blend(Palette.text(this), Palette.accent(this), 0.1f) else Palette.text(this)).apply {
            setLineSpacing(0f, 1.3f)
        }.lp(top = 10))
        body.addView(label(dhikr.transliteration, 13.5f, Palette.secondary(this)).apply {
            gravity = Gravity.CENTER
            setTypeface(typeface, Typeface.ITALIC)
            setLineSpacing(0f, 1.1f)
        }.lp(top = 14))
        body.addView(label(dhikr.meaning(language), 14.5f, if (dark) blend(Palette.text(this), Palette.secondary(this), 0.25f) else Palette.text(this)).apply {
            gravity = Gravity.CENTER
            setLineSpacing(0f, 1.15f)
        }.lp(top = 8))
        virtueBox(dhikr)?.let { body.addView(it) }
        (body.parent as? ScrollView)?.scrollTo(0, 0)
    }

    /** The dhikr as a picture to send (ShareCard). */
    private fun share(dhikr: Dhikr) {
        val language = store.translationLanguage
        ShareCard.share(host, ShareCard.Content(
            dhikr.arabic, dhikr.transliteration, dhikr.meaning(language),
            dhikr.virtue?.text(language), dhikr.virtue?.source?.text(language),
        ))
    }

    /** The dhikr's virtue and source, on a soft gold box. */
    private fun virtueBox(dhikr: Dhikr): View? {
        val virtue = dhikr.virtue ?: return null
        val language = store.translationLanguage
        return vertical().apply {
            background = GradientDrawable().apply {
                cornerRadius = dp(16).toFloat()
                setColor(withAlpha(Palette.accent(context), if (dark) 0.08f else 0.1f))
                setStroke(dp(1), withAlpha(Palette.accent(context), 0.22f))
            }
            setPadding(dp(14), dp(12), dp(14), dp(12))
            addView(label(virtue.text(language), 13f, if (dark) bright else Palette.text(context)).apply { setLineSpacing(0f, 1.1f) })
            addView(label(virtue.source.text(language), 11.5f, Palette.secondary(context)).lp(top = 6))
        }.lp(top = 14)
    }

    private fun refreshCounter() {
        val s = store.s
        val dhikr = list[index]
        val n = said(dhikr)
        val done = n >= dhikr.repeat
        counter?.apply {
            progress = n / dhikr.repeat.toFloat()
            centerText = if (done) "✓" else "$n"
            subText = if (done) "" else "/ ${dhikr.repeat}"
        }
        repeatLabel?.apply {
            text = if (done) "✓ ${s.done}" else s.times(dhikr.repeat)
            setTextColor(if (done) bright else Palette.secondary(context))
        }
        segments?.apply {
            fills = list.map { said(it) / it.repeat.toFloat() }
            current = index
        }
        position?.text = "${index + 1} / ${list.size}"
        val allDone = doneCount() == list.size
        hint?.apply {
            text = when {
                allDone -> completeText()
                list.size == 1 -> s.tapOrVolume
                else -> s.swipeHint
            }
            setTextColor(if (allDone) bright else Palette.secondary(context))
        }
    }

    private fun count(dhikr: Dhikr) {
        progress[dhikr.id] = (progress[dhikr.id] ?: 0) + 1
        store.saveProgress(set, progress)
        store.recordDone()
    }

    private fun tap() {
        if (!oneByOne) return
        if (pendingAdvance != null) { // tapped again while moving on: move on now
            cancelAdvance()
            go(firstUnfinished(index), 1)
            return
        }
        val dhikr = list[index]
        val n = said(dhikr)
        if (n >= dhikr.repeat) { // already finished: go to the next one that isn't
            val next = firstUnfinished(index)
            if (next != index) go(next, 1)
            return
        }
        count(dhikr)
        refreshCounter()
        counter?.pop(1.06f)
        if (n + 1 < dhikr.repeat) {
            host.vibrate(20)
            return
        }
        host.vibrate(250)
        val everything = doneCount() == list.size
        counter?.let { Sparkles.burst(host, it, gold = everything) }
        val next = firstUnfinished(index)
        if (next != index) {
            pendingAdvance = Runnable { pendingAdvance = null; go(next, 1) }.also { handler.postDelayed(it, ADVANCE_DELAY_MS) }
        }
    }

    /** Shows dhikr [newIndex]: the card flies off ([direction] +1 to the left) and the new one comes in. */
    private fun go(newIndex: Int, direction: Int, flown: Boolean = false) {
        cancelAdvance()
        val c = card
        if (c == null || newIndex == index) {
            index = newIndex
            c?.settle()
            return
        }
        val change = {
            index = newIndex
            bindCard()
            refreshCounter()
            c.enterFrom(direction)
        }
        if (flown) change() else c.flyOff(direction, change)
    }

    private fun cancelAdvance() {
        pendingAdvance?.let { handler.removeCallbacks(it) }
        pendingAdvance = null
    }

    // MARK: As a list

    private fun renderList() {
        val s = store.s
        val language = store.translationLanguage
        val column = vertical().apply { setPadding(dp(18), padTop + dp(12), dp(18), padBottom + dp(8)) }
        val scroll = ScrollView(this).apply {
            isVerticalScrollBarEnabled = false
            clipToPadding = false
            addView(column)
        }
        header(column)
        val doneNow = doneCount()
        val summary = label(
            if (doneNow == list.size) completeText() else "${s.tapCard} · $doneNow / ${list.size}",
            13.5f, if (doneNow == list.size) bright else Palette.secondary(this), bold = doneNow == list.size,
        ).lp(top = 14, start = 4, end = 4)
        column.addView(summary)

        list.forEachIndexed { i, dhikr ->
            val card = card().apply { setPadding(dp(20), dp(16), dp(20), dp(16)) }
            card.addView(arabic(dhikr.arabic, 23f, center = false).apply { setLineSpacing(0f, 1.25f) })
            card.addView(label(dhikr.transliteration, 13.5f, Palette.secondary(this)).apply {
                setTypeface(typeface, Typeface.ITALIC)
            }.lp(top = 10))
            card.addView(label(dhikr.meaning(language), 14.5f).lp(top = 6))
            dhikr.virtue?.let {
                card.addView(label("${it.text(language)} — ${it.source.text(language)}", 12.5f, Palette.secondary(this)).lp(top = 8))
            }
            val footer = label("", 14f, bright, bold = true)
            card.addView(horizontal().apply {
                addView(footer.lp(width = 0, weight = 1f))
                addView(circleButton(R.drawable.ic_ui_share, s.share, 36) { share(dhikr) }.lp(width = dp(36), height = dp(36)))
            }.lp(top = 8))
            fun update() {
                val n = said(dhikr)
                footer.text = if (n >= dhikr.repeat) "✓  ${s.times(dhikr.repeat)}" else "${s.times(dhikr.repeat)}   ·   $n / ${dhikr.repeat}"
                card.alpha = if (n >= dhikr.repeat) 0.55f else 1f
            }
            update()
            card.foreground = ripple()
            card.setOnClickListener {
                val n = said(dhikr)
                if (n >= dhikr.repeat) return@setOnClickListener
                count(dhikr)
                host.vibrate(if (n + 1 == dhikr.repeat) 250 else 20)
                update()
                footer.pop(1.08f)
                val nowDone = doneCount()
                summary.text = if (nowDone == list.size) completeText() else "${s.tapCard} · $nowDone / ${list.size}"
                if (nowDone == list.size) {
                    summary.setTextColor(bright)
                    Sparkles.burst(host, summary, gold = true)
                }
            }
            column.addView(card)
            card.enter(delay = 30L * i.coerceAtMost(8))
        }
        root.addView(scroll, FrameLayout.LayoutParams(MATCH, MATCH))
    }
}
