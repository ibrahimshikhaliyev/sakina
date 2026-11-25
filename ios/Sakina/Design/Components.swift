import SwiftUI

// The building blocks of the Night & Gold screens, matching the Android app's look: frosted glass cards over the
// night sky, gold buttons with dark text, serif numbers and titles, small gold capitals for section labels.

// MARK: Glass

/// A frosted glass card: the sky blurred behind it, a faint tint, and a thin light edge brighter at the top.
/// On the light themes, a plain card with a hairline border.
struct GlassBackground: View {
    @Environment(\.palette) private var palette
    var cornerRadius: CGFloat = 26
    /// Tinted with the accent (the open tab, a "now" tile).
    var highlight = false

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        if palette.dark {
            shape
                .fill(.ultraThinMaterial)
                .overlay(shape.fill(palette.colors.card.opacity(0.42)))
                .overlay(highlight ? shape.fill(palette.colors.accent.opacity(0.10)) : nil)
                .overlay(shape.strokeBorder(
                    LinearGradient(colors: [.white.opacity(highlight ? 0.26 : 0.16), .white.opacity(0.04)],
                                   startPoint: .top, endPoint: .bottom), lineWidth: 1))
        } else {
            shape
                .fill(highlight ? palette.colors.soft : palette.colors.card)
                .overlay(shape.strokeBorder(palette.colors.divider, lineWidth: 1))
                .shadow(color: .black.opacity(0.04), radius: 8, y: 2)
        }
    }
}

extension View {
    /// Pads the content and puts it on a glass card.
    func glassCard(padding: CGFloat = 18, cornerRadius: CGFloat = 26, highlight: Bool = false) -> some View {
        self.padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(GlassBackground(cornerRadius: cornerRadius, highlight: highlight))
    }
}

// MARK: Text

/// Small letter-spaced capitals in the accent colour: section labels, the weekday over the date.
struct CapsLabel: View {
    @Environment(\.palette) private var palette
    let text: String
    var color: Color?
    var size: CGFloat = 11.5

    init(_ text: String, color: Color? = nil, size: CGFloat = 11.5) {
        self.text = text
        self.color = color
        self.size = size
    }

    var body: some View {
        Text(text.uppercased(with: Store.shared.language.locale))
            .font(.system(size: size, weight: .semibold))
            .tracking(1.6)
            .foregroundStyle(color ?? palette.bright)
            .lineLimit(1)
    }
}

extension Font {
    /// The serif of titles and big numbers.
    static func display(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }

    /// Amiri for Arabic. Amiri's letters are smaller than the system Arabic at the same size (its tall vowel marks
    /// take the room), so sizes are scaled up by 1.12, as on Android.
    static func arabic(_ size: CGFloat) -> Font { .custom("Amiri", size: size * 1.12) }
}

/// Arabic text in Amiri, right to left, centred, with room for the vowel marks.
struct ArabicText: View {
    let text: String
    var size: CGFloat = 28
    var color: Color?
    var alignment: TextAlignment = .center

    init(_ text: String, size: CGFloat = 28, color: Color? = nil, alignment: TextAlignment = .center) {
        self.text = text
        self.size = size
        self.color = color
        self.alignment = alignment
    }

    var body: some View {
        Text(text)
            .font(.arabic(size))
            .foregroundStyle(color ?? .primary)
            .multilineTextAlignment(alignment)
            .lineSpacing(size * 0.25)
            .padding(.vertical, 4)
            .environment(\.layoutDirection, .rightToLeft)
            .fixedSize(horizontal: false, vertical: true)
    }
}

// MARK: Buttons

/// The gold main button (dark text) or the quiet glass one.
struct PillButtonStyle: ButtonStyle {
    @Environment(\.palette) private var palette
    @Environment(\.isEnabled) private var isEnabled
    var primary = true
    var height: CGFloat = 50

    func makeBody(configuration: Configuration) -> some View {
        let c = palette.colors
        let shape = RoundedRectangle(cornerRadius: 15, style: .continuous)
        configuration.label
            .font(.system(size: 16, weight: .semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity, minHeight: height)
            .foregroundStyle(primary ? c.onButton : (palette.dark ? c.text : c.accent))
            .background {
                if primary {
                    shape.fill(LinearGradient(colors: [c.button.mix(.white, 0.16), c.button.mix(.black, 0.06)],
                                              startPoint: .top, endPoint: .bottom))
                        .overlay(shape.strokeBorder(.white.opacity(0.25), lineWidth: 1))
                        .shadow(color: c.button.opacity(palette.dark ? 0.25 : 0.15), radius: 10, y: 3)
                } else if palette.dark {
                    shape.fill(.white.opacity(0.06)).overlay(shape.strokeBorder(.white.opacity(0.12), lineWidth: 1))
                } else {
                    shape.fill(c.soft)
                }
            }
            .opacity(isEnabled ? (configuration.isPressed ? 0.8 : 1) : 0.45)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == PillButtonStyle {
    static var gold: PillButtonStyle { PillButtonStyle(primary: true) }
    static var glass: PillButtonStyle { PillButtonStyle(primary: false) }
}

// MARK: Small pieces

/// An icon on a small rounded glass square (the bell beside the next reminder, a list's icon).
struct IconTile: View {
    @Environment(\.palette) private var palette
    let symbol: String
    var size: CGFloat = 40

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: size * 0.45, weight: .regular))
            .foregroundStyle(palette.bright)
            .frame(width: size, height: size)
            .background(RoundedRectangle(cornerRadius: size * 0.32, style: .continuous)
                .fill(palette.dark ? Color.white.opacity(0.07) : palette.colors.soft))
            .overlay(RoundedRectangle(cornerRadius: size * 0.32, style: .continuous)
                .strokeBorder(.white.opacity(palette.dark ? 0.08 : 0), lineWidth: 1))
    }
}

/// A small pill: "Now" filled with gold, "Done" outlined.
struct Badge: View {
    @Environment(\.palette) private var palette
    let text: String
    var filled = true

    var body: some View {
        Text(text.uppercased(with: Store.shared.language.locale))
            .font(.system(size: 10, weight: .bold))
            .tracking(0.8)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .foregroundStyle(filled ? palette.colors.onButton : palette.bright)
            .background(Capsule().fill(filled ? palette.colors.button : .clear))
            .overlay(Capsule().strokeBorder(filled ? .clear : palette.bright.opacity(0.6), lineWidth: 1))
    }
}

/// A ring that fills clockwise from the top: a faint track and a gold arc with a round end.
struct ProgressRing: View {
    @Environment(\.palette) private var palette
    /// 0…1 (more than 1 shows full).
    var fraction: Double
    var lineWidth: CGFloat = 10
    /// Gold for things completed, otherwise the accent.
    var gold = true

    var body: some View {
        let color = gold ? palette.gold : palette.colors.accent
        ZStack {
            Circle().stroke(palette.dark ? Color.white.opacity(0.08) : palette.colors.soft, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: min(max(fraction, 0), 1))
                .stroke(AngularGradient(colors: [color.mix(.black, 0.12), color.mix(.white, 0.2), color],
                                        center: .center, startAngle: .degrees(0), endAngle: .degrees(360)),
                        style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .shadow(color: color.opacity(palette.dark ? 0.35 : 0), radius: 8)
        }
        .padding(lineWidth / 2)
    }
}

/// A thin rounded progress bar: a faint track and an accent fill.
struct ThinBar: View {
    @Environment(\.palette) private var palette
    var fraction: Double
    var height: CGFloat = 4

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(palette.hairline)
                Capsule()
                    .fill(LinearGradient(colors: [palette.colors.accent.mix(.black, 0.18), palette.colors.accent.mix(.white, 0.25)],
                                         startPoint: .leading, endPoint: .trailing))
                    .frame(width: max(proxy.size.width * min(max(fraction, 0), 1), fraction > 0 ? height : 0))
            }
        }
        .frame(height: height)
    }
}

/// A page's big title in the serif, with an optional small capitals line above it.
struct PageTitle: View {
    @Environment(\.palette) private var palette
    let title: String
    var caption: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let caption { CapsLabel(caption) }
            Text(title)
                .font(.display(32))
                .foregroundStyle(palette.colors.text)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// A row that opens something: an icon tile, a title and a line under it, and a chevron.
struct LinkRow: View {
    @Environment(\.palette) private var palette
    let symbol: String
    let title: String
    var subtitle: String?
    var badge: String?

    var body: some View {
        HStack(spacing: 12) {
            IconTile(symbol: symbol, size: 38)
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 8) {
                    Text(title).font(.system(size: 15.5, weight: .semibold)).foregroundStyle(palette.colors.text)
                        .lineLimit(1)
                    if let badge { Badge(text: badge) }
                }
                if let subtitle {
                    Text(subtitle).font(.system(size: 13)).foregroundStyle(palette.colors.secondary).lineLimit(2)
                }
            }
            Spacer(minLength: 8)
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(palette.colors.secondary.opacity(0.7))
        }
        .contentShape(Rectangle())
    }
}

/// The scrolling page every tab uses: the night sky behind, the content in a column with room for the tab bar.
struct PageScroll<Content: View>: View {
    @EnvironmentObject private var store: Store
    @ViewBuilder var content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                content
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)
            .padding(.bottom, 110) // the floating tab bar
        }
        .scrollIndicators(.hidden)
        .defaultScrollAnchor(LaunchOptions.scrollToBottom ? .bottom : .top)
        .background(NightSky(moonDay: Hijri.today(offsetDays: store.hijriOffset).day))
    }
}
