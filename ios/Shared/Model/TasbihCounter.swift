import Foundation

/// One part of a tasbih round: the zikr said (nil in free count) and how many times (0 = no target).
struct TasbihStep: Equatable {
    let zikr: Zikr?
    let target: Int

    /// The beads on the ring: one round of the string.
    static let beads = 33

    /// After namaz: SubhanAllah 33, Alhamdulillah 33, Allahu Akbar 34, or Allahu Akbar first (34 · 33 · 33).
    /// The same as Android's afterNamazSteps.
    static func afterNamaz(akbarFirst: Bool) -> [TasbihStep] {
        let subhan = ZikrLibrary.builtIn[0], hamd = ZikrLibrary.builtIn[1], akbar = ZikrLibrary.builtIn[2]
        return akbarFirst
            ? [TasbihStep(zikr: akbar, target: 34), TasbihStep(zikr: hamd, target: 33), TasbihStep(zikr: subhan, target: 33)]
            : [TasbihStep(zikr: subhan, target: 33), TasbihStep(zikr: hamd, target: 33), TasbihStep(zikr: akbar, target: 34)]
    }

    /// Free count: one part, up to `target` (0 = no target).
    static func free(target: Int) -> [TasbihStep] { [TasbihStep(zikr: nil, target: max(0, target))] }

    /// The free count targets offered, as on Android (0 = no target).
    static let freeTargets = [33, 99, 100, 500, 1000, 0]
}

/// Where the tasbih is: the mode, the part, the count in it, whether it's finished, and how far the bead ring has
/// turned (one bead per count since the last reset). The same state and rules as Android's TasbihPage.
/// Saved as a short text ("free;step;count;finished;beads") so it can live in scene storage.
struct TasbihCounter: Equatable, RawRepresentable {
    var free = false
    var step = 0
    var count = 0
    var finished = false
    var beads = 0

    /// What a tap did.
    enum Tap: Equatable {
        /// One more.
        case counted
        /// One more, and the ring went all the way round (every 33 in free count).
        case round
        /// A part is done (33, 33…); on to the next.
        case stepDone
        /// The last part is done, or the free count reached its target.
        case finished
        /// A tap after finishing starts again (nothing counted).
        case restarted
    }

    init(free: Bool = false) {
        self.free = free
    }

    /// The part being said now.
    func current(_ steps: [TasbihStep]) -> TasbihStep {
        steps[min(max(step, 0), steps.count - 1)]
    }

    /// Counts one. After finishing, a tap starts again instead (like Android).
    mutating func tap(_ steps: [TasbihStep]) -> Tap {
        if finished {
            reset()
            return .restarted
        }
        let target = current(steps).target
        count += 1
        beads += 1
        if target > 0 && count >= target {
            if step < steps.count - 1 {
                step += 1
                count = 0
                return .stepDone
            }
            finished = true
            return .finished
        }
        return free && count % TasbihStep.beads == 0 ? .round : .counted
    }

    /// Takes back the last count, going back into the part before if this one hasn't started. Returns false if there
    /// was nothing to take back. Either way it's no longer finished.
    mutating func undo(_ steps: [TasbihStep]) -> Bool {
        defer { finished = false }
        if count > 0 {
            count -= 1
            beads = max(0, beads - 1)
            return true
        }
        if step > 0 {
            step -= 1
            count = max(0, current(steps).target - 1)
            beads = max(0, beads - 1)
            return true
        }
        return false
    }

    mutating func reset() {
        step = 0
        count = 0
        finished = false
        beads = 0
    }

    /// Beads glowing on the ring: those counted in this round. Free count goes round the 33 beads again and again.
    var lit: Int {
        if finished { return TasbihStep.beads }
        if free { return count == 0 ? 0 : (count - 1) % TasbihStep.beads + 1 }
        return min(count, TasbihStep.beads)
    }

    /// 0…1: how strongly the centre of the ring glows (how full the part is).
    func glow(_ steps: [TasbihStep]) -> Double {
        if finished { return 1 }
        let target = current(steps).target
        if target > 0 { return min(1, Double(count) / Double(target)) }
        return Double(lit) / Double(TasbihStep.beads)
    }

    // MARK: Saving

    var rawValue: String {
        [free ? 1 : 0, step, count, finished ? 1 : 0, beads].map(String.init).joined(separator: ";")
    }

    init?(rawValue: String) {
        let parts = rawValue.split(separator: ";").compactMap { Int($0) }
        guard parts.count == 5, parts[1] >= 0, parts[2] >= 0, parts[4] >= 0 else { return nil }
        free = parts[0] == 1
        step = parts[1]
        count = parts[2]
        finished = parts[3] == 1
        beads = parts[4]
    }
}
