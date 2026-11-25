import Foundation

/// A reminder that came and hasn't been answered: it waits on Today for "Did you say them?".
struct WaitingReminder: Codable, Equatable, Identifiable {
    /// Its notification's identifier.
    let id: String
    let time: Date
    /// The zikr it showed.
    let zikr: String
}

/// Reminders that came while you were doing something else.
///
/// iPhone can't put a one-tap Done on a notification (its buttons are behind press-and-hold, and a tap opens the
/// app), so nobody has to answer a reminder when it comes: say the zikr and carry on. The app knows which
/// reminders it scheduled (`plannedReminders`); the ones whose time has passed were delivered and wait here until
/// Today asks about them, all at once.
extension Store {
    private static let plannedKey = "plannedReminders"
    private static let waitingKey = "waitingReminders"

    private func reminders(_ key: String) -> [WaitingReminder] {
        guard let data = defaults.data(forKey: key) else { return [] }
        return (try? JSONDecoder().decode([WaitingReminder].self, from: data)) ?? []
    }

    private func save(_ list: [WaitingReminder], _ key: String) {
        if Thread.isMainThread { objectWillChange.send() } else { DispatchQueue.main.async { self.objectWillChange.send() } }
        defaults.set(try? JSONEncoder().encode(list), forKey: key)
    }

    /// The zikr reminders scheduled with iOS and not yet due.
    var plannedReminders: [WaitingReminder] {
        get { reminders(Self.plannedKey) }
        set { save(newValue, Self.plannedKey) }
    }

    /// Reminders that came and weren't answered, oldest first (today's and yesterday's).
    var waitingReminders: [WaitingReminder] { reminders(Self.waitingKey) }

    /// Moves the planned reminders whose time has passed to the waiting ones. `delivered` false (notifications
    /// aren't allowed): nothing was shown, so they're only forgotten. Each one that came today also counts for
    /// "remind less when busy", until an answer brings the normal pace back.
    func collectDelivered(now: Date = Date(), delivered: Bool, calendar: Calendar = .current) {
        let planned = plannedReminders
        let passed = planned.filter { $0.time <= now }
        var waiting = waitingReminders
        if !passed.isEmpty {
            plannedReminders = planned.filter { $0.time > now }
            if delivered {
                for reminder in passed where !waiting.contains(where: { $0.id == reminder.id }) {
                    waiting.append(reminder)
                    if calendar.isDate(reminder.time, inSameDayAs: now) { noteUnanswered() }
                }
                if let last = passed.last { lastZikrID = last.zikr }
            }
        }
        // Only today's and yesterday's are asked about; older ones are let go.
        let oldest = calendar.date(byAdding: .day, value: -1, to: calendar.startOfDay(for: now)) ?? now
        let kept = waiting.filter { $0.time >= oldest }.sorted { $0.time < $1.time }
        if kept != waitingReminders { save(kept, Self.waitingKey) }
    }

    /// A reminder shown right now (Remind me now) waits like the others.
    func addWaiting(_ reminder: WaitingReminder) {
        save(waitingReminders.filter { $0.id != reminder.id } + [reminder], Self.waitingKey)
    }

    /// One reminder was answered by itself (Done or Skip on its notification).
    func removeWaiting(id: String) {
        let waiting = waitingReminders
        guard waiting.contains(where: { $0.id == id }) else { return }
        save(waiting.filter { $0.id != id }, Self.waitingKey)
    }

    /// "Yes, count them": counts the latest `count` of the waiting reminders, each on the day it came, and lets the
    /// rest go. Like any Done, it ends "remind less when busy". Returns today's new count.
    @discardableResult
    func confirmWaiting(count: Int, now: Date = Date(), calendar: Calendar = .current) -> Int {
        let said = waitingReminders.suffix(max(0, count))
        for (day, group) in Dictionary(grouping: said, by: { calendar.startOfDay(for: $0.time) }) {
            record(group.count, on: day, now: now)
        }
        save([], Self.waitingKey)
        if !said.isEmpty { resetFatigue() }
        return todayCount
    }

    /// "No, skip": none of them are counted.
    func skipWaiting() {
        save([], Self.waitingKey)
    }
}
