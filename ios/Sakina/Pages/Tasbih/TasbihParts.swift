import SwiftUI
import UIKit

// The smaller pieces of the Tasbih tab: its texts, haptics, round buttons, the choice of mode and the sparkles.

// MARK: Texts

extension TranslationLanguage {
    /// The hint under the ring on iPhone, where the volume buttons can't count (Android: tapAnywhere).
    var tasbihTapHint: String {
        pick("Tap anywhere to count", "Нажимайте в любом месте, чтобы считать",
             "Saymaq üçün istənilən yerə toxunun", "Saymak için herhangi bir yere dokunun")
    }
}

// MARK: Haptics

/// A light tap for each count, a stronger one when a part (or a round of 33 in free count) is done, and a success
/// when the tasbih is finished (Android: a 25 ms buzz, a 350 ms one).
@MainActor
enum TasbihHaptics {
    private static let light = UIImpactFeedbackGenerator(style: .light)
    private static let strong = UIImpactFeedbackGenerator(style: .heavy)
    private static let notification = UINotificationFeedbackGenerator()

    /// Wakes the Taptic Engine, so the first count isn't late.
    static func prepare() {
        light.prepare()
        strong.prepare()
        notification.prepare()
    }

    static func play(_ tap: TasbihCounter.Tap) {
        switch tap {
        case .counted:
            light.impactOccurred()
            light.prepare()
        case .round, .stepDone:
            strong.impactOccurred()
            strong.prepare()
        case .finished:
            notification.notificationOccurred(.success)
        case .restarted:
            break
        }
    }
}

// MARK: Buttons and the choice of mode

/// The see-through glass behind a second button or a choice, lighter at the top with a lit edge (Android's
/// ghostFill). `highlight` tints it with the accent: the chosen choice.
struct TasbihGhost<S: InsettableShape>: View {
    @Environment(\.palette) private var palette
    let shape: S
    var highlight = false

    var body: some View {
        let c = palette.colors
        let fill: [Color] = highlight
            ? [c.accent.opacity(palette.dark ? 0.26 : 0.2), c.accent.opacity(palette.dark ? 0.1 : 0.08)]
            : palette.dark ? [.white.opacity(0.075), .white.opacity(0.03)] : [c.soft.mix(.white, 0.45), c.soft]
        let edge: [Color] = highlight
            ? [c.accent.opacity(0.62), c.accent.opacity(0.3), c.accent.opacity(0.18)]
            : palette.dark ? [.white.opacity(0.22), .white.opacity(0.08), .white.opacity(0.05)]
            : [.white.opacity(0.95), .white.opacity(0.35), c.divider.opacity(0.6)]
        shape
            .fill(LinearGradient(colors: fill, startPoint: .top, endPoint: .bottom))
            .overlay(shape.strokeBorder(LinearGradient(stops: [.init(color: edge[0], location: 0), .init(color: edge[1], location: 0.4),
                                                              .init(color: edge[2], location: 1)],
                                                       startPoint: .top, endPoint: .bottom), lineWidth: 1))
    }
}

/// A round icon button (−1, reset). `glow` fills it with gold, like a main button.
struct TasbihCircleButtonStyle: ButtonStyle {
    @Environment(\.palette) private var palette
    var glow = false
    var size: CGFloat = 52

    func makeBody(configuration: Configuration) -> some View {
        let c = palette.colors
        configuration.label
            .font(.system(size: 20, weight: .medium))
            .foregroundStyle(glow ? c.onButton : c.text)
            .frame(width: size, height: size)
            .background {
                if glow {
                    Circle()
                        .fill(LinearGradient(colors: [c.button.mix(.white, 0.16), c.button.mix(.black, 0.06)],
                                             startPoint: .top, endPoint: .bottom))
                        .overlay(Circle().strokeBorder(.white.opacity(0.25), lineWidth: 1))
                        .shadow(color: c.button.opacity(palette.dark ? 0.3 : 0.15), radius: 10, y: 3)
                } else {
                    TasbihGhost(shape: Circle())
                }
            }
            .contentShape(Circle())
            .opacity(configuration.isPressed ? 0.75 : 1)
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
            .animation(.easeOut(duration: 0.25), value: glow)
    }
}

/// "After namaz | Free count": two choices in a rounded glass box; the chosen one glows (Android's segmented).
struct TasbihModePicker: View {
    @Environment(\.palette) private var palette
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let titles: [String]
    let selected: Int
    let onPick: (Int) -> Void
    @Namespace private var pill

    var body: some View {
        let on = palette.dark ? palette.colors.accent.mix(.white, 0.25) : palette.colors.accent
        HStack(spacing: 2) {
            ForEach(titles.indices, id: \.self) { i in
                let chosen = i == selected
                Button { if !chosen { onPick(i) } } label: {
                    Text(titles[i])
                        .font(.system(size: 13.5, weight: .bold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .foregroundStyle(chosen ? on : palette.colors.secondary)
                        .padding(.horizontal, 8)
                        .frame(maxWidth: .infinity, minHeight: 42)
                        .background {
                            if chosen {
                                TasbihGhost(shape: RoundedRectangle(cornerRadius: 14, style: .continuous), highlight: true)
                                    .matchedGeometryEffect(id: "pill", in: pill)
                            }
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(chosen ? .isSelected : [])
            }
        }
        .animation(reduceMotion ? nil : .spring(response: 0.35, dampingFraction: 0.85), value: selected)
        .padding(4)
        .background(TasbihGhost(shape: RoundedRectangle(cornerRadius: 18, style: .continuous)))
    }
}

// MARK: Sparkles

/// Small soft dots and a few four-pointed sparkles drifting out from the ring's centre and fading, when a part is
/// done (gold when the tasbih is finished). Android's Sparkles.burst.
struct TasbihBurst: Identifiable, Equatable {
    struct Bit: Equatable {
        let angle: Double
        let speed: Double
        let size: Double
        let star: Bool
        /// Gold rather than the accent.
        let gold: Bool
    }

    let id = UUID()
    let start = Date()
    let bits: [Bit]

    static let duration: TimeInterval = 1.1

    init(gold: Bool) {
        bits = (0..<18).map { i in
            Bit(angle: .random(in: 0..<(2 * .pi)), speed: .random(in: 40..<110), size: .random(in: 2..<5),
                star: i % 4 == 0, gold: gold || i % 3 == 0)
        }
    }
}

struct TasbihSparkles: View {
    @Environment(\.palette) private var palette
    let burst: TasbihBurst

    var body: some View {
        TimelineView(.animation) { timeline in
            let t = min(1, max(0, timeline.date.timeIntervalSince(burst.start) / TasbihBurst.duration))
            Canvas { context, size in
                guard t < 1 else { return }
                let cx = size.width / 2, cy = size.height / 2
                let eased = 1 - (1 - t) * (1 - t)
                for bit in burst.bits {
                    let d = bit.speed * eased
                    let x = cx + cos(bit.angle) * d
                    let y = cy + sin(bit.angle) * d - 10 * t // drifting up a little
                    let color = (bit.gold ? palette.tasbihGold : palette.colors.accent).opacity(1 - t)
                    if bit.star {
                        let r = bit.size * 2.2
                        var path = Path()
                        path.move(to: CGPoint(x: x, y: y - r))
                        path.addQuadCurve(to: CGPoint(x: x + r, y: y), control: CGPoint(x: x, y: y))
                        path.addQuadCurve(to: CGPoint(x: x, y: y + r), control: CGPoint(x: x, y: y))
                        path.addQuadCurve(to: CGPoint(x: x - r, y: y), control: CGPoint(x: x, y: y))
                        path.addQuadCurve(to: CGPoint(x: x, y: y - r), control: CGPoint(x: x, y: y))
                        context.fill(path, with: .color(color))
                    } else {
                        let r = bit.size * (1 - t * 0.4)
                        context.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r)),
                                     with: .color(color))
                    }
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

// MARK: Trying it in the Simulator

#if DEBUG
/// Launch arguments for screenshots of states that otherwise need many taps (Debug builds only), e.g.
/// `-tasbihCount 21`, `-tasbihStep 1`, `-tasbihFinished YES`, `-tasbihFree YES`, `-tasbihTarget 99` (saved),
/// `-tasbihAkbarFirst YES` (saved), or `-tasbihTaps 40` to tap that many times (each counts towards today).
enum TasbihLaunchOptions {
    private static var defaults: UserDefaults { .standard }
    private static var applied = false

    private static let keys = ["tasbihFree", "tasbihStep", "tasbihCount", "tasbihFinished", "tasbihTarget",
                               "tasbihAkbarFirst", "tasbihTaps"]

    /// The state asked for at launch (nil if none was), and the taps to make. Only once per launch.
    static func take(store: Store) -> (counter: TasbihCounter?, taps: Int) {
        guard !applied, keys.contains(where: { defaults.object(forKey: $0) != nil }) else { return (nil, 0) }
        applied = true
        if defaults.object(forKey: "tasbihTarget") != nil { store.tasbihFreeTarget = defaults.integer(forKey: "tasbihTarget") }
        if defaults.object(forKey: "tasbihAkbarFirst") != nil { store.tasbihAkbarFirst = defaults.bool(forKey: "tasbihAkbarFirst") }
        var counter = TasbihCounter(free: defaults.bool(forKey: "tasbihFree"))
        let steps = counter.free ? TasbihStep.free(target: store.tasbihFreeTarget)
            : TasbihStep.afterNamaz(akbarFirst: store.tasbihAkbarFirst)
        counter.step = min(max(0, defaults.integer(forKey: "tasbihStep")), steps.count - 1)
        counter.count = max(0, defaults.integer(forKey: "tasbihCount"))
        counter.finished = defaults.bool(forKey: "tasbihFinished")
        if counter.finished {
            counter.step = steps.count - 1
            counter.count = steps.last?.target ?? 0
        }
        counter.beads = steps.prefix(counter.step).reduce(0) { $0 + $1.target } + counter.count
        return (counter, max(0, defaults.integer(forKey: "tasbihTaps")))
    }
}
#endif
