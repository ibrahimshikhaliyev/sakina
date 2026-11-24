package app.zikrreminder

import android.annotation.TargetApi
import android.content.Context
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.ColorFilter
import android.graphics.ColorMatrix
import android.graphics.ColorMatrixColorFilter
import android.graphics.LinearGradient
import android.graphics.Outline
import android.graphics.Paint
import android.graphics.PixelFormat
import android.graphics.RadialGradient
import android.graphics.Rect
import android.graphics.RectF
import android.graphics.RenderEffect
import android.graphics.RenderNode
import android.graphics.Shader
import android.graphics.drawable.Drawable
import android.graphics.drawable.LayerDrawable
import android.os.Build
import android.os.SystemClock
import android.view.View
import android.view.ViewTreeObserver
import android.view.WindowInsets
import android.widget.FrameLayout
import kotlin.math.cos
import kotlin.math.max
import kotlin.math.min
import kotlin.math.sin
import kotlin.random.Random

/*
 * Glass: cards and the tab bar are frosted panes over the night sky.
 *
 * On Android 12+ a pane shows a blurred, slightly more colourful copy of what is behind it: the sky for cards,
 * and for the tab bar also the page scrolling under it. Over that come a see-through tint, a soft sheen from the
 * top-left, and an edge that catches the light from above. Older phones get the same tint, sheen and edge over
 * a solid fill, which looks like the cards did before.
 *
 * How the blur works: [GlassRoot] (the window's background) keeps the sky as a RenderNode, and [GlassLayer]
 * (the pages) keeps what it draws as another. A pane draws those nodes, moved to its own position, into a node
 * of its own with a blur effect. Nothing is copied to bitmaps; the GPU does the blur.
 *
 * The sky lives: while the window is on screen, GlassRoot moves it on about ten times a second (slow enough for the
 * GPU to re-blur the panes on it each time) and tells the panes; a shooting star crosses the top now and then.
 */

/** The window's background: the night sky, kept as a RenderNode so glass panes can show it blurred. */
class GlassRoot(context: Context) : FrameLayout(context) {
    private companion object {
        /** How often the sky moves on: its motion is slow, so ten frames a second look smooth. */
        const val SKY_FRAME_MS = 100L
    }

    private val sky = NightSky(context)
    private var skyStale = true
    internal var skyNode: RenderNode? = null
        private set
    /** The pages. Glass outside them (the tab bar) shows them blurred too. */
    var layer: GlassLayer? = null
    /** Frosted panes on the sky: they redraw when it moves. */
    internal val skyWatchers = ArrayList<() -> Unit>()

    private val dark = Palette.isDark(context)
    private val start = SystemClock.uptimeMillis()
    private var ticking = false
    private val tick = object : Runnable {
        override fun run() {
            if (!ticking) return
            sky.time = (SystemClock.uptimeMillis() - start) / 1000f
            skyStale = true
            invalidate()
            for (watcher in skyWatchers.toTypedArray()) watcher()
            if (dark && meteor == null && SystemClock.uptimeMillis() >= nextMeteor) launchMeteor()
            postDelayed(this, SKY_FRAME_MS)
        }
    }

    // A shooting star: drawn over the sky (behind the cards, not in their frost), every half a minute or so.
    private class Meteor(val startedAt: Long, val x: Float, val y: Float, val dx: Float, val dy: Float)
    private var meteor: Meteor? = null
    private var nextMeteor = start + 6_000L + Random.nextLong(6_000L)
    private val meteorPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { strokeCap = Paint.Cap.ROUND }
    private val meteorHead = Paint(Paint.ANTI_ALIAS_FLAG)
    private val meteorColor = blend(Color.WHITE, Palette.goldShape(context), 0.35f)

    init { setWillNotDraw(false) }

    override fun onAttachedToWindow() {
        super.onAttachedToWindow()
        updateTicking()
    }

    override fun dispatchApplyWindowInsets(insets: WindowInsets): WindowInsets {
        @Suppress("DEPRECATION")
        val top = insets.systemWindowInsetTop
        if (top != sky.topInset) { sky.topInset = top; skyStale = true; invalidate() }
        return super.dispatchApplyWindowInsets(insets)
    }

    override fun onDetachedFromWindow() {
        super.onDetachedFromWindow()
        updateTicking()
    }

    override fun onWindowVisibilityChanged(visibility: Int) {
        super.onWindowVisibilityChanged(visibility)
        updateTicking()
    }

    /** The sky moves only while the window is on screen, and not at all with Remove animations. */
    private fun updateTicking() {
        val should = isAttachedToWindow && windowVisibility == View.VISIBLE && animationsOn
        if (should == ticking) return
        ticking = should
        if (should) post(tick) else { removeCallbacks(tick); meteor = null }
    }

    /** From somewhere in the upper right, gliding down to the left across the top of the sky (the title's band). */
    private fun launchMeteor() {
        val d = resources.displayMetrics.density
        val angle = Math.toRadians(204.0 + Random.nextDouble(-8.0, 8.0)) // down and to the left
        val travel = (200 + Random.nextInt(60)) * d
        meteor = Meteor(
            SystemClock.uptimeMillis(),
            width * (0.5f + Random.nextFloat() * 0.45f), height * (0.02f + Random.nextFloat() * 0.1f),
            (cos(angle) * travel).toFloat(), (-sin(angle) * travel).toFloat(),
        )
        nextMeteor = SystemClock.uptimeMillis() + 25_000L + Random.nextLong(30_000L)
        postInvalidateOnAnimation()
    }

    private fun drawMeteor(canvas: Canvas) {
        val m = meteor ?: return
        val t = (SystemClock.uptimeMillis() - m.startedAt) / 1400f
        if (t >= 1f) { meteor = null; return }
        val eased = 1f - (1f - t) * (1f - t) // slowing a little as it goes
        val fadeIn = (t / 0.15f).coerceAtMost(1f)
        val fadeOut = ((1f - t) / 0.4f).coerceAtMost(1f)
        val a = fadeIn * fadeOut
        val hx = m.x + m.dx * eased
        val hy = m.y + m.dy * eased
        val tail = 0.38f // of the whole path
        val tx = hx - m.dx * tail * (0.4f + 0.6f * fadeIn)
        val ty = hy - m.dy * tail * (0.4f + 0.6f * fadeIn)
        val d = resources.displayMetrics.density
        meteorPaint.strokeWidth = 1.6f * d
        meteorPaint.shader = LinearGradient(hx, hy, tx, ty, withAlpha(meteorColor, 0.85f * a), Color.TRANSPARENT, Shader.TileMode.CLAMP)
        canvas.drawLine(tx, ty, hx, hy, meteorPaint)
        meteorHead.shader = RadialGradient(hx, hy, 6 * d, withAlpha(meteorColor, 0.9f * a), Color.TRANSPARENT, Shader.TileMode.CLAMP)
        canvas.drawCircle(hx, hy, 6 * d, meteorHead)
        postInvalidateOnAnimation()
    }

    override fun onSizeChanged(w: Int, h: Int, oldw: Int, oldh: Int) {
        super.onSizeChanged(w, h, oldw, oldh)
        sky.setBounds(0, 0, w, h)
        skyStale = true
    }

    override fun onDraw(canvas: Canvas) {
        if (Build.VERSION.SDK_INT < 31 || !canvas.isHardwareAccelerated) { sky.draw(canvas); drawMeteor(canvas); return }
        val node = skyNode ?: RenderNode("sky").also { skyNode = it }
        if (skyStale || !node.hasDisplayList()) {
            node.setPosition(0, 0, width, height)
            val recording = node.beginRecording(width, height)
            sky.draw(recording)
            node.endRecording()
            skyStale = false
        }
        canvas.drawRenderNode(node)
        drawMeteor(canvas)
    }
}

/** The pages under the tab bar: records what they draw so the bar can show it blurred. */
class GlassLayer(context: Context) : FrameLayout(context) {
    internal var node: RenderNode? = null
        private set
    /** Glass that shows this layer and has to redraw when anything in it changes. */
    internal val watchers = ArrayList<() -> Unit>()

    override fun dispatchDraw(canvas: Canvas) {
        if (Build.VERSION.SDK_INT < 31 || !canvas.isHardwareAccelerated) { super.dispatchDraw(canvas); return }
        val n = node ?: RenderNode("pages").also { node = it }
        n.setPosition(0, 0, width, height)
        val recording = n.beginRecording(width, height)
        super.dispatchDraw(recording)
        n.endRecording()
        canvas.drawRenderNode(n)
    }

    override fun onDescendantInvalidated(child: View, target: View) {
        super.onDescendantInvalidated(child, target)
        for (i in watchers.indices) watchers[i]()
    }
}

/**
 * The glass look, as a background drawable.
 * - [Kind.PANE]: a card. Frosted when it lies on the sky; a lighter see-through tile when inside another pane.
 * - [Kind.BAR]: the floating tab bar, frosted over the pages too, a little denser so the icons stay clear.
 * - [Kind.GHOST]: a second button or a choice: see-through with a lit edge, never frosted.
 * - [Kind.GOLD]: a main button: the theme's button colour with a glossy top and a lit edge.
 * [highlight] tints it with the accent (the thing to do now, the chosen tab); [accentEdge] only the edge.
 */
class GlassDrawable(
    context: Context,
    internal val kind: Kind,
    radiusDp: Float,
    private val highlight: Boolean = false,
    private val accentEdge: Boolean = false,
) : Drawable() {
    enum class Kind { PANE, BAR, GHOST, GOLD }

    /** Over a window that already blurs what's behind it (the reminder card): see-through without a frost of its own. */
    var overBlurredWindow = false
        set(value) { field = value; invalidateSelf() }

    private enum class Look { FROSTED, NESTED, SOLID }

    private val density = context.resources.displayMetrics.density
    private val radius = radiusDp * density
    private val dark = Palette.isDark(context)
    private val c = Palette.colors(context)
    private val fill = Paint(Paint.ANTI_ALIAS_FLAG)
    private val sheen = Paint(Paint.ANTI_ALIAS_FLAG)
    private val edge = Paint(Paint.ANTI_ALIAS_FLAG).apply { style = Paint.Style.STROKE; strokeWidth = max(1f, density * 0.9f) }
    private val rect = RectF()
    private var shadedLook: Look? = null
    private val shadedBounds = Rect()
    private var drawAlpha = 255

    // The frost (Android 12+).
    private var blurNode: RenderNode? = null
    private val outline = Outline()
    private var host: View? = null
    private var observer: ViewTreeObserver? = null
    private var root: GlassRoot? = null
    private var watchedLayer: GlassLayer? = null
    private val location = IntArray(2)
    private var px = 0
    private var py = 0
    private var lastX = Int.MIN_VALUE
    private var lastY = Int.MIN_VALUE
    private val onLayerChanged: () -> Unit = { invalidateSelf() }
    /** The sky moved: show it again, if this pane is frosted and on screen. */
    private val onSkyChanged: () -> Unit = {
        val r = root
        val b = bounds
        if (frosted && r != null && host?.isShown == true &&
            lastX < r.width && lastY < r.height && lastX + b.width() > 0 && lastY + b.height() > 0
        ) invalidateSelf()
    }
    private var frosted = false

    /** Scrolling or sliding moves the pane over the sky: redraw it where it is now (only while on screen). */
    private val preDraw = ViewTreeObserver.OnPreDrawListener {
        val v = host
        val r = root
        if (v != null && r != null && v.isShown) {
            positionIn(v, r)
            val b = bounds
            val onScreen = px < r.width && py < r.height && px + b.width() > 0 && py + b.height() > 0
            if (onScreen && (px != lastX || py != lastY)) invalidateSelf()
        }
        true
    }

    private val attach = object : View.OnAttachStateChangeListener {
        override fun onViewAttachedToWindow(v: View) {
            listen(v)
            watchedLayer?.let { if (onLayerChanged !in it.watchers) it.watchers += onLayerChanged }
            root?.let { if (onSkyChanged !in it.skyWatchers) it.skyWatchers += onSkyChanged }
        }
        override fun onViewDetachedFromWindow(v: View) {
            stopListening()
            watchedLayer?.watchers?.remove(onLayerChanged)
            root?.skyWatchers?.remove(onSkyChanged)
        }
    }

    override fun draw(canvas: Canvas) {
        val b = bounds
        if (b.isEmpty) return
        val r = min(radius, min(b.width(), b.height()) / 2f)
        var look = Look.SOLID
        if (kind == Kind.PANE || kind == Kind.BAR) {
            val view = host()
            val backdrop = view?.let { backdropOf(it) }
            look = when {
                backdrop === NESTED -> Look.NESTED
                view != null && backdrop is Backdrop && Build.VERSION.SDK_INT >= 31 && canvas.isHardwareAccelerated &&
                    frost(canvas, view, backdrop, r) -> Look.FROSTED
                overBlurredWindow -> Look.FROSTED
                else -> Look.SOLID
            }
        }
        frosted = look == Look.FROSTED && !overBlurredWindow
        shade(look)
        rect.set(b)
        fill.alpha = drawAlpha
        canvas.drawRoundRect(rect, r, r, fill)
        if (sheen.shader != null) {
            sheen.alpha = drawAlpha
            canvas.drawRoundRect(rect, r, r, sheen)
        }
        val inset = edge.strokeWidth / 2f
        rect.inset(inset, inset)
        edge.alpha = drawAlpha
        canvas.drawRoundRect(rect, r - inset, r - inset, edge)
    }

    // MARK: Colours

    /** Builds the fill, sheen and edge gradients for these bounds and this look (once, until they change). */
    private fun shade(look: Look) {
        val b = bounds
        if (look == shadedLook && b == shadedBounds) return
        shadedLook = look
        shadedBounds.set(b)
        val top = b.top.toFloat()
        val bottom = b.bottom.toFloat()
        val white = Color.WHITE
        val accent = c.accent
        val tile = kind == Kind.GHOST || look == Look.NESTED

        // Fill: lighter at the top.
        val fillColors: IntArray = when {
            kind == Kind.GOLD -> intArrayOf(blend(c.button, white, 0.26f), c.button, blend(c.button, Color.BLACK, 0.05f))
            tile && highlight -> intArrayOf(withAlpha(accent, if (dark) 0.26f else 0.2f), withAlpha(accent, if (dark) 0.1f else 0.08f))
            tile && dark -> intArrayOf(withAlpha(white, 0.075f), withAlpha(white, 0.03f))
            tile -> if (kind == Kind.GHOST) intArrayOf(blend(c.soft, white, 0.45f), c.soft) else intArrayOf(withAlpha(white, 0.55f), withAlpha(white, 0.25f))
            else -> {
                val card = c.card
                val (t, bt) = when {
                    highlight -> blend(card, accent, if (dark) 0.2f else 0.13f) to blend(card, accent, if (dark) 0.06f else 0.04f)
                    kind == Kind.BAR -> blend(card, white, if (dark) 0.04f else 0.5f) to (if (dark) blend(card, Color.BLACK, 0.15f) else card)
                    else -> blend(card, white, if (dark) 0.06f else 0.55f) to card
                }
                // See-through over the frost; solid without it.
                val a = when {
                    look == Look.SOLID -> 1f
                    kind == Kind.BAR -> if (dark) 0.64f else 0.7f
                    else -> if (dark) 0.42f else 0.55f
                }
                intArrayOf(withAlpha(t, a), withAlpha(bt, a))
            }
        }
        fill.shader = LinearGradient(0f, top, 0f, bottom, fillColors, null, Shader.TileMode.CLAMP)

        // Sheen: light from the top-left that fades out by the middle (a glossy upper half on gold buttons).
        sheen.shader = when {
            kind == Kind.GOLD -> LinearGradient(0f, top, 0f, top + b.height() * 0.55f, withAlpha(white, 0.3f), withAlpha(white, 0f), Shader.TileMode.CLAMP)
            else -> {
                val strength = when {
                    !dark -> if (tile) 0.25f else 0.45f
                    kind == Kind.BAR -> 0.07f
                    tile -> 0.05f
                    else -> 0.11f
                }
                val reach = min(b.width().toFloat(), b.height() * 2.2f)
                LinearGradient(b.left.toFloat(), top, b.left + reach * 0.55f, top + reach * 0.45f, withAlpha(white, strength), withAlpha(white, 0f), Shader.TileMode.CLAMP)
            }
        }

        // Edge: bright where the light falls on top, faint below.
        val edgeColors: IntArray = when {
            kind == Kind.GOLD -> intArrayOf(withAlpha(white, 0.6f), withAlpha(white, 0.12f), withAlpha(blend(c.button, Color.BLACK, 0.35f), 0.45f))
            highlight -> intArrayOf(withAlpha(accent, 0.62f), withAlpha(accent, 0.3f), withAlpha(accent, 0.18f))
            accentEdge -> intArrayOf(withAlpha(accent, if (dark) 0.5f else 0.45f), withAlpha(accent, 0.22f), withAlpha(accent, 0.14f))
            !dark && tile -> intArrayOf(withAlpha(white, 0.95f), withAlpha(white, 0.35f), withAlpha(c.divider, 0.6f))
            !dark -> intArrayOf(blend(c.divider, white, 0.6f), c.divider, blend(c.divider, Color.BLACK, 0.04f))
            kind == Kind.BAR -> intArrayOf(withAlpha(white, 0.34f), withAlpha(white, 0.11f), withAlpha(white, 0.06f))
            tile -> intArrayOf(withAlpha(white, 0.22f), withAlpha(white, 0.08f), withAlpha(white, 0.05f))
            else -> intArrayOf(withAlpha(white, 0.34f), withAlpha(white, 0.1f), withAlpha(white, 0.055f))
        }
        edge.shader = LinearGradient(0f, top, 0f, bottom, edgeColors, floatArrayOf(0f, 0.4f, 1f), Shader.TileMode.CLAMP)
    }

    // MARK: Frost

    private class Backdrop(val root: GlassRoot, val showsLayer: Boolean)

    /** The view this drawable is the background of (through a ripple or other wrapper). */
    private fun host(): View? {
        var cb: Callback? = callback
        while (cb is Drawable) cb = cb.callback
        return cb as? View
    }

    /** What the pane lies on: the sky (and the pages, if it's outside them), [NESTED] in another pane, or nothing. */
    private fun backdropOf(view: View): Any? {
        var inLayer = false
        var p = view.parent
        while (p is View) {
            when {
                p is GlassRoot -> return Backdrop(p, showsLayer = !inLayer)
                p is GlassLayer -> inLayer = true
                p.background.isPane() -> return NESTED
            }
            p = p.parent
        }
        return null
    }

    private fun Drawable?.isPane(): Boolean = when (this) {
        is GlassDrawable -> kind == Kind.PANE || kind == Kind.BAR
        is LayerDrawable -> (0 until numberOfLayers).any { getDrawable(it).isPane() }
        else -> false
    }

    /** This drawable's top-left in the root's coordinates, into [px], [py]. */
    private fun positionIn(view: View, root: View) {
        view.getLocationInWindow(location)
        val x = location[0]
        val y = location[1]
        root.getLocationInWindow(location)
        px = x - location[0] + bounds.left
        py = y - location[1] + bounds.top
    }

    @TargetApi(31)
    private fun frost(canvas: Canvas, view: View, backdrop: Backdrop, r: Float): Boolean {
        val sky = backdrop.root.skyNode ?: return false
        val layer = if (backdrop.showsLayer) backdrop.root.layer else null
        watch(view, backdrop.root, layer)
        positionIn(view, backdrop.root)
        lastX = px
        lastY = py

        val b = bounds
        val node = blurNode ?: RenderNode("glass").also {
            val blur = (if (kind == Kind.BAR) 20f else 26f) * density
            val saturate = ColorMatrixColorFilter(ColorMatrix().apply { setSaturation(if (dark) 1.8f else 1.35f) })
            it.setRenderEffect(
                RenderEffect.createChainEffect(
                    RenderEffect.createColorFilterEffect(saturate),
                    RenderEffect.createBlurEffect(blur, blur, Shader.TileMode.CLAMP),
                ),
            )
            blurNode = it
        }
        node.setPosition(b)
        outline.setRoundRect(0, 0, b.width(), b.height(), r)
        node.setOutline(outline)
        node.setClipToOutline(true)
        node.setAlpha(drawAlpha / 255f)
        val recording = node.beginRecording(b.width(), b.height())
        recording.translate(-px.toFloat(), -py.toFloat())
        recording.drawRenderNode(sky)
        val pages = layer?.node
        if (layer != null && pages != null) {
            layer.getLocationInWindow(location)
            val lx = location[0]
            val ly = location[1]
            backdrop.root.getLocationInWindow(location)
            recording.translate((lx - location[0]).toFloat(), (ly - location[1]).toFloat())
            recording.drawRenderNode(pages)
        }
        node.endRecording()
        canvas.drawRenderNode(node)
        return true
    }

    /** Starts following the host view (moves) and the layer it shows (changes). */
    private fun watch(view: View, root: GlassRoot, layer: GlassLayer?) {
        if (this.root !== root) {
            this.root?.skyWatchers?.remove(onSkyChanged)
            root.skyWatchers += onSkyChanged
        }
        this.root = root
        if (host !== view) {
            host?.removeOnAttachStateChangeListener(attach)
            stopListening()
            host = view
            view.addOnAttachStateChangeListener(attach)
        }
        if (observer == null && view.isAttachedToWindow) listen(view)
        if (layer !== watchedLayer) {
            watchedLayer?.watchers?.remove(onLayerChanged)
            watchedLayer = layer
            layer?.watchers?.add(onLayerChanged)
        }
    }

    private fun listen(view: View) {
        if (observer != null) return
        observer = view.viewTreeObserver.also { it.addOnPreDrawListener(preDraw) }
    }

    private fun stopListening() {
        observer?.let { if (it.isAlive) it.removeOnPreDrawListener(preDraw) }
        observer = null
    }

    // MARK: Drawable

    override fun getOutline(outline: Outline) {
        val b = bounds
        outline.setRoundRect(b, min(radius, min(b.width(), b.height()) / 2f))
        outline.alpha = if (kind == Kind.GHOST) 0f else 1f
    }

    override fun setAlpha(alpha: Int) {
        if (alpha != drawAlpha) { drawAlpha = alpha; invalidateSelf() }
    }

    override fun getAlpha(): Int = drawAlpha
    override fun setColorFilter(colorFilter: ColorFilter?) {}
    @Deprecated("Deprecated in Java")
    override fun getOpacity() = PixelFormat.TRANSLUCENT

    private companion object {
        val NESTED = Any()
    }
}
