import SwiftUI
import UserNotifications

/// The Today tab, as on Android (TodayPage.kt): the Hijri date, today's zikr against the goal, the next reminder
/// with Remind me now and Pause, today's adhkar, prayer times, your lists, the next special day and the verse.
struct TodayPage: View {
    @EnvironmentObject private var store: Store
    @EnvironmentObject private var router: AppRouter
    @Environment(\.palette) private var palette
    @Environment(\.scenePhase) private var scenePhase
    @State private var notificationsOff = false

    var body: some View {
        NavigationStack {
            // Redrawn each minute, so the next reminder, the next prayer and "now" stay current.
            TimelineView(.everyMinute) { timeline in
                let now = timeline.date
                PageScroll {
                    header(now)
                    if !store.waitingReminders.isEmpty { WaitingRemindersCard() }
                    hero(now)
                    reminderCard(now)
                    if notificationsOff { notificationsNotice }
                    adhkarTiles(now)
                    prayerCard(now)
                    lists
                    comingUp(now)
                    quote
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $router.duaTime) { time in MyDuasView(time: time) }
        }
        .task(id: scenePhase) {
            notificationsOff = await Notifier.shared.authorizationStatus() == .denied
        }
        .task(id: "\(router.pauseAsked) \(scenePhase)") {
            // The Reminders widget was tapped: ask once the app is in front.
            guard router.pauseAsked, scenePhase == .active else { return }
            try? await Task.sleep(for: .milliseconds(350))
            guard !Task.isCancelled else { return }
            router.pauseAsked = false
            router.choosingPause = true
        }
    }

    private var s: Strings { store.language.s }
    private var language: TranslationLanguage { store.language }

    // MARK: Header: the special day or weekday, the Hijri date

    private func header(_ now: Date) -> some View {
        let date = Hijri.today(offsetDays: store.hijriOffset, now: now)
        let special = IslamicCalendarDays.on(now, offsetDays: store.hijriOffset).first
        let weekday = Fmt.weekday(now, language)
        let dayMonth = Fmt.dayMonth(now, language)
        return VStack(alignment: .leading, spacing: 7) {
            CapsLabel(special?.name(language) ?? weekday)
            Text("\(date.day) \(Hijri.monthName(date.month, language))")
                .font(.display(31))
                .foregroundStyle(palette.colors.text)
            Text("\(s.hijriYear(date.year)) · \(special != nil ? "\(weekday), " : "")\(dayMonth)")
                .font(.system(size: 13.5))
                .foregroundStyle(palette.colors.secondary)
        }
        .padding(.top, 34) // below tonight's moon, which shines in the sky behind
        .padding(.bottom, 6)
        .padding(.trailing, 60)
    }

    // MARK: Today's zikr

    private func hero(_ now: Date) -> some View {
        let count = store.todayCount
        let goal = store.dailyGoal
        let month = store.monthConsistency
        let goalDays = store.thisMonthCounts(now: now).filter { $0 >= goal }.count
        return VStack(spacing: 16) {
            ZStack {
                ProgressRing(fraction: Double(count) / Double(goal), lineWidth: 11)
                VStack(spacing: 4) {
                    Text(Fmt.number(count, language))
                        .font(.display(56))
                        .foregroundStyle(palette.colors.text)
                        .contentTransition(.numericText())
                    CapsLabel(s.ofGoalToday(goal), color: palette.colors.secondary, size: 10.5)
                }
            }
            .frame(width: 196, height: 196)
            .accessibilityElement(children: .combine)
            if count >= goal {
                Label(s.goalReached, systemImage: "sparkles")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(palette.gold)
            }
            HStack(spacing: 8) {
                stat("leaf", "\(month.activeDays)/\(month.daysSoFar)", s.statThisMonth)
                stat("target", "\(goalDays)", s.statGoalDays)
                stat("sparkle", Fmt.number(store.totalCount, language), s.statAllTime)
            }
        }
        .frame(maxWidth: .infinity)
        .glassCard(padding: 16)
    }

    private func stat(_ symbol: String, _ value: String, _ name: String) -> some View {
        Button { router.tab = .progress } label: {
            VStack(spacing: 3) {
                Image(systemName: symbol).font(.system(size: 15)).foregroundStyle(palette.bright)
                Text(value).font(.system(size: 17, weight: .bold)).foregroundStyle(palette.colors.text).lineLimit(1)
                    .minimumScaleFactor(0.7)
                Text(name).font(.system(size: 11)).foregroundStyle(palette.colors.secondary)
                    .multilineTextAlignment(.center).lineLimit(2)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .padding(.horizontal, 4)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(palette.dark ? Color.white.opacity(0.04) : palette.colors.soft)
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(palette.hairline, lineWidth: 1)))
        }
        .buttonStyle(.plain)
    }

    // MARK: Next reminder, Remind me now, Pause

    private func status(_ now: Date) -> (title: String, value: String) {
        if store.pausedUntil == .distantFuture { return ("", s.paused) }
        if let until = store.pausedUntil { return (s.pausedUntilLabel, Fmt.time(until)) }
        if let quiet = store.quietEnd(now) { return (s.quietUntilLabel, Fmt.time(quiet)) }
        if let next = store.nextDue, next > now { return (s.nextAtLabel, Fmt.time(next)) }
        return ("", "")
    }

    private func reminderCard(_ now: Date) -> some View {
        let (title, value) = status(now)
        return VStack(alignment: .leading, spacing: 14) {
            if !value.isEmpty {
                HStack(spacing: 12) {
                    IconTile(symbol: store.isPaused ? "pause" : "bell", size: 40)
                    VStack(alignment: .leading, spacing: 1) {
                        if !title.isEmpty {
                            Text(title).font(.system(size: 12.5)).foregroundStyle(palette.colors.secondary)
                        }
                        Text(value).font(.system(size: 22, weight: .bold)).foregroundStyle(palette.colors.text)
                    }
                }
            }
            if store.fatigueLevel > 0 {
                Button { ReminderActions.remindAsUsual() } label: {
                    Text("\(s.fatigueNote) · \(s.remindAsUsual) ›")
                        .font(.system(size: 13.5)).foregroundStyle(palette.bright)
                        .multilineTextAlignment(.leading)
                }
                .buttonStyle(.plain)
            } else if store.isReturning {
                Text(s.welcomeBack).font(.system(size: 13.5)).foregroundStyle(palette.bright)
            }
            if store.waitingReminders.isEmpty, !store.mindfulDone {
                Text(language.reminderTip(done: s.done))
                    .font(.system(size: 12.5)).foregroundStyle(palette.colors.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack(spacing: 10) {
                Button(s.remindNow) { ReminderActions.remindNow() }
                    .buttonStyle(.gold)
                if store.isPaused {
                    Button(s.resume) { ReminderActions.resume() }.buttonStyle(.glass)
                } else {
                    Button(s.pause) { router.choosingPause = true }.buttonStyle(.glass)
                }
            }
        }
        .glassCard()
        // Also opened by a tap on the Reminders widget; when reminders are paused, it offers to resume them.
        .confirmationDialog(store.isPaused ? (value.isEmpty ? s.paused : "\(title) \(value)".trimmingCharacters(in: .whitespaces))
                                           : s.pauseTitle,
                            isPresented: $router.choosingPause, titleVisibility: .visible) {
            if store.isPaused {
                Button(s.resume) { ReminderActions.resume() }
            } else {
                Button(s.pause30) { ReminderActions.pause(until: Date().addingTimeInterval(30 * 60)) }
                Button(s.pause60) { ReminderActions.pause(until: Date().addingTimeInterval(60 * 60)) }
                Button(s.pauseForever) { ReminderActions.pause(until: nil) }
            }
            Button(s.cancel, role: .cancel) {}
        }
    }

    private var notificationsNotice: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(s.notificationsOffTitle).font(.system(size: 16, weight: .semibold)).foregroundStyle(palette.colors.text)
            Text(s.notificationsOffBody).font(.system(size: 13.5)).foregroundStyle(palette.colors.secondary)
            Button(s.turnOn) {
                if let url = URL(string: UIApplication.openNotificationSettingsURLString) { UIApplication.shared.open(url) }
            }
            .buttonStyle(.gold)
            .padding(.top, 4)
        }
        .glassCard(highlight: true)
    }

    // MARK: Today's adhkar

    private func adhkarTiles(_ now: Date) -> some View {
        let current: AdhkarSet = store.isEvening(now: now) ? .evening : .morning
        let columns = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]
        return VStack(alignment: .leading, spacing: 10) {
            CapsLabel(s.todaysAdhkar).padding(.top, 10).padding(.leading, 4)
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach([AdhkarSet.morning, .evening, .wird, .sleep], id: \.self) { set in
                    adhkarTile(set, isNow: set == current)
                }
            }
        }
    }

    private func adhkarTile(_ set: AdhkarSet, isNow: Bool) -> some View {
        let (done, total) = store.doneOf(set)
        let complete = done == total
        let now = isNow && !complete
        let (symbol, title): (String, String) = {
            switch set {
            case .morning: return ("sunrise", s.morningAdhkar)
            case .evening: return ("sunset", s.eveningAdhkar)
            case .wird: return ("sparkle", s.wird)
            default: return ("moon.stars", s.sleepAdhkar)
            }
        }()
        return Button {
            router.adhkarSet = set
            router.tab = .adhkar
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    IconTile(symbol: symbol, size: 34)
                    Spacer()
                    if complete { Badge(text: s.done, filled: false) } else if now { Badge(text: s.badgeNow) }
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.system(size: 15, weight: .semibold)).foregroundStyle(palette.colors.text)
                        .lineLimit(1).minimumScaleFactor(0.85)
                    Text(s.ofGoal(done, goal: total)).font(.system(size: 12.5)).foregroundStyle(palette.colors.secondary)
                }
                ThinBar(fraction: Double(done) / Double(max(total, 1)))
            }
            .glassCard(padding: 14, cornerRadius: 22, highlight: now)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(title), \(s.ofGoal(done, goal: total))")
    }

    // MARK: Prayer times

    @ViewBuilder private func prayerCard(_ now: Date) -> some View {
        if let times = store.prayerTimes(on: now) {
            let next = PrayerTimes.prayers.first { times[$0] > now }
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    CapsLabel(store.placeName.isEmpty ? s.prayerTimes : "\(s.prayerTimes) · \(store.placeName)")
                    Spacer()
                    if let next {
                        let minutes = Int(ceil(times[next].timeIntervalSince(now) / 60))
                        Text("\(s.prayerNames[next]) \(s.inTime(s.durationShort(minutes)))")
                            .font(.system(size: 12.5, weight: .bold)).foregroundStyle(palette.bright)
                    }
                }
                HStack(spacing: 0) {
                    ForEach(0..<6, id: \.self) { i in
                        let highlight = i == next
                        VStack(spacing: 4) {
                            Text(s.prayerNames[i]).font(.system(size: 10.5, weight: .bold))
                                .foregroundStyle(highlight ? palette.bright : palette.colors.secondary)
                                .lineLimit(1).minimumScaleFactor(0.7)
                            Text(Fmt.time(times[i])).font(.system(size: 14, weight: highlight ? .bold : .regular))
                                .foregroundStyle(i == PrayerTimes.sunrise ? palette.colors.secondary : palette.colors.text)
                                .lineLimit(1).minimumScaleFactor(0.7)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(highlight ? RoundedRectangle(cornerRadius: 14).fill(palette.colors.accent.opacity(0.12)) : nil)
                    }
                }
                if let lat = store.prayerLatitude, let lon = store.prayerLongitude {
                    let bearing = Int(Qibla.bearing(latitude: lat, longitude: lon).rounded())
                    let km = Int(Qibla.distanceKm(latitude: lat, longitude: lon).rounded())
                    LinkRow(symbol: "location.north.line", title: s.qibla, subtitle: s.qiblaSummary(bearing, km: km))
                }
            }
            .glassCard()
        } else {
            Button { router.openSettings(section: "prayer") } label: {
                LinkRow(symbol: "clock", title: s.setUpPrayer, subtitle: s.setUpPrayerHint).glassCard(padding: 14)
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: Zikr list and My duas

    private var lists: some View {
        let openDuas = store.duas.filter { !$0.answered }.count
        return VStack(spacing: 10) {
            NavigationLink { ZikrListView() } label: {
                LinkRow(symbol: "list.bullet", title: s.zikrList,
                        subtitle: s.zikrInReminders(store.enabledCount, total: store.allZikrs.count))
                    .glassCard(padding: 14)
            }
            NavigationLink { MyDuasView() } label: {
                LinkRow(symbol: "hands.sparkles", title: openDuas > 0 ? "\(s.myDuas) · \(openDuas)" : s.myDuas,
                        subtitle: store.hasLocation ? s.duaCount(openDuas) : s.duaNeedsLocationShort)
                    .glassCard(padding: 14)
            }
        }
        .buttonStyle(.plain)
        .padding(.top, 10)
    }

    // MARK: The next special day, and the verse

    @State private var shownDay: SacredDay?

    @ViewBuilder private func comingUp(_ now: Date) -> some View {
        if let next = IslamicCalendarDays.upcoming(offsetDays: store.hijriOffset, count: 1, now: now).first {
            Button { shownDay = next.day } label: {
                HStack(spacing: 12) {
                    IconTile(symbol: "calendar", size: 38)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(next.day.name(language)).font(.system(size: 14.5, weight: .semibold))
                            .foregroundStyle(palette.colors.text)
                        if next.daysFromToday == 0 {
                            Text(next.day.note(language)).font(.system(size: 12.5)).foregroundStyle(palette.colors.secondary)
                                .lineLimit(2)
                        }
                    }
                    Spacer(minLength: 8)
                    Text(s.inDays(next.daysFromToday)).font(.system(size: 13, weight: .bold)).foregroundStyle(palette.bright)
                }
                .glassCard(padding: 14, cornerRadius: 20)
            }
            .buttonStyle(.plain)
            .alert(shownDay?.name(language) ?? "", isPresented: Binding(get: { shownDay != nil }, set: { if !$0 { shownDay = nil } })) {
                Button("OK", role: .cancel) {}
            } message: {
                if let day = shownDay { Text("\(day.note(language))\n\n\(day.source.text(language))") }
            }
        }
    }

    private var quote: some View {
        VStack(spacing: 4) {
            ArabicText("أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ", size: 22, color: palette.colors.accent.opacity(0.85))
            Text(s.quote).font(.system(size: 12)).foregroundStyle(palette.colors.secondary).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 14)
        .padding(.horizontal, 12)
    }
}
