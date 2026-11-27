package app.zikrreminder

import android.content.Context
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.DashPathEffect
import android.graphics.LinearGradient
import android.graphics.Matrix
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RectF
import android.graphics.Shader
import android.graphics.SweepGradient
import android.view.View
import kotlin.math.max
import kotlin.math.min

/**
 * A ring that fills up as you get closer to a target, with a serif number in the middle. The arc glows in the
 * dark and turns gold when the target is reached.
 */
class ProgressRing(context: Context) : View(context) {
    var progress = 0f
        set(value) { field = value; invalidate() }
    var centerText = ""
        set(value) { field = value; invalidate() }
    var subText = ""
        set(value) { field = value; invalidate() }
    var thickness = context.dpf(12f)
    /** A soft glow around the arc (on by default in the dark). */
    var glow = Palette.isDark(context)
    /** The sub text in small spaced capitals ("OF 100 TODAY") instead of "/ 33". */
    var capsSub = false
    /** A second number and line that [roll] brings in from below ("79 LEFT TO THE GOAL" on Today's ring). */
    var backText = ""
    var backSub = ""
    /**
     * 0: the number and its line as usual. 1: they've rolled up and away, [backText] and [backSub] have come up
     * from below, and the way still to go round the ring is softly tinted. In between while it rolls.
     */
    var roll = 0f
        set(value) { field = value; invalidate() }

    private val dark = Palette.isDark(context)
    private val track = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE
        strokeCap = Paint.Cap.ROUND
        color = if (dark) Color.argb(22, 255, 255, 255) else Palette.greenSoft(context)
    }
    private val arc = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE
        strokeCap = Paint.Cap.ROUND
    }
    private val rest = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE
        strokeCap = Paint.Cap.ROUND
    }
    private val number = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        textAlign = Paint.Align.CENTER
        typeface = context.serif
        color = if (dark) blend(Palette.text(context), Palette.goldShape(context), 0.35f) else Palette.text(context)
    }
    private val small = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        textAlign = Paint.Align.CENTER
        color = Palette.secondary(context)
    }
    private val oval = RectF()
    private val matrix = Matrix()
    private val inside = Path()

    override fun onDraw(canvas: Canvas) {
        val pad = if (glow) context.dpf(7f) else 0f
        track.strokeWidth = thickness
        arc.strokeWidth = thickness
        val cx = width / 2f
        val cy = height / 2f
        val r = (min(width, height) - thickness) / 2f - pad
        canvas.drawCircle(cx, cy, r, track)
        oval.set(cx - r, cy - r, cx + r, cy + r)

        val complete = progress >= 1f
        val color = if (complete) Palette.goldShape(context) else Palette.accent(context)
        val sweep = 360f * progress.coerceIn(0f, 1f)
        // The way still to go, tinted while rolled: under the arc, so the arc's round end stays on top.
        if (roll > 0f && sweep < 360f) {
            rest.strokeWidth = thickness
            rest.color = withAlpha(Palette.goldShape(context), 0.3f * roll)
            canvas.drawArc(oval, -90f + sweep, 360f - sweep, false, rest)
        }
        if (sweep > 0f) {
            if (complete) {
                arc.shader = null
                arc.color = blend(color, Color.WHITE, if (dark) 0.12f else 0f)
            } else {
                // Deeper at the start, brighter towards the tip.
                val f = (sweep / 360f).coerceAtLeast(0.01f)
                arc.shader = SweepGradient(cx, cy, intArrayOf(blend(color, Color.BLACK, 0.22f), blend(color, Color.WHITE, if (dark) 0.3f else 0.1f), blend(color, Color.WHITE, if (dark) 0.3f else 0.1f)), floatArrayOf(0f, f, 1f)).apply {
                    matrix.setRotate(-90f, cx, cy)
                    setLocalMatrix(matrix)
                }
            }
            if (glow) arc.setShadowLayer(context.dpf(8f), 0f, 0f, withAlpha(color, 0.6f)) else arc.clearShadowLayer()
            canvas.drawArc(oval, -90f, sweep, false, arc)
        }

        if (roll <= 0f) {
            drawFace(canvas, centerText, subText, cx, cy, r, 0f, 1f)
        } else {
            // Rolling: the two faces move up together inside the ring, each fading as it leaves.
            canvas.save()
            inside.reset()
            inside.addCircle(cx, cy, r - thickness / 2, Path.Direction.CW)
            canvas.clipPath(inside)
            val shift = r * 0.62f
            drawFace(canvas, centerText, subText, cx, cy, r, -shift * roll, (1f - roll * 1.4f).coerceIn(0f, 1f))
            drawFace(canvas, backText, backSub, cx, cy, r, shift * (1f - roll), ((roll - 0.2f) / 0.8f).coerceIn(0f, 1f))
            canvas.restore()
        }
    }

    /** The number and the line under it, moved down by [dy] and drawn at [alpha]. */
    private fun drawFace(canvas: Canvas, text: String, sub: String, cx: Float, cy: Float, r: Float, dy: Float, alpha: Float) {
        if (alpha <= 0f) return
        val a = (255 * alpha).toInt()
        number.textSize = r * if (text.length > 3) 0.52f else 0.66f
        number.alpha = a
        canvas.drawText(text, cx, cy + dy + number.textSize * 0.3f - if (capsSub) r * 0.08f else 0f, number)
        if (sub.isNotEmpty()) {
            small.alpha = a
            if (capsSub) {
                small.textSize = r * 0.12f
                small.letterSpacing = 0.14f
                small.isFakeBoldText = true
                canvas.drawText(context.upper(sub), cx, cy + dy + r * 0.42f, small)
            } else {
                small.textSize = r * 0.2f
                canvas.drawText(sub, cx, cy + dy + r * 0.56f, small)
            }
        }
    }
}

/**
 * Daily counts as bars, with a dashed line at the daily goal. Days at the goal are gold, the others a soft
 * colour; today shows its number on top. The last bar is today.
 */
class BarChart(context: Context) : View(context) {
    var values: List<Int> = emptyList()
        set(value) { field = value; invalidate() }
    var goal = 0
        set(value) { field = value; invalidate() }
    var labels: List<String> = emptyList()
        set(value) { field = value; invalidate() }
    /** "goal 100", drawn by the goal line. */
    var goalLabel = ""

    private val dark = Palette.isDark(context)
    private val gold = Palette.goldShape(context)
    private val bar = Paint(Paint.ANTI_ALIAS_FLAG)
    private val soft = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Palette.leaf(context); alpha = if (dark) 160 else 130 }
    private val goalLine = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = withAlpha(gold, 0.45f)
        style = Paint.Style.STROKE
        strokeWidth = context.dpf(1f)
        pathEffect = DashPathEffect(floatArrayOf(10f, 8f), 0f)
    }
    private val label = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Palette.secondary(context)
        textAlign = Paint.Align.CENTER
        textSize = context.dpf(11f)
    }
    private val valuePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = if (dark) blend(gold, Color.WHITE, 0.2f) else Palette.gold(context)
        textAlign = Paint.Align.CENTER
        textSize = context.dpf(11f)
        isFakeBoldText = true
    }
    private val goalText = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = withAlpha(gold, 0.85f)
        textAlign = Paint.Align.RIGHT
        textSize = context.dpf(10f)
        isFakeBoldText = true
    }
    private val rect = RectF()

    override fun onDraw(canvas: Canvas) {
        if (values.isEmpty()) return
        val labelSpace = if (labels.isNotEmpty()) context.dpf(18f) else 0f
        val topSpace = context.dpf(16f)
        val chartHeight = height - labelSpace
        val usable = chartHeight - topSpace
        val top = max(values.maxOrNull() ?: 0, goal).coerceAtLeast(1).toFloat()
        val slot = width.toFloat() / values.size
        val barWidth = min(slot * if (values.size > 10) 0.62f else 0.5f, context.dpf(26f))
        val radius = min(barWidth / 2, context.dpf(6f))
        values.forEachIndexed { i, v ->
            val h = (v / top) * usable
            val left = i * slot + (slot - barWidth) / 2
            if (v > 0) {
                rect.set(left, chartHeight - max(h, radius * 2), left + barWidth, chartHeight)
                val paint = if (goal > 0 && v >= goal) {
                    bar.shader = LinearGradient(0f, rect.top, 0f, rect.bottom, blend(gold, Color.WHITE, 0.25f), blend(gold, Color.BLACK, 0.15f), Shader.TileMode.CLAMP)
                    if (dark) bar.setShadowLayer(context.dpf(5f), 0f, 0f, withAlpha(gold, 0.35f)) else bar.clearShadowLayer()
                    bar
                } else soft
                canvas.drawRoundRect(rect, radius, radius, paint)
                if (i == values.lastIndex && values.size <= 10) canvas.drawText("$v", left + barWidth / 2, rect.top - context.dpf(5f), valuePaint)
            }
            labels.getOrNull(i)?.takeIf { it.isNotEmpty() }?.let {
                canvas.drawText(it, left + barWidth / 2, height - context.dpf(3f), label)
            }
        }
        if (goal > 0) {
            val y = chartHeight - (goal / top) * usable
            canvas.drawLine(0f, y, width.toFloat(), y, goalLine)
            if (goalLabel.isNotEmpty()) canvas.drawText(goalLabel, width.toFloat(), y - context.dpf(4f), goalText)
        }
    }
}
