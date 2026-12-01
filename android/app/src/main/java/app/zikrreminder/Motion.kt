package app.zikrreminder

import android.animation.Animator
import android.animation.AnimatorListenerAdapter
import android.animation.ObjectAnimator
import android.animation.TimeAnimator
import android.animation.ValueAnimator
import android.app.Activity
import android.content.Context
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Path
import android.graphics.PathMeasure
import android.graphics.RadialGradient
import android.graphics.RectF
import android.graphics.Shader
import android.view.View
import android.view.ViewGroup
import android.view.animation.DecelerateInterpolator
import android.view.animation.LinearInterpolator
import android.view.animation.OvershootInterpolator
import android.widget.FrameLayout
import kotlin.math.PI
import kotlin.math.abs
import kotlin.math.ceil
import kotlin.math.cos
import kotlin.math.exp
import kotlin.math.min
import kotlin.math.sin
import kotlin.random.Random

/*
 * Calm motion: things rise softly into place, rings fill, leaves grow, a star turns slowly.
 * Nothing flashes or bounces hard. When "Remove animations" is on (Android accessibility), it all stays still.
 * Only geometric and plant shapes, no images of living beings.
 */

/** False when the phone's "Remove animations" setting is on. */
val animationsOn: Boolean get() = ValueAnimator.areAnimatorsEnabled()

/** Fades in while rising a little, after [delay] ms. */
fun View.enter(delay: Long = 0, distanceDp: Int = 14, duration: Long = 420) {
    if (!animationsOn) return
    alpha = 0f
    translationY = context.dp(distanceDp).toFloat()
    animate().alpha(1f).translationY(0f).setStartDelay(delay).setDuration(duration)
        .setInterpolator(DecelerateInterpolator(1.6f)).start()
}

/** A quick, small swell, e.g. a number that just went up. */
fun View.pop(scale: Float = 1.12f) {
    if (!animationsOn) return
    animate().cancel()
    scaleX = 1f; scaleY = 1f
    animate().scaleX(scale).scaleY(scale).setDuration(90).withEndAction {
        animate().scaleX(1f).scaleY(1f).setDuration(220).setInterpolator(OvershootInterpolator(2f)).start()
    }.start()
}

/** Fills the ring from [from] to [to] and counts the number up with it. The animator, to end it early (null when still). */
fun ProgressRing.animateTo(to: Float, from: Float = 0f, count: Int? = null, fromCount: Int = 0, duration: Long = 900): ValueAnimator? {
    if (!animationsOn) {
        progress = to
        if (count != null) centerText = "$count"
        return null
    }
    return ValueAnimator.ofFloat(0f, 1f).apply {
        this.duration = duration
        interpolator = DecelerateInterpolator(1.8f)
        addUpdateListener {
            val t = it.animatedValue as Float
            progress = from + (to - from) * t
            if (count != null) centerText = "${(fromCount + (count - fromCount) * t).toInt()}"
        }
        start()
    }
}

/** Small soft dots (and a few four-pointed sparkles) drifting out from a point and fading. */
class Sparkles(context: Context, private val cx: Float, private val cy: Float, private val gold: Boolean) : View(context) {
    private class Bit(val angle: Double, val speed: Float, val size: Float, val star: Boolean, val color: Int)

    private val bits = List(18) {
        val goldColor = Palette.goldShape(context)
        Bit(
            angle = Random.nextDouble(0.0, 2 * PI),
            speed = context.dp(Random.nextInt(40, 110)).toFloat(),
            size = context.dp(Random.nextInt(2, 5)).toFloat(),
            star = it % 4 == 0,
            color = if (gold || it % 3 == 0) goldColor else Palette.accent(context),
        )
    }
    private val paint = Paint(Paint.ANTI_ALIAS_FLAG)
    private var t = 0f

    override fun onDraw(canvas: Canvas) {
        val eased = 1 - (1 - t) * (1 - t)
        for (b in bits) {
            val d = b.speed * eased
            val x = cx + (cos(b.angle) * d).toFloat()
            val y = cy + (sin(b.angle) * d).toFloat() - context.dp(10) * t // drift up a little
            paint.color = b.color
            paint.alpha = (255 * (1 - t)).toInt().coerceIn(0, 255)
            if (b.star) drawSparkle(canvas, x, y, b.size * 2.2f) else canvas.drawCircle(x, y, b.size * (1 - t * 0.4f), paint)
        }
    }

    private fun drawSparkle(canvas: Canvas, x: Float, y: Float, r: Float) {
        val path = Path().apply {
            moveTo(x, y - r); quadTo(x, y, x + r, y); quadTo(x, y, x, y + r); quadTo(x, y, x - r, y); quadTo(x, y, x, y - r); close()
        }
        canvas.drawPath(path, paint)
    }

    companion object {
        /** Bursts over the whole screen at [view]'s centre; removes itself afterwards. */
        fun burst(activity: Activity, view: View, gold: Boolean = false) {
            burst(activity.window.decorView as? ViewGroup ?: return, view, gold)
        }

        /** The same inside [root], which fills its window (e.g. the pause drawn over other apps). */
        fun burst(root: ViewGroup, view: View, gold: Boolean = false) {
            if (!animationsOn) return
            val loc = IntArray(2).also { view.getLocationInWindow(it) }
            val sparkles = Sparkles(root.context, loc[0] + view.width / 2f, loc[1] + view.height / 2f, gold)
            root.addView(sparkles, FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT))
            ValueAnimator.ofFloat(0f, 1f).apply {
                duration = 1100
                interpolator = LinearInterpolator()
                addUpdateListener { sparkles.t = it.animatedValue as Float; sparkles.invalidate() }
                addListener(object : AnimatorListenerAdapter() {
                    override fun onAnimationEnd(animation: Animator) { root.removeView(sparkles) }
                })
                start()
            }
        }
    }
}

/**
 * An eight-pointed star (two overlapping squares) with a circle inside, a traditional geometric motif.
 * Drawn faintly behind Arabic text and turning very slowly.
 */
class StarView(context: Context) : View(context) {
    private val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE
        strokeWidth = context.dp(1).toFloat() * 1.5f
        color = Palette.accent(context)
        alpha = 34
    }
    private val fill = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Palette.greenSoft(context); alpha = 90 }
    private var spinner: ObjectAnimator? = null

    override fun onDraw(canvas: Canvas) {
        val cx = width / 2f
        val cy = height / 2f
        val r = min(width, height) / 2f - paint.strokeWidth
        val half = r / 1.4142f * 1.0f
        canvas.drawCircle(cx, cy, r * 0.62f, fill)
        for (angle in listOf(0f, 45f)) {
            canvas.save()
            canvas.rotate(angle, cx, cy)
            canvas.drawRect(cx - half, cy - half, cx + half, cy + half, paint)
            canvas.restore()
        }
        canvas.drawCircle(cx, cy, r * 0.62f, paint)
    }

    override fun onAttachedToWindow() {
        super.onAttachedToWindow()
        if (!animationsOn) return
        spinner = ObjectAnimator.ofFloat(this, "rotation", 0f, 360f).apply {
            duration = 90_000
            repeatCount = ValueAnimator.INFINITE
            interpolator = LinearInterpolator()
            start()
        }
    }

    override fun onDetachedFromWindow() {
        spinner?.cancel()
        super.onDetachedFromWindow()
    }
}

/**
 * "Zikr time" (the pause before an app): a soft glow, the slowly turning star, and a ring with one bead for each
 * time to say the zikr. [tap] lights the next bead with a ripple; the last one turns everything gold and draws a
 * check. With "Remove animations" on, it all stays still and simply changes.
 */
class ZikrCircle(context: Context, private val target: Int) : View(context) {
    var count = 0
        private set
    val done: Boolean get() = count >= target

    private val dark = Palette.isDark(context)
    private val accent = Palette.accent(context)
    private val gold = Palette.goldShape(context)

    private val glow = Paint(Paint.ANTI_ALIAS_FLAG)
    private var glowAccent: RadialGradient? = null
    private var glowGold: RadialGradient? = null
    private val disc = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = if (dark) Color.argb(18, 255, 255, 255) else withAlpha(accent, 0.07f)
    }
    private val line = Paint(Paint.ANTI_ALIAS_FLAG).apply { style = Paint.Style.STROKE; strokeWidth = context.dpf(1.2f) }
    private val track = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE
        strokeWidth = context.dpf(3f)
        color = if (dark) Color.argb(30, 255, 255, 255) else withAlpha(accent, 0.16f)
    }
    private val arc = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE; strokeWidth = context.dpf(3.5f); strokeCap = Paint.Cap.ROUND
    }
    private val bead = Paint(Paint.ANTI_ALIAS_FLAG)
    private val ripple = Paint(Paint.ANTI_ALIAS_FLAG).apply { style = Paint.Style.STROKE }
    private val number = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        textAlign = Paint.Align.CENTER
        typeface = context.serif
        color = if (dark) blend(Palette.text(context), gold, 0.35f) else Palette.text(context)
    }
    private val small = Paint(Paint.ANTI_ALIAS_FLAG).apply { textAlign = Paint.Align.CENTER; color = Palette.secondary(context) }
    private val check = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE; strokeCap = Paint.Cap.ROUND; strokeJoin = Paint.Join.ROUND; color = gold
    }
    private val checkPath = Path()
    private val checkPart = Path()
    private val measure = PathMeasure()
    private val oval = RectF()

    private val still = !animationsOn
    private var clock: TimeAnimator? = null
    /** Time (ms) since the circle appeared; drives everything that moves. */
    private var time = 0L
    /** The ring's fill as drawn: follows count / target smoothly. */
    private var shown = 0f
    private var tapAt = Long.MIN_VALUE / 2
    private var doneAt = Long.MIN_VALUE / 2
    private val ripples = ArrayDeque<Long>()

    /** One more time said. True when that was the last one. */
    fun tap(): Boolean {
        if (done) return false
        count++
        tapAt = time
        ripples.addLast(time)
        while (ripples.size > 4) ripples.removeFirst()
        if (done) doneAt = time
        if (still) shown = count.toFloat() / target
        invalidate()
        return done
    }

    /** 0 → 1 over [duration] ms from [start] (always 1 when animations are off). */
    private fun phase(start: Long, duration: Long, delay: Long = 0): Float =
        if (still) 1f else ((time - start - delay).toFloat() / duration).coerceIn(0f, 1f)

    private fun easeOut(x: Float) = 1 - (1 - x) * (1 - x) * (1 - x)

    override fun onSizeChanged(w: Int, h: Int, oldw: Int, oldh: Int) {
        val r = min(w, h) / 2f
        fun gradient(c: Int) = RadialGradient(
            w / 2f, h / 2f, r,
            intArrayOf(withAlpha(c, if (dark) 0.34f else 0.22f), withAlpha(c, if (dark) 0.12f else 0.08f), Color.TRANSPARENT),
            floatArrayOf(0f, 0.6f, 1f), Shader.TileMode.CLAMP,
        )
        glowAccent = gradient(accent)
        glowGold = gradient(gold)
        val ring = r - context.dpf(14f)
        checkPath.reset()
        checkPath.moveTo(w / 2f - ring * 0.22f, h / 2f + ring * 0.01f)
        checkPath.lineTo(w / 2f - ring * 0.06f, h / 2f + ring * 0.17f)
        checkPath.lineTo(w / 2f + ring * 0.24f, h / 2f - ring * 0.15f)
        measure.setPath(checkPath, false)
    }

    override fun onDraw(canvas: Canvas) {
        val cx = width / 2f
        val cy = height / 2f
        val ring = min(width, height) / 2f - context.dpf(14f)
        val inner = ring * 0.64f
        val gilt = if (done) phase(doneAt, 700) else 0f // 0 → 1 as it all turns gold
        val wave = if (still) 0.5f else (0.5f - 0.5f * cos(2 * PI * time / 5_000.0)).toFloat()

        // The glow: swells and settles slowly; flares once when done.
        val flare = if (done && !still) sin(PI * phase(doneAt, 900)).toFloat() else 0f
        canvas.save()
        val s = 0.9f + 0.08f * wave + 0.1f * flare
        canvas.scale(s, s, cx, cy)
        glow.shader = glowAccent; glow.alpha = (255 * (1 - gilt)).toInt()
        canvas.drawCircle(cx, cy, min(width, height) / 2f, glow)
        glow.shader = glowGold; glow.alpha = (255 * gilt).toInt()
        canvas.drawCircle(cx, cy, min(width, height) / 2f, glow)
        canvas.restore()

        // The disc and the star turning behind the number.
        val color = blend(accent, gold, gilt)
        canvas.drawCircle(cx, cy, inner, disc)
        line.color = withAlpha(color, 0.35f)
        canvas.drawCircle(cx, cy, inner, line)
        line.color = withAlpha(color, 0.18f)
        canvas.save()
        canvas.rotate((time % 90_000) / 90_000f * 360f, cx, cy)
        val half = inner * 0.78f / 1.4142f
        for (angle in listOf(0f, 45f)) {
            canvas.save()
            canvas.rotate(angle, cx, cy)
            canvas.drawRect(cx - half, cy - half, cx + half, cy + half, line)
            canvas.restore()
        }
        canvas.restore()

        // Ripples from each tap, from the disc out to the ring.
        for (at in ripples) {
            val p = phase(at, 650)
            if (p >= 1f) continue
            val e = easeOut(p)
            ripple.color = color
            ripple.alpha = (150 * (1 - p)).toInt()
            ripple.strokeWidth = context.dpf(2.5f) * (1 - p) + context.dpf(0.5f)
            canvas.drawCircle(cx, cy, inner + (ring + context.dpf(8f) - inner) * e, ripple)
        }

        // The ring and its fill.
        canvas.drawCircle(cx, cy, ring, track)
        if (shown > 0f) {
            arc.color = color
            if (dark) arc.setShadowLayer(context.dpf(6f), 0f, 0f, withAlpha(color, 0.7f)) else arc.clearShadowLayer()
            oval.set(cx - ring, cy - ring, cx + ring, cy + ring)
            canvas.drawArc(oval, -90f, 360f * shown.coerceAtMost(1f), false, arc)
        }

        // Beads: bead i sits where the fill reaches after i + 1 times. The next one to light breathes softly.
        val size = if (target <= 10) context.dpf(5f) else if (target <= 20) context.dpf(3.6f) else context.dpf(2.6f)
        for (i in 0 until target) {
            val angle = -PI / 2 + 2 * PI * (i + 1) / target
            val x = cx + (ring * cos(angle)).toFloat()
            val y = cy + (ring * sin(angle)).toFloat()
            val lit = shown * target >= i + 1 - 0.02f
            if (lit) {
                val pop = if (i == count - 1 && !still) 1f + 0.55f * sin(PI * phase(tapAt, 380)).toFloat() else 1f
                bead.style = Paint.Style.FILL
                bead.color = blend(gold, Color.WHITE, if (dark) 0.15f else 0f)
                if (dark) bead.setShadowLayer(context.dpf(5f), 0f, 0f, withAlpha(gold, 0.8f)) else bead.clearShadowLayer()
                canvas.drawCircle(x, y, size * pop, bead)
            } else {
                val next = i == count && !still
                val breathe = if (next) (0.5f - 0.5f * cos(2 * PI * time / 1_600.0)).toFloat() else 0f
                bead.clearShadowLayer()
                bead.style = Paint.Style.FILL
                bead.color = if (dark) Palette.page(context) else Color.WHITE
                canvas.drawCircle(x, y, size * (1 + 0.3f * breathe), bead)
                bead.style = Paint.Style.STROKE
                bead.strokeWidth = context.dpf(1.4f)
                bead.color = withAlpha(accent, if (next) 0.55f + 0.45f * breathe else 0.45f)
                canvas.drawCircle(x, y, size * (1 + 0.3f * breathe), bead)
            }
        }

        // The count, which gives way to a check.
        val fade = if (done) 1 - phase(doneAt, 260) else 1f
        if (fade > 0f) {
            val pop = if (still) 1f else 1f + 0.14f * sin(PI * phase(tapAt, 300)).toFloat()
            number.textSize = ring * 0.5f * pop
            number.alpha = (255 * fade).toInt()
            canvas.drawText("$count", cx, cy + number.textSize * 0.3f, number)
            small.textSize = ring * 0.15f
            small.alpha = (255 * fade).toInt()
            canvas.drawText("/ $target", cx, cy + ring * 0.42f, small)
        }
        val drawn = if (done) phase(doneAt, 420, delay = 180) else 0f
        if (drawn > 0f) {
            check.strokeWidth = ring * 0.075f
            if (dark) check.setShadowLayer(context.dpf(6f), 0f, 0f, withAlpha(gold, 0.7f))
            checkPart.reset()
            measure.getSegment(0f, measure.length * easeOut(drawn), checkPart, true)
            canvas.drawPath(checkPart, check)
        }
    }

    override fun onAttachedToWindow() {
        super.onAttachedToWindow()
        if (still) return
        clock = TimeAnimator().apply {
            setTimeListener { _, total, delta ->
                time = total
                val goal = count.toFloat() / target
                shown += (goal - shown) * (1 - exp(-delta / 110.0)).toFloat()
                if (abs(goal - shown) < 0.001f) shown = goal
                invalidate()
            }
            start()
        }
    }

    override fun onDetachedFromWindow() {
        clock?.cancel()
        clock = null
        super.onDetachedFromWindow()
    }
}

/** The moon as it looks on a day of the Hijri month (a new crescent on the 1st, full around the 14th). */
class MoonView(context: Context, private val hijriDay: Int) : View(context) {
    private val dark = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Palette.divider(context) }
    private val lit = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Palette.goldShape(context) }

    override fun onDraw(canvas: Canvas) {
        val cx = width / 2f
        val cy = height / 2f
        val r = min(width, height) / 2f
        canvas.drawCircle(cx, cy, r, dark)
        canvas.drawPath(moonLitPath(cx, cy, r, hijriDay), lit)
    }
}

/** The lit part of the moon on a day of the Hijri month, in the circle at ([cx], [cy]) of radius [r]. */
fun moonLitPath(cx: Float, cy: Float, r: Float, hijriDay: Int): Path {
    // Moon age in days ≈ Hijri day − 0.5 (the month starts when the crescent is first seen).
    val phase = 2 * PI * ((hijriDay - 0.5) / 29.53).coerceIn(0.0, 1.0)
    val k = cos(phase).toFloat() // 1 = new, 0 = half, −1 = full
    return Path().apply {
        moveTo(cx, cy - r)
        arcTo(RectF(cx - r, cy - r, cx + r, cy + r), -90f, 180f) // the lit limb, on the right
        val w = r * abs(k)
        // Back up the terminator: bulging right (crescent) or left (gibbous).
        arcTo(RectF(cx - w, cy - r, cx + w, cy + r), 90f, if (k > 0) -180f else 180f)
        close()
        if (phase >= PI) transform(android.graphics.Matrix().apply { setScale(-1f, 1f, cx, cy) }) // waning: lit on the left
    }
}

/**
 * This month as a little garden: one cell per day, Monday first. A leaf grows for each day with zikr
 * (bigger the closer to the goal) and turns gold when the goal was reached. Missed days stay empty —
 * nothing wilts or is lost, and every month starts a fresh garden.
 */
class MonthGarden(context: Context) : View(context) {
    var counts: List<Int> = emptyList() // index 0 = the 1st, up to today
    var daysInMonth = 30
    var firstWeekday = 0 // Monday = 0
    var goal = 100
    var weekdayLabels: List<String> = emptyList()

    private val leafPaint = Paint(Paint.ANTI_ALIAS_FLAG)
    private val stem = Paint(Paint.ANTI_ALIAS_FLAG).apply { style = Paint.Style.STROKE; strokeCap = Paint.Cap.ROUND }
    private val empty = Paint(Paint.ANTI_ALIAS_FLAG).apply { style = Paint.Style.STROKE }
    private val future = Paint(Paint.ANTI_ALIAS_FLAG)
    private val todayRing = Paint(Paint.ANTI_ALIAS_FLAG).apply { style = Paint.Style.STROKE }
    private val label = Paint(Paint.ANTI_ALIAS_FLAG).apply { textAlign = Paint.Align.CENTER }
    private var grow = 1f

    private val header get() = context.dp(18).toFloat()
    private val rows get() = ceil((firstWeekday + daysInMonth) / 7f).toInt()
    private fun cellHeight(width: Int) = min(width / 7f, context.dp(38).toFloat())

    override fun onMeasure(widthMeasureSpec: Int, heightMeasureSpec: Int) {
        val w = MeasureSpec.getSize(widthMeasureSpec)
        setMeasuredDimension(w, (header + rows * cellHeight(w)).toInt() + context.dp(2))
    }

    /** Grows the leaves one after another. */
    fun growIn() {
        if (!animationsOn) return
        grow = 0f
        ValueAnimator.ofFloat(0f, 1f).apply {
            startDelay = 250
            duration = 1300
            interpolator = LinearInterpolator()
            addUpdateListener { grow = it.animatedValue as Float; invalidate() }
            start()
        }
    }

    override fun onDraw(canvas: Canvas) {
        // Ordinary leaves in the leaf colour (teal in Night, whose accent is gold); goal days are gold.
        val accent = Palette.leaf(context)
        val gold = Palette.goldShape(context)
        val dark = Palette.isDark(context)
        val divider = if (dark) android.graphics.Color.argb(60, 255, 255, 255) else Palette.divider(context)
        label.color = Palette.secondary(context)
        label.textSize = context.dp(11).toFloat()
        empty.color = divider; empty.strokeWidth = context.dp(1).toFloat() * 1.2f
        future.color = if (dark) android.graphics.Color.argb(45, 255, 255, 255) else divider
        todayRing.color = Palette.accent(context); todayRing.strokeWidth = context.dp(1).toFloat() * 1.5f
        if (dark) todayRing.setShadowLayer(context.dp(4).toFloat(), 0f, 0f, Palette.accent(context)) else todayRing.clearShadowLayer()
        stem.strokeWidth = context.dp(1).toFloat() * 1.4f

        val cw = width / 7f
        val ch = cellHeight(width)
        weekdayLabels.forEachIndexed { i, text -> canvas.drawText(text, cw * (i + 0.5f), header - context.dp(5), label) }
        for (day in 1..daysInMonth) {
            val slot = firstWeekday + day - 1
            val cx = cw * (slot % 7 + 0.5f)
            val cy = header + ch * (slot / 7 + 0.5f)
            val count = counts.getOrNull(day - 1)
            val isToday = day == counts.size
            if (isToday) canvas.drawCircle(cx, cy, ch * 0.44f, todayRing)
            when {
                count == null -> canvas.drawCircle(cx, cy, context.dp(2).toFloat(), future)
                count == 0 -> canvas.drawCircle(cx, cy, context.dp(4).toFloat(), empty)
                else -> {
                    // Leaves appear in order, each over ~30% of the animation.
                    val start = (day - 1) / daysInMonth.toFloat() * 0.7f
                    val t = ((grow - start) / 0.3f).coerceIn(0f, 1f)
                    if (t <= 0f) continue
                    val eased = 1 + 2.2f * (t - 1) * (t - 1) * (t - 1) + 1.2f * (t - 1) * (t - 1) // ease out, slight overshoot
                    val size = ch * 0.34f * (0.5f + 0.5f * (count / goal.toFloat()).coerceAtMost(1f)) * eased
                    val color = if (count >= goal) gold else accent
                    drawLeaf(canvas, cx, cy, size, color)
                }
            }
        }
    }

    private fun drawLeaf(canvas: Canvas, cx: Float, cy: Float, s: Float, color: Int) {
        leafPaint.color = color
        stem.color = color
        canvas.save()
        canvas.translate(cx, cy + s * 0.15f)
        canvas.rotate(35f)
        val path = Path().apply {
            moveTo(0f, s); quadTo(s * 0.95f, 0f, 0f, -s); quadTo(-s * 0.95f, 0f, 0f, s); close()
        }
        canvas.drawPath(path, leafPaint)
        canvas.drawLine(0f, s, 0f, s * 1.35f, stem)
        canvas.restore()
    }
}

/** A circle with a checkmark that draws itself. */
class CheckView(context: Context) : View(context) {
    private val circle = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Palette.button(context) }
    private val mark = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE; strokeCap = Paint.Cap.ROUND; strokeJoin = Paint.Join.ROUND
        color = Palette.onButton(context)
    }
    private var t = 0f
    var gold = false

    fun play(onEnd: () -> Unit) {
        if (gold) circle.color = Palette.goldShape(context)
        if (!animationsOn) { t = 1f; invalidate(); onEnd(); return }
        scaleX = 0.6f; scaleY = 0.6f; alpha = 0f
        animate().scaleX(1f).scaleY(1f).alpha(1f).setDuration(260).setInterpolator(OvershootInterpolator(1.6f)).start()
        ValueAnimator.ofFloat(0f, 1f).apply {
            startDelay = 140
            duration = 360
            interpolator = DecelerateInterpolator()
            addUpdateListener { t = it.animatedValue as Float; invalidate() }
            addListener(object : AnimatorListenerAdapter() {
                override fun onAnimationEnd(animation: Animator) = onEnd()
            })
            start()
        }
    }

    override fun onDraw(canvas: Canvas) {
        val r = min(width, height) / 2f
        val cx = width / 2f
        val cy = height / 2f
        canvas.drawCircle(cx, cy, r, circle)
        mark.strokeWidth = r * 0.16f
        val path = Path().apply {
            moveTo(cx - r * 0.42f, cy + r * 0.02f)
            lineTo(cx - r * 0.1f, cy + r * 0.32f)
            lineTo(cx + r * 0.45f, cy - r * 0.3f)
        }
        val measure = PathMeasure(path, false)
        val part = Path()
        measure.getSegment(0f, measure.length * t, part, true)
        canvas.drawPath(part, mark)
    }
}
