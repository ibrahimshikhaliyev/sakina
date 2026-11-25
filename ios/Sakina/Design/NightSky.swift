import SwiftUI

/// The page background, as on Android (NightSky in Design.kt): the theme's page colour with a soft glow from the top
/// and two faint washes of colour (an aurora) for the glass cards to catch; the dark themes set their own (Night:
/// indigo and teal). In the dark, stars across the sky, tonight's moon high in the top right with its halo, and a
/// warm gold glow in the bottom corner.
///
/// It lives: the washes drift on slow loops of a minute or so, every star twinkles at its own pace (a few bright
/// ones with a glint) and the moon's halo breathes. With Reduce Motion on, it's still.
struct NightSky: View {
    @Environment(\.palette) private var palette
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Today's Hijri day, for the moon's phase.
    var moonDay: Int

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 15, paused: reduceMotion)) { timeline in
            let t = reduceMotion ? 0 : timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 3600)
            Canvas { context, size in
                draw(&context, size: size, time: t)
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }

    // Stars near the top: x on a 390-wide screen, y and size in points, brightness (the Android app's values).
    private static let stars: [(x: Double, y: Double, size: Double, alpha: Double)] = [
        (34, 30, 2, 0.5), (92, 74, 1.5, 0.35), (150, 22, 1.5, 0.45), (212, 58, 2, 0.3), (268, 18, 1.5, 0.5),
        (318, 92, 2, 0.4), (356, 40, 1.5, 0.35), (24, 130, 1.5, 0.3), (178, 112, 1, 0.4), (300, 150, 1.5, 0.3),
        (64, 210, 1, 0.3), (372, 220, 1.5, 0.25), (120, 168, 1, 0.3), (248, 196, 1, 0.3),
    ]
    /// The top stars that glint: ones usually clear of titles and the status bar.
    private static let glinting: Set<Int> = [2, 3, 11]

    /// Fainter stars over the rest of the sky: x, y as a share of the height below the top stars, size, brightness.
    private static let lowerStars: [(x: Double, y: Double, size: Double, alpha: Double)] = {
        var random = SeededRandom(seed: 7)
        return (0..<34).map { _ in
            (8 + random.next() * 374, random.next(), 1 + random.next() * 0.8, 0.1 + random.next() * 0.22)
        }
    }()

    /// Each star's twinkle: phase and speed (radians a second), the same every time.
    private static let twinkles: [(phase: Double, speed: Double)] = {
        var random = SeededRandom(seed: 31)
        return (0..<(stars.count + lowerStars.count)).map { _ in (random.next() * 6.283, 0.35 + random.next() * 0.8) }
    }()

    /// 0.45…1: how bright star `i` is now.
    private func twinkle(_ i: Int, _ t: Double) -> Double {
        guard t != 0 else { return 1 }
        let s = sin(t * Self.twinkles[i].speed + Self.twinkles[i].phase)
        return 0.45 + 0.55 * (0.5 + 0.5 * s) * (0.5 + 0.5 * s)
    }

    private func draw(_ context: inout GraphicsContext, size: CGSize, time t: Double) {
        let c = palette.colors
        let w = size.width, h = size.height
        context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(c.page))
        guard w > 0, h > 0 else { return }

        func glow(_ x: Double, _ y: Double, _ radius: Double, _ color: Color) {
            let gradient = Gradient(colors: [color, color.opacity(0)])
            context.fill(Path(CGRect(origin: .zero, size: size)),
                         with: .radialGradient(gradient, center: CGPoint(x: x, y: y), startRadius: 0, endRadius: radius))
        }
        let sky = c.sky ?? []
        let (top, left, right): (Color, Color, Color) = palette.dark
            ? (sky.count == 3 ? (sky[0], sky[1], sky[2]) : (c.accent.opacity(0.12), c.accent.opacity(0.10), c.gold.opacity(0.07)))
            : (c.accent.opacity(0.09), c.accent.opacity(0.11), c.gold.opacity(0.10))
        // The glow from the top, and the aurora: one wash on the left a third of the way down, one on the right
        // lower down. Each drifts and breathes on its own slow loop.
        glow(w / 2 + sin(t / 11) * w * 0.1, -60 + sin(t / 8) * 24, max(w, 420) * 0.85,
             top.opacity(min(1, 1 + 0.15 * sin(t / 6))))
        glow(-w * 0.08 + sin(t / 9) * w * 0.17, h * 0.36 + cos(t / 13) * h * 0.09, w * (0.9 + 0.1 * sin(t / 7)),
             left.opacity(min(1, 0.85 + 0.15 * sin(t / 5 + 1))))
        glow(w * 1.08 + cos(t / 10) * w * 0.17, h * 0.56 + sin(t / 14) * h * 0.09, w * (0.95 + 0.1 * cos(t / 8)),
             right.opacity(min(1, 0.85 + 0.15 * cos(t / 6))))
        guard palette.dark else { return } // white stars and a moon would vanish on a light page
        glow(w * 1.05, h * 1.02, w * 0.8, c.gold.opacity(0.12 + 0.025 * sin(t / 5)))

        let starBrightness = palette.theme.alwaysDark ? 1.0 : 0.75
        let starColor = Color.white.mix(c.accent, 0.18)
        let scale = w / 390
        let topInset = 54.0 // below the status bar
        for (i, s) in Self.stars.enumerated() {
            let k = twinkle(i, t)
            let x = s.x * scale, y = s.y + topInset - 20
            let r = s.size / 2 * (0.85 + 0.15 * k)
            context.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)),
                         with: .color(starColor.opacity(s.alpha * starBrightness * k)))
            if Self.glinting.contains(i), k > 0.7 {
                let g = (k - 0.7) / 0.3 // 0…1 as it comes to its brightest
                let reach = 2 + 2.4 * g, waist = reach * 0.16
                var sparkle = Path()
                sparkle.move(to: CGPoint(x: x, y: y - reach))
                sparkle.addQuadCurve(to: CGPoint(x: x + reach, y: y), control: CGPoint(x: x + waist, y: y - waist))
                sparkle.addQuadCurve(to: CGPoint(x: x, y: y + reach), control: CGPoint(x: x + waist, y: y + waist))
                sparkle.addQuadCurve(to: CGPoint(x: x - reach, y: y), control: CGPoint(x: x - waist, y: y + waist))
                sparkle.addQuadCurve(to: CGPoint(x: x, y: y - reach), control: CGPoint(x: x - waist, y: y - waist))
                context.fill(sparkle, with: .color(starColor.opacity(0.5 * g * starBrightness)))
            }
        }
        let below = 240.0
        for (i, s) in Self.lowerStars.enumerated() {
            let r = s.size / 2
            let x = s.x * scale, y = below + s.y * (h - below)
            context.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)),
                         with: .color(starColor.opacity(s.alpha * starBrightness * twinkle(Self.stars.count + i, t))))
        }
        drawMoon(&context, center: CGPoint(x: w - 44, y: topInset + 17), radius: 12, time: t, brightness: starBrightness)
    }

    /// Tonight's moon, lit as on this day of the Hijri month, with a halo that breathes.
    private func drawMoon(_ context: inout GraphicsContext, center: CGPoint, radius r: Double, time t: Double,
                          brightness: Double) {
        let gold = palette.colors.gold
        let breathe = 1 + 0.2 * sin(t / 3)
        let age = (Double(moonDay) - 0.5) / 29.53
        let litShare = min(max((1 - cos(2 * .pi * age)) / 2, 0.15), 1) // a crescent glows less
        func halo(_ radius: Double, _ color: Color) {
            context.fill(Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)),
                         with: .radialGradient(Gradient(colors: [color, color.opacity(0)]), center: center,
                                               startRadius: 0, endRadius: radius))
        }
        halo(r * 7, gold.opacity(0.13 * breathe * litShare * brightness))
        halo(r * 2.4, gold.mix(.white, 0.3).opacity(0.4 * breathe * litShare * brightness))
        // The unlit part, just visible (earthshine).
        context.fill(Path(ellipseIn: CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2)),
                     with: .color(.white.opacity(0.06)))

        // Moon age in days ≈ Hijri day − 0.5 (the month starts when the crescent is first seen).
        let phase = 2 * .pi * min(max(age, 0), 1)
        let k = cos(phase) // 1 = new, 0 = half, −1 = full
        var lit = Path()
        lit.move(to: CGPoint(x: center.x, y: center.y - r))
        lit.addArc(center: center, radius: r, startAngle: .degrees(-90), endAngle: .degrees(90), clockwise: false)
        // The terminator: half an ellipse back to the top, bulging out (gibbous) or in (crescent).
        let half = r * abs(k)
        let steps = 24
        for n in 1...steps {
            let a = Double.pi / 2 + Double.pi * Double(n) / Double(steps) // from the bottom back to the top
            let x = center.x + (k > 0 ? half : -half) * -cos(a) // a crescent's edge bulges into the lit side
            lit.addLine(to: CGPoint(x: x, y: center.y + r * sin(a)))
        }
        lit.closeSubpath()
        if phase >= .pi { // waning: lit on the left
            lit = lit.applying(CGAffineTransform(translationX: center.x, y: 0).scaledBy(x: -1, y: 1)
                .translatedBy(x: -center.x, y: 0))
        }
        context.fill(lit, with: .radialGradient(
            Gradient(colors: [gold.mix(.white, 0.6), gold.mix(.white, 0.15)]),
            center: CGPoint(x: center.x - r * 0.35, y: center.y - r * 0.35), startRadius: 0, endRadius: r * 1.7))
        // The seas: a few faint darker patches on the lit part.
        var seas = context
        seas.clip(to: lit)
        for (dx, dy, rr) in [(-0.28, -0.22, 0.3), (0.18, -0.32, 0.2), (0.05, 0.25, 0.24), (0.42, 0.12, 0.13)] {
            let cx = center.x + r * dx, cy = center.y + r * dy, radius = r * rr
            seas.fill(Path(ellipseIn: CGRect(x: cx - radius, y: cy - radius, width: radius * 2, height: radius * 2)),
                      with: .color(gold.mix(.black, 0.3).opacity(0.15)))
        }
    }
}

/// The same pseudo-random numbers as the Android app (a linear congruential generator), so the stars sit in the
/// same places.
struct SeededRandom {
    var seed: Int64
    mutating func next() -> Double {
        seed = (seed &* 1_103_515_245 &+ 12_345) & 0x7fff_ffff
        return Double(seed) / 2_147_483_647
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
