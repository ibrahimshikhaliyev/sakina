import AppKit
import QuartzCore
import SwiftUI

// Calm motion and geometric ornaments for the cards. No images of living beings: only geometry and light.
// Everything here has a still or fade-only version for Reduce Motion.

// MARK: - Eight-pointed star

/// An eight-pointed star made of two overlapping squares, one turned 45° (like ۞), with a small circle in the
/// middle. A traditional geometric motif.
struct EightPointStar: Shape {
    func path(in rect: CGRect) -> Path {
        Path(StarGeometry.path(in: rect))
    }
}

enum StarGeometry {
    /// The two squares and the inner circle, fitted into `rect`.
    static func path(in rect: CGRect) -> CGPath {
        let side = min(rect.width, rect.height)
        let center = CGPoint(x: rect.midX, y: rect.midY)
        // A square whose corners touch the circle of diameter `side` has sides of side/√2.
        let half = side / 2 / 2.squareRoot()
        let square = CGRect(x: center.x - half, y: center.y - half, width: half * 2, height: half * 2)
        let path = CGMutablePath()
        path.addRect(square)
        path.addRect(square, transform: CGAffineTransform(translationX: center.x, y: center.y)
            .rotated(by: .pi / 4)
            .translatedBy(x: -center.x, y: -center.y))
        let r = side * 0.2
        path.addEllipse(in: CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2))
        return path
    }
}

/// The faint star behind the Arabic text. It turns very slowly (one turn in 90 seconds) when `spinning`;
/// with Reduce Motion it stands still.
///
/// The spinning version is a Core Animation layer: the rotation runs in the window server, so a card that waits on
/// screen for an hour costs the app nothing. The still version is a SwiftUI shape (which also renders in
/// `ImageRenderer`, for screenshots).
struct StarBackdrop: View {
    var spinning: Bool
    var size: CGFloat = 116
    var opacity: Double = 0.11

    var body: some View {
        Group {
            if spinning {
                SpinningStar(color: Theme.nsColor(\.accent, "accent"), opacity: opacity)
            } else {
                EightPointStar()
                    .stroke(Theme.accent, lineWidth: 1.2)
                    .opacity(opacity)
            }
        }
        .frame(width: size, height: size)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// `StarBackdrop`'s spinning layer.
struct SpinningStar: NSViewRepresentable {
    var color: NSColor
    var opacity: Double
    static let secondsPerTurn: CFTimeInterval = 90

    func makeNSView(context: Context) -> SpinningStarView {
        let view = SpinningStarView()
        view.color = color
        view.starOpacity = Float(opacity)
        return view
    }

    func updateNSView(_ view: SpinningStarView, context: Context) {
        view.color = color
        view.starOpacity = Float(opacity)
    }
}

final class SpinningStarView: NSView {
    private let shape = CAShapeLayer()
    var color: NSColor = .systemGreen { didSet { updateColor() } }
    var starOpacity: Float = 0.11 { didSet { shape.opacity = starOpacity } }

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        shape.fillColor = nil
        shape.lineWidth = 1.2
        shape.opacity = starOpacity
        layer?.addSublayer(shape)
    }

    required init?(coder: NSCoder) { fatalError("not used") }

    override func layout() {
        super.layout()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        shape.bounds = bounds
        shape.position = CGPoint(x: bounds.midX, y: bounds.midY)
        shape.anchorPoint = CGPoint(x: 0.5, y: 0.5)
        shape.path = StarGeometry.path(in: bounds.insetBy(dx: 1, dy: 1))
        CATransaction.commit()
        startSpinning()
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        startSpinning()
    }

    override func viewDidChangeEffectiveAppearance() {
        super.viewDidChangeEffectiveAppearance()
        updateColor()
    }

    private func updateColor() {
        var cg: CGColor = color.cgColor
        effectiveAppearance.performAsCurrentDrawingAppearance { cg = color.cgColor }
        shape.strokeColor = cg
    }

    /// Adds the endless rotation once. Core Animation keeps it going by itself.
    private func startSpinning() {
        guard window != nil, shape.animation(forKey: "spin") == nil else { return }
        let spin = CABasicAnimation(keyPath: "transform.rotation.z")
        spin.fromValue = 0
        spin.toValue = -2 * Double.pi // clockwise
        spin.duration = SpinningStar.secondsPerTurn
        spin.repeatCount = .infinity
        spin.isRemovedOnCompletion = false
        shape.add(spin, forKey: "spin")
        updateColor()
    }
}

// MARK: - Done

/// A checkmark that can draw itself: animate `.trim(from: 0, to:)` from 0 to 1.
struct CheckmarkShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + rect.width * 0.24, y: rect.minY + rect.height * 0.53))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.43, y: rect.minY + rect.height * 0.71))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.77, y: rect.minY + rect.height * 0.33))
        return path
    }
}

/// A few small, soft gold dots that drift outward from the edge of the Done circle and fade, as `progress` goes
/// from 0 to 1. Subtle on purpose: six dots, 4 pt, about 15 pt of travel.
///
/// `Animatable`, so SwiftUI redraws it at every step of the animation: the fade isn't a straight line (the dots
/// stay bright while they leave the circle, then fade), which plain modifier interpolation can't do.
struct GoldDots: View, Animatable {
    var progress: CGFloat
    var count = 6
    /// Where the dots start (just inside the 22 pt circle) and how far they travel.
    var start: CGFloat = 8
    var distance: CGFloat = 15

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        let p = min(max(progress, 0), 1)
        let radius = start + distance * p
        let fade = p <= 0 ? 0 : (1 - p * p) // hidden before Done, bright as they leave, gone at the end
        ZStack {
            ForEach(0..<count, id: \.self) { i in
                let angle = Double(i) / Double(count) * 2 * .pi - .pi / 2 + .pi / Double(count)
                Circle()
                    .fill(Theme.gold)
                    .frame(width: 4, height: 4)
                    .scaleEffect(1 - p * 0.35)
                    .offset(x: cos(angle) * radius, y: sin(angle) * radius)
                    .opacity(Double(fade) * 0.9)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// The short gold glow when this Done reaches the daily goal: the card's edge warms to gold (`glow` 0…1…0) while a
/// soft band of light passes across it once (`sweep` 0 → 1). With Reduce Motion only the glow fades in and out.
struct GoalShimmer: View, Animatable {
    var glow: Double
    var sweep: CGFloat
    var cornerRadius: CGFloat
    var reduceMotion: Bool

    /// Both values are animated (at different speeds); the band shows only while it's passing.
    var animatableData: AnimatablePair<Double, CGFloat> {
        get { AnimatablePair(glow, sweep) }
        set { glow = newValue.first; sweep = newValue.second }
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        ZStack {
            shape.fill(Theme.gold.opacity(0.07 * glow))
            shape.strokeBorder(Theme.gold.opacity(0.8 * glow), lineWidth: 1.5)
            if !reduceMotion {
                GeometryReader { geometry in
                    let width = geometry.size.width
                    LinearGradient(colors: [.clear, Theme.gold.opacity(0.22), .clear],
                                   startPoint: .leading, endPoint: .trailing)
                        .frame(width: width * 0.35, height: geometry.size.height * 2)
                        .rotationEffect(.degrees(18))
                        .offset(x: -width * 0.5 + width * 1.6 * sweep, y: -geometry.size.height * 0.5)
                        .opacity(sweep > 0 && sweep < 1 ? 1 : 0)
                }
                .clipShape(shape)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

// MARK: - Breathing

/// A softly breathing circle for the pause card: 4 seconds in (it grows), 4 seconds out (it shrinks), with a still
/// eight-pointed star inside. With Reduce Motion it doesn't change size; it only brightens and dims.
struct BreathingCircle: View {
    var startedAt: Date
    var reduceMotion: Bool
    var size: CGFloat = 88

    static let breathIn: TimeInterval = 4
    static let breathOut: TimeInterval = 4

    /// 0 = fully out, 1 = fully in, eased so it slows at both ends like a real breath.
    static func fullness(after t: TimeInterval) -> Double {
        let cycle = breathIn + breathOut
        let phase = t.truncatingRemainder(dividingBy: cycle)
        let linear = phase < breathIn ? phase / breathIn : 1 - (phase - breathIn) / breathOut
        return (1 - cos(linear * .pi)) / 2
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30)) { context in
            let f = Self.fullness(after: max(context.date.timeIntervalSince(startedAt), 0))
            ZStack {
                Circle()
                    .fill(Theme.soft)
                    .opacity(reduceMotion ? 0.55 + 0.45 * f : 1)
                Circle()
                    .strokeBorder(Theme.accent.opacity(reduceMotion ? 0.3 + 0.4 * f : 0.55), lineWidth: 1.5)
                EightPointStar()
                    .stroke(Theme.accent.opacity(0.35), lineWidth: 1)
                    .frame(width: size * 0.42, height: size * 0.42)
            }
            .frame(width: size, height: size)
            .scaleEffect(reduceMotion ? 1 : 0.72 + 0.28 * f)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
