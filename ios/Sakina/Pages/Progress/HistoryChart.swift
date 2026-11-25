import SwiftUI

/// Daily counts as bars (Android's BarChart), with a dashed line at the daily goal. Days at the goal are gold, the
/// others a soft leaf colour; the last bar is today, with its number on top when there are few bars.
struct HistoryBars: View {
    @Environment(\.palette) private var palette
    /// Oldest first, ending today.
    var values: [Int]
    var goal: Int
    /// One per bar ("" for none).
    var labels: [String]
    /// "goal 100", by the goal line.
    var goalLabel: String

    var body: some View {
        Canvas { context, size in
            draw(&context, size: size)
        }
        .frame(height: 140)
    }

    private func draw(_ context: inout GraphicsContext, size: CGSize) {
        guard !values.isEmpty else { return }
        let labelSpace: CGFloat = labels.isEmpty ? 0 : 18
        let chartHeight = size.height - labelSpace
        let usable = chartHeight - 16 // room above the highest bar for today's number
        let top = CGFloat(ProgressMath.chartTop(values, goal: goal))
        let slot = size.width / CGFloat(values.count)
        let barWidth = min(slot * (values.count > 10 ? 0.62 : 0.5), 26)
        let radius = min(barWidth / 2, 6)
        let gold = palette.gardenGold
        let soft = palette.leaf.opacity(palette.dark ? 160.0 / 255 : 130.0 / 255)
        let valueColor = palette.dark ? gold.mix(.white, 0.2) : palette.colors.gold

        for (i, value) in values.enumerated() {
            let left = CGFloat(i) * slot + (slot - barWidth) / 2
            if value > 0 {
                let height = max(CGFloat(value) / top * usable, radius * 2)
                let rect = CGRect(x: left, y: chartHeight - height, width: barWidth, height: height)
                let bar = Path(roundedRect: rect, cornerRadius: radius, style: .continuous)
                if goal > 0 && value >= goal {
                    context.drawLayer { layer in
                        if palette.dark { layer.addFilter(.shadow(color: gold.opacity(0.35), radius: 4)) }
                        layer.fill(bar, with: .linearGradient(Gradient(colors: [gold.mix(.white, 0.25), gold.mix(.black, 0.15)]),
                                                              startPoint: CGPoint(x: rect.midX, y: rect.minY),
                                                              endPoint: CGPoint(x: rect.midX, y: rect.maxY)))
                    }
                } else {
                    context.fill(bar, with: .color(soft))
                }
                if i == values.count - 1 && values.count <= 10 {
                    context.draw(Text("\(value)").font(.system(size: 11, weight: .bold)).foregroundColor(valueColor),
                                 at: CGPoint(x: rect.midX, y: rect.minY - 3), anchor: .bottom)
                }
            }
            if i < labels.count, !labels[i].isEmpty {
                context.draw(Text(labels[i]).font(.system(size: 11)).foregroundColor(palette.colors.secondary),
                             at: CGPoint(x: left + barWidth / 2, y: size.height), anchor: .bottom)
            }
        }

        if goal > 0 {
            let y = (chartHeight - CGFloat(goal) / top * usable).rounded() + 0.5
            var line = Path()
            line.move(to: CGPoint(x: 0, y: y))
            line.addLine(to: CGPoint(x: size.width, y: y))
            context.stroke(line, with: .color(gold.opacity(0.45)), style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
            if !goalLabel.isEmpty {
                // On a small pill of the card's colour, so it stays readable where a tall bar passes behind it.
                let label = context.resolve(Text(goalLabel).font(.system(size: 10, weight: .bold))
                    .foregroundColor(gold.opacity(0.85)))
                let textSize = label.measure(in: size)
                let pill = CGRect(x: size.width - textSize.width - 6, y: y - 3 - textSize.height - 1,
                                  width: textSize.width + 6, height: textSize.height + 2)
                context.fill(Path(roundedRect: pill, cornerRadius: pill.height / 2),
                             with: .color(palette.colors.card.opacity(palette.dark ? 0.85 : 0.92)))
                context.draw(label, at: CGPoint(x: pill.midX, y: pill.midY), anchor: .center)
            }
        }
    }
}

/// A row of choices in a rounded see-through box; the chosen one glows with the accent (Android's `segmented`).
struct ProgressSegmented: View {
    @Environment(\.palette) private var palette
    let options: [String]
    @Binding var selected: Int
    var height: CGFloat = 32
    @Namespace private var glow

    var body: some View {
        let on = palette.dark ? palette.colors.accent.mix(.white, 0.25) : palette.colors.accent
        HStack(spacing: 2) {
            ForEach(options.indices, id: \.self) { i in
                let chosen = i == selected
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) { selected = i }
                } label: {
                    Text(options[i])
                        .font(.system(size: 12.5, weight: .bold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .foregroundStyle(chosen ? on : palette.colors.secondary)
                        .padding(.horizontal, 6)
                        .frame(maxWidth: .infinity, minHeight: height)
                        .background {
                            if chosen { chosenFill.matchedGeometryEffect(id: "chosen", in: glow) }
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(chosen ? .isSelected : [])
            }
        }
        .padding(4)
        .background(boxFill)
    }

    /// The box: see-through with a lit edge (dark), or the soft colour with a white edge (light).
    private var boxFill: some View {
        let shape = RoundedRectangle(cornerRadius: 18, style: .continuous)
        let c = palette.colors
        return shape
            .fill(LinearGradient(colors: palette.dark ? [.white.opacity(0.075), .white.opacity(0.03)]
                                                       : [c.soft.mix(.white, 0.45), c.soft],
                                 startPoint: .top, endPoint: .bottom))
            .overlay(shape.strokeBorder(LinearGradient(
                stops: palette.dark
                    ? [.init(color: .white.opacity(0.22), location: 0), .init(color: .white.opacity(0.08), location: 0.4),
                       .init(color: .white.opacity(0.05), location: 1)]
                    : [.init(color: .white.opacity(0.95), location: 0), .init(color: .white.opacity(0.35), location: 0.4),
                       .init(color: c.divider.opacity(0.6), location: 1)],
                startPoint: .top, endPoint: .bottom), lineWidth: 1))
    }

    /// The chosen choice: tinted with the accent, with an accent edge.
    private var chosenFill: some View {
        let shape = RoundedRectangle(cornerRadius: 14, style: .continuous)
        let accent = palette.colors.accent
        return shape
            .fill(LinearGradient(colors: [accent.opacity(palette.dark ? 0.26 : 0.2), accent.opacity(palette.dark ? 0.1 : 0.08)],
                                 startPoint: .top, endPoint: .bottom))
            .overlay(shape.strokeBorder(LinearGradient(
                stops: [.init(color: accent.opacity(0.62), location: 0), .init(color: accent.opacity(0.3), location: 0.4),
                        .init(color: accent.opacity(0.18), location: 1)],
                startPoint: .top, endPoint: .bottom), lineWidth: 1))
    }
}
