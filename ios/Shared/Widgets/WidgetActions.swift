import AppIntents
import Foundation
import WidgetKit

/// What a tap on a widget's button does. iOS runs these inside the widgets, without opening the app, so they only
/// change what's saved: the widgets can't plan notifications. The app plans again the next time it runs.
enum WidgetActions {
    /// Done: counts one zikr. If a reminder came and waits for an answer, this answers the latest one, so Today
    /// doesn't ask about it again. Like any Done, it ends "remind less when busy". Returns today's count.
    @discardableResult
    static func done(store: Store = .shared, now: Date = Date()) -> Int {
        if let answered = WidgetSnapshot.came(store, now).last {
            store.removeWaiting(id: answered.id)
            let planned = store.plannedReminders
            if planned.contains(where: { $0.id == answered.id }) {
                store.plannedReminders = planned.filter { $0.id != answered.id }
            }
            store.lastZikrID = answered.zikr
        }
        let count = store.recordDone(now: now)
        store.resetFatigue()
        return count
    }

    /// A tap on the Tasbih widget: counts one (towards today too) and moves on to the next part at 33. After the
    /// last part, the next tap starts a new round and counts nothing (as on Android).
    static func tasbihTap(store: Store = .shared, now: Date = Date()) {
        let steps = TasbihStep.afterNamaz(akbarFirst: store.tasbihAkbarFirst)
        var (step, count) = WidgetSnapshot.tasbihState(store, now)
        if step >= steps.count {
            (step, count) = (0, 0)
        } else {
            count += 1
            store.recordDone(now: now)
            if count >= steps[step].target {
                step += 1
                count = 0
            }
        }
        saveTasbih(store, step, count, now)
    }

    static func tasbihReset(store: Store = .shared, now: Date = Date()) {
        saveTasbih(store, 0, 0, now)
    }

    private static func saveTasbih(_ store: Store, _ step: Int, _ count: Int, _ now: Date) {
        store.widgetTasbihStep = step
        store.widgetTasbihCount = count
        store.widgetTasbihAt = now
    }
}

// The buttons themselves. They aren't offered in the Shortcuts app (the app has no shortcuts yet).

struct DoneIntent: AppIntent {
    static let title: LocalizedStringResource = "Done"
    static let isDiscoverable = false

    func perform() async throws -> some IntentResult {
        WidgetActions.done()
        WidgetCenter.shared.reloadAllTimelines() // the count is on other widgets too
        return .result()
    }
}

struct TasbihTapIntent: AppIntent {
    static let title: LocalizedStringResource = "Count one"
    static let isDiscoverable = false

    func perform() async throws -> some IntentResult {
        WidgetActions.tasbihTap()
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

struct TasbihResetIntent: AppIntent {
    static let title: LocalizedStringResource = "Start the tasbih again"
    static let isDiscoverable = false

    func perform() async throws -> some IntentResult {
        WidgetActions.tasbihReset()
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}
