import Foundation

#if DEBUG
/// Sample counts and progress for trying the app and taking screenshots (launch argument `-demoData YES`).
/// Only in Debug builds; it writes into the Simulator's own copy of the app's data.
enum DemoData {
    static func fill(_ store: Store, now: Date = Date(), calendar: Calendar = .current) {
        var history: [String: Int] = [:]
        var random = SeededRandom(seed: 11)
        for back in 1..<60 {
            let r = random.next()
            guard r > 0.18 else { continue } // a few days without zikr: nothing is lost
            history[Days.key(daysAgo: back, now: now, calendar: calendar)] = r > 0.55 ? 100 + Int(r * 40) : Int(r * 90)
        }
        let today = 69
        history[Days.key(now, calendar: calendar)] = today
        let data = try? JSONSerialization.data(withJSONObject: history, options: [.sortedKeys])
        store.defaults.set(data.flatMap { String(data: $0, encoding: .utf8) }, forKey: "history")
        store.defaults.set(Days.key(now, calendar: calendar), forKey: "todayKey")
        store.defaults.set(today, forKey: "todayCount")
        store.defaults.set(2240, forKey: "totalCount")
        let morning = Adhkar.list(evening: false)
        store.saveProgress(.morning, Dictionary(uniqueKeysWithValues: morning.prefix(7).map { ($0.id, $0.repeatCount) }))
        store.saveProgress(.wird, [Wird.list[0].id: 100, Wird.list[1].id: 40])
        if !store.hasLocation { // Baku, for the prayer times
            store.prayerLatitude = 40.4093
            store.prayerLongitude = 49.8671
            store.placeName = "Baku"
        }
    }
}
#endif
