import Foundation

/// When reminders may appear: on the chosen weekdays, from `start` to `end`.
struct ActiveHours: Equatable {
    var enabled: Bool
    /// `Calendar` weekday numbers: 1 = Sunday, 2 = Monday … 7 = Saturday.
    var weekdays: Set<Int>
    /// Minutes after midnight, e.g. 8:00 = 480.
    var start: Int
    var end: Int

    /// Monday to Friday, 08:00–17:00.
    static let standard = ActiveHours(enabled: true, weekdays: [2, 3, 4, 5, 6], start: 8 * 60, end: 17 * 60)

    /// Whether reminders may appear at `date`. Always true when the schedule is off.
    ///
    /// If `end` is earlier than `start` (e.g. 22:00–02:00), the hours run past midnight and belong
    /// to the day they start on. If `start` and `end` are the same, it's the whole day.
    func contains(_ date: Date, calendar: Calendar = .current) -> Bool {
        guard enabled else { return true }
        let c = calendar.dateComponents([.weekday, .hour, .minute], from: date)
        guard let weekday = c.weekday else { return true }
        let minute = (c.hour ?? 0) * 60 + (c.minute ?? 0)
        if start < end {
            return weekdays.contains(weekday) && minute >= start && minute < end
        }
        let previousDay = weekday == 1 ? 7 : weekday - 1
        return (weekdays.contains(weekday) && minute >= start)
            || (weekdays.contains(previousDay) && minute < end)
    }

    /// The next time active hours begin, after `date`. nil when the schedule is off or no day is chosen.
    func nextStart(after date: Date, calendar: Calendar = .current) -> Date? {
        guard enabled, !weekdays.isEmpty else { return nil }
        let today = calendar.startOfDay(for: date)
        for offset in 0...7 {
            guard let day = calendar.date(byAdding: .day, value: offset, to: today),
                  weekdays.contains(calendar.component(.weekday, from: day)),
                  let begin = calendar.date(bySettingHour: start / 60, minute: start % 60, second: 0, of: day),
                  begin > date
            else { continue }
            return begin
        }
        return nil
    }
}

/// How long to wait after a card closes before the next one.
enum ReminderInterval: Equatable {
    case minutes(Int)
    /// A different random wait each time, between 5 and 15 minutes.
    case random

    static let randomRange: ClosedRange<TimeInterval> = 5 * 60 ... 15 * 60

    /// Seconds until the next reminder. For `.random`, a new value every time.
    func nextDelay() -> TimeInterval {
        switch self {
        case .minutes(let minutes): return TimeInterval(max(1, minutes) * 60)
        case .random: return TimeInterval.random(in: Self.randomRange)
        }
    }
}

/// One line of the menu's status, e.g. "Next reminder at 10:05".
enum ScheduleStatus: Equatable {
    /// `until` is nil for "until I resume".
    case paused(until: Date?)
    /// `back` is when active hours begin again; nil if no weekday is chosen.
    case outsideHours(back: Date?)
    case onScreen
    case next(Date)
    /// The next reminder would come after active hours end. `back` is when they begin again.
    case noMoreUntil(Date?)
}

/// Decides when the next card appears. The manual pause and the active hours are independent:
/// reminders appear only when neither of them is holding them back.
@MainActor
final class ReminderScheduler {
    /// When the next card should appear.
    private(set) var nextDue: Date
    /// nil = running; a date = paused until then; `.distantFuture` = paused until resumed.
    private(set) var pausedUntil: Date?

    private let hours: () -> ActiveHours
    private let interval: () -> ReminderInterval
    /// Multiplies every interval: 1 normally, 2 or 3 while "Remind less when I'm busy" has stepped back (`FatigueGuard`).
    private let scale: () -> Double
    private var wasInActiveHours: Bool
    private var lastTick: Date

    init(now: Date = Date(), hours: @escaping () -> ActiveHours, interval: @escaping () -> ReminderInterval,
         scale: @escaping () -> Double = { 1 }) {
        self.hours = hours
        self.interval = interval
        self.scale = scale
        nextDue = now.addingTimeInterval(interval().nextDelay() * max(scale(), 1))
        wasInActiveHours = hours().contains(now)
        lastTick = now
    }

    var isPaused: Bool { pausedUntil != nil }

    /// True when cards can appear now: not paused, and inside active hours (or the schedule is off).
    func remindersOn(now: Date = Date()) -> Bool {
        !isPaused && hours().contains(now)
    }

    /// The next card comes one interval from now (times the fatigue scale).
    func scheduleNext(from now: Date = Date()) {
        nextDue = now.addingTimeInterval(interval().nextDelay() * max(scale(), 1))
    }

    /// True when a card would appear now if nothing else held it back: not paused, inside active hours, and due.
    func isDue(now: Date = Date()) -> Bool {
        remindersOn(now: now) && now >= nextDue
    }

    /// Pauses for `minutes`, or until `resume()` when nil.
    func pause(minutes: Int?, now: Date = Date()) {
        pausedUntil = minutes.map { now.addingTimeInterval(TimeInterval($0 * 60)) } ?? .distantFuture
    }

    /// Ends a pause; the next card comes one interval later.
    func resume(now: Date = Date()) {
        pausedUntil = nil
        scheduleNext(from: now)
    }

    /// Ends a pause without rescheduling (used by "Remind Me Now", whose card schedules the next one when it closes).
    func clearPause() {
        pausedUntil = nil
    }

    /// Called every couple of seconds. Returns true when a card should appear now.
    func tick(now: Date = Date(), cardShowing: Bool) -> Bool {
        defer { lastTick = now }

        // A timed pause ends by itself; the next card comes one interval later.
        if let until = pausedUntil, now >= until {
            pausedUntil = nil
            scheduleNext(from: now)
        }

        // Active hours (re)started: the next card comes one interval after that. This also catches a
        // start that passed while the Mac was asleep, so you don't get a card the moment you wake it.
        let hours = self.hours()
        let inHours = hours.contains(now)
        if inHours {
            let passedStart = hours.nextStart(after: lastTick).map { $0 <= now } ?? false
            if !wasInActiveHours || passedStart { scheduleNext(from: now) }
        }
        wasInActiveHours = inHours

        return !isPaused && inHours && !cardShowing && now >= nextDue
    }

    /// What the menu says about the schedule. Pause and active hours each get a line when they apply.
    func status(now: Date = Date(), cardShowing: Bool) -> [ScheduleStatus] {
        let hours = self.hours()
        var lines: [ScheduleStatus] = []
        if let until = pausedUntil {
            lines.append(.paused(until: until == .distantFuture ? nil : until))
        }
        if !hours.contains(now) {
            lines.append(.outsideHours(back: hours.nextStart(after: now)))
        }
        guard lines.isEmpty else { return lines }
        if cardShowing { return [.onScreen] }
        if !hours.contains(nextDue) { return [.noMoreUntil(hours.nextStart(after: nextDue))] }
        return [.next(nextDue)]
    }
}
