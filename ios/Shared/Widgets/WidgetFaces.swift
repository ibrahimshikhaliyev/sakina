import AppIntents
import SwiftUI
import WidgetKit

/// What one widget shows, at one size, for one moment. The same view draws the real widgets and their previews
/// inside the app (Settings → Widgets). It needs the theme in the environment (`\.palette`).
struct WidgetFace: View {
    let kind: WidgetKind
    let family: WidgetFamily
    let data: WidgetSnapshot

    var body: some View {
        switch (kind, family) {
        case (.prayer, .accessoryRectangular): PrayerLockFace(data: data)
        case (.prayer, .accessoryInline): PrayerInlineFace(data: data)
        case (.progress, .accessoryCircular): ProgressLockFace(data: data)
        case (.zikr, _): ZikrFace(data: data)
        case (.tasbih, _): TasbihFace(data: data, wide: family == .systemMedium)
        case (.prayer, _): PrayerFace(data: data, wide: family == .systemMedium)
        case (.times, _): TimesFace(data: data)
        case (.done, _): DoneFace(data: data)
        case (.adhkar, _): AdhkarFace(data: data)
        case (.progress, _): ProgressFace(data: data)
        case (.week, _): WeekFace(data: data)
        case (.status, _): StatusFace(data: data)
        }
    }
}

// MARK: Current zikr (medium): the zikr, today's count, and Done

struct ZikrFace: View {
    @Environment(\.palette) private var palette
    let data: WidgetSnapshot

    var body: some View {
        let s = data.language.s
        let zikr = data.zikr
        let details = [zikr.arabic.isEmpty ? "" : zikr.transliteration, zikr.meaning(data.language)]
            .filter { !$0.isEmpty }.joined(separator: " · ")
        HStack(spacing: 12) {
            VStack(spacing: 3) {
                CapsLabel(s.todayOfGoal(data.todayCount, goal: data.goal), size: 10.5).minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Spacer(minLength: 0)
                if zikr.arabic.isEmpty {
                    Text(zikr.transliteration).font(.display(22)).foregroundStyle(palette.colors.text)
                        .lineLimit(2).minimumScaleFactor(0.6).multilineTextAlignment(.center)
                } else {
                    Text(zikr.arabic).font(.arabic(23)).foregroundStyle(palette.colors.text)
                        .lineLimit(2).minimumScaleFactor(0.5).multilineTextAlignment(.center)
                        .environment(\.layoutDirection, .rightToLeft)
                }
                Text(details).font(.system(size: 12)).foregroundStyle(palette.colors.secondary)
                    .lineLimit(2).minimumScaleFactor(0.85).multilineTextAlignment(.center)
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity)
            Button(intent: DoneIntent()) {
                VStack(spacing: 6) {
                    WidgetGoldCircle(dot: data.reminderPending) {
                        Image(systemName: "checkmark").font(.system(size: 22, weight: .bold))
                    }
                    .frame(width: 60, height: 60)
                    Text(s.done).font(.system(size: 12.5, weight: .semibold)).foregroundStyle(palette.bright)
                        .lineLimit(1).minimumScaleFactor(0.7)
                }
                .frame(width: 72)
                .frame(maxHeight: .infinity)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(s.done)
        }
    }
}

// MARK: Done button (small): one tap counts one

struct DoneFace: View {
    @Environment(\.palette) private var palette
    let data: WidgetSnapshot

    var body: some View {
        let s = data.language.s
        Button(intent: DoneIntent()) {
            WidgetGoldCircle(dot: data.reminderPending) {
                VStack(spacing: 0) {
                    Text("\(data.todayCount)").font(.display(data.todayCount >= 1000 ? 28 : 38, weight: .medium))
                        .lineLimit(1).minimumScaleFactor(0.6)
                        .contentTransition(.numericText())
                    Text(s.done.uppercased(with: data.language.locale))
                        .font(.system(size: 10.5, weight: .bold)).tracking(1.2)
                        .lineLimit(1).minimumScaleFactor(0.7)
                        .opacity(0.85)
                }
                .padding(.horizontal, 12)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(s.done), \(s.todayOfGoal(data.todayCount, goal: data.goal))")
    }
}

// MARK: Tasbih (small, medium): tap to count 33 · 33 · 34

struct TasbihFace: View {
    @Environment(\.palette) private var palette
    let data: WidgetSnapshot
    var wide = false

    var body: some View {
        let s = data.language.s
        let t = data.tasbih
        Button(intent: TasbihTapIntent()) {
            Group {
                if wide {
                    HStack(spacing: 16) {
                        ring(t, size: 104, number: 34)
                        VStack(spacing: 4) {
                            Spacer(minLength: 0)
                            step(t).padding(.bottom, 2)
                            if t.finished {
                                Text(s.tasbihComplete).font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(palette.gold).multilineTextAlignment(.center)
                                    .lineLimit(3).minimumScaleFactor(0.8)
                            } else {
                                Text(t.zikr?.arabic ?? "").font(.arabic(25)).foregroundStyle(palette.colors.text)
                                    .lineLimit(1).minimumScaleFactor(0.6)
                                    .environment(\.layoutDirection, .rightToLeft)
                                Text(t.zikr?.transliteration ?? "").font(.system(size: 13))
                                    .foregroundStyle(palette.colors.secondary).lineLimit(1)
                            }
                            Spacer(minLength: 0)
                        }
                        .frame(maxWidth: .infinity)
                    }
                } else {
                    VStack(spacing: 5) {
                        step(t).frame(maxWidth: .infinity, minHeight: 24, alignment: .leading)
                        ring(t, size: 74, number: 26)
                        Text(t.finished ? s.done : (t.zikr?.transliteration ?? ""))
                            .font(.system(size: 12.5, weight: .medium))
                            .foregroundStyle(t.finished ? palette.gold : palette.colors.secondary)
                            .lineLimit(1).minimumScaleFactor(0.8)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(t.finished ? s.tasbihComplete
                            : "\(s.ofGoal(t.count, goal: t.target)), \(t.zikr?.transliteration ?? "")")
        .overlay(alignment: .topTrailing) {
            Button(intent: TasbihResetIntent()) {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundStyle(palette.colors.secondary)
                    .frame(width: 26, height: 26)
                    .background(Circle().fill(palette.dark ? Color.white.opacity(0.08) : palette.colors.soft))
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(s.reset)
        }
    }

    /// "1 / 3", or a gold tick when all three are said.
    @ViewBuilder private func step(_ t: WidgetSnapshot.Tasbih) -> some View {
        if t.finished {
            Image(systemName: "checkmark").font(.system(size: 13, weight: .bold)).foregroundStyle(palette.gold)
        } else {
            CapsLabel("\(t.step + 1) / \(t.steps)", size: 11)
        }
    }

    private func ring(_ t: WidgetSnapshot.Tasbih, size: CGFloat, number: CGFloat) -> some View {
        ZStack {
            ProgressRing(fraction: t.fraction, lineWidth: size * 0.085, gold: t.finished)
                .widgetAccentable()
            VStack(spacing: -1) {
                Text("\(t.count)").font(.display(number)).foregroundStyle(palette.colors.text)
                    .contentTransition(.numericText())
                if !t.finished {
                    Text("/ \(t.target)").font(.system(size: size * 0.125)).foregroundStyle(palette.colors.secondary)
                }
            }
        }
        .frame(width: size, height: size)
    }
}

// MARK: Next prayer (small, medium): the time left; the wide one adds the day's times

struct PrayerFace: View {
    @Environment(\.palette) private var palette
    let data: WidgetSnapshot
    var wide = false

    var body: some View {
        let s = data.language.s
        if let prayer = data.prayer {
            let name = s.prayerNames[prayer.next]
            let time = Fmt.time(prayer.times[prayer.next])
            if wide {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 2) {
                            CapsLabel([s.nextPrayer, prayer.place].filter { !$0.isEmpty }.joined(separator: " · "), size: 10.5).minimumScaleFactor(0.7)
                            HStack(alignment: .firstTextBaseline, spacing: 8) {
                                Text(name).font(.display(25)).foregroundStyle(palette.colors.text)
                                Text(time).font(.system(size: 18, weight: .bold)).foregroundStyle(palette.bright)
                                    .widgetAccentable()
                            }
                            .lineLimit(1).minimumScaleFactor(0.7)
                        }
                        Spacer(minLength: 8)
                        countdown(prayer)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(palette.colors.text)
                            .multilineTextAlignment(.center)
                            .minimumScaleFactor(0.8)
                            .frame(width: 98, height: 26)
                            .background(Capsule().fill(palette.dark ? Color.white.opacity(0.08) : palette.colors.soft))
                    }
                    Spacer(minLength: 0)
                    PrayerRow(data: data, prayer: prayer, icons: false)
                }
            } else {
                VStack(alignment: .leading, spacing: 1) {
                    CapsLabel(s.nextPrayer, size: 10.5).minimumScaleFactor(0.7)
                    Spacer(minLength: 0)
                    Text(name).font(.display(27)).foregroundStyle(palette.colors.text)
                        .lineLimit(1).minimumScaleFactor(0.6)
                    Text(time).font(.system(size: 21, weight: .bold)).foregroundStyle(palette.bright)
                        .lineLimit(1).minimumScaleFactor(0.7)
                        .widgetAccentable()
                    Spacer(minLength: 0)
                    HStack(spacing: 5) {
                        Image(systemName: "clock").font(.system(size: 11.5, weight: .medium))
                        countdown(prayer).font(.system(size: 13.5, weight: .medium)).multilineTextAlignment(.leading)
                    }
                    .foregroundStyle(palette.colors.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            }
        } else {
            PrayerSetUp(data: data)
        }
    }

    private func countdown(_ prayer: WidgetSnapshot.Prayer) -> some View {
        WidgetCountdown(from: data.date, end: prayer.times[prayer.next], language: data.language)
    }
}

/// Without a location: where to set the prayer times up (a tap opens Settings there).
struct PrayerSetUp: View {
    @Environment(\.palette) private var palette
    let data: WidgetSnapshot

    var body: some View {
        let s = data.language.s
        VStack(alignment: .leading, spacing: 6) {
            IconTile(symbol: "clock", size: 34)
            Spacer(minLength: 0)
            CapsLabel(s.prayerTimes, size: 10.5).minimumScaleFactor(0.7)
            Text(s.setUpPrayer).font(.system(size: 15, weight: .semibold)).foregroundStyle(palette.colors.text)
                .lineLimit(2).minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}

/// The day's six times side by side. With icons (the Prayer times widget), the current prayer is a filled pill and
/// the next one is outlined; without (under Next prayer), the next one has a soft highlight.
struct PrayerRow: View {
    @Environment(\.palette) private var palette
    @Environment(\.widgetRenderingMode) private var mode
    let data: WidgetSnapshot
    let prayer: WidgetSnapshot.Prayer
    let icons: Bool

    var body: some View {
        let s = data.language.s
        let c = palette.colors
        HStack(spacing: 2) {
            ForEach(0..<6, id: \.self) { i in
                let now = icons && i == prayer.current
                let next = i == prayer.next
                let filled = now && mode == .fullColor
                let dim = i == PrayerTimes.sunrise
                let shape = RoundedRectangle(cornerRadius: 13, style: .continuous)
                VStack(spacing: icons ? 5 : 3) {
                    if icons {
                        Image(systemName: PrayerSymbols.all[i]).font(.system(size: 15))
                            .foregroundStyle(filled ? c.onButton : (dim ? c.secondary : palette.bright))
                            .frame(height: 18)
                    }
                    Text(s.prayerNames[i]).font(.system(size: 10.5, weight: now || next ? .bold : .semibold))
                        .foregroundStyle(filled ? c.onButton : (next && !icons ? palette.bright : c.secondary))
                    Text(Fmt.time(prayer.times[i])).font(.system(size: 13, weight: now || next ? .bold : .regular))
                        .foregroundStyle(filled ? c.onButton : (dim ? c.secondary : c.text))
                }
                .lineLimit(1).minimumScaleFactor(0.65)
                .frame(maxWidth: .infinity)
                .padding(.vertical, icons ? 9 : 7)
                .padding(.horizontal, 1)
                .background {
                    if filled {
                        shape.fill(LinearGradient(colors: [c.button.mix(.white, 0.16), c.button.mix(.black, 0.06)],
                                                  startPoint: .top, endPoint: .bottom))
                    } else if now {
                        shape.fill(.white.opacity(0.2))
                    } else if next && icons {
                        shape.strokeBorder(palette.bright.opacity(0.55), lineWidth: 1.2)
                    } else if next {
                        shape.fill(c.accent.opacity(0.13))
                    }
                }
                .accessibilityElement(children: .combine)
            }
        }
    }
}

// MARK: Prayer times (medium): all six with icons

struct TimesFace: View {
    @Environment(\.palette) private var palette
    let data: WidgetSnapshot

    var body: some View {
        let s = data.language.s
        if let prayer = data.prayer {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 8) {
                    CapsLabel([s.prayerTimes, prayer.place].filter { !$0.isEmpty }.joined(separator: " · "), size: 10.5).minimumScaleFactor(0.7)
                    WidgetCountdown(from: data.date, end: prayer.times[prayer.next], language: data.language,
                                    lead: s.prayerNames[prayer.next])
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(palette.bright)
                        .multilineTextAlignment(.trailing)
                        .minimumScaleFactor(0.8)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
                Spacer(minLength: 6)
                PrayerRow(data: data, prayer: prayer, icons: true)
                Spacer(minLength: 2)
            }
        } else {
            PrayerSetUp(data: data)
        }
    }
}

// MARK: Adhkar (small): morning or evening, how many are read

struct AdhkarFace: View {
    @Environment(\.palette) private var palette
    let data: WidgetSnapshot

    var body: some View {
        let s = data.language.s
        let complete = data.adhkarDone >= data.adhkarTotal
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                IconTile(symbol: data.evening ? "sunset" : "sunrise", size: 34)
                Spacer()
                if complete {
                    Image(systemName: "checkmark.circle.fill").font(.system(size: 20)).foregroundStyle(palette.gold)
                        .widgetAccentable()
                }
            }
            Spacer(minLength: 0)
            Text(data.evening ? s.eveningAdhkar : s.morningAdhkar)
                .font(.system(size: 15.5, weight: .semibold)).foregroundStyle(palette.colors.text)
                .lineLimit(2).minimumScaleFactor(0.8)
            Text(s.ofGoal(data.adhkarDone, goal: data.adhkarTotal))
                .font(.system(size: 12.5)).foregroundStyle(complete ? palette.gold : palette.colors.secondary)
                .lineLimit(1)
            ThinBar(fraction: Double(data.adhkarDone) / Double(max(data.adhkarTotal, 1)), height: 5)
                .padding(.top, 4)
                .widgetAccentable()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

// MARK: Today (small): a ring towards the daily goal, and days this month

struct ProgressFace: View {
    @Environment(\.palette) private var palette
    let data: WidgetSnapshot

    var body: some View {
        let s = data.language.s
        let reached = data.todayCount >= data.goal
        VStack(spacing: 6) {
            ZStack {
                ProgressRing(fraction: Double(data.todayCount) / Double(data.goal), lineWidth: 8, gold: reached)
                    .widgetAccentable()
                VStack(spacing: -1) {
                    Text(Fmt.number(data.todayCount, data.language))
                        .font(.display(data.todayCount >= 1000 ? 22 : 28)).foregroundStyle(palette.colors.text)
                        .lineLimit(1).minimumScaleFactor(0.6)
                    Text("/ \(data.goal)").font(.system(size: 11)).foregroundStyle(palette.colors.secondary)
                }
                .padding(.horizontal, 14)
            }
            .aspectRatio(1, contentMode: .fit)
            .frame(maxHeight: .infinity)
            if reached {
                Text(s.goalReached).font(.system(size: 11, weight: .bold)).foregroundStyle(palette.gold)
                    .lineLimit(2).minimumScaleFactor(0.75).multilineTextAlignment(.center)
            } else {
                HStack(spacing: 4) {
                    Image(systemName: "leaf").font(.system(size: 10.5)).foregroundStyle(palette.leaf)
                    Text(s.daysOf(data.monthActive, days: data.monthDays)).font(.system(size: 11.5))
                        .foregroundStyle(palette.colors.secondary).lineLimit(1).minimumScaleFactor(0.75)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(s.todayOfGoal(data.todayCount, goal: data.goal))
    }
}

// MARK: Last 7 days (medium): a bar for each day, today on the right

struct WeekFace: View {
    @Environment(\.palette) private var palette
    let data: WidgetSnapshot

    var body: some View {
        let s = data.language.s
        let values = data.week
        let top = max(data.goal, values.max() ?? 0, 1)
        let dayNames = (0..<values.count).map { i -> String in
            let day = Calendar.current.date(byAdding: .day, value: i - (values.count - 1), to: data.date) ?? data.date
            return s.weekdaysShort[Days.mondayIndex(day)]
        }
        VStack(spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text("\(s.history) · \(s.last7)").font(.system(size: 13.5, weight: .semibold))
                    .foregroundStyle(palette.colors.text)
                Spacer(minLength: 8)
                Text(s.averagePerDay(values.reduce(0, +) / max(values.count, 1))).font(.system(size: 12))
                    .foregroundStyle(palette.colors.secondary)
            }
            .lineLimit(1).minimumScaleFactor(0.75)
            GeometryReader { proxy in
                let room = max(proxy.size.height - 30, 10) // the number above each bar and the day under it
                HStack(alignment: .bottom, spacing: 0) {
                    ForEach(0..<values.count, id: \.self) { i in
                        let value = values[i]
                        let today = i == values.count - 1
                        let reached = value >= data.goal
                        VStack(spacing: 3) {
                            Text(value > 0 ? "\(value)" : " ").font(.system(size: 10, weight: today ? .bold : .regular))
                                .foregroundStyle(today ? palette.bright : palette.colors.secondary)
                                .lineLimit(1).minimumScaleFactor(0.7)
                            RoundedRectangle(cornerRadius: 5, style: .continuous)
                                .fill(reached
                                      ? AnyShapeStyle(LinearGradient(colors: [palette.gold.mix(.white, 0.2), palette.gold.mix(.black, 0.12)],
                                                                     startPoint: .top, endPoint: .bottom))
                                      : AnyShapeStyle(value > 0 ? palette.leaf.opacity(palette.dark ? 0.62 : 0.5) : palette.hairline))
                                .frame(width: 20, height: value > 0 ? max(room * CGFloat(value) / CGFloat(top), 6) : 3)
                                .widgetAccentable(reached)
                            Text(dayNames[i]).font(.system(size: 10.5, weight: today ? .bold : .regular))
                                .foregroundStyle(today ? palette.bright : palette.colors.secondary)
                                .lineLimit(1).minimumScaleFactor(0.7)
                        }
                        .frame(maxWidth: .infinity)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("\(dayNames[i]): \(value)")
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            }
        }
    }
}

// MARK: Reminders (small): when the next one comes; a tap opens Pause or Resume

struct StatusFace: View {
    @Environment(\.palette) private var palette
    let data: WidgetSnapshot

    var body: some View {
        let s = data.language.s
        let (label, value) = data.status.words(data.language)
        VStack(alignment: .leading, spacing: 1) {
            IconTile(symbol: data.status.symbol, size: 32)
            Spacer(minLength: 0)
            Text(label.isEmpty ? s.sectionReminders : label).font(.system(size: 12))
                .foregroundStyle(palette.colors.secondary).lineLimit(1).minimumScaleFactor(0.8)
            Text(value.isEmpty ? "—" : value).font(.system(size: 24, weight: .bold))
                .foregroundStyle(palette.colors.text).lineLimit(1).minimumScaleFactor(0.6)
            Spacer(minLength: 4)
            WidgetPill(text: data.status.isPaused ? s.resume : s.pause, primary: data.status.isPaused, height: 30)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

// MARK: Lock Screen

/// The next prayer in the rectangle under the clock: its name and time, and the time left.
struct PrayerLockFace: View {
    let data: WidgetSnapshot

    var body: some View {
        let s = data.language.s
        VStack(alignment: .leading, spacing: 1) {
            if let prayer = data.prayer {
                Text(s.nextPrayer).font(.system(size: 12, weight: .semibold)).opacity(0.75).widgetAccentable()
                Text("\(s.prayerNames[prayer.next]) \(Fmt.time(prayer.times[prayer.next]))")
                    .font(.system(size: 17, weight: .bold))
                WidgetCountdown(from: data.date, end: prayer.times[prayer.next], language: data.language)
                    .font(.system(size: 13)).multilineTextAlignment(.leading)
            } else {
                Text(s.prayerTimes).font(.system(size: 12, weight: .semibold)).opacity(0.75)
                Text(s.setUpPrayer).font(.system(size: 14, weight: .semibold)).lineLimit(2)
            }
        }
        .lineLimit(1).minimumScaleFactor(0.7)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// The next prayer in the line above the clock: "Asr 15:02".
struct PrayerInlineFace: View {
    let data: WidgetSnapshot

    var body: some View {
        let s = data.language.s
        if let prayer = data.prayer {
            Label("\(s.prayerNames[prayer.next]) \(Fmt.time(prayer.times[prayer.next]))",
                  systemImage: PrayerSymbols.all[prayer.next])
        } else {
            Label(s.setUpPrayer, systemImage: "clock")
        }
    }
}

/// Today's count in a small ring towards the goal.
struct ProgressLockFace: View {
    let data: WidgetSnapshot

    var body: some View {
        Gauge(value: Double(min(data.todayCount, data.goal)), in: 0...Double(data.goal)) {
            Image(systemName: "leaf")
        } currentValueLabel: {
            Text("\(data.todayCount)")
        }
        .gaugeStyle(.accessoryCircularCapacity)
        .widgetAccentable()
        .accessibilityLabel(data.language.s.todayOfGoal(data.todayCount, goal: data.goal))
    }
}
