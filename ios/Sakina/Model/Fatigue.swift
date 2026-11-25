import Foundation

/// "Remind less when I'm busy": the same rules as the Android and Mac apps.
///
/// Closing reminders without Done, one after another, usually means "not now, I'm in the middle of something".
/// Instead of nagging at the same pace, the app steps back: after 3 unanswered reminders in a row the intervals
/// double (level 1), after 3 more they triple (level 2, the most). One Done brings everything back to normal,
/// and so does a new day. The app says when it's reminding less and offers "Remind as usual".
///
/// On the iPhone a reminder is "unanswered" when its notification is dismissed or still unanswered when the next one comes.
/// Pausing reminders doesn't count: that's already a clear "not now".
struct FatigueGuard: Equatable {
    /// Unanswered reminders that make one level.
    static let perLevel = 3
    static let maxLevel = 2

    /// The day key (`Store.dayKey`) the count belongs to. A count from another day counts as 0.
    var day: String
    /// Reminders closed without Done in a row, today.
    var unanswered: Int

    static let none = FatigueGuard(day: "", unanswered: 0)

    /// 0 = as usual, 1 = intervals ×2, 2 = intervals ×3.
    func level(today: String) -> Int {
        guard day == today else { return 0 }
        return min(max(unanswered, 0) / Self.perLevel, Self.maxLevel)
    }

    /// How much longer than usual to wait before the next reminder: 1, 2 or 3.
    func intervalScale(today: String) -> Double {
        Double(level(today: today) + 1)
    }

    /// A reminder was closed without Done. A count left from an earlier day starts again from 0.
    func recordingUnanswered(today: String) -> FatigueGuard {
        FatigueGuard(day: today, unanswered: (day == today ? unanswered : 0) + 1)
    }

    /// Done, "Remind as usual", or turning the setting off: back to normal.
    static func reset(today: String) -> FatigueGuard {
        FatigueGuard(day: today, unanswered: 0)
    }
}
