import SwiftUI

/// The colour themes in Settings → Appearance, the same eight as the Android app. All are calm (muted, no
/// red/orange) and every text colour meets WCAG AA contrast (white on fill ≥ 5.4:1, accent and gold text ≥ 4.5:1,
/// body text ≥ 7:1). The raw values are Android's names, so a saved choice reads the same.
enum AppTheme: String, CaseIterable, Identifiable {
    // Light or dark with the phone (the first row in Settings):
    case sage = "SAGE", sea = "SEA", sand = "SAND", sky = "SKY"
    // Always dark, a night sky behind glass (the second row):
    case night = "NIGHT", emerald = "EMERALD", dusk = "DUSK", moon = "MOON"

    var id: String { rawValue }

    func displayName(_ language: TranslationLanguage) -> String {
        switch self {
        case .sage: return language.pick("Sage", "Шалфей", "Adaçayı", "Adaçayı")
        case .sea: return language.pick("Sea", "Море", "Dəniz", "Deniz")
        case .sand: return language.pick("Sand", "Песок", "Qum", "Kum")
        case .sky: return language.pick("Sky", "Небо", "Səma", "Gökyüzü")
        case .night: return language.pick("Night", "Ночь", "Gecə", "Gece")
        case .emerald: return language.pick("Emerald", "Изумруд", "Zümrüd", "Zümrüt")
        case .dusk: return language.pick("Dusk", "Сумерки", "Alatoran", "Alacakaranlık")
        case .moon: return language.pick("Moon", "Луна", "Ay", "Ay")
        }
    }

    /// Night, Emerald, Dusk and Moon are always dark; the others follow the phone's light/dark setting.
    var alwaysDark: Bool {
        switch self {
        case .night, .emerald, .dusk, .moon: return true
        default: return false
        }
    }

    /// The colours for this theme, in dark mode when `dark` (ignored by the always-dark themes).
    func colors(dark: Bool) -> ThemeColors {
        switch self {
        case .sage: return dark ? Themes.sageDark : Themes.sageLight
        case .sea: return dark ? Themes.seaDark : Themes.seaLight
        case .sand: return dark ? Themes.sandDark : Themes.sandLight
        case .sky: return dark ? Themes.skyDark : Themes.skyLight
        case .night: return Themes.night
        case .emerald: return Themes.emerald
        case .dusk: return Themes.dusk
        case .moon: return Themes.moon
        }
    }
}

/// One theme in light or dark mode.
struct ThemeColors: Equatable {
    /// Filled buttons and highlights, with white text on top.
    let fill: Color
    /// Green (or theme) text, icons, rings and bars.
    let accent: Color
    let page: Color
    let card: Color
    let text: Color
    let secondary: Color
    let divider: Color
    /// Soft backgrounds: secondary buttons, the empty part of rings and bars.
    let soft: Color
    /// Only for things completed: the daily goal, a finished tasbih or adhkar.
    let gold: Color
    /// Main buttons inside the app (notifications keep `fill` with white text).
    var button: Color
    var onButton: Color = .white
    /// The night sky behind the screens: the glow from the top, the wash of colour on the left and the one on the
    /// right. nil: tints of the accent and gold.
    var sky: [Color]?
    /// Leaves and bars for days below the goal, when the accent is itself gold (nil: the accent).
    var leaf: Color?
    /// Always-dark themes draw the night sky with frosted-glass cards.
    var isNight = false

    init(fill: Color, accent: Color, page: Color, card: Color, text: Color, secondary: Color, divider: Color,
         soft: Color, gold: Color, button: Color? = nil, onButton: Color = .white, sky: [Color]? = nil,
         leaf: Color? = nil, isNight: Bool = false) {
        self.fill = fill
        self.accent = accent
        self.page = page
        self.card = card
        self.text = text
        self.secondary = secondary
        self.divider = divider
        self.soft = soft
        self.gold = gold
        self.button = button ?? fill
        self.onButton = onButton
        self.sky = sky
        self.leaf = leaf
        self.isNight = isNight
    }
}

extension Color {
    /// A colour from "RRGGBB".
    init(hex: String, alpha: Double = 1) {
        let v = UInt32(hex, radix: 16) ?? 0
        self.init(.sRGB, red: Double(v >> 16 & 0xFF) / 255, green: Double(v >> 8 & 0xFF) / 255,
                  blue: Double(v & 0xFF) / 255, opacity: alpha)
    }

    /// A colour from Android's ARGB parts (alpha 0–255).
    init(a: Int, r: Int, g: Int, b: Int) {
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: Double(a) / 255)
    }
}

/// The colour values, copied from the Android app's Themes.kt.
enum Themes {
    private static func colors(_ fill: String, _ accent: String, _ page: String, _ card: String, _ text: String,
                               _ secondary: String, _ divider: String, _ soft: String, _ gold: String) -> ThemeColors {
        ThemeColors(fill: Color(hex: fill), accent: Color(hex: accent), page: Color(hex: page), card: Color(hex: card),
                    text: Color(hex: text), secondary: Color(hex: secondary), divider: Color(hex: divider),
                    soft: Color(hex: soft), gold: Color(hex: gold))
    }

    static let sageLight = colors("2E7560", "2E7560", "F5F3EE", "FFFDF9", "1F2623", "68716D", "E7E3DB", "E3EEE8", "8F6B25")
    static let sageDark = colors("2E7560", "86C7AA", "0F1412", "1A211E", "E6EBE8", "98A29D", "29312D", "1D3329", "D2B36E")
    static let seaLight = colors("216E7A", "216E7A", "F1F5F6", "FBFDFD", "1B2629", "5D6F75", "DCE6E8", "DCEDF0", "8F6B25")
    static let seaDark = colors("216E7A", "7DC4CE", "0D1417", "172124", "E3ECEE", "92A4A9", "25343A", "173439", "D2B36E")
    static let sandLight = colors("5B6834", "5B6834", "F4EEE3", "FBF8F1", "2B271F", "6E6759", "E6DDCC", "EAE8D6", "8A6524")
    static let sandDark = colors("5B6834", "C2C98F", "16130E", "211D16", "EEE8DC", "A89F8F", "352F24", "2D2E1D", "D8B66A")
    // Sky: dusty blue and pearl white.
    static let skyLight = colors("3F5E8C", "3F5E8C", "F2F4F8", "FBFCFE", "1D2330", "626B7C", "E0E5EE", "E2E9F4", "8F6B25")
    static let skyDark = colors("3F5E8C", "9DB8E0", "0D1118", "171D27", "E5EAF2", "9AA4B5", "262E3B", "1B2638", "D2B36E")

    // Night & Gold: near-black navy, glowing gold, gold buttons with dark text. Indigo and teal in the sky.
    static let night = ThemeColors(
        fill: Color(hex: "34508A"), accent: Color(hex: "E8C77A"), page: Color(hex: "080C18"), card: Color(hex: "121A2D"),
        text: Color(hex: "EEF0F6"), secondary: Color(hex: "A0A8BC"), divider: Color(hex: "232C44"),
        soft: Color(hex: "1C2540"), gold: Color(hex: "F0D592"), button: Color(hex: "E4C075"), onButton: Color(hex: "1A1408"),
        sky: [Color(a: 110, r: 70, g: 92, b: 170), Color(a: 70, r: 96, g: 74, b: 200), Color(a: 56, r: 36, g: 130, b: 152)],
        leaf: Color(hex: "7FA79F"), isNight: true)
    // Emerald: a deep green night with gold, like the green and gold of old Qur'an bindings.
    static let emerald = ThemeColors(
        fill: Color(hex: "1E6A52"), accent: Color(hex: "E6C87E"), page: Color(hex: "06120E"), card: Color(hex: "0F221A"),
        text: Color(hex: "ECF3EF"), secondary: Color(hex: "9DB3A8"), divider: Color(hex: "1E3A2F"),
        soft: Color(hex: "16332A"), gold: Color(hex: "F0D592"), button: Color(hex: "E2C074"), onButton: Color(hex: "15120A"),
        sky: [Color(a: 100, r: 36, g: 120, b: 88), Color(a: 66, r: 30, g: 118, b: 98), Color(a: 50, r: 24, g: 96, b: 120)],
        leaf: Color(hex: "7DB89D"), isNight: true)
    // Dusk: violet twilight with soft lavender buttons; gold stays for things completed.
    static let dusk = ThemeColors(
        fill: Color(hex: "5A4AA0"), accent: Color(hex: "C7B8F5"), page: Color(hex: "0C0A16"), card: Color(hex: "19142C"),
        text: Color(hex: "EFECF7"), secondary: Color(hex: "ABA4C2"), divider: Color(hex: "2B2444"),
        soft: Color(hex: "241D3E"), gold: Color(hex: "EBCF8C"), button: Color(hex: "C4B3F3"), onButton: Color(hex: "19122E"),
        sky: [Color(a: 110, r: 98, g: 70, b: 170), Color(a: 72, r: 132, g: 76, b: 182), Color(a: 56, r: 62, g: 86, b: 172)],
        isNight: true)
    // Moon: a blue-black night with silver; gold stays for things completed.
    static let moon = ThemeColors(
        fill: Color(hex: "3D5A80"), accent: Color(hex: "CCD7E8"), page: Color(hex: "080B11"), card: Color(hex: "131924"),
        text: Color(hex: "EEF1F6"), secondary: Color(hex: "A3ABBA"), divider: Color(hex: "232B3A"),
        soft: Color(hex: "1B2333"), gold: Color(hex: "F0D592"), button: Color(hex: "D4DDEA"), onButton: Color(hex: "121722"),
        sky: [Color(a: 96, r: 120, g: 140, b: 184), Color(a: 54, r: 74, g: 94, b: 156), Color(a: 46, r: 90, g: 122, b: 164)],
        isNight: true)
}
