import SwiftUI

/// The Progress tab, as on Android (ProgressPage.kt): today, days this month and all time; this month as a garden
/// (a leaf for each day with zikr, gold at the goal); the last 7 or 30 days as bars; and the coming days of the
/// Islamic calendar. Forgiving on purpose: there are no streaks, a missed day is just one empty day, and every
/// month starts a fresh garden.
struct ProgressPage: View {
    @EnvironmentObject private var store: Store
    @EnvironmentObject private var router: AppRouter
    @Environment(\.palette) private var palette
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// The last 30 days rather than 7. (For screenshots, a Debug build starts on 30 with `-historyDays 30`.)
    @State private var showMonth = ProgressPage.startsOnMonth
    /// How far the garden's leaves have grown in (they grow each time the tab opens).
    @State private var grow: Double = 1
    /// The sections rise into place each time the tab opens, one after another.
    @State private var entered = true
    @State private var shownDay: SacredDay?

    var body: some View {
        // Redrawn each minute, so a new day (and a new month) shows without leaving the tab.
        TimelineView(.everyMinute) { timeline in
            let now = timeline.date
            PageScroll {
                PageTitle(title: s.tabProgress).enter(0, entered)
                stats.enter(1, entered)
                garden(now).enter(2, entered)
                history(now).enter(3, entered)
                calendar(now).enter(4, entered)
            }
        }
        .onAppear { if router.tab == .progress { play() } }
        .onChange(of: router.tab) { _, tab in if tab == .progress { play() } }
        .alert(shownDay?.name(language) ?? "", isPresented: Binding(get: { shownDay != nil },
                                                                    set: { if !$0 { shownDay = nil } })) {
            Button("OK", role: .cancel) {}
        } message: {
            if let day = shownDay { Text("\(day.note(language))\n\n\(day.source.text(language))") }
        }
    }

    private var s: Strings { store.language.s }
    private var language: TranslationLanguage { store.language }

    private static var startsOnMonth: Bool {
        #if DEBUG
        return UserDefaults.standard.integer(forKey: "historyDays") == 30
        #else
        return false
        #endif
    }

    /// Grows the garden and brings the sections in, as when the tab is opened on Android.
    private func play() {
        var still = Transaction()
        still.disablesAnimations = true
        guard !reduceMotion else {
            withTransaction(still) { grow = 1; entered = true }
            return
        }
        withTransaction(still) { grow = 0; entered = false }
        DispatchQueue.main.async {
            entered = true
            withAnimation(.linear(duration: 1.3).delay(0.25)) { grow = 1 }
        }
    }

    // MARK: Today, this month, all time

    private var stats: some View {
        let month = store.monthConsistency
        return HStack(spacing: 8) {
            stat(Fmt.number(store.todayCount, language), s.statToday)
            stat("\(month.activeDays)/\(month.daysSoFar)", s.statThisMonth)
            stat(Fmt.number(store.totalCount, language), s.statAllTime)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 2)
    }

    private func stat(_ value: String, _ name: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(value)
                .font(.display(27))
                .foregroundStyle(palette.dark ? palette.colors.text.mix(palette.gardenGold, 0.35) : palette.colors.text)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            Text(name)
                .font(.system(size: 11.5))
                .foregroundStyle(palette.colors.secondary)
                .lineLimit(2)
        }
        .padding(.leading, 14)
        .padding(.trailing, 10)
        .padding(.top, 14)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(GlassBackground(cornerRadius: 20))
        .accessibilityElement(children: .combine)
    }

    // MARK: This month's garden

    private func garden(_ now: Date) -> some View {
        let month = store.monthConsistency
        let counts = store.thisMonthCounts(now: now)
        let goal = store.dailyGoal
        let tally = ProgressMath.tally(counts, goal: goal)
        return VStack(spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(ProgressMath.monthName(now, language))
                    .font(.display(23))
                    .foregroundStyle(palette.colors.text)
                    .lineLimit(1)
                Spacer(minLength: 0)
                Text(s.daysOf(month.activeDays, days: month.daysSoFar))
                    .font(.system(size: 12.5, weight: .bold))
                    .foregroundStyle(palette.bright)
                    .lineLimit(1)
            }
            .padding(.horizontal, 4)
            .accessibilityElement(children: .combine)
            MonthGarden(counts: counts,
                        daysInMonth: ProgressMath.daysInMonth(of: now),
                        firstWeekday: ProgressMath.firstWeekday(of: now),
                        goal: goal,
                        weekdayLabels: s.weekdaysShort.map { String($0.prefix(2)) },
                        grow: grow)
                .padding(.top, 12)
                .accessibilityElement()
                .accessibilityLabel("\(s.legendGoal): \(tally.goal), \(s.legendSome): \(tally.some), "
                    + "\(s.legendMissed): \(tally.missed)")
            GardenLegend()
                .padding(.top, 10)
        }
        .padding(.horizontal, 14)
        .padding(.top, 16)
        .padding(.bottom, 14)
        .frame(maxWidth: .infinity)
        .background(GlassBackground())
    }

    // MARK: History: the last 7 or 30 days

    private func history(_ now: Date) -> some View {
        let days = showMonth ? 30 : 7
        let values = store.lastDays(days)
        let goal = store.dailyGoal
        return VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                Text(s.history)
                    .font(.display(23))
                    .foregroundStyle(palette.colors.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .padding(.leading, 2)
                Spacer(minLength: 0)
                ProgressSegmented(options: [s.last7, s.last30],
                                  selected: Binding(get: { showMonth ? 1 : 0 }, set: { showMonth = $0 == 1 }))
                    .frame(width: 170)
            }
            HistoryBars(values: values, goal: goal,
                        labels: ProgressMath.historyLabels(days: days, weekdaysShort: s.weekdaysShort, now: now),
                        goalLabel: s.goalLine(goal))
                .padding(.top, 14)
                .accessibilityElement()
                .accessibilityLabel(s.history)
                .accessibilityValue(spokenHistory(values, now: now))
            Text(s.averagePerDay(ProgressMath.average(values)))
                .font(.system(size: 12.5))
                .foregroundStyle(palette.colors.secondary)
                .padding(.top, 8)
                .padding(.leading, 2)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(GlassBackground())
    }

    /// Each day and its count, for VoiceOver ("Monday 120, Tuesday 80, …").
    private func spokenHistory(_ values: [Int], now: Date) -> String {
        values.enumerated().map { i, value in
            let day = Calendar.current.date(byAdding: .day, value: i - (values.count - 1), to: now) ?? now
            let name = values.count > 7 ? Fmt.dayMonth(day, language) : Fmt.weekday(day, language)
            return "\(name) \(value)"
        }
        .joined(separator: ", ")
    }

    // MARK: The coming days of the Islamic calendar

    @ViewBuilder private func calendar(_ now: Date) -> some View {
        let upcoming = IslamicCalendarDays.upcoming(offsetDays: store.hijriOffset, count: 3, now: now)
        if !upcoming.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                // Upper-cased in the language first, so a Turkish or Azerbaijani i becomes İ.
                CapsLabel(s.islamicCalendar.uppercased(with: language.locale))
                    .padding(.leading, 4)
                    .padding(.top, 10)
                VStack(spacing: 0) {
                    ForEach(Array(upcoming.enumerated()), id: \.element.day.id) { i, item in
                        if i > 0 {
                            Rectangle().fill(palette.hairline).frame(height: 1).padding(.horizontal, 18)
                        }
                        dayRow(item.day, inDays: item.daysFromToday, symbol: ["moon", "calendar", "sparkle"][i % 3])
                    }
                }
                .background(GlassBackground())
            }
        }
    }

    private func dayRow(_ day: SacredDay, inDays: Int, symbol: String) -> some View {
        let today = inDays == 0
        return Button { shownDay = day } label: {
            HStack(spacing: 12) {
                IconTile(symbol: symbol, size: 38)
                VStack(alignment: .leading, spacing: 2) {
                    Text(day.name(language))
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(today ? palette.bright : palette.colors.text)
                    if today {
                        Text(day.note(language))
                            .font(.system(size: 12.5))
                            .foregroundStyle(palette.colors.secondary)
                            .lineLimit(3)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Text(s.inDays(inDays))
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(palette.bright)
                    .lineLimit(1)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(palette.colors.accent.opacity(0.12)))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .buttonStyle(RowPressStyle())
    }
}

/// A row that lights up faintly while pressed (Android's ripple).
private struct RowPressStyle: ButtonStyle {
    @Environment(\.palette) private var palette

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(configuration.isPressed ? (palette.dark ? Color.white.opacity(0.06) : palette.colors.soft) : .clear)
    }
}

/// Rising into place: faded in and 14 points lower until `shown`, then up after a short delay for its place.
private struct Enter: ViewModifier {
    let index: Int
    let shown: Bool

    func body(content: Content) -> some View {
        content
            .opacity(shown ? 1 : 0)
            .offset(y: shown ? 0 : 14)
            .animation(shown ? .timingCurve(0.2, 0.8, 0.3, 1, duration: 0.42).delay(0.045 * Double(index)) : nil,
                       value: shown)
    }
}

private extension View {
    func enter(_ index: Int, _ shown: Bool) -> some View { modifier(Enter(index: index, shown: shown)) }
}
