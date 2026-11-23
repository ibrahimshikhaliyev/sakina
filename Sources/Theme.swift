import AppKit
import SwiftUI

/// The colour themes in Settings → Appearance, the same four as the phone (android/…/Themes.kt), with the same values.
///
/// All are calm: muted, desaturated colours and warm neutrals, no red or orange, because saturated colours feel
/// urgent. Every text colour meets WCAG AA contrast (white on fill ≥ 5.4:1, accent and gold text ≥ 4.5:1,
/// body text ≥ 7:1). Gold is only for things completed, like the daily goal.
enum AppTheme: String, CaseIterable, Identifiable {
    case sage, sea, sand, night

    var id: String { rawValue }

    /// Night is dark even when the Mac is in light mode. The others follow the Mac.
    var alwaysDark: Bool { self == .night }

    func displayName(_ language: TranslationLanguage) -> String {
        switch (self, language) {
        case (.sage, .english): return "Sage"
        case (.sage, .russian): return "Шалфей"
        case (.sea, .english): return "Sea"
        case (.sea, .russian): return "Море"
        case (.sand, .english): return "Sand"
        case (.sand, .russian): return "Песок"
        case (.night, .english): return "Night"
        case (.night, .russian): return "Ночь"
        }
    }

    /// The theme's colours in light or dark mode (Night has only one set).
    func colors(dark: Bool) -> ThemeColors {
        switch self {
        case .sage: return dark ? .sageDark : .sageLight
        case .sea: return dark ? .seaDark : .seaLight
        case .sand: return dark ? .sandDark : .sandLight
        case .night: return .night
        }
    }
}

/// One theme in light or dark mode, as 0xRRGGBB values.
struct ThemeColors: Equatable {
    /// Filled buttons and highlights, with white text on top.
    let fill: UInt32
    /// Theme-coloured text, icons and ornaments on the page or card.
    let accent: UInt32
    let page: UInt32
    let card: UInt32
    let text: UInt32
    let secondary: UInt32
    let divider: UInt32
    /// Soft backgrounds: the unfilled Done button, the breathing circle.
    let soft: UInt32
    /// Only for things completed: the daily goal.
    let gold: UInt32

    // Same order and values as `colors(...)` in Themes.kt: fill, accent, page, card, text, secondary, divider, soft, gold.
    static let sageLight = ThemeColors(fill: 0x2E7560, accent: 0x2E7560, page: 0xF5F3EE, card: 0xFFFDF9, text: 0x1F2623, secondary: 0x68716D, divider: 0xE7E3DB, soft: 0xE3EEE8, gold: 0x8F6B25)
    static let sageDark = ThemeColors(fill: 0x2E7560, accent: 0x86C7AA, page: 0x0F1412, card: 0x1A211E, text: 0xE6EBE8, secondary: 0x98A29D, divider: 0x29312D, soft: 0x1D3329, gold: 0xD2B36E)
    static let seaLight = ThemeColors(fill: 0x216E7A, accent: 0x216E7A, page: 0xF1F5F6, card: 0xFBFDFD, text: 0x1B2629, secondary: 0x5D6F75, divider: 0xDCE6E8, soft: 0xDCEDF0, gold: 0x8F6B25)
    static let seaDark = ThemeColors(fill: 0x216E7A, accent: 0x7DC4CE, page: 0x0D1417, card: 0x172124, text: 0xE3ECEE, secondary: 0x92A4A9, divider: 0x25343A, soft: 0x173439, gold: 0xD2B36E)
    static let sandLight = ThemeColors(fill: 0x5B6834, accent: 0x5B6834, page: 0xF4EEE3, card: 0xFBF8F1, text: 0x2B271F, secondary: 0x6E6759, divider: 0xE6DDCC, soft: 0xEAE8D6, gold: 0x8A6524)
    static let sandDark = ThemeColors(fill: 0x5B6834, accent: 0xC2C98F, page: 0x16130E, card: 0x211D16, text: 0xEEE8DC, secondary: 0xA89F8F, divider: 0x352F24, soft: 0x2D2E1D, gold: 0xD8B66A)
    static let night = ThemeColors(fill: 0x34508A, accent: 0xD6B66E, page: 0x0B1020, card: 0x151C2E, text: 0xE6E9F1, secondary: 0x9AA3B7, divider: 0x252E45, soft: 0x1E2A45, gold: 0xEDCF85)
}

/// The colours of the chosen theme, for SwiftUI and AppKit.
///
/// Each colour is computed when it's read, from `Theme.current`, so views pick up a new theme the next time they
/// draw (the Settings window redraws straight away because `Store.appTheme` is `@Published`; the card on its next
/// appearance). Each one also follows the light/dark appearance of whatever it's drawn in.
enum Theme {
    /// The chosen theme. Set by `Store` (at launch and when it changes); only written on the main thread.
    nonisolated(unsafe) static var current: AppTheme = .sage

    /// For **fills with white text** on top: the Done button, the weekday chips, prominent buttons (`.tint`).
    static var primary: Color { color(\.fill, "fill") }
    /// For theme-coloured **text, icons and ornaments** on the window or card background.
    static var accent: Color { color(\.accent, "accent") }
    /// Soft background, e.g. the Done button before Mindful Done's 2 seconds are up.
    static var soft: Color { color(\.soft, "soft") }
    /// Sparingly, for completion and achievement (e.g. the daily goal reached).
    static var gold: Color { color(\.gold, "gold") }
    static var page: Color { color(\.page, "page") }
    static var card: Color { color(\.card, "card") }
    static var text: Color { color(\.text, "text") }
    static var secondary: Color { color(\.secondary, "secondary") }
    static var divider: Color { color(\.divider, "divider") }

    /// The AppKit version of a role, e.g. for Core Animation layers.
    static func nsColor(_ role: KeyPath<ThemeColors, UInt32>, _ name: String, theme: AppTheme = current) -> NSColor {
        // A distinct name per theme and role, so SwiftUI sees a different colour after the theme changes.
        NSColor(name: "zikr.\(theme.rawValue).\(name)") { appearance in
            let dark = theme.alwaysDark || appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
            return rgb(theme.colors(dark: dark)[keyPath: role])
        }
    }

    static func color(_ role: KeyPath<ThemeColors, UInt32>, _ name: String, theme: AppTheme = current) -> Color {
        Color(nsColor: nsColor(role, name, theme: theme))
    }

    /// Night makes the app's windows (and menu) dark; the other themes follow the Mac's appearance.
    @MainActor
    static func applyAppearance(_ theme: AppTheme) {
        NSApp.appearance = theme.alwaysDark ? NSAppearance(named: .darkAqua) : nil
    }

    static func rgb(_ hex: UInt32) -> NSColor {
        NSColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
                green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255,
                alpha: 1)
    }
}
