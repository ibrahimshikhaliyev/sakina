import SwiftUI

/// The Adhkar tab, as on Android (AdhkarPage.kt): the morning or evening adhkar, the daily wird (×100), the adhkar
/// before sleep, or one sunnah moment, counted one by one with the progress kept for the day.
///
/// One by one (the default): a card per dhikr, like stories. Tap the card to count; after the last repetition it
/// moves on by itself. Swipe the card for the next or previous one. As a list: every dhikr as a card; tap a card
/// to count. Each repetition also counts as one zikr today.
struct AdhkarPage: View {
    @EnvironmentObject private var store: Store
    @EnvironmentObject private var router: AppRouter
    @Environment(\.palette) private var palette
    @Environment(\.scenePhase) private var scenePhase

    @State private var set: AdhkarSet = .morning
    /// For a sunnah moment: which one.
    @State private var momentID: String?
    /// The dhikr shown one by one.
    @State private var index = 0
    @State private var started = false
    /// Changed when the app comes back, so a new day shows a fresh list.
    @State private var refresh = 0

    var body: some View {
        let _ = refresh
        let round = AdhkarRound(set: set, momentID: momentID, store: store)
        Group {
            if round.oneByOne(flow: store.adhkarFlow) {
                AdhkarReader(round: round, index: $index) { position in header(round, position: position) }
            } else {
                AdhkarCardList(round: round) { header(round, position: nil) }
            }
        }
        .id("\(set.rawValue)-\(momentID ?? "")-\(store.adhkarFlow)")
        .onChange(of: router.adhkarSet, initial: true) { _, wanted in
            // A notification or a Today tile asked for a list: open it, then let the router forget it.
            if let wanted {
                open(wanted)
                router.adhkarSet = nil
            } else if !started {
                open(nil)
            }
        }
        .onChange(of: router.tab, initial: true) { old, new in keepScreenOn(leaving: old, showing: new) }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            refresh += 1
            keepScreenOn(leaving: nil, showing: router.tab)
        }
    }

    private var s: Strings { store.language.s }

    /// Opens a list: `newSet`, else the morning or evening adhkar by the time of day, on its first unfinished dhikr.
    private func open(_ newSet: AdhkarSet?, momentID: String? = nil) {
        started = true
        set = newSet ?? (store.isEvening() ? .evening : .morning)
        self.momentID = momentID
        index = AdhkarRound(set: set, momentID: momentID, store: store).firstUnfinished(from: 0)
        #if DEBUG
        AdhkarDebug.apply(store, set: set, index: &index)
        #endif
    }

    /// Counting keeps the screen on, as on Android: while this tab is open (the Tasbih tab does the same, so
    /// going there leaves it on).
    private func keepScreenOn(leaving old: AppRouter.Tab?, showing new: AppRouter.Tab) {
        guard new == .adhkar || old == .adhkar else { return }
        let on = new == .adhkar || new == .tasbih
        // After the other tabs have had their say in this same change.
        DispatchQueue.main.async { UIApplication.shared.isIdleTimerDisabled = on }
    }

    // MARK: Header

    private static let choices: [AdhkarSet] = [.morning, .evening, .wird, .sleep]

    /// The title, how far along ("3 / 12", one by one), the list/cards switch, and the four lists to choose from.
    @ViewBuilder private func header(_ round: AdhkarRound, position: String?) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(round.title(s))
                    .font(.display(32))
                    .foregroundStyle(palette.colors.text)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityAddTraits(.isHeader)
                if let position {
                    Text(position)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(palette.colors.secondary)
                        .monospacedDigit()
                }
                if round.list.count > 1 {
                    Button {
                        store.adhkarFlow.toggle()
                    } label: {
                        Text(store.adhkarFlow ? s.asList : s.oneByOne)
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(palette.bright)
                            .padding(.leading, 10)
                            .padding(.vertical, 10)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            if round.set != .moment {
                let options = [("sunrise", s.morning), ("sunset", s.evening), ("sparkle", s.wirdShort), ("moon.stars", s.sleepShort)]
                    .map { (symbol: $0.0, name: $0.1) }
                AdhkarSetPicker(options: options, selected: Self.choices.firstIndex(of: round.set) ?? 0) { i in
                    open(Self.choices[i])
                }
            }
        }
        .padding(.top, 28) // below tonight's moon, which shines in the sky behind
    }
}
