import SwiftUI

/// This month as a little garden (Android's MonthGarden): one cell per day, Monday first. A leaf grows for each day
/// with zikr (bigger the closer to the goal) and turns gold when the goal was reached. Missed days stay empty:
/// nothing wilts or is lost, and every month starts a fresh garden.
struct MonthGarden: View, Animatable {
    @Environment(\.palette) private var palette
    /// Index 0 = the 1st, up to today.
    var counts: [Int]
    var daysInMonth: Int
    /// The column of the 1st (Monday = 0).
    var firstWeekday: Int
    var goal: Int
    /// Monday first.
    var weekdayLabels: [String]
    /// How far the leaves have grown in, 0…1 (animated when the tab opens).
    var grow: Double = 1

    var animatableData: Double {
        get { grow }
        set { grow = newValue }
    }

    private static let header: CGFloat = 18
    private static let maxCell: CGFloat = 38

    var body: some View {
        let rows = ProgressMath.gardenRows(firstWeekday: firstWeekday, daysInMonth: daysInMonth)
        Canvas { context, size in
            draw(&context, size: size)
        }
        .frame(height: Self.header + CGFloat(rows) * Self.maxCell + 2)
    }

    private func draw(_ context: inout GraphicsContext, size: CGSize) {
        let cw = size.width / 7
        let ch = min(cw, Self.maxCell)
        let leaf = palette.leaf // teal in Night, whose accent is itself gold
        let gold = palette.gardenGold
        let future = palette.dark ? Color.white.opacity(45.0 / 255) : palette.colors.divider

        for (i, text) in weekdayLabels.prefix(7).enumerated() {
            context.draw(Text(text).font(.system(size: 11)).foregroundColor(palette.colors.secondary),
                         at: CGPoint(x: cw * (CGFloat(i) + 0.5), y: Self.header - 3), anchor: .bottom)
        }

        guard daysInMonth > 0 else { return }
        for day in 1...daysInMonth {
            let cell = ProgressMath.gardenCell(day: day, firstWeekday: firstWeekday)
            let center = CGPoint(x: cw * (CGFloat(cell.column) + 0.5), y: Self.header + ch * (CGFloat(cell.row) + 0.5))
            let count: Int? = day <= counts.count ? counts[day - 1] : nil

            if day == counts.count { // today: a thin ring in the accent, glowing in the dark
                let r = ch * 0.44
                let ring = Path(ellipseIn: CGRect(x: center.x - r, y: center.y - r, width: 2 * r, height: 2 * r))
                context.drawLayer { layer in
                    if palette.dark { layer.addFilter(.shadow(color: palette.colors.accent.opacity(0.8), radius: 3)) }
                    layer.stroke(ring, with: .color(palette.colors.accent), lineWidth: 1.5)
                }
            }

            switch count {
            case nil: // a day still to come
                context.fill(Path(ellipseIn: CGRect(x: center.x - 2, y: center.y - 2, width: 4, height: 4)),
                             with: .color(future))
            case 0?: // missed: an empty ring, nothing more
                context.stroke(Path(ellipseIn: CGRect(x: center.x - 4, y: center.y - 4, width: 8, height: 8)),
                               with: .color(palette.gardenFaint), lineWidth: 1.2)
            case let count?:
                let growth = ProgressMath.leafGrowth(day: day, daysInMonth: daysInMonth, grow: grow)
                guard growth > 0 else { continue }
                let s = ch * 0.34 * ProgressMath.leafScale(count: count, goal: goal) * growth
                drawLeaf(&context, at: center, size: s, color: count >= goal ? gold : leaf)
            }
        }
    }

    /// A leaf leaning to the right on a short stem, `s` from its middle to its tip.
    private func drawLeaf(_ context: inout GraphicsContext, at center: CGPoint, size s: CGFloat, color: Color) {
        var c = context
        c.translateBy(x: center.x, y: center.y + s * 0.15)
        c.rotate(by: .degrees(35))
        var blade = Path()
        blade.move(to: CGPoint(x: 0, y: s))
        blade.addQuadCurve(to: CGPoint(x: 0, y: -s), control: CGPoint(x: s * 0.95, y: 0))
        blade.addQuadCurve(to: CGPoint(x: 0, y: s), control: CGPoint(x: -s * 0.95, y: 0))
        blade.closeSubpath()
        c.fill(blade, with: .color(color))
        var stem = Path()
        stem.move(to: CGPoint(x: 0, y: s))
        stem.addLine(to: CGPoint(x: 0, y: s * 1.35))
        c.stroke(stem, with: .color(color), style: StrokeStyle(lineWidth: 1.4, lineCap: .round))
    }
}

/// The key under the garden: a gold dot for the goal reached, a leaf-coloured one for some zikr, a ring for missed.
struct GardenLegend: View {
    @EnvironmentObject private var store: Store
    @Environment(\.palette) private var palette

    var body: some View {
        let s = store.language.s
        HStack(spacing: 16) {
            item(palette.gardenGold, filled: true, s.legendGoal)
            item(palette.leaf, filled: true, s.legendSome)
            item(palette.dark ? .white.opacity(80.0 / 255) : palette.colors.divider, filled: false, s.legendMissed)
        }
        .frame(maxWidth: .infinity)
        .accessibilityHidden(true) // the garden itself tells VoiceOver the same
    }

    private func item(_ color: Color, filled: Bool, _ name: String) -> some View {
        HStack(spacing: 6) {
            Group {
                if filled {
                    Circle().fill(color)
                } else {
                    Circle().strokeBorder(color, lineWidth: 1.5)
                }
            }
            .frame(width: 9, height: 9)
            Text(name)
                .font(.system(size: 11.5))
                .foregroundStyle(palette.colors.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
    }
}
