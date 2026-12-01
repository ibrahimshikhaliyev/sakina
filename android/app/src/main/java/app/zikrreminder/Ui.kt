package app.zikrreminder

import android.app.Activity
import android.content.Context
import android.content.res.ColorStateList
import android.content.res.Configuration
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.ColorDrawable
import android.graphics.drawable.GradientDrawable
import android.graphics.drawable.InsetDrawable
import android.graphics.drawable.RippleDrawable
import android.os.Build
import android.util.TypedValue
import android.view.Gravity
import android.view.View
import android.view.ViewGroup
import android.view.Window
import android.widget.FrameLayout
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.Switch
import android.widget.TextView

// Small helpers for building the screens in code (no XML layouts, no extra libraries).
// The look is "Night & Gold": frosted glass cards over a night sky (Glass.kt), gold buttons, a serif face for big numbers.

/**
 * The current theme's colours (Settings → Appearance; see Themes.kt), in light or dark mode as the phone is set.
 * Default theme Night: near-black navy with glowing gold.
 */
object Palette {
    private fun Context.isDarkMode() =
        (resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK) == Configuration.UI_MODE_NIGHT_YES

    /** True when the screens are dark (the Night theme, or any theme in the phone's dark mode). */
    fun isDark(c: Context): Boolean = Store(c).appTheme.alwaysDark || c.isDarkMode()

    fun colors(c: Context): ThemeColors {
        val theme = Store(c).appTheme
        return Themes.colors(theme, theme.alwaysDark || c.isDarkMode())
    }

    /** Filled widgets and notifications, with white text on top. */
    fun green(c: Context) = colors(c).fill
    /** Theme-coloured text, icons, rings and bars (gold in Night). */
    fun accent(c: Context) = colors(c).accent
    fun page(c: Context) = colors(c).page
    fun card(c: Context) = colors(c).card
    fun text(c: Context) = colors(c).text
    fun secondary(c: Context) = colors(c).secondary
    fun divider(c: Context) = colors(c).divider
    fun greenSoft(c: Context) = colors(c).soft
    /** Used sparingly, for things completed: the daily goal, a finished tasbih or adhkar. */
    fun gold(c: Context) = colors(c).gold
    /** Main buttons in the app, and the text on them. */
    fun button(c: Context) = colors(c).button
    fun onButton(c: Context) = colors(c).onButton

    /** The thin edge around cards and outlined buttons. */
    fun hairline(c: Context): Int = if (isDark(c)) Color.argb(26, 255, 255, 255) else colors(c).divider

    /**
     * Leaves and bars for days with zikr below the goal. In Night and Emerald the accent is itself gold, so there
     * they're a soft teal or mint and only goal days are gold.
     */
    fun leaf(c: Context): Int = colors(c).leaf ?: accent(c)

    /** A see-through tint of the accent, behind icons and the selected tab. */
    fun accentTint(c: Context, alpha: Float = 0.14f): Int = withAlpha(accent(c), alpha)

    /**
     * Gold for shapes (rings, leaves, the moon, sparkles). In light mode the text gold is deep enough to read
     * but looks brown on a leaf, so shapes use a brighter gold, #B08A3E (3.2:1 against the card, enough for graphics).
     */
    fun goldShape(c: Context): Int {
        if (isDark(c)) return colors(c).gold
        return Color.parseColor("#B08A3E")
    }
}

const val MATCH = ViewGroup.LayoutParams.MATCH_PARENT
const val WRAP = ViewGroup.LayoutParams.WRAP_CONTENT

fun Context.dp(value: Int): Int = (value * resources.displayMetrics.density).toInt()
fun Context.dpf(value: Float): Float = value * resources.displayMetrics.density

fun withAlpha(color: Int, alpha: Float): Int =
    Color.argb((alpha.coerceIn(0f, 1f) * 255).toInt(), Color.red(color), Color.green(color), Color.blue(color))

/** [a] mixed with [b]: t = 0 is all [a], 1 is all [b]. */
fun blend(a: Int, b: Int, t: Float): Int {
    fun mix(x: Int, y: Int) = (x + (y - x) * t).toInt()
    return Color.argb(mix(Color.alpha(a), Color.alpha(b)), mix(Color.red(a), Color.red(b)), mix(Color.green(a), Color.green(b)), mix(Color.blue(a), Color.blue(b)))
}

/** The display face for big numbers and titles (the phone's serif, Noto Serif on most). */
val Context.serif: Typeface get() = Typeface.create(Typeface.SERIF, 500, false)

/**
 * Amiri (res/font/amiri.ttf), a classical Naskh typeface in the style of old Qur'an printing, for every Arabic text.
 * SIL Open Font License, copy in assets/licenses/Amiri-OFL.txt.
 */
object ArabicFont {
    /**
     * Amiri's letters are smaller than the phone's Arabic at the same size (its tall vowel marks take the room),
     * so Arabic sizes are scaled up by this much.
     */
    const val SCALE = 1.12f
    private var face: Typeface? = null

    fun face(context: Context): Typeface =
        face ?: runCatching { context.applicationContext.resources.getFont(R.font.amiri) }.getOrDefault(Typeface.SERIF).also { face = it }
}

val Context.arabicFace: Typeface get() = ArabicFont.face(this)

/** Arabic text in Amiri, right to left: centred, or along the right edge with [center] false. */
fun Context.arabic(text: CharSequence, sizeSp: Float, color: Int = Palette.text(this), center: Boolean = true): TextView =
    label(text, sizeSp * ArabicFont.SCALE, color).apply {
        typeface = arabicFace
        textDirection = View.TEXT_DIRECTION_RTL
        gravity = if (center) Gravity.CENTER else Gravity.RIGHT
        includeFontPadding = false
        setLineSpacing(0f, 1.18f)
        // The vowel marks reach above and below the line; a little padding keeps them from being clipped.
        setPadding(0, dp(6), 0, dp(4))
    }

/** Sets LinearLayout params; margins are in dp. */
fun <T : View> T.lp(
    top: Int = 0, bottom: Int = 0, start: Int = 0, end: Int = 0,
    width: Int = MATCH, height: Int = WRAP, weight: Float = 0f,
): T {
    val c = context
    layoutParams = LinearLayout.LayoutParams(width, height, weight).apply {
        topMargin = c.dp(top)
        bottomMargin = c.dp(bottom)
        marginStart = c.dp(start)
        marginEnd = c.dp(end)
    }
    return this
}

/** FrameLayout params; size and margins in px (use dp()). */
fun <T : View> T.flp(width: Int = MATCH, height: Int = MATCH, gravity: Int = Gravity.NO_GRAVITY): T {
    layoutParams = FrameLayout.LayoutParams(width, height, gravity)
    return this
}

fun Context.label(
    text: CharSequence, sizeSp: Float = 16f, color: Int = Palette.text(this), bold: Boolean = false,
): TextView = TextView(this).apply {
    this.text = text
    setTextSize(TypedValue.COMPLEX_UNIT_SP, sizeSp)
    setTextColor(color)
    if (bold) setTypeface(typeface, Typeface.BOLD)
}

/** Upper case in the app's language, so a Turkish or Azerbaijani i becomes İ, not I. */
fun Context.upper(text: String): String = text.uppercase(Store(this).translationLanguage.locale)

/** Small capitals with wide letter spacing, for labels above things ("PRAYER · MOSCOW"). */
fun Context.caps(text: String, color: Int = Palette.secondary(this), sizeSp: Float = 11.5f): TextView =
    label(upper(text), sizeSp, color, bold = true).apply { letterSpacing = 0.14f }

/** Big serif text: titles and numbers. */
fun Context.display(text: CharSequence, sizeSp: Float, color: Int = Palette.text(this)): TextView =
    label(text, sizeSp, color).apply { typeface = serif; includeFontPadding = false }

fun Context.vertical(): LinearLayout = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL }

fun Context.horizontal(): LinearLayout = LinearLayout(this).apply {
    orientation = LinearLayout.HORIZONTAL
    gravity = Gravity.CENTER_VERTICAL
}

/** A tinted stroke icon (the ic_ui_… drawables). */
fun Context.icon(res: Int, sizeDp: Int = 20, color: Int = Palette.accent(this)): ImageView = ImageView(this).apply {
    setImageResource(res)
    imageTintList = ColorStateList.valueOf(color)
    layoutParams = LinearLayout.LayoutParams(dp(sizeDp), dp(sizeDp))
}

/** An icon on a soft rounded square of the accent colour. */
fun Context.iconTile(res: Int, sizeDp: Int = 38, iconDp: Int = 19, color: Int = Palette.accent(this), background: Int = Palette.accentTint(this, 0.13f)): View =
    FrameLayout(this).apply {
        this.background = GradientDrawable().apply { cornerRadius = dp(sizeDp * 12 / 38).toFloat(); setColor(background) }
        addView(icon(res, iconDp, color).flp(dp(iconDp), dp(iconDp), Gravity.CENTER))
        layoutParams = LinearLayout.LayoutParams(dp(sizeDp), dp(sizeDp))
    }

/** Lets the window draw behind the status and navigation bars (Android 15+ always does). */
fun Window.edgeToEdge(root: View) {
    if (Build.VERSION.SDK_INT >= 35) return
    if (Build.VERSION.SDK_INT >= 30) {
        @Suppress("DEPRECATION")
        setDecorFitsSystemWindows(false)
    } else {
        @Suppress("DEPRECATION")
        root.systemUiVisibility = View.SYSTEM_UI_FLAG_LAYOUT_STABLE or
            View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN or View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION
    }
}

/** Scrolling page that stays clear of the status bar and navigation bar. Returns the column to fill. */
fun Activity.setUpPage(): LinearLayout {
    val content = vertical().apply { setPadding(dp(18), 0, dp(18), dp(32)) }
    val scroll = ScrollView(this).apply {
        isVerticalScrollBarEnabled = false
        addView(content)
    }
    val root = GlassRoot(this).apply { addView(scroll, FrameLayout.LayoutParams(MATCH, MATCH)) }
    setContentView(root)
    window.setBackgroundDrawable(ColorDrawable(Palette.page(this)))
    window.edgeToEdge(root)
    window.systemBarsFor(this)
    scroll.setOnApplyWindowInsetsListener { view, insets ->
        @Suppress("DEPRECATION")
        view.setPadding(
            insets.systemWindowInsetLeft, insets.systemWindowInsetTop,
            insets.systemWindowInsetRight, insets.systemWindowInsetBottom,
        )
        insets
    }
    return content
}

fun Context.pageTitle(text: String): TextView =
    display(text, 34f).apply { letterSpacing = -0.01f }.lp(top = 30, bottom = 6, start = 6)

/** A section heading in small capitals, with the section's icon if given. */
fun Context.sectionTitle(text: String, icon: Int? = null): View {
    val title = caps(text)
    if (icon == null) return title.lp(top = 26, bottom = 2, start = 8)
    return horizontal().apply {
        addView(icon(icon, 15, Palette.accent(context)).apply { alpha = 0.9f })
        addView(title.lp(width = WRAP, start = 8))
    }.lp(top = 26, bottom = 2, start = 8)
}

/**
 * The glass look (see Glass.kt): frosted over the sky, a see-through tile inside another card, with a sheen and
 * an edge lit from above. [highlight] tints it with the accent (the thing to do now, the next prayer);
 * [accentEdge] only its edge.
 */
fun Context.glass(radiusDp: Int = 24, highlight: Boolean = false, accentEdge: Boolean = false): GlassDrawable =
    GlassDrawable(this, GlassDrawable.Kind.PANE, radiusDp.toFloat(), highlight, accentEdge)

/** A rounded glass card. */
fun Context.card(): LinearLayout = vertical().apply {
    background = glass()
    clipToOutline = true
}.lp(top = 12)

fun Context.ripple(): RippleDrawable {
    val color = if (Palette.isDark(this)) Color.argb(40, 255, 255, 255) else Color.argb(48, 128, 128, 128)
    return RippleDrawable(ColorStateList.valueOf(color), null, ColorDrawable(Color.WHITE))
}

/** The gold (theme-coloured) background of a main button: glossy on top, with a lit edge. A large radius makes it round. */
fun Context.buttonFill(radiusDp: Int = 16): GlassDrawable = GlassDrawable(this, GlassDrawable.Kind.GOLD, radiusDp.toFloat())

/** The see-through glass of a second button, with a lit edge. A large radius makes it round. */
fun Context.ghostFill(radiusDp: Int = 16, highlight: Boolean = false): GlassDrawable =
    GlassDrawable(this, GlassDrawable.Kind.GHOST, radiusDp.toFloat(), highlight)

/** A main button (gold with dark text in Night), or a quiet outlined one. */
fun Context.pillButton(text: String, primary: Boolean, onClick: () -> Unit): TextView {
    val dark = Palette.isDark(this)
    val textColor = when {
        primary -> Palette.onButton(this)
        dark -> Palette.text(this)
        else -> Palette.accent(this)
    }
    return label(text, 15f, textColor, bold = true).apply {
        gravity = Gravity.CENTER
        val shape = if (primary) buttonFill() else ghostFill()
        val rippleColor = if (primary) Color.argb(60, 255, 255, 255) else Color.argb(40, 255, 255, 255)
        background = RippleDrawable(ColorStateList.valueOf(rippleColor), shape, null)
        setPadding(dp(16), dp(14), dp(16), dp(14))
        setOnClickListener { onClick() }
    }
}

/** A round icon button (‹ › ↺ −1). [glow] fills it with the accent. */
fun Context.circleButton(res: Int, description: String, sizeDp: Int = 50, glow: Boolean = false, onClick: () -> Unit): FrameLayout =
    FrameLayout(this).apply {
        val fill = if (glow) buttonFill(sizeDp) else ghostFill(sizeDp)
        background = RippleDrawable(ColorStateList.valueOf(Color.argb(50, 255, 255, 255)), fill, null)
        val iconDp = (sizeDp * 21 / 50).coerceAtLeast(15)
        addView(icon(res, iconDp, if (glow) Palette.onButton(context) else Palette.text(context)).flp(dp(iconDp), dp(iconDp), Gravity.CENTER))
        contentDescription = description
        isClickable = true
        setOnClickListener { onClick() }
        layoutParams = LinearLayout.LayoutParams(dp(sizeDp), dp(sizeDp))
    }

/** A row of choices in a rounded box (icon and name each); the chosen one glows. */
fun Context.segmented(options: List<Pair<Int?, String>>, selected: Int, heightDp: Int = 42, onPick: (Int) -> Unit): LinearLayout =
    horizontal().apply {
        background = ghostFill(18)
        setPadding(dp(4), dp(4), dp(4), dp(4))
        val accent = Palette.accent(context)
        val on = if (Palette.isDark(context)) blend(accent, Color.WHITE, 0.25f) else accent
        val off = Palette.secondary(context)
        options.forEachIndexed { i, (res, text) ->
            val chosen = i == selected
            val cell = horizontal().apply {
                gravity = Gravity.CENTER
                if (chosen) background = ghostFill(14, highlight = true)
                if (res != null) addView(icon(res, 15, if (chosen) on else off))
                addView(label(text, 12.5f, if (chosen) on else off, bold = true).apply {
                    maxLines = 1
                    ellipsize = android.text.TextUtils.TruncateAt.END
                }.lp(width = WRAP, start = if (res != null) 5 else 0))
                isClickable = true
                isSelected = chosen
                contentDescription = text
                setOnClickListener { if (!chosen) onPick(i) }
            }
            addView(cell.lp(width = 0, height = dp(heightDp), weight = 1f, start = if (i > 0) 2 else 0))
        }
    }

/** A tappable row with a title, its current value underneath, and a chevron. */
fun Context.settingRow(title: String, value: String, onClick: () -> Unit): View = horizontal().apply {
    setPadding(dp(18), dp(13), dp(14), dp(13))
    background = ripple()
    addView(vertical().apply {
        addView(label(title, 15.5f))
        if (value.isNotEmpty()) addView(label(value, 13.5f, Palette.secondary(context)).lp(top = 2))
    }.lp(width = 0, weight = 1f, end = 10))
    addView(icon(R.drawable.ic_ui_right, 16, Palette.secondary(context)).apply { alpha = 0.7f })
    setOnClickListener { onClick() }
}

/** A switch in the theme's colours: a gold track with a dark knob when on (Night). */
fun Context.themedSwitch(checked: Boolean): Switch = Switch(this).apply {
    val dark = Palette.isDark(context)
    val states = arrayOf(intArrayOf(android.R.attr.state_checked), intArrayOf())
    trackDrawable = GradientDrawable().apply { cornerRadius = dp(14).toFloat(); setSize(dp(52), dp(28)); setColor(Color.WHITE) }
    thumbDrawable = InsetDrawable(GradientDrawable().apply { shape = GradientDrawable.OVAL; setSize(dp(22), dp(22)); setColor(Color.WHITE) }, dp(3))
    trackTintList = ColorStateList(states, intArrayOf(Palette.button(context), if (dark) Color.argb(40, 255, 255, 255) else Palette.divider(context)))
    thumbTintList = ColorStateList(states, intArrayOf(Palette.onButton(context), if (dark) Color.parseColor("#C9CFDC") else Color.WHITE))
    showText = false
    switchMinWidth = dp(52)
    isChecked = checked
}

fun Context.switchRow(title: String, checked: Boolean, summary: String? = null, onChange: (Boolean) -> Unit): View {
    val toggle = themedSwitch(checked).apply { setOnCheckedChangeListener { _, on -> onChange(on) } }
    val texts = vertical().apply {
        addView(label(title, 15.5f))
        if (summary != null) addView(label(summary, 13.5f, Palette.secondary(context)).lp(top = 2))
    }
    return horizontal().apply {
        setPadding(dp(18), dp(12), dp(14), dp(12))
        background = ripple()
        addView(texts.lp(width = 0, weight = 1f, end = 12))
        addView(toggle)
        setOnClickListener { toggle.toggle() }
    }
}

fun Context.divider(): View = View(this).apply {
    setBackgroundColor(Palette.hairline(context))
}.lp(height = 1, start = 18, end = 18)

/** A small rounded label: filled with the accent ("Now") or outlined ("Done"). */
fun Context.badge(text: String, filled: Boolean): TextView =
    caps(text, if (filled) Palette.onButton(this) else Palette.accent(this), 10f).apply {
        background = GradientDrawable().apply {
            cornerRadius = dp(99).toFloat()
            if (filled) setColor(Palette.button(context)) else setStroke(dp(1), withAlpha(Palette.accent(context), 0.5f))
        }
        setPadding(dp(9), dp(4), dp(9), dp(4))
    }

/** A thin progress bar in the accent (gold) colour. */
fun Context.thinBar(fraction: Float, heightDp: Int = 4): ThinBar =
    ThinBar(this).apply { this.fraction = fraction }.lp(height = dp(heightDp))

/** Status and navigation bar icons: light on the dark screens, dark on the light ones. */
fun Window.systemBarsFor(context: Context) {
    val dark = Palette.isDark(context)
    if (Build.VERSION.SDK_INT >= 30) {
        val light = android.view.WindowInsetsController.APPEARANCE_LIGHT_STATUS_BARS or android.view.WindowInsetsController.APPEARANCE_LIGHT_NAVIGATION_BARS
        insetsController?.setSystemBarsAppearance(if (dark) 0 else light, light)
    } else {
        @Suppress("DEPRECATION")
        decorView.systemUiVisibility = if (dark) {
            decorView.systemUiVisibility and (View.SYSTEM_UI_FLAG_LIGHT_STATUS_BAR or View.SYSTEM_UI_FLAG_LIGHT_NAVIGATION_BAR).inv()
        } else {
            decorView.systemUiVisibility or View.SYSTEM_UI_FLAG_LIGHT_STATUS_BAR or View.SYSTEM_UI_FLAG_LIGHT_NAVIGATION_BAR
        }
    }
}

/** A short vibration (widget taps, which otherwise give no feedback). */
fun Context.vibrate(ms: Long) {
    runCatching { vibrator().vibrate(android.os.VibrationEffect.createOneShot(ms, android.os.VibrationEffect.DEFAULT_AMPLITUDE)) }
}

/** Two quick ticks, unlike the single buzz of a count: "no", that tap wasn't counted. */
fun Context.vibrateNo() {
    runCatching { vibrator().vibrate(android.os.VibrationEffect.createWaveform(longArrayOf(0, 18, 80, 18), -1)) }
}

private fun Context.vibrator(): android.os.Vibrator =
    if (android.os.Build.VERSION.SDK_INT >= 31) {
        getSystemService(android.os.VibratorManager::class.java).defaultVibrator
    } else {
        @Suppress("DEPRECATION") getSystemService(android.os.Vibrator::class.java)
    }
