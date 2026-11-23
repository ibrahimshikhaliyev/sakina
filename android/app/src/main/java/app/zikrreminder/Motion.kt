package app.zikrreminder

import android.animation.Animator
import android.animation.AnimatorListenerAdapter
import android.animation.ObjectAnimator
import android.animation.ValueAnimator
import android.app.Activity
import android.content.Context
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.Path
import android.graphics.PathMeasure
import android.graphics.RectF
import android.view.View
import android.view.ViewGroup
import android.view.animation.AccelerateDecelerateInterpolator
import android.view.animation.DecelerateInterpolator
import android.view.animation.LinearInterpolator
import android.view.animation.OvershootInterpolator
import android.widget.FrameLayout
import kotlin.math.PI
import kotlin.math.abs
import kotlin.math.ceil
import kotlin.math.cos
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

/** Fills the ring from [from] to [to] and counts the number up with it. */
fun ProgressRing.animateTo(to: Float, from: Float = 0f, count: Int? = null, fromCount: Int = 0, duration: Long = 900) {
    if (!animationsOn) {
        progress = to
        if (count != null) centerText = "$count"
        return
    }
    ValueAnimator.ofFloat(0f, 1f).apply {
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
            if (!animationsOn) return
            val root = activity.window.decorView as? ViewGroup ?: return
            val loc = IntArray(2).also { view.getLocationInWindow(it) }
            val sparkles = Sparkles(activity, loc[0] + view.width / 2f, loc[1] + view.height / 2f, gold)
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

/** Soft circles that slowly grow (breathe in, 4 s) and shrink (breathe out, 4 s). */
class BreathingView(context: Context) : View(context) {
    /** Called with true when breathing in starts, false when breathing out starts. */
    var onPhase: ((Boolean) -> Unit)? = null
    private val ring = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE; strokeWidth = context.dp(2).toFloat(); color = Palette.accent(context); alpha = 90
    }
    private val outer = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Palette.greenSoft(context) }
    private val inner = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Palette.accent(context); alpha = 50 }
    private var t = if (animationsOn) 0f else 1f
    private var animator: ValueAnimator? = null

    override fun onDraw(canvas: Canvas) {
        val cx = width / 2f
        val cy = height / 2f
        val max = min(width, height) / 2f - ring.strokeWidth
        val r = max * (0.62f + 0.38f * t)
        canvas.drawCircle(cx, cy, r, outer)
        canvas.drawCircle(cx, cy, r * 0.72f, inner)
        canvas.drawCircle(cx, cy, max, ring)
    }

    override fun onAttachedToWindow() {
        super.onAttachedToWindow()
        if (!animationsOn) return
        animator = ValueAnimator.ofFloat(0f, 1f).apply {
            duration = 4_000
            repeatCount = ValueAnimator.INFINITE
            repeatMode = ValueAnimator.REVERSE
            interpolator = AccelerateDecelerateInterpolator()
            addUpdateListener { t = it.animatedValue as Float; invalidate() }
            addListener(object : AnimatorListenerAdapter() {
                private var inhale = true
                override fun onAnimationStart(animation: Animator) = onPhase?.invoke(true) ?: Unit
                override fun onAnimationRepeat(animation: Animator) {
                    inhale = !inhale
                    onPhase?.invoke(inhale)
                }
            })
            start()
        }
    }

    override fun onDetachedFromWindow() {
        animator?.cancel()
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
        // Moon age in days ≈ Hijri day − 0.5 (the month starts when the crescent is first seen).
        val phase = 2 * PI * ((hijriDay - 0.5) / 29.53).coerceIn(0.0, 1.0)
        val k = cos(phase).toFloat() // 1 = new, 0 = half, −1 = full
        val waxing = phase < PI
        canvas.save()
        if (!waxing) canvas.scale(-1f, 1f, cx, cy) // waning: lit on the left
        val path = Path().apply {
            moveTo(cx, cy - r)
            arcTo(RectF(cx - r, cy - r, cx + r, cy + r), -90f, 180f) // the lit limb, on the right
            val w = r * abs(k)
            // Back up the terminator: bulging right (crescent) or left (gibbous).
            arcTo(RectF(cx - w, cy - r, cx + w, cy + r), 90f, if (k > 0) -180f else 180f)
            close()
        }
        canvas.drawPath(path, lit)
        canvas.restore()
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
