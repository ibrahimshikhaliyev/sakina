import SwiftUI
import UIKit

// The small pieces of the Adhkar tab, from the Android app's Design.kt, Ui.kt and Motion.kt: the choice of list,
// the story-like progress, round glass buttons, the virtue box, sparkles and the taps you feel.

// MARK: Haptics

/// What a tasbih feels like: a light tick for each count, a firmer one when a dhikr is finished, and a success
/// when the whole list is.
@MainActor
enum AdhkarHaptics {
    private static let light = UIImpactFeedbackGenerator(style: .light)
    private static let medium = UIImpactFeedbackGenerator(style: .medium)
    private static let notification = UINotificationFeedbackGenerator()

    static func count() {
        light.impactOccurred()
        light.prepare()
    }

    static func dhikrDone() { medium.impactOccurred() }

    static func listDone() { notification.notificationOccurred(.success) }
}

// MARK: Glass for choices and round buttons

/// See-through glass with a lit edge, never frosted (Android's ghost fill): a choice, a round button.
/// `highlight` tints it with the accent (the chosen list).
struct AdhkarGhostFill: View {
    @Environment(\.palette) private var palette
    var cornerRadius: CGFloat
    var highlight = false

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        let accent = palette.colors.accent
        if highlight {
            shape
                .fill(LinearGradient(colors: [accent.opacity(palette.dark ? 0.26 : 0.2), accent.opacity(palette.dark ? 0.1 : 0.08)],
                                     startPoint: .top, endPoint: .bottom))
                .overlay(shape.strokeBorder(
                    LinearGradient(colors: [accent.opacity(0.62), accent.opacity(0.3), accent.opacity(0.18)],
                                   startPoint: .top, endPoint: .bottom), lineWidth: 1))
        } else if palette.dark {
            shape.fill(.white.opacity(0.06))
                .overlay(shape.strokeBorder(
                    LinearGradient(colors: [.white.opacity(0.16), .white.opacity(0.06)], startPoint: .top, endPoint: .bottom),
                    lineWidth: 1))
        } else {
            shape.fill(LinearGradient(colors: [palette.colors.soft.mix(.white, 0.45), palette.colors.soft],
                                      startPoint: .top, endPoint: .bottom))
        }
    }
}

/// A round glass icon button (‹ ›).
struct AdhkarCircleButtonStyle: ButtonStyle {
    @Environment(\.palette) private var palette
    var size: CGFloat = 50

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: size * 0.38, weight: .semibold))
            .foregroundStyle(palette.colors.text)
            .frame(width: size, height: size)
            .background(AdhkarGhostFill(cornerRadius: size / 2))
            .contentShape(Circle())
            .opacity(configuration.isPressed ? 0.7 : 1)
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

// MARK: The choice of list

/// A row of choices in a rounded glass box, each an icon and a name; the chosen one glows (Android's segmented).
struct AdhkarSetPicker: View {
    @Environment(\.palette) private var palette
    let options: [(symbol: String, name: String)]
    let selected: Int
    let onPick: (Int) -> Void

    var body: some View {
        let on = palette.dark ? palette.colors.accent.mix(.white, 0.25) : palette.colors.accent
        HStack(spacing: 2) {
            ForEach(options.indices, id: \.self) { i in
                let chosen = i == selected
                Button { if !chosen { onPick(i) } } label: {
                    HStack(spacing: 5) {
                        Image(systemName: options[i].symbol).font(.system(size: 14, weight: .medium))
                        Text(options[i].name).font(.system(size: 12.5, weight: .bold)).lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .foregroundStyle(chosen ? on : palette.colors.secondary)
                    .padding(.horizontal, 4)
                    .frame(maxWidth: .infinity, minHeight: 42)
                    .background { if chosen { AdhkarGhostFill(cornerRadius: 14, highlight: true) } }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(options[i].name)
                .accessibilityAddTraits(chosen ? .isSelected : [])
            }
        }
        .padding(4)
        .background(AdhkarGhostFill(cornerRadius: 18))
    }
}

// MARK: Progress like stories

/// The list's progress, like stories: a segment per dhikr, filled as it's said; the current one glows.
/// Tap a segment to go to that dhikr (Android's Segments).
struct AdhkarProgressSegments: View {
    @Environment(\.palette) private var palette
    let fills: [Double]
    let current: Int
    let onJump: (Int) -> Void

    var body: some View {
        let accent = palette.colors.accent
        GeometryReader { proxy in
            let n = max(fills.count, 1)
            let gap: CGFloat = 4, height: CGFloat = 4
            let width = (proxy.size.width - gap * CGFloat(n - 1)) / CGFloat(n)
            HStack(spacing: gap) {
                ForEach(fills.indices, id: \.self) { i in
                    let isCurrent = i == current
                    let fill = min(max(fills[i], 0), 1)
                    ZStack(alignment: .leading) {
                        Capsule().fill(isCurrent ? accent.opacity(0.3) : palette.hairline)
                        if fill > 0 {
                            Capsule()
                                .fill(isCurrent ? accent.mix(.white, 0.25) : accent.mix(.black, 0.12))
                                .frame(width: max(width * fill, height))
                                .shadow(color: isCurrent && palette.dark ? accent.opacity(0.8) : .clear, radius: 3)
                        }
                    }
                    .frame(width: max(width, 0), height: height)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .contentShape(Rectangle())
            .onTapGesture(coordinateSpace: .local) { location in
                let i = Int(location.x / max(proxy.size.width, 1) * CGFloat(fills.count))
                onJump(min(max(i, 0), fills.count - 1))
            }
        }
    }
}

// MARK: Virtue

/// A dhikr's virtue and its source, on a soft gold box.
struct AdhkarVirtueBox: View {
    @Environment(\.palette) private var palette
    let virtue: Virtue
    let language: TranslationLanguage

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)
        VStack(alignment: .leading, spacing: 6) {
            Text(virtue.text(language))
                .font(.system(size: 13))
                .lineSpacing(1.5)
                .foregroundStyle(palette.dark ? palette.bright : palette.colors.text)
            Text(virtue.source.text(language))
                .font(.system(size: 11.5))
                .foregroundStyle(palette.colors.secondary)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(shape.fill(palette.colors.accent.opacity(palette.dark ? 0.08 : 0.1)))
        .overlay(shape.strokeBorder(palette.colors.accent.opacity(0.22), lineWidth: 1))
    }
}

// MARK: Motion

/// Small soft dots and a few four-pointed sparkles drifting out from the middle and fading, each time `trigger`
/// changes (Android's Sparkles). Gold for a finished list; still with Reduce Motion.
struct AdhkarSparkles: View {
    @Environment(\.palette) private var palette
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var trigger: Int
    var gold: Bool
    @State private var start: Date?

    private static let duration = 1.1

    var body: some View {
        TimelineView(.animation(paused: start == nil)) { timeline in
            Canvas { context, size in
                guard let start else { return }
                let t = timeline.date.timeIntervalSince(start) / Self.duration
                guard t >= 0, t < 1 else { return }
                draw(&context, size: size, t: t)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .onChange(of: trigger) { _, _ in
            if !reduceMotion { start = Date() }
        }
        .task(id: start) {
            guard start != nil else { return }
            try? await Task.sleep(for: .seconds(Self.duration + 0.05))
            if !Task.isCancelled { start = nil }
        }
    }

    private func draw(_ context: inout GraphicsContext, size: CGSize, t: Double) {
        var random = SeededRandom(seed: Int64(31 + trigger * 7))
        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        let eased = 1 - (1 - t) * (1 - t)
        for i in 0..<18 {
            let angle = random.next() * 2 * .pi
            let speed = 40 + random.next() * 70
            let bit = 2 + random.next() * 3
            let color = gold || i % 3 == 0 ? palette.gold : palette.colors.accent
            let d = speed * eased
            let x = center.x + cos(angle) * d
            let y = center.y + sin(angle) * d - 10 * t // drifting up a little
            let shading = GraphicsContext.Shading.color(color.opacity(1 - t))
            if i % 4 == 0 {
                let r = bit * 2.2
                var star = Path()
                star.move(to: CGPoint(x: x, y: y - r))
                star.addQuadCurve(to: CGPoint(x: x + r, y: y), control: CGPoint(x: x, y: y))
                star.addQuadCurve(to: CGPoint(x: x, y: y + r), control: CGPoint(x: x, y: y))
                star.addQuadCurve(to: CGPoint(x: x - r, y: y), control: CGPoint(x: x, y: y))
                star.addQuadCurve(to: CGPoint(x: x, y: y - r), control: CGPoint(x: x, y: y))
                context.fill(star, with: shading)
            } else {
                let r = bit * (1 - t * 0.4)
                context.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)), with: shading)
            }
        }
    }
}

/// A quick, small swell each time `trigger` changes (a number that just went up). Still with Reduce Motion.
struct AdhkarPop: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var trigger: Int
    var scale: CGFloat

    func body(content: Content) -> some View {
        content.keyframeAnimator(initialValue: CGFloat(1), trigger: reduceMotion ? 0 : trigger) { view, value in
            view.scaleEffect(value)
        } keyframes: { _ in
            LinearKeyframe(scale, duration: 0.09)
            SpringKeyframe(1, duration: 0.22, spring: .bouncy)
        }
    }
}

/// Fades in while rising a little, after `delay` (cards as a list appears). Still with Reduce Motion.
struct AdhkarRise: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var delay: Double
    @State private var shown = false

    func body(content: Content) -> some View {
        content
            .opacity(shown || reduceMotion ? 1 : 0)
            .offset(y: shown || reduceMotion ? 0 : 14)
            .task {
                // A task rather than onAppear's animation: that one could be dropped when the list was swapped in
                // during the same update, leaving the cards invisible.
                guard !shown, !reduceMotion else { return }
                try? await Task.sleep(for: .seconds(delay))
                withAnimation(.timingCurve(0.2, 0.8, 0.3, 1, duration: 0.42)) { shown = true }
            }
    }
}

extension View {
    func adhkarPop(_ trigger: Int, scale: CGFloat = 1.08) -> some View { modifier(AdhkarPop(trigger: trigger, scale: scale)) }
    func adhkarRise(delay: Double) -> some View { modifier(AdhkarRise(delay: delay)) }
}

// MARK: Texts

extension TranslationLanguage {
    /// Upper case in this language, so a Turkish or Azerbaijani i becomes İ (for small capitals).
    func adhkarCaps(_ text: String) -> String { text.uppercased(with: locale) }
}
