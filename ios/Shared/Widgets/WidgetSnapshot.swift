import Foundation

/// Everything the widgets show, worked out for one moment.
///
/// iOS draws a widget ahead of time: the app hands over a list of moments (`changeDates`) and what the widget
/// looks like at each. So nothing here reads the clock; every value is for `date`, which may be later today or
/// tomorrow (after midnight today's count is 0 again, after Asr the next prayer is Maghrib, and so on).
struct WidgetSnapshot: Equatable {
    let date: Date
    let language: TranslationLanguage
    let theme: AppTheme

    // Today's zikr and the days before
    let todayCount: Int
    let goal: Int
    /// Days this month with zikr, and days of the month so far.
    let monthActive: Int
    let monthDays: Int
    /// The last 7 days, oldest first, ending today.
    let week: [Int]

    /// The zikr of the latest reminder.
    let zikr: Zikr
    /// A reminder came and hasn't been answered: Done answers it.
    let reminderPending: Bool
    let status: Status

    /// Nil without a location.
    let prayer: Prayer?

    /// Evening adhkar now (otherwise morning), and how many of the list are read.
    let evening: Bool
    let adhkarDone: Int
    let adhkarTotal: Int

    let tasbih: Tasbih

    /// What the reminders are doing.
    enum Status: Equatable {
        /// Paused until resumed.
        case paused
        case pausedUntil(Date)
        case quietUntil(Date)
        case nextAt(Date)
        /// Nothing is planned (the app hasn't run yet, or notifications are off).
        case none

        var isPaused: Bool {
            switch self {
            case .paused, .pausedUntil: return true
            default: return false
            }
        }
    }

    /// The day's six times (see PrayerTimes), the prayer coming next and the one whose time it is now.
    struct Prayer: Equatable {
        let times: [Date]
        let next: Int
        /// Fajr until sunrise, nothing from sunrise to Dhuhr, then each prayer until the next one begins.
        let current: Int?
        let place: String
    }

    /// The Tasbih widget's round of 33 · 33 · 34.
    struct Tasbih: Equatable {
        /// The part being said (0…2).
        let step: Int
        let steps: Int
        let count: Int
        let target: Int
        let zikr: Zikr?
        /// All three parts are said: the next tap starts again.
        let finished: Bool
        /// 100: every part together.
        let total: Int

        /// 0…1, how full the ring is.
        var fraction: Double { finished ? 1 : Double(count) / Double(max(target, 1)) }
    }

    /// A round left alone this long starts again from the beginning, as on Android.
    static let tasbihRests: TimeInterval = 30 * 60

    init(store: Store, now: Date = Date(), calendar: Calendar = .current) {
        date = now
        language = store.language
        theme = store.appTheme
        todayCount = store.todayCount(now: now)
        goal = store.dailyGoal
        (monthActive, monthDays) = store.monthConsistency(now: now)
        week = store.lastDays(7, now: now)

        let came = Self.came(store, now)
        zikr = store.findZikr(came.last?.zikr) ?? store.findZikr(store.lastZikrID) ?? ZikrLibrary.builtIn[0]
        reminderPending = !came.isEmpty
        status = Self.status(store, now)
        prayer = Self.prayer(store, now, calendar)

        evening = store.isEvening(now: now, calendar: calendar)
        (adhkarDone, adhkarTotal) = store.doneOf(evening ? .evening : .morning, now: now)
        tasbih = Self.tasbih(store, now)
    }

    // MARK: Reminders

    /// Reminders that came and wait for an answer, oldest first: the ones Today will ask about, and the planned
    /// ones whose time has passed since the app last ran (if notifications are allowed; otherwise nothing came).
    static func came(_ store: Store, _ now: Date) -> [WaitingReminder] {
        let passed = store.notificationsAllowed ? store.plannedReminders.filter { $0.time <= now } : []
        return (store.waitingReminders.filter { $0.time <= now } + passed).sorted { $0.time < $1.time }
    }

    static func status(_ store: Store, _ now: Date) -> Status {
        if let until = store.pausedUntil, until > now {
            return until == .distantFuture ? .paused : .pausedUntil(until)
        }
        if let quiet = store.quietEnd(now) { return .quietUntil(quiet) }
        let planned = store.plannedReminders.map(\.time) + [store.nextDue].compactMap { $0 }
        if let next = planned.filter({ $0 > now }).min() { return .nextAt(next) }
        return .none
    }

    // MARK: Prayer times

    /// Today's times and the next prayer; after Isha, tomorrow's times and Fajr (Android's nextPrayer).
    static func prayer(_ store: Store, _ now: Date, _ calendar: Calendar) -> Prayer? {
        func day(_ ahead: Int) -> [Date]? {
            store.prayerTimes(on: Days.at(now, daysAhead: ahead, minute: 12 * 60, calendar: calendar))
        }
        guard let today = day(0) else { return nil }
        if let next = PrayerTimes.prayers.first(where: { today[$0] > now }) {
            return Prayer(times: today, next: next, current: current(today, next: next, now: now), place: store.placeName)
        }
        guard let tomorrow = day(1) else { return nil }
        return Prayer(times: tomorrow, next: PrayerTimes.fajr, current: PrayerTimes.isha, place: store.placeName)
    }

    /// The prayer whose time it is, given the next one (Android's currentPrayer).
    static func current(_ times: [Date], next: Int, now: Date) -> Int? {
        switch next {
        case PrayerTimes.fajr: return PrayerTimes.isha
        case PrayerTimes.dhuhr: return now < times[PrayerTimes.sunrise] ? PrayerTimes.fajr : nil
        default:
            guard let i = PrayerTimes.prayers.firstIndex(of: next), i > 0 else { return nil }
            return PrayerTimes.prayers[i - 1]
        }
    }

    // MARK: Tasbih

    /// The widget's round: (part, count in it). The part after the last one means finished.
    static func tasbihState(_ store: Store, _ now: Date) -> (step: Int, count: Int) {
        guard let last = store.widgetTasbihAt, now.timeIntervalSince(last) <= tasbihRests else { return (0, 0) }
        return (max(0, store.widgetTasbihStep), max(0, store.widgetTasbihCount))
    }

    static func tasbih(_ store: Store, _ now: Date) -> Tasbih {
        let steps = TasbihStep.afterNamaz(akbarFirst: store.tasbihAkbarFirst)
        let total = steps.reduce(0) { $0 + $1.target }
        let (step, count) = tasbihState(store, now)
        guard step < steps.count else {
            return Tasbih(step: steps.count - 1, steps: steps.count, count: total, target: total, zikr: nil,
                          finished: true, total: total)
        }
        return Tasbih(step: step, steps: steps.count, count: min(count, steps[step].target), target: steps[step].target,
                      zikr: steps[step].zikr, finished: false, total: total)
    }

    // MARK: When the widgets change by themselves

    /// The coming moments when a widget should look different without anyone touching it: midnight, each prayer
    /// time and sunrise, the adhkar changing over, quiet hours or a pause ending, each planned reminder, and the
    /// tasbih round starting again. Soonest first, a second late so the change has happened.
    static func changeDates(store: Store, now: Date = Date(), calendar: Calendar = .current, limit: Int = 40) -> [Date] {
        var dates = [Days.at(now, daysAhead: 1, minute: 0, calendar: calendar)]
        for ahead in 0...1 {
            let day = Days.at(now, daysAhead: ahead, minute: 12 * 60, calendar: calendar)
            dates += store.prayerTimes(on: day) ?? []
            dates += store.adhkarSwitches(now: day, calendar: calendar)
        }
        if let quiet = store.quietEnd(now) { dates.append(quiet) }
        if let until = store.pausedUntil, until != .distantFuture { dates.append(until) }
        if let next = store.nextDue { dates.append(next) }
        dates += store.plannedReminders.map(\.time).filter { $0 > now }.sorted().prefix(20)
        if let tapped = store.widgetTasbihAt { dates.append(tapped.addingTimeInterval(tasbihRests)) }
        let coming = Set(dates.filter { $0 > now }.map { $0.addingTimeInterval(1) })
        return Array(coming.sorted().prefix(limit))
    }
}
