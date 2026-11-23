import CoreGraphics
import Foundation

/// "Wait until I stop typing": holds a due reminder back while you're typing, so the card doesn't land in the
/// middle of a sentence.
///
/// When a reminder is due, the card waits until no key has been pressed for `quiet` seconds, checking twice a
/// second, but never longer than `longestWait`; after that it shows anyway, so a long typing session can't
/// swallow reminders. The time since the last key press comes from
/// `CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: .keyDown)`, which needs no
/// permission (it only says *when*, never *which* key). Mouse movement doesn't count: reading or scrolling is a
/// fine moment for a reminder.
@MainActor
final class TypingPause {
    /// Seconds without a key press that count as a pause.
    nonisolated static let quiet: TimeInterval = 4
    /// The longest a due reminder waits.
    nonisolated static let longestWait: TimeInterval = 3 * 60
    static let checkEvery: TimeInterval = 0.5

    /// When the current wait began; nil when not waiting.
    private(set) var waitingSince: Date?
    private var timer: Timer?

    var isWaiting: Bool { waitingSince != nil }

    /// Seconds since the last key press anywhere on the Mac. Needs no permission.
    nonisolated static func secondsSinceKeyPress() -> TimeInterval {
        let seconds = CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: .keyDown)
        return seconds.isFinite && seconds >= 0 ? seconds : .infinity
    }

    /// Whether the card may appear: you've paused typing, or it has waited long enough.
    nonisolated static func mayShow(secondsSinceKeyPress: TimeInterval, waited: TimeInterval) -> Bool {
        secondsSinceKeyPress >= quiet || waited >= longestWait
    }

    /// Calls `show` once you've paused typing: straight away if you aren't typing now, otherwise from a
    /// half-second timer. While it waits, `stillDue` is checked too; if it turns false (paused, active hours
    /// ended, another card appeared) the wait ends without showing anything. Does nothing if already waiting.
    func wait(now: Date = Date(), stillDue: @escaping () -> Bool, show: @escaping () -> Void) {
        guard waitingSince == nil else { return }
        if Self.mayShow(secondsSinceKeyPress: Self.secondsSinceKeyPress(), waited: 0) {
            show()
            return
        }
        waitingSince = now
        let timer = Timer(timeInterval: Self.checkEvery, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self, let since = self.waitingSince else { return }
                guard stillDue() else {
                    self.cancel()
                    return
                }
                if Self.mayShow(secondsSinceKeyPress: Self.secondsSinceKeyPress(), waited: Date().timeIntervalSince(since)) {
                    self.cancel()
                    show()
                }
            }
        }
        timer.tolerance = 0.1
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    func cancel() {
        timer?.invalidate()
        timer = nil
        waitingSince = nil
    }
}
