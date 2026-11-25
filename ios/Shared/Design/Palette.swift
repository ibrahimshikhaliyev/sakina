import SwiftUI

/// The current theme's colours and whether the page is dark, for every view below the root.
struct Palette: Equatable {
    let theme: AppTheme
    let colors: ThemeColors
    let dark: Bool

    init(theme: AppTheme, systemDark: Bool) {
        self.theme = theme
        dark = theme.alwaysDark || systemDark
        colors = theme.colors(dark: dark)
    }

    /// Gold text: a little lighter in the dark so it glows (Android's `bright`).
    var bright: Color { dark ? colors.accent.mix(.white, 0.18) : colors.accent }
    /// Thin lines and empty tracks.
    var hairline: Color { dark ? .white.opacity(0.10) : colors.divider }
    /// Leaves and bars for days below the goal.
    var leaf: Color { colors.leaf ?? colors.accent }
    /// The gold for things completed (the goal ring, a finished tasbih).
    var gold: Color { colors.gold }
}

private struct PaletteKey: EnvironmentKey {
    static let defaultValue = Palette(theme: .night, systemDark: true)
}

extension EnvironmentValues {
    var palette: Palette {
        get { self[PaletteKey.self] }
        set { self[PaletteKey.self] = newValue }
    }
}

extension Color {
    /// This colour mixed with `other` by `t` (0 = this, 1 = other), in sRGB.
    func mix(_ other: Color, _ t: Double) -> Color {
        let a = UIColor(self), b = UIColor(other)
        var (r1, g1, b1, a1): (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 0)
        var (r2, g2, b2, a2): (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 0)
        a.getRed(&r1, green: &g1, blue: &b1, alpha: &a1)
        b.getRed(&r2, green: &g2, blue: &b2, alpha: &a2)
        let t = CGFloat(t)
        return Color(.sRGB, red: Double(r1 + (r2 - r1) * t), green: Double(g1 + (g2 - g1) * t),
                     blue: Double(b1 + (b2 - b1) * t), opacity: Double(a1 + (a2 - a1) * t))
    }
}

/// Puts the theme chosen in Settings into the environment, with the matching light/dark mode and accent.
struct Themed: ViewModifier {
    @EnvironmentObject private var store: Store
    @Environment(\.colorScheme) private var scheme

    func body(content: Content) -> some View {
        let palette = Palette(theme: store.appTheme, systemDark: scheme == .dark)
        content
            .environment(\.palette, palette)
            .tint(palette.colors.accent)
            .preferredColorScheme(store.appTheme.alwaysDark ? .dark : nil)
    }
}

extension View {
    func themed() -> some View { modifier(Themed()) }
}
