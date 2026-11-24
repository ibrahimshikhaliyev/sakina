package app.zikrreminder

import android.app.UiModeManager
import android.content.Context
import android.graphics.Color
import android.os.Build

/**
 * The colour themes in Settings → Appearance. All are calm (muted, no red/orange) and every text colour
 * meets WCAG AA contrast (white on fill ≥ 5.4:1, accent and gold text ≥ 4.5:1, body text ≥ 7:1).
 */
enum class AppTheme(
    val english: String,
    val russian: String,
    val azerbaijani: String,
    val turkish: String,
    val alwaysDark: Boolean = false,
) {
    // Light or dark with the phone (the first row in Settings):
    SAGE("Sage", "Шалфей", "Adaçayı", "Adaçayı"),
    SEA("Sea", "Море", "Dəniz", "Deniz"),
    SAND("Sand", "Песок", "Qum", "Kum"),
    SKY("Sky", "Небо", "Səma", "Gökyüzü"),
    // Always dark, a night sky behind glass (the second row):
    NIGHT("Night", "Ночь", "Gecə", "Gece", alwaysDark = true),
    EMERALD("Emerald", "Изумруд", "Zümrüd", "Zümrüt", alwaysDark = true),
    DUSK("Dusk", "Сумерки", "Alatoran", "Alacakaranlık", alwaysDark = true),
    MOON("Moon", "Луна", "Ay", "Ay", alwaysDark = true);

    fun displayName(language: TranslationLanguage) = language.pick(english, russian, azerbaijani, turkish)
}

/** One theme in light or dark mode. Colours are ARGB ints. */
class ThemeColors(
    /** Filled buttons and highlights, with white text on top. */
    val fill: Int,
    /** Green (or theme) text, icons, rings and bars. */
    val accent: Int,
    val page: Int,
    val card: Int,
    val text: Int,
    val secondary: Int,
    val divider: Int,
    /** Soft backgrounds: secondary buttons, the empty part of rings and bars. */
    val soft: Int,
    /** Only for things completed: the daily goal, a finished tasbih or adhkar. */
    val gold: Int,
    /** Main buttons inside the app (widgets and notifications keep [fill] with white text). */
    val button: Int = fill,
    val onButton: Int = Color.WHITE,
    /**
     * The night sky behind the screens: the glow from the top, the wash of colour on the left and the one on the
     * right, as ARGB. Null: tints of the accent and gold (see NightSky).
     */
    val sky: IntArray? = null,
    /** Leaves and bars for days below the goal, when the accent is itself gold (null: the accent). */
    val leaf: Int? = null,
)

object Themes {
    private fun c(hex: String) = Color.parseColor("#$hex")

    private fun colors(fill: String, accent: String, page: String, card: String, text: String, secondary: String, divider: String, soft: String, gold: String) =
        ThemeColors(c(fill), c(accent), c(page), c(card), c(text), c(secondary), c(divider), c(soft), c(gold))

    private val SAGE_LIGHT = colors("2E7560", "2E7560", "F5F3EE", "FFFDF9", "1F2623", "68716D", "E7E3DB", "E3EEE8", "8F6B25")
    private val SAGE_DARK = colors("2E7560", "86C7AA", "0F1412", "1A211E", "E6EBE8", "98A29D", "29312D", "1D3329", "D2B36E")
    private val SEA_LIGHT = colors("216E7A", "216E7A", "F1F5F6", "FBFDFD", "1B2629", "5D6F75", "DCE6E8", "DCEDF0", "8F6B25")
    private val SEA_DARK = colors("216E7A", "7DC4CE", "0D1417", "172124", "E3ECEE", "92A4A9", "25343A", "173439", "D2B36E")
    private val SAND_LIGHT = colors("5B6834", "5B6834", "F4EEE3", "FBF8F1", "2B271F", "6E6759", "E6DDCC", "EAE8D6", "8A6524")
    private val SAND_DARK = colors("5B6834", "C2C98F", "16130E", "211D16", "EEE8DC", "A89F8F", "352F24", "2D2E1D", "D8B66A")
    // Sky: dusty blue and pearl white.
    private val SKY_LIGHT = colors("3F5E8C", "3F5E8C", "F2F4F8", "FBFCFE", "1D2330", "626B7C", "E0E5EE", "E2E9F4", "8F6B25")
    private val SKY_DARK = colors("3F5E8C", "9DB8E0", "0D1118", "171D27", "E5EAF2", "9AA4B5", "262E3B", "1B2638", "D2B36E")

    // Night & Gold: near-black navy, glowing gold, gold buttons with dark text. Indigo and teal in the sky.
    private val NIGHT = ThemeColors(
        fill = c("34508A"), accent = c("E8C77A"), page = c("080C18"), card = c("121A2D"), text = c("EEF0F6"),
        secondary = c("A0A8BC"), divider = c("232C44"), soft = c("1C2540"), gold = c("F0D592"),
        button = c("E4C075"), onButton = c("1A1408"),
        sky = intArrayOf(Color.argb(110, 70, 92, 170), Color.argb(70, 96, 74, 200), Color.argb(56, 36, 130, 152)),
        leaf = c("7FA79F"),
    )
    // Emerald: a deep green night with gold, like the green and gold of old Qur'an bindings.
    private val EMERALD = ThemeColors(
        fill = c("1E6A52"), accent = c("E6C87E"), page = c("06120E"), card = c("0F221A"), text = c("ECF3EF"),
        secondary = c("9DB3A8"), divider = c("1E3A2F"), soft = c("16332A"), gold = c("F0D592"),
        button = c("E2C074"), onButton = c("15120A"),
        sky = intArrayOf(Color.argb(100, 36, 120, 88), Color.argb(66, 30, 118, 98), Color.argb(50, 24, 96, 120)),
        leaf = c("7DB89D"),
    )
    // Dusk: violet twilight with soft lavender buttons; gold stays for things completed.
    private val DUSK = ThemeColors(
        fill = c("5A4AA0"), accent = c("C7B8F5"), page = c("0C0A16"), card = c("19142C"), text = c("EFECF7"),
        secondary = c("ABA4C2"), divider = c("2B2444"), soft = c("241D3E"), gold = c("EBCF8C"),
        button = c("C4B3F3"), onButton = c("19122E"),
        sky = intArrayOf(Color.argb(110, 98, 70, 170), Color.argb(72, 132, 76, 182), Color.argb(56, 62, 86, 172)),
    )
    // Moon: a blue-black night with silver; gold stays for things completed.
    private val MOON = ThemeColors(
        fill = c("3D5A80"), accent = c("CCD7E8"), page = c("080B11"), card = c("131924"), text = c("EEF1F6"),
        secondary = c("A3ABBA"), divider = c("232B3A"), soft = c("1B2333"), gold = c("F0D592"),
        button = c("D4DDEA"), onButton = c("121722"),
        sky = intArrayOf(Color.argb(96, 120, 140, 184), Color.argb(54, 74, 94, 156), Color.argb(46, 90, 122, 164)),
    )

    fun colors(theme: AppTheme, dark: Boolean): ThemeColors = when (theme) {
        AppTheme.SAGE -> if (dark) SAGE_DARK else SAGE_LIGHT
        AppTheme.SEA -> if (dark) SEA_DARK else SEA_LIGHT
        AppTheme.SAND -> if (dark) SAND_DARK else SAND_LIGHT
        AppTheme.SKY -> if (dark) SKY_DARK else SKY_LIGHT
        AppTheme.NIGHT -> NIGHT
        AppTheme.EMERALD -> EMERALD
        AppTheme.DUSK -> DUSK
        AppTheme.MOON -> MOON
    }

    /**
     * Night, Emerald, Dusk and Moon are always dark: Android 12+ lets an app choose its own dark mode, so dialogs,
     * switches and the status bar match too. Other themes follow the phone's light/dark setting.
     */
    fun applyNightMode(context: Context, theme: AppTheme) {
        if (Build.VERSION.SDK_INT < 31) return
        val mode = if (theme.alwaysDark) UiModeManager.MODE_NIGHT_YES else UiModeManager.MODE_NIGHT_AUTO
        context.getSystemService(UiModeManager::class.java).setApplicationNightMode(mode)
    }
}
