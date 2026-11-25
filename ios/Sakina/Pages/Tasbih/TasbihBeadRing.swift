import SwiftUI

/// The tasbih's string of 33 beads in a ring, as on Android (BeadRing in Design.kt). Each count turns the ring by
/// one bead, so the next bead arrives at the gold mark on top; the beads counted in this round glow gold, and the
/// glow inside grows as the round fills. The turn and the glow animate with the change that moves them (none with
/// Reduce Motion, so the ring jumps).
struct TasbihBeadRing: View, Animatable {
    @Environment(\.palette) private var palette
    /// How far the ring is turned, in beads (animated towards `position`).
    var shown: Double
    /// 0…1: how strongly the centre glows.
    var glow: Double
    /// Beads counted since the last reset: the bead at the mark is `position % 33`.
    let position: Int
    /// Beads counted in this round (lit behind the mark).
    let lit: Int
    /// Finished: every bead glows.
    let done: Bool

    var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(shown, glow) }
        set {
            shown = newValue.first
            glow = newValue.second
        }
    }

    /// Room around the ring for the mark and the beads' glow, which reach past it.
    private static let margin: CGFloat = 14

    var body: some View {
        Canvas { context, size in draw(&context, size) }
            .padding(-Self.margin)
            .accessibilityHidden(true)
    }

    private func draw(_ context: inout GraphicsContext, _ size: CGSize) {
        let beads = TasbihStep.beads
        let gold = palette.tasbihGold
        let side = min(size.width, size.height) - 2 * Self.margin
        guard side > 0 else { return }
        let unit = side / 296 // Android's ring is 296 dp
        let cx = size.width / 2, cy = size.height / 2
        let beadR = 7 * unit
        let r = side / 2 - beadR * 2.4

        if glow > 0 {
            let g = r * 0.9
            context.fill(Path(ellipseIn: CGRect(x: cx - g, y: cy - g, width: 2 * g, height: 2 * g)),
                         with: .radialGradient(Gradient(colors: [gold.opacity(0.06 + 0.3 * glow), gold.opacity(0)]),
                                               center: CGPoint(x: cx, y: cy), startRadius: 0, endRadius: g))
        }

        func circle(_ x: CGFloat, _ y: CGFloat, _ radius: CGFloat) -> CGRect {
            CGRect(x: x - radius, y: y - radius, width: 2 * radius, height: 2 * radius)
        }
        let step = 360.0 / Double(beads)
        let turn = -shown * step
        let current = ((position % beads) + beads) % beads
        var idle = Path(), lit = Path(), shine = Path(), now = Path()
        for i in 0..<beads {
            let a = (Double(i) * step + turn) * .pi / 180
            let x = cx + r * CGFloat(sin(a))
            let y = cy - r * CGFloat(cos(a))
            let behind = (((position - 1 - i) % beads) + beads) % beads
            if done || behind < self.lit {
                lit.addEllipse(in: circle(x, y, beadR))
                shine.addEllipse(in: circle(x - beadR * 0.3, y - beadR * 0.32, beadR * 0.32))
            } else if i == current {
                now.addEllipse(in: circle(x, y, beadR * 1.45))
            } else {
                idle.addEllipse(in: circle(x, y, beadR))
            }
        }
        let idleColor = palette.dark ? Color.white.opacity(28 / 255) : palette.colors.divider.mix(.black, 0.05)
        context.fill(idle, with: .color(idleColor))
        context.drawLayer { layer in
            layer.addFilter(.shadow(color: gold.opacity(0.6), radius: 4 * unit))
            layer.fill(lit, with: .color(gold))
        }
        context.fill(shine, with: .color(.white.opacity(140 / 255)))
        let pale = gold.mix(.white, 0.3)
        context.drawLayer { layer in
            layer.addFilter(.shadow(color: gold.opacity(0.7), radius: 6 * unit))
            layer.fill(now, with: .color(pale.opacity(0.75)))
        }

        // The mark on top, where the next bead arrives: a small diamond.
        let my = cy - r - beadR * 2.0
        let d = 4.5 * unit * sqrt(2)
        var mark = Path()
        mark.move(to: CGPoint(x: cx, y: my - d))
        mark.addLine(to: CGPoint(x: cx + d, y: my))
        mark.addLine(to: CGPoint(x: cx, y: my + d))
        mark.addLine(to: CGPoint(x: cx - d, y: my))
        mark.closeSubpath()
        context.drawLayer { layer in
            layer.addFilter(.shadow(color: gold.opacity(0.9), radius: 5 * unit))
            layer.fill(mark, with: .color(pale))
        }
    }
}

extension Palette {
    /// The gold of the tasbih's beads and number (Android's goldShape): the theme's gold in the dark, a deeper gold
    /// that holds on light pages.
    var tasbihGold: Color { dark ? colors.gold : Color(hex: "B08A3E") }
}
