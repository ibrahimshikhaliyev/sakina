package app.zikrreminder

import android.animation.ValueAnimator
import android.content.Context
import android.content.res.ColorStateList
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.ColorFilter
import android.graphics.LinearGradient
import android.graphics.Paint
import android.graphics.Path
import android.graphics.PixelFormat
import android.graphics.RadialGradient
import android.graphics.Rect
import android.graphics.RectF
import android.graphics.Shader
import android.graphics.drawable.Drawable
import android.graphics.drawable.GradientDrawable
import android.view.Gravity
import android.view.MotionEvent
import android.view.View
import android.view.ViewConfiguration
import android.view.animation.DecelerateInterpolator
import android.view.animation.OvershootInterpolator
import android.view.animation.PathInterpolator
import android.widget.FrameLayout
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.TextView
import kotlin.math.PI
import kotlin.math.abs
import kotlin.math.cos
import kotlin.math.max
import kotlin.math.min
import kotlin.math.sin

/*
 * The pieces of the Night & Gold look that are drawn in code: the night sky behind every screen, the floating
 * tab bar, the bead ring of the tasbih, the story-like progress of the adhkar and their swipeable card.
 */

/**
 * The page background: the theme's page colour with a soft glow from the top and two faint washes of colour
 * (an aurora) for the glass cards to catch as they pass; the dark themes set their own (Night: indigo and teal).
 * In the dark, stars across the sky (tinted towards the accent), tonight's moon high in the top right with its halo,
 * and a warm gold glow in the bottom corner.
 *
 * It lives: [time] (seconds, set by GlassRoot a few times a second) drifts the washes on slow loops of a minute or
 * so, lets every star twinkle at its own pace (a few bright ones with a glint), and makes the moon's halo breathe.
 * At time 0 (Remove animations) it's still.
 */
class NightSky(context: Context) : Drawable() {
    private val page = Palette.page(context)
    private val dark = Palette.isDark(context)
    private val sky = Palette.colors(context).sky
    /** The always-dark themes get the full starry sky; others in dark mode a quieter one. */
    private val starBrightness = if (Store(context).appTheme.alwaysDark) 1f else 0.75f
    private val starColor = blend(Color.WHITE, Palette.accent(context), 0.18f)
    private val accent = Palette.accent(context)
    private val gold = Palette.goldShape(context)
    private val density = context.resources.displayMetrics.density
    private val paint = Paint(Paint.ANTI_ALIAS_FLAG)
    private val sparkle = Path()
    private val moonDay = Hijri.today(Store(context)).day
    private val moonPath = Path()
    private val oval = RectF()

    /** Seconds the sky has been moving; 0 = still. */
    var time = 0f
    /** The status bar's height (px): the moon rises just below it, above the pages' titles. */
    var topInset = 0

    // Stars near the top: x on a 390-wide screen, y and size in dp, brightness.
    private val stars = listOf(
        floatArrayOf(34f, 30f, 2f, 0.5f), floatArrayOf(92f, 74f, 1.5f, 0.35f), floatArrayOf(150f, 22f, 1.5f, 0.45f),
        floatArrayOf(212f, 58f, 2f, 0.3f), floatArrayOf(268f, 18f, 1.5f, 0.5f), floatArrayOf(318f, 92f, 2f, 0.4f),
        floatArrayOf(356f, 40f, 1.5f, 0.35f), floatArrayOf(24f, 130f, 1.5f, 0.3f), floatArrayOf(178f, 112f, 1f, 0.4f),
        floatArrayOf(300f, 150f, 1.5f, 0.3f), floatArrayOf(64f, 210f, 1f, 0.3f), floatArrayOf(372f, 220f, 1.5f, 0.25f),
        floatArrayOf(120f, 168f, 1f, 0.3f), floatArrayOf(248f, 196f, 1f, 0.3f),
    )
    /**
     * The top stars that glint (a small four-pointed sparkle when they're at their brightest): ones in parts of the
     * sky that are usually clear of titles, buttons and the status bar's text.
     */
    private val glinting = setOf(2, 3, 11)

    // Fainter stars over the rest of the sky: x on a 390-wide screen, y as a share of the height below the top
    // stars, size in dp, brightness. Behind a glass card they melt into its frost.
    private val lowerStars = run {
        var seed = 7L
        fun next(): Float { seed = (seed * 1103515245L + 12345L) and 0x7fffffffL; return seed / 2147483647f }
        List(34) { floatArrayOf(8f + next() * 374f, next(), 1f + next() * 0.8f, 0.1f + next() * 0.22f) }
    }

    /** Each star's twinkle: phase and speed (radians a second), the same every time. */
    private val twinkles = run {
        var seed = 31L
        fun next(): Float { seed = (seed * 1103515245L + 12345L) and 0x7fffffffL; return seed / 2147483647f }
        List(stars.size + lowerStars.size) { floatArrayOf(next() * 6.283f, 0.35f + next() * 0.8f) }
    }

    /** 0.45…1: how bright star [i] is now. */
    private fun twinkle(i: Int): Float {
        if (time == 0f) return 1f
        val (phase, speed) = twinkles[i].let { it[0] to it[1] }
        val s = sin(time * speed + phase)
        return 0.45f + 0.55f * (0.5f + 0.5f * s) * (0.5f + 0.5f * s)
    }

    /** [color] with its alpha scaled by [f]. */
    private fun fade(color: Int, f: Float) =
        Color.argb((Color.alpha(color) * f).toInt().coerceIn(0, 255), Color.red(color), Color.green(color), Color.blue(color))

    override fun draw(canvas: Canvas) {
        val b = bounds
        val w = b.width().toFloat()
        val h = b.height().toFloat()
        canvas.drawColor(page)
        if (w <= 0 || h <= 0) return
        val t = time
        fun glow(x: Float, y: Float, radius: Float, color: Int) {
            paint.shader = RadialGradient(b.left + x, b.top + y, radius, color, Color.TRANSPARENT, Shader.TileMode.CLAMP)
            canvas.drawRect(b, paint)
        }
        // The glow from the top, and the aurora: one wash on the left a third of the way down, one on the right lower
        // down. Each drifts and breathes on its own slow loop.
        val (top, left, right) = when {
            dark && sky != null -> Triple(sky[0], sky[1], sky[2])
            dark -> Triple(withAlpha(accent, 0.12f), withAlpha(accent, 0.1f), withAlpha(gold, 0.07f))
            else -> Triple(withAlpha(accent, 0.09f), withAlpha(accent, 0.11f), withAlpha(gold, 0.1f))
        }
        glow(w / 2 + sin(t / 11f) * w * 0.1f, -60 * density + sin(t / 8f) * 24 * density, max(w, 420 * density) * 0.85f, fade(top, 1f + 0.15f * sin(t / 6f)))
        glow(-w * 0.08f + sin(t / 9f) * w * 0.17f, h * 0.36f + cos(t / 13f) * h * 0.09f, w * (0.9f + 0.1f * sin(t / 7f)), fade(left, 1f + 0.22f * sin(t / 5f + 1f)))
        glow(w * 1.08f + cos(t / 10f) * w * 0.17f, h * 0.56f + sin(t / 14f) * h * 0.09f, w * (0.95f + 0.1f * cos(t / 8f)), fade(right, 1f + 0.22f * cos(t / 6f)))
        if (dark) glow(w * 1.05f, h * 1.02f, w * 0.8f, withAlpha(gold, 0.12f + 0.025f * sin(t / 5f)))
        paint.shader = null
        if (!dark) return // white stars and a moon would vanish on a light page

        val scale = w / 390f
        stars.forEachIndexed { i, s ->
            val k = twinkle(i)
            val x = b.left + s[0] * scale
            val y = b.top + s[1] * density
            paint.color = withAlpha(starColor, s[3] * starBrightness * k)
            canvas.drawCircle(x, y, s[2] * density / 2f * (0.85f + 0.15f * k), paint)
            if (i in glinting && k > 0.7f) {
                val g = (k - 0.7f) / 0.3f // 0…1 as it comes to its brightest
                val reach = density * (2f + 2.4f * g)
                val waist = reach * 0.16f
                sparkle.reset()
                sparkle.moveTo(x, y - reach)
                sparkle.quadTo(x + waist, y - waist, x + reach, y)
                sparkle.quadTo(x + waist, y + waist, x, y + reach)
                sparkle.quadTo(x - waist, y + waist, x - reach, y)
                sparkle.quadTo(x - waist, y - waist, x, y - reach)
                sparkle.close()
                paint.color = withAlpha(starColor, 0.5f * g * starBrightness)
                canvas.drawPath(sparkle, paint)
            }
        }
        val below = 240 * density
        lowerStars.forEachIndexed { i, s ->
            paint.color = withAlpha(starColor, s[3] * starBrightness * twinkle(stars.size + i))
            canvas.drawCircle(b.left + s[0] * scale, b.top + below + s[1] * (b.height() - below), s[2] * density / 2f, paint)
        }
        drawMoon(canvas, b.right - 44 * density, b.top + topInset + 17 * density, 12 * density)
    }

    /** Tonight's moon, lit as on this day of the Hijri month, with a halo that breathes. */
    private fun drawMoon(canvas: Canvas, cx: Float, cy: Float, r: Float) {
        val breathe = 1f + 0.2f * sin(time / 3f)
        val litShare = ((1f - cos(2 * PI * ((moonDay - 0.5) / 29.53)).toFloat()) / 2f).coerceIn(0.15f, 1f) // a crescent glows less
        paint.shader = RadialGradient(cx, cy, r * 7f, withAlpha(gold, 0.13f * breathe * litShare * starBrightness), Color.TRANSPARENT, Shader.TileMode.CLAMP)
        canvas.drawCircle(cx, cy, r * 7f, paint)
        paint.shader = RadialGradient(cx, cy, r * 2.4f, withAlpha(blend(gold, Color.WHITE, 0.3f), 0.4f * breathe * litShare * starBrightness), Color.TRANSPARENT, Shader.TileMode.CLAMP)
        canvas.drawCircle(cx, cy, r * 2.4f, paint)
        paint.shader = null
        // The unlit part, just visible (earthshine).
        paint.color = withAlpha(Color.WHITE, 0.06f)
        canvas.drawCircle(cx, cy, r, paint)
        // Moon age in days ≈ Hijri day − 0.5 (the month starts when the crescent is first seen).
        val phase = 2 * PI * ((moonDay - 0.5) / 29.53).coerceIn(0.0, 1.0)
        val k = cos(phase).toFloat() // 1 = new, 0 = half, −1 = full
        canvas.save()
        if (phase >= PI) canvas.scale(-1f, 1f, cx, cy) // waning: lit on the left
        moonPath.reset()
        moonPath.moveTo(cx, cy - r)
        oval.set(cx - r, cy - r, cx + r, cy + r)
        moonPath.arcTo(oval, -90f, 180f)
        val half = r * abs(k)
        oval.set(cx - half, cy - r, cx + half, cy + r)
        moonPath.arcTo(oval, 90f, if (k > 0) -180f else 180f)
        moonPath.close()
        paint.shader = RadialGradient(cx - r * 0.35f, cy - r * 0.35f, r * 1.7f, blend(gold, Color.WHITE, 0.6f), blend(gold, Color.WHITE, 0.15f), Shader.TileMode.CLAMP)
        paint.alpha = (235 * starBrightness).toInt()
        canvas.drawPath(moonPath, paint)
        paint.alpha = 255
        paint.shader = null
        canvas.restore()
        // The seas: a few faint darker patches on the lit part (round shapes only).
        canvas.save()
        canvas.clipPath(moonPathOnScreen(cx, phase))
        paint.color = withAlpha(blend(gold, Color.BLACK, 0.3f), 0.15f)
        canvas.drawCircle(cx - r * 0.28f, cy - r * 0.22f, r * 0.3f, paint)
        canvas.drawCircle(cx + r * 0.18f, cy - r * 0.32f, r * 0.2f, paint)
        canvas.drawCircle(cx + r * 0.05f, cy + r * 0.25f, r * 0.24f, paint)
        canvas.drawCircle(cx + r * 0.42f, cy + r * 0.12f, r * 0.13f, paint)
        canvas.restore()
    }

    /** The lit part as it is on screen (mirrored for a waning moon), for clipping the seas to it. */
    private fun moonPathOnScreen(cx: Float, phase: Double): Path {
        if (phase < PI) return moonPath
        val mirrored = Path(moonPath)
        mirrored.transform(android.graphics.Matrix().apply { setScale(-1f, 1f, cx, 0f) })
        return mirrored
    }

    override fun setAlpha(alpha: Int) {}
    override fun setColorFilter(colorFilter: ColorFilter?) {}
    @Deprecated("Deprecated in Java")
    override fun getOpacity() = PixelFormat.OPAQUE
}

/** A thin rounded progress bar: a faint track and a gold (accent) fill. */
class ThinBar(context: Context) : View(context) {
    var fraction = 0f
        set(value) { field = value.coerceIn(0f, 1f); invalidate() }
    var trackColor = Palette.hairline(context)
    private val paint = Paint(Paint.ANTI_ALIAS_FLAG)
    private val accent = Palette.accent(context)
    private val rect = RectF()

    override fun onDraw(canvas: Canvas) {
        val r = height / 2f
        rect.set(0f, 0f, width.toFloat(), height.toFloat())
        paint.shader = null
        paint.color = trackColor
        canvas.drawRoundRect(rect, r, r, paint)
        if (fraction <= 0f) return
        rect.right = max(width * fraction, height.toFloat())
        paint.shader = LinearGradient(0f, 0f, rect.right, 0f, blend(accent, Color.BLACK, 0.18f), blend(accent, Color.WHITE, 0.25f), Shader.TileMode.CLAMP)
        canvas.drawRoundRect(rect, r, r, paint)
    }
}

/**
 * The floating tab bar: a frosted glass bar above the page, which shows the page blurred as it scrolls under.
 * The open tab grows and shows its name on a gold-tinted glass pill; the others are icons only.
 */
class FloatingNav(context: Context, items: List<Pair<Int, String>>, private val onSelect: (Int) -> Unit) : LinearLayout(context) {
    private val cells = mutableListOf<LinearLayout>()
    private val icons = mutableListOf<ImageView>()
    private val names = mutableListOf<TextView>()
    private val activeColor: Int
    private val idleColor: Int
    private var weightAnimator: ValueAnimator? = null
    var selected = -1
        private set

    init {
        val dark = Palette.isDark(context)
        val accent = Palette.accent(context)
        activeColor = if (dark) blend(accent, Color.WHITE, 0.25f) else accent
        idleColor = withAlpha(Palette.secondary(context), 0.9f)
        orientation = HORIZONTAL
        gravity = Gravity.CENTER_VERTICAL
        setPadding(context.dp(8), 0, context.dp(8), 0)
        background = GlassDrawable(context, GlassDrawable.Kind.BAR, 32f)
        elevation = context.dpf(14f)
        outlineSpotShadowColor = Color.BLACK
        items.forEachIndexed { i, (res, name) ->
            val icon = context.icon(res, 22, idleColor)
            val text = context.label(name, 13f, activeColor, bold = true).apply {
                maxLines = 1
                visibility = GONE
            }
            val cell = LinearLayout(context).apply {
                orientation = HORIZONTAL
                gravity = Gravity.CENTER
                setPadding(context.dp(8), 0, context.dp(8), 0)
                addView(icon)
                addView(text.lp(width = WRAP, start = 7))
                contentDescription = name
                isClickable = true
                isFocusable = true
                setOnClickListener { if (i != selected) onSelect(i) }
                layoutParams = LayoutParams(0, context.dp(48), 1f).apply { marginStart = context.dp(2); marginEnd = context.dp(2) }
            }
            cells += cell; icons += icon; names += text
            addView(cell)
        }
    }

    fun select(index: Int, animate: Boolean) {
        if (index == selected) return
        selected = index
        val from = cells.map { (it.layoutParams as LayoutParams).weight }
        val to = cells.indices.map { if (it == index) 2.5f else 1f }
        cells.forEachIndexed { i, cell ->
            val on = i == index
            cell.isSelected = on
            cell.background = if (on) activeBackground() else null
            icons[i].imageTintList = ColorStateList.valueOf(if (on) activeColor else idleColor)
            names[i].visibility = if (on) VISIBLE else GONE
            if (on && animate && animationsOn) {
                names[i].alpha = 0f
                names[i].animate().alpha(1f).setStartDelay(120).setDuration(220).start()
            }
        }
        weightAnimator?.cancel()
        if (!animate || !animationsOn) {
            cells.forEachIndexed { i, cell -> (cell.layoutParams as LayoutParams).weight = to[i] }
            requestLayout()
            return
        }
        weightAnimator = ValueAnimator.ofFloat(0f, 1f).apply {
            duration = 320
            interpolator = PathInterpolator(0.2f, 0.8f, 0.2f, 1f)
            addUpdateListener {
                val t = it.animatedValue as Float
                cells.forEachIndexed { i, cell -> (cell.layoutParams as LayoutParams).weight = from[i] + (to[i] - from[i]) * t }
                requestLayout()
            }
            start()
        }
    }

    private fun activeBackground(): Drawable = context.ghostFill(24, highlight = true)
}

/**
 * The tasbih's string of 33 beads in a ring. Each count turns the ring by one bead, so the next bead arrives
 * at the gold mark on top; the beads counted in this round glow gold, and the glow inside grows as the round fills.
 */
class BeadRing(context: Context) : View(context) {
    var beads = 33
    /** Beads counted in this round (lit behind the mark). */
    var lit = 0
        set(value) { field = value; invalidate() }
    var done = false
        set(value) { field = value; invalidate() }
    /** 0…1: how strongly the centre glows. */
    var glow = 0f
        set(value) { field = value; invalidate() }

    private var position = 0
    private var shown = 0f
    private var animator: ValueAnimator? = null
    private val gold = Palette.goldShape(context)
    private val dark = Palette.isDark(context)
    private val litPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = gold
        setShadowLayer(context.dpf(5f), 0f, 0f, withAlpha(gold, 0.6f))
    }
    private val shine = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.argb(140, 255, 255, 255) }
    private val idle = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = if (dark) Color.argb(28, 255, 255, 255) else blend(Palette.divider(context), Color.BLACK, 0.05f)
    }
    private val current = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = withAlpha(blend(gold, Color.WHITE, 0.3f), 0.75f)
        setShadowLayer(context.dpf(7f), 0f, 0f, withAlpha(gold, 0.7f))
    }
    private val mark = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = blend(gold, Color.WHITE, 0.3f)
        setShadowLayer(context.dpf(6f), 0f, 0f, withAlpha(gold, 0.9f))
    }
    private val glowPaint = Paint(Paint.ANTI_ALIAS_FLAG)

    /** Moves the ring to [newPosition] beads from the start (one per count), turning smoothly. */
    fun setPosition(newPosition: Int, animate: Boolean) {
        position = newPosition
        animator?.cancel()
        if (!animate || !animationsOn) {
            shown = newPosition.toFloat()
            invalidate()
            return
        }
        animator = ValueAnimator.ofFloat(shown, newPosition.toFloat()).apply {
            duration = 420
            interpolator = PathInterpolator(0.2f, 0.9f, 0.25f, 1f)
            addUpdateListener { shown = it.animatedValue as Float; invalidate() }
            start()
        }
    }

    override fun onDraw(canvas: Canvas) {
        val cx = width / 2f
        val cy = height / 2f
        val beadR = context.dpf(7f)
        val r = min(width, height) / 2f - beadR * 2.4f
        if (glow > 0f) {
            glowPaint.shader = RadialGradient(cx, cy, r * 0.9f, withAlpha(gold, 0.06f + 0.3f * glow), Color.TRANSPARENT, Shader.TileMode.CLAMP)
            canvas.drawCircle(cx, cy, r * 0.9f, glowPaint)
        }
        val step = 360f / beads
        val turn = -shown * step
        val cur = ((position % beads) + beads) % beads
        for (i in 0 until beads) {
            val a = Math.toRadians((i * step + turn).toDouble())
            val x = cx + r * sin(a).toFloat()
            val y = cy - r * cos(a).toFloat()
            val behind = (((position - 1 - i) % beads) + beads) % beads
            val isLit = done || behind < lit
            val isCurrent = i == cur && !done
            when {
                isLit -> {
                    canvas.drawCircle(x, y, beadR, litPaint)
                    canvas.drawCircle(x - beadR * 0.3f, y - beadR * 0.32f, beadR * 0.32f, shine)
                }
                isCurrent -> canvas.drawCircle(x, y, beadR * 1.45f, current)
                else -> canvas.drawCircle(x, y, beadR, idle)
            }
        }
        // The mark on top, where the next bead arrives.
        val my = cy - r - beadR * 2.0f
        val s = context.dpf(4.5f)
        canvas.save()
        canvas.rotate(45f, cx, my)
        canvas.drawRect(cx - s, my - s, cx + s, my + s, mark)
        canvas.restore()
    }
}

/**
 * The adhkar's progress, like stories: one segment per dhikr, filled as it's said. The current one glows.
 * Tap a segment to go to that dhikr.
 */
class Segments(context: Context, private val onJump: (Int) -> Unit) : View(context) {
    var fills: List<Float> = emptyList()
        set(value) { field = value; invalidate() }
    var current = 0
        set(value) { field = value; invalidate() }

    private val accent = Palette.accent(context)
    private val track = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = if (Palette.isDark(context)) Color.argb(26, 255, 255, 255) else Palette.divider(context) }
    private val currentTrack = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = withAlpha(accent, 0.3f) }
    private val fill = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = blend(accent, Color.BLACK, 0.12f) }
    private val currentFill = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = blend(accent, Color.WHITE, 0.25f)
        setShadowLayer(context.dpf(4f), 0f, 0f, withAlpha(accent, 0.8f))
    }
    private val rect = RectF()

    override fun onDraw(canvas: Canvas) {
        val n = fills.size
        if (n == 0) return
        val gap = context.dpf(4f)
        val h = context.dpf(4f)
        val w = (width - gap * (n - 1)) / n
        val top = (height - h) / 2f
        for (i in 0 until n) {
            val left = i * (w + gap)
            rect.set(left, top, left + w, top + h)
            canvas.drawRoundRect(rect, h / 2, h / 2, if (i == current) currentTrack else track)
            val f = fills[i].coerceIn(0f, 1f)
            if (f > 0f) {
                rect.right = left + max(w * f, h)
                canvas.drawRoundRect(rect, h / 2, h / 2, if (i == current) currentFill else fill)
            }
        }
    }

    override fun onTouchEvent(event: MotionEvent): Boolean {
        if (event.actionMasked == MotionEvent.ACTION_UP && fills.isNotEmpty()) {
            val i = (event.x / width * fills.size).toInt().coerceIn(0, fills.lastIndex)
            onJump(i)
            performClick()
        }
        return true
    }

    override fun performClick(): Boolean = super.performClick()
}

/**
 * A card that can be swiped left (next) or right (previous) and tapped. It leans as it's dragged, flies off
 * when let go far enough, and the page then brings the new content in with [enterFrom].
 */
class SwipeCard(context: Context) : FrameLayout(context) {
    var onTap: (() -> Unit)? = null
    /** +1 = next (swiped to the left), −1 = previous. */
    var onSwipe: ((Int) -> Unit)? = null
    var canSwipe: (Int) -> Boolean = { true }
    /** A button inside the card (Share): a tap on it is its own, not the card's. */
    var noTap: View? = null

    private val slop = ViewConfiguration.get(context).scaledTouchSlop
    private var downX = 0f
    private var downY = 0f
    private var downTime = 0L
    private var dragging = false

    override fun onInterceptTouchEvent(ev: MotionEvent): Boolean {
        when (ev.actionMasked) {
            MotionEvent.ACTION_DOWN -> {
                downX = ev.rawX; downY = ev.rawY; downTime = ev.eventTime; dragging = false
            }
            MotionEvent.ACTION_MOVE -> {
                val dx = ev.rawX - downX
                val dy = ev.rawY - downY
                if (abs(dx) > slop && abs(dx) > abs(dy) * 1.2f) {
                    dragging = true
                    parent?.requestDisallowInterceptTouchEvent(true)
                    return true
                }
            }
            MotionEvent.ACTION_UP -> if (isTap(ev) && !isOver(noTap, ev)) onTap?.invoke()
        }
        return false
    }

    override fun onTouchEvent(ev: MotionEvent): Boolean {
        when (ev.actionMasked) {
            MotionEvent.ACTION_DOWN -> {
                downX = ev.rawX; downY = ev.rawY; downTime = ev.eventTime; dragging = false
            }
            MotionEvent.ACTION_MOVE -> {
                val dx = ev.rawX - downX
                if (!dragging && abs(dx) > slop) dragging = true
                if (dragging) {
                    val dir = if (dx < 0) 1 else -1
                    val moved = if (canSwipe(dir)) dx else dx * 0.25f
                    translationX = moved
                    rotation = moved / max(width, 1) * 9f
                }
            }
            MotionEvent.ACTION_UP, MotionEvent.ACTION_CANCEL -> {
                if (dragging) release()
                else if (ev.actionMasked == MotionEvent.ACTION_UP && isTap(ev)) { onTap?.invoke(); performClick() }
                dragging = false
            }
        }
        return true
    }

    override fun performClick(): Boolean = super.performClick()

    private fun isOver(view: View?, ev: MotionEvent): Boolean {
        if (view == null || !view.isShown) return false
        val r = Rect()
        return view.getGlobalVisibleRect(r) && r.contains(ev.rawX.toInt(), ev.rawY.toInt())
    }

    private fun isTap(ev: MotionEvent) =
        abs(ev.rawX - downX) < slop && abs(ev.rawY - downY) < slop && ev.eventTime - downTime < 400

    private fun release() {
        val dir = if (translationX < 0) 1 else -1
        if (abs(translationX) > width * 0.22f && canSwipe(dir)) flyOff(dir) { onSwipe?.invoke(dir) }
        else animate().translationX(0f).rotation(0f).setDuration(260).setInterpolator(OvershootInterpolator(1.1f)).start()
    }

    /** Flies off to the left (+1) or right (−1), then calls [then]. */
    fun flyOff(dir: Int, then: () -> Unit) {
        if (!animationsOn) { then(); return }
        animate().translationX(-dir * width * 1.15f).rotation(-dir * 10f).alpha(0f).setDuration(190)
            .setInterpolator(DecelerateInterpolator()).withEndAction(then).start()
    }

    /** The new content arrives from the side it's coming from. */
    fun enterFrom(dir: Int) {
        animate().cancel()
        if (!animationsOn) { translationX = 0f; rotation = 0f; alpha = 1f; return }
        translationX = dir * width * 0.35f
        rotation = dir * 4f
        alpha = 0f
        animate().translationX(0f).rotation(0f).alpha(1f).setDuration(320).setInterpolator(DecelerateInterpolator(1.6f)).start()
    }

    /** Settles back in place without moving (e.g. the same dhikr again). */
    fun settle() {
        animate().cancel()
        translationX = 0f; rotation = 0f; alpha = 1f
    }
}
