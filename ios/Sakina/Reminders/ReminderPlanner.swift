import Foundation

/// When the coming reminders appear. On Android one alarm at a time decides the next reminder when it fires
/// (Scheduler.kt). An iPhone app can't wake itself like that: every notification has to be scheduled in advance,
/// at most 64 at a time, and the app only runs again when it's opened or a notification is answered.
///
/// So the plan is made ahead, with Android's rules, as if none of the reminders gets answered:
/// - each reminder comes one interval after the previous one;
/// - one landing in quiet hours moves to one interval after they end;
/// - a prayer pauses reminders for the namaz pause from its start; the next one comes one interval after that;
/// - "Remind less when busy": after 3 unanswered in a row the intervals double, after 3 more they triple,
///   and each day starts at the normal pace again.
/// Answering (Done) or opening the app makes a new plan from that moment, so an answered reminder brings the normal
/// pace back exactly as on Android.
enum ReminderPlanner {
    struct Settings {
        var intervalMinutes: Int
        /// Remind less when busy.
        var lessWhenBusy: Bool
        /// Reminders already unanswered today (before the plan starts), from FatigueGuard.
        var unansweredToday: Int
        /// nil = running; a date = paused until then. `.distantFuture` = paused until resumed.
        var pausedUntil: Date?
        /// If a time is inside quiet hours, when they end (Store.quietEnd).
        var quietEnd: (Date) -> Date?
        /// Prayer pauses: from each prayer's start for the namaz pause (none without a location or with no pause).
        var prayerPauses: [DateInterval] = []
    }

    /// Up to `limit` reminder times after `now`, within `horizon`, in order.
    static func times(from now: Date, settings s: Settings, limit: Int, horizon: TimeInterval = 3 * 86_400,
                      calendar: Calendar = .current) -> [Date] {
        guard limit > 0, s.pausedUntil != .distantFuture else { return [] }
        let end = now.addingTimeInterval(horizon)
        let pauses = s.prayerPauses.sorted { $0.start < $1.start }
        let interval = TimeInterval(max(1, s.intervalMinutes) * 60)

        // The moment the next gap is measured from: the last reminder, or the end of a pause.
        var previous = max(now, s.pausedUntil ?? now)
        if let pause = pauses.first(where: { $0.contains(previous) }) { previous = pause.end }
        var day = Days.key(now, calendar: calendar)
        var unanswered = s.unansweredToday

        /// The wait after `reference`: stretched while earlier reminders that day went unanswered.
        func gap(after reference: Date) -> TimeInterval {
            guard s.lessWhenBusy, Days.key(reference, calendar: calendar) == day else { return interval }
            return interval * Double(FatigueGuard(day: day, unanswered: unanswered).level(today: day) + 1)
        }

        var result: [Date] = []
        while result.count < limit {
            var at = previous.addingTimeInterval(gap(after: previous))
            // Quiet hours and prayer pauses push it on; each push may land in another, so look again a few times.
            for _ in 0..<8 {
                if let quiet = s.quietEnd(at) {
                    at = quiet.addingTimeInterval(gap(after: quiet))
                } else if let pause = pauses.first(where: { $0.start > previous && $0.start <= at }) {
                    previous = pause.end
                    at = pause.end.addingTimeInterval(gap(after: pause.end))
                } else {
                    break
                }
            }
            guard at <= end else { break }
            let atDay = Days.key(at, calendar: calendar)
            if atDay != day {
                day = atDay
                unanswered = 0
            }
            result.append(at)
            previous = at
            unanswered += 1 // planned as if it goes unanswered; an answer makes a new plan
        }
        return result
    }
}
