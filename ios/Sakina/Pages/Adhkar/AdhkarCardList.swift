import SwiftUI

/// The adhkar as a list (Android's AdhkarPage as a list): every dhikr as a card with its Arabic, transliteration,
/// meaning and virtue; tap a card each time you say it. Finished cards fade.
struct AdhkarCardList<Header: View>: View {
    @EnvironmentObject private var store: Store
    @Environment(\.palette) private var palette

    let round: AdhkarRound
    @ViewBuilder let header: () -> Header

    /// Per dhikr, changed on each count (its line swells).
    @State private var counted: [String: Int] = [:]
    @State private var sparkles = 0

    private var s: Strings { store.language.s }
    private var language: TranslationLanguage { store.language }

    var body: some View {
        PageScroll {
            header()
            summary
            VStack(spacing: 12) {
                ForEach(Array(round.list.enumerated()), id: \.element.id) { i, dhikr in
                    card(dhikr)
                        .adhkarRise(delay: 0.03 * Double(min(i, 8)))
                }
            }
        }
    }

    /// "Tap a card each time you say it · 3 / 12", or the completion message.
    private var summary: some View {
        let done = round.doneCount, total = round.list.count
        let complete = done == total
        return Text(complete ? round.completeText(s) : "\(s.tapCard) · \(done) / \(total)")
            .font(.system(size: 13.5, weight: complete ? .bold : .regular))
            .foregroundStyle(complete ? palette.bright : palette.colors.secondary)
            .padding(.horizontal, 4)
            .overlay(AdhkarSparkles(trigger: sparkles, gold: true).frame(width: 300, height: 300))
    }

    private func card(_ dhikr: Dhikr) -> some View {
        let n = round.count(dhikr)
        let done = n >= dhikr.repeatCount
        let times = s.times(dhikr.repeatCount)
        let footer = done ? "✓  \(times)" : "\(times)   ·   \(n) / \(dhikr.repeatCount)"
        return Button { count(dhikr) } label: {
            VStack(alignment: .leading, spacing: 0) {
                ArabicText(dhikr.arabic, size: 23, color: palette.colors.text, alignment: .leading)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                Text(dhikr.transliteration)
                    .font(.system(size: 13.5).italic())
                    .foregroundStyle(palette.colors.secondary)
                    .padding(.top, 10)
                Text(dhikr.meaning(language))
                    .font(.system(size: 14.5))
                    .foregroundStyle(palette.colors.text)
                    .lineSpacing(1.5)
                    .padding(.top, 6)
                if let virtue = dhikr.virtue {
                    Text("\(virtue.text(language)) — \(virtue.source.text(language))")
                        .font(.system(size: 12.5))
                        .foregroundStyle(palette.colors.secondary)
                        .padding(.top, 8)
                }
                Text(footer)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(palette.bright)
                    .contentTransition(.numericText(value: Double(n)))
                    .adhkarPop(counted[dhikr.id] ?? 0)
                    .padding(.top, 8)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(GlassBackground(cornerRadius: 24))
            .opacity(done ? 0.55 : 1)
            .contentShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        }
        .buttonStyle(AdhkarCardPress())
        .accessibilityHint(done ? "" : s.countOne)
    }

    private func count(_ dhikr: Dhikr) {
        let n = round.refreshed(store).count(dhikr)
        guard n < dhikr.repeatCount else { return }
        store.countAdhkar(dhikr, in: round.set)
        counted[dhikr.id, default: 0] += 1
        if n + 1 < dhikr.repeatCount {
            AdhkarHaptics.count()
            return
        }
        if round.refreshed(store).isComplete {
            AdhkarHaptics.listDone()
            sparkles += 1
        } else {
            AdhkarHaptics.dhikrDone()
        }
        ReminderActions.refresh() // the wird reminder goes once the wird is finished
    }
}

/// A card pressed: a little dimmer and smaller, like Android's ripple.
private struct AdhkarCardPress: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .brightness(configuration.isPressed ? 0.04 : 0)
            .scaleEffect(configuration.isPressed ? 0.985 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}
