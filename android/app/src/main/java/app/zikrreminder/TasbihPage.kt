package app.zikrreminder

import android.app.AlertDialog
import android.content.ContextWrapper
import android.content.res.ColorStateList
import android.graphics.Color
import android.graphics.drawable.GradientDrawable
import android.graphics.drawable.RippleDrawable
import android.os.Bundle
import android.util.TypedValue
import android.view.Gravity
import android.view.View
import android.widget.FrameLayout
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import kotlin.math.min

/**
 * Tasbih: tap anywhere (or press a volume button) to count. A ring of 33 beads turns one bead per count.
 * "After namaz" runs 33 · 33 · 34 (order selectable); "Free count" counts up to a target of your choice.
 * Every count also counts towards today.
 */
class TasbihPage(private val host: MainActivity) : ContextWrapper(host), Page {
    private companion object {
        const val BEADS = 33
        const val FREE_ARABIC = "اذْكُرُوا اللَّهَ ذِكْرًا كَثِيرًا"
        const val FREE_TRANSLITERATION = "Udhkurullaha dhikran kathira"
    }

    private val store get() = host.store
    private val column = vertical()
    private val scroll = ScrollView(host).apply {
        isVerticalScrollBarEnabled = false
        isFillViewport = true
        clipToPadding = false
        addView(column)
    }
    override val view: View get() = scroll

    private var freeMode = false
    private var step = 0
    private var count = 0
    private var finished = false
    /** How far the bead ring has turned (one per count in this session). */
    private var beads = 0

    private lateinit var area: FrameLayout
    private lateinit var ring: BeadRing
    private lateinit var number: TextView
    private lateinit var sub: TextView
    private lateinit var steps: LinearLayout
    private lateinit var arabic: TextView
    private lateinit var transliteration: TextView
    private lateinit var meaning: TextView
    private lateinit var status: TextView
    private lateinit var resetButton: FrameLayout

    private data class Step(val zikr: Zikr?, val target: Int)

    init { build() }

    override val keepsScreenOn get() = true
    override val volumeCounts get() = true
    override fun onVolumeKey() = tap()

    override fun applyInsets(top: Int, bottom: Int) {
        column.setPadding(dp(18), top + dp(12), dp(18), bottom)
    }

    override fun onHide() = Widgets.updateAll(this) // counts changed

    override fun save(out: Bundle) {
        out.putBoolean("free", freeMode)
        out.putInt("step", step)
        out.putInt("count", count)
        out.putBoolean("finished", finished)
        out.putInt("beads", beads)
    }

    override fun restore(state: Bundle) {
        freeMode = state.getBoolean("free")
        step = state.getInt("step")
        count = state.getInt("count")
        finished = state.getBoolean("finished")
        beads = state.getInt("beads")
        build()
    }

    private fun steps(): List<Step> {
        if (freeMode) return listOf(Step(null, store.tasbihFreeTarget))
        return afterNamazSteps(store).map { (zikr, target) -> Step(zikr, target) }
    }

    private val dark get() = Palette.isDark(this)
    private val bright get() = if (dark) blend(Palette.accent(this), Color.WHITE, 0.22f) else Palette.accent(this)

    private fun build() {
        val s = store.s
        column.removeAllViews()
        column.setOnClickListener { tap() } // tap anywhere on the page

        column.addView(display(s.tasbih, 34f).lp(top = 6, start = 2))
        column.addView(segmented(listOf(null to s.afterNamaz, null to s.freeCount), if (freeMode) 1 else 0) { switchMode(it == 1) }.lp(top = 14))

        val option = if (freeMode) {
            "${s.target}: ${if (store.tasbihFreeTarget == 0) s.noTarget else store.tasbihFreeTarget}"
        } else {
            if (store.tasbihAkbarFirst) s.akbarFirst else s.subhanFirst
        }
        column.addView(label("$option  ›", 13.5f, bright).apply {
            gravity = Gravity.CENTER
            setPadding(0, dp(10), 0, dp(8))
            setOnClickListener { if (freeMode) chooseTarget() else chooseOrder() }
        })

        steps = horizontal().apply { gravity = Gravity.TOP }
        column.addView(steps.lp(top = 2))

        // The ring, with the count in the middle. Tapping here counts too.
        area = FrameLayout(this).apply {
            isClickable = true
            contentDescription = s.countOne
            setOnClickListener { tap() }
        }
        ring = BeadRing(this)
        area.addView(ring, FrameLayout.LayoutParams(MATCH, MATCH))
        val center = vertical().apply { gravity = Gravity.CENTER_HORIZONTAL }
        number = display("0", 88f, if (dark) blend(Palette.text(this), Palette.goldShape(this), 0.35f) else Palette.text(this)).apply {
            gravity = Gravity.CENTER
            if (dark) setShadowLayer(dpf(16f), 0f, 0f, withAlpha(Palette.accent(context), 0.45f))
        }
        sub = label("", 15f, Palette.secondary(this), bold = true).apply { gravity = Gravity.CENTER }
        center.addView(number.lp(width = WRAP))
        center.addView(sub.lp(width = WRAP, top = 4))
        area.addView(center, FrameLayout.LayoutParams(WRAP, WRAP, Gravity.CENTER))
        // The number's glow spreads past its edges; clipped, it showed as a faint box. (Set after adding the views.)
        center.clipChildren = false
        area.clipChildren = false
        column.addView(area.lp(top = 4, width = dp(296), height = dp(296)).apply {
            (layoutParams as LinearLayout.LayoutParams).gravity = Gravity.CENTER_HORIZONTAL
        })

        arabic = label("", 34f, if (dark) blend(Palette.text(this), Palette.accent(this), 0.12f) else Palette.text(this)).apply {
            gravity = Gravity.CENTER
            textDirection = View.TEXT_DIRECTION_RTL
        }
        column.addView(arabic.lp(top = 2))
        transliteration = label("", 17f, bold = true).apply { gravity = Gravity.CENTER }
        column.addView(transliteration)
        meaning = label("", 13.5f, Palette.secondary(this)).apply { gravity = Gravity.CENTER }
        column.addView(meaning.lp(top = 2))

        column.addView(View(this).lp(height = 0, weight = 1f)) // the buttons stay at the bottom

        val controls = horizontal()
        controls.addView(circleButton(R.drawable.ic_ui_undo, s.undoOne, 52) { undo() })
        status = label("", 12.5f, Palette.secondary(this), bold = true).apply { gravity = Gravity.CENTER }
        controls.addView(status.lp(width = 0, weight = 1f, start = 8, end = 8))
        resetButton = circleButton(R.drawable.ic_ui_reset, s.reset, 52) { reset() }
        controls.addView(resetButton)
        column.addView(controls.lp(top = 16, bottom = 4))
        refresh(animate = false)
    }

    private fun refresh(animate: Boolean) {
        val s = store.s
        val all = steps()
        val current = all[step.coerceIn(0, all.lastIndex)]
        val target = current.target

        if (finished) {
            number.text = s.mashaAllah
            number.setTextSize(TypedValue.COMPLEX_UNIT_SP, 38f)
            sub.text = all.joinToString(" · ") { "${it.target}" }
        } else {
            number.text = "$count"
            number.setTextSize(TypedValue.COMPLEX_UNIT_SP, if (count >= 1000) 62f else 88f)
            sub.text = if (target > 0) "/ $target" else s.counted
        }

        val cycling = freeMode // free count goes round the 33 beads again and again
        ring.lit = when {
            finished -> BEADS
            cycling -> if (count == 0) 0 else (count - 1) % BEADS + 1
            else -> min(count, BEADS)
        }
        ring.done = finished
        ring.glow = when {
            finished -> 1f
            target > 0 -> count / target.toFloat()
            else -> ring.lit / BEADS.toFloat()
        }
        ring.setPosition(beads, animate)

        steps.removeAllViews()
        if (all.size > 1) {
            all.forEachIndexed { i, st ->
                val done = finished || i < step
                val on = !finished && i == step
                steps.addView(vertical().apply {
                    gravity = Gravity.CENTER_HORIZONTAL
                    addView(thinBar(if (done) 1f else if (on) count / st.target.toFloat() else 0f, 3))
                    addView(caps(if (on) "${st.zikr?.transliteration ?: ""} · ${st.target}" else "${st.target}", if (done || on) bright else Palette.secondary(context), 10.5f).apply {
                        maxLines = 1
                        letterSpacing = 0.06f
                    }.lp(width = WRAP, top = 7))
                }.lp(width = 0, weight = 1f, start = if (i > 0) 4 else 0, end = if (i < all.lastIndex) 4 else 0))
            }
        } else {
            steps.addView(label(if (target > 0) s.ofGoal(count, target) else s.round(count / BEADS + 1), 12.5f, Palette.secondary(this), bold = true).apply {
                gravity = Gravity.CENTER
            })
        }

        val zikr = current.zikr
        arabic.text = zikr?.arabic ?: FREE_ARABIC
        transliteration.text = zikr?.transliteration ?: FREE_TRANSLITERATION
        meaning.text = zikr?.meaning(store.translationLanguage) ?: s.freeVerseMeaning

        status.text = if (finished) s.tasbihComplete else s.tapAnywhere
        status.setTextColor(if (finished) bright else Palette.secondary(this))
        resetButton.background = RippleDrawable(
            ColorStateList.valueOf(Color.argb(50, 255, 255, 255)),
            if (finished) buttonFill(99) else ghostFill(99), // round
            null,
        )
        (resetButton.getChildAt(0) as ImageView).imageTintList =
            ColorStateList.valueOf(if (finished) Palette.onButton(this) else Palette.text(this))
    }

    private fun tap() {
        if (finished) {
            reset()
            return
        }
        val all = steps()
        val target = all[step].target
        count++
        beads++
        store.recordDone()
        var stepDone = false
        if (target > 0 && count >= target) {
            host.vibrate(350)
            stepDone = true
            if (step < all.lastIndex) {
                step++
                count = 0
            } else {
                finished = true
            }
        } else {
            host.vibrate(25)
        }
        refresh(animate = true)
        if (stepDone) {
            area.pop(1.04f)
            Sparkles.burst(host, area, gold = finished)
            if (!freeMode) listOf(arabic, transliteration, meaning).forEach { it.enter(distanceDp = 8, duration = 360) }
        } else {
            number.pop(1.05f)
        }
    }

    private fun undo() {
        if (count > 0) {
            count--
            beads--
            store.undoDone()
        } else if (step > 0) {
            step--
            count = steps()[step].target - 1
            beads--
            store.undoDone()
        }
        finished = false
        refresh(animate = true)
    }

    private fun reset() {
        step = 0
        count = 0
        finished = false
        beads = 0
        refresh(animate = false)
    }

    private fun switchMode(free: Boolean) {
        freeMode = free
        step = 0; count = 0; finished = false; beads = 0
        build()
    }

    private fun chooseOrder() {
        val s = store.s
        AlertDialog.Builder(host)
            .setTitle(s.order)
            .setSingleChoiceItems(arrayOf(s.subhanFirst, s.akbarFirst), if (store.tasbihAkbarFirst) 1 else 0) { d, which ->
                store.tasbihAkbarFirst = which == 1
                d.dismiss()
                switchMode(false)
            }
            .setNegativeButton(s.cancel, null)
            .show()
    }

    private fun chooseTarget() {
        val s = store.s
        val targets = listOf(33, 99, 100, 500, 1000, 0)
        AlertDialog.Builder(host)
            .setTitle(s.target)
            .setSingleChoiceItems(
                targets.map { if (it == 0) s.noTarget else "$it" }.toTypedArray(),
                targets.indexOf(store.tasbihFreeTarget).coerceAtLeast(0),
            ) { d, which ->
                store.tasbihFreeTarget = targets[which]
                d.dismiss()
                switchMode(true)
            }
            .setNegativeButton(s.cancel, null)
            .show()
    }
}
