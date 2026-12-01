import SwiftUI
import WidgetKit

// What the widget faces are built from, in the Night & Gold look: the night sky behind, gold buttons with dark
// text, serif numbers. Everything is drawn in fixed sizes, because a widget's own size is fixed.

/// Behind every widget: on the dark themes the night sky (the page colour, the theme's glow from the top and its
/// two washes of colour, a few stars); on the light themes the card colour.
struct WidgetBackdrop: View {
    @Environment(\.palette) private var palette

    // x and y as shares of the widget, size in points, brightness.
    private static let stars: [(x: Double, y: Double, size: Double, alpha: Double)] = [
        (0.09, 0.14, 1.6, 0.5), (0.30, 0.07, 1.2, 0.38), (0.52, 0.19, 1.4, 0.3), (0.71, 0.08, 1.6, 0.45),
        (0.90, 0.24, 1.2, 0.35), (0.17, 0.44, 1.0, 0.24), (0.83, 0.55, 1.0, 0.2), (0.40, 0.90, 1.0, 0.16),
        (0.62, 0.74, 1.0, 0.18), (0.06, 0.80, 1.2, 0.2),
    ]

    var body: some View {
        let c = palette.colors
        if c.isNight {
            let sky = c.sky ?? [c.accent.opacity(0.3), c.accent.opacity(0.2), c.gold.opacity(0.15)]
            GeometryReader { proxy in
                let w = proxy.size.width, h = proxy.size.height
                ZStack {
                    c.page
                    RadialGradient(colors: [sky[0], sky[0].opacity(0)], center: UnitPoint(x: 0.5, y: -0.15),
                                   startRadius: 0, endRadius: max(w, h) * 0.85)
                    RadialGradient(colors: [sky[1], sky[1].opacity(0)], center: UnitPoint(x: -0.1, y: 0.75),
                                   startRadius: 0, endRadius: max(w, h) * 0.6)
                    RadialGradient(colors: [sky[2], sky[2].opacity(0)], center: UnitPoint(x: 1.1, y: 0.9),
                                   startRadius: 0, endRadius: max(w, h) * 0.6)
                    ForEach(0..<Self.stars.count, id: \.self) { i in
                        let star = Self.stars[i]
                        Circle().fill(.white.opacity(star.alpha))
                            .frame(width: star.size, height: star.size)
                            .position(x: star.x * w, y: star.y * h)
                    }
                }
            }
        } else {
            LinearGradient(colors: [c.card, c.card.mix(c.soft, 0.55)], startPoint: .top, endPoint: .bottom)
        }
    }
}

/// A button's face: gold with dark text, or the quiet glass one. On a tinted Home Screen iOS paints every colour
/// the same, so there the fill is thinned to keep the words readable.
struct WidgetPill: View {
    @Environment(\.palette) private var palette
    @Environment(\.widgetRenderingMode) private var mode
    let text: String
    var primary = true
    var height: CGFloat = 32

    var body: some View {
        let c = palette.colors
        let shape = RoundedRectangle(cornerRadius: height * 0.42, style: .continuous)
        let solid = primary && mode == .fullColor
        Text(text)
            .font(.system(size: 14, weight: .semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.75)
            .padding(.horizontal, 10)
            .frame(maxWidth: .infinity, minHeight: height)
            .foregroundStyle(solid ? c.onButton : (palette.dark ? c.text : c.accent))
            .background {
                if solid {
                    shape.fill(LinearGradient(colors: [c.button.mix(.white, 0.16), c.button.mix(.black, 0.06)],
                                              startPoint: .top, endPoint: .bottom))
                } else if palette.dark || mode != .fullColor {
                    shape.fill(.white.opacity(0.08)).overlay(shape.strokeBorder(.white.opacity(0.14), lineWidth: 1))
                } else {
                    shape.fill(c.soft)
                }
            }
            .widgetAccentable(primary)
    }
}

/// A round gold button face with something on it (the Done tick, today's count).
struct WidgetGoldCircle<Content: View>: View {
    @Environment(\.palette) private var palette
    @Environment(\.widgetRenderingMode) private var mode
    /// A small dot at the top right: a reminder is waiting.
    var dot = false
    @ViewBuilder var content: Content

    var body: some View {
        let c = palette.colors
        let solid = mode == .fullColor
        ZStack {
            if solid {
                Circle().fill(LinearGradient(colors: [c.button.mix(.white, 0.2), c.button.mix(.black, 0.08)],
                                             startPoint: .top, endPoint: .bottom))
                    .overlay(Circle().strokeBorder(.white.opacity(0.28), lineWidth: 1))
                    .shadow(color: c.button.opacity(palette.dark ? 0.35 : 0.2), radius: 8, y: 2)
            } else {
                Circle().fill(.white.opacity(0.12)).overlay(Circle().strokeBorder(.white.opacity(0.4), lineWidth: 1.5))
            }
            content.foregroundStyle(solid ? c.onButton : c.text)
        }
        .aspectRatio(1, contentMode: .fit)
        .overlay(alignment: .topTrailing) {
            if dot {
                Circle().fill(palette.dark ? c.text : c.accent)
                    .frame(width: 9, height: 9)
                    .overlay(Circle().strokeBorder(c.page, lineWidth: 1.5))
                    .padding(3)
            }
        }
        .widgetAccentable()
    }
}

/// Text that counts down by itself to `end` ("1:23:45", then "23:45"), inside the language's "in …" words, after
/// `lead` (a prayer's name).
///
/// A counting text takes all the width it's offered, and must be given one: asking it for its own size
/// (`fixedSize`) makes iOS fail to draw the whole widget. So it's put in a frame and aligned inside it.
struct WidgetCountdown: View {
    let from: Date
    let end: Date
    let language: TranslationLanguage
    var lead = ""

    var body: some View {
        // "in ⏱" in English, "⏱ sonra" in Turkish: the words either side of the time.
        let words = language.s.inTime("\u{1}").components(separatedBy: "\u{1}")
        let range = min(from, end)...end
        (Text(lead.isEmpty ? "" : lead + " ") + Text(words.first ?? "") + Text(timerInterval: range, countsDown: true)
            + Text(words.count > 1 ? words[1] : ""))
            .monospacedDigit()
            .lineLimit(1)
    }
}

extension WidgetSnapshot.Status {
    /// The small words over the time ("Next at", "Paused until"), and the time or "Paused".
    func words(_ language: TranslationLanguage) -> (label: String, value: String) {
        let s = language.s
        switch self {
        case .paused: return ("", s.paused)
        case .pausedUntil(let date): return (s.pausedUntilLabel, Fmt.time(date))
        case .quietUntil(let date): return (s.quietUntilLabel, Fmt.time(date))
        case .nextAt(let date): return (s.nextAtLabel, Fmt.time(date))
        case .none: return ("", "")
        }
    }

    var symbol: String {
        switch self {
        case .paused, .pausedUntil: return "pause"
        case .quietUntil: return "moon"
        case .nextAt, .none: return "bell"
        }
    }
}

enum PrayerSymbols {
    /// An icon for each of the day's six times: Fajr, sunrise, Dhuhr, Asr, Maghrib, Isha.
    static let all = ["sun.horizon", "sunrise", "sun.max", "sun.min", "sunset", "moon.stars"]
}
