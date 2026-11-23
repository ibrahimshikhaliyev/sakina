import Combine
import Foundation

/// Settings, counters, history and your own zikr, saved in UserDefaults so they survive restarts.
@MainActor
final class Store: ObservableObject {
    static let shared = Store()

    /// How many days of history to keep.
    nonisolated static let historyDays = 400

    private let defaults = UserDefaults.standard

    private enum Key {
        static let interval = "intervalMinutes"
        static let randomInterval = "randomInterval"
        static let sound = "soundEnabled"
        static let language = "translationLanguage"
        static let shortcut = "doneShortcut"
        static let customZikrs = "customZikrs"
        static let disabledZikrIDs = "disabledZikrIDs"
        static let todayCount = "todayCount"
        static let todayKey = "todayKey"
        static let totalCount = "totalCount"
        static let history = "history"
        static let hoursEnabled = "activeHoursEnabled"
        static let hoursDays = "activeHoursDays"
        static let hoursStart = "activeHoursStart"
        static let hoursEnd = "activeHoursEnd"
        static let fridaySalawat = "fridaySalawat"
        static let dailyGoal = "dailyGoal"
        static let mindfulDone = "mindfulDone"
        static let showVirtues = "showVirtues"
        static let typingPause = "typingPause"
        static let fatigueGuard = "fatigueGuard"
        static let fatigueDay = "fatigueDay"
        static let fatigueUnanswered = "fatigueUnanswered"
        static let hijriOffset = "hijriOffset"
        static let specialZikr = "specialZikr"
        static let appPause = "appPause"
        static let appPauseList = "appPauseList"
        static let appTheme = "appTheme"
    }

    private var lastSeenDay: String

    private init() {
        let d = UserDefaults.standard
        let standard = ActiveHours.standard
        d.register(defaults: [
            Key.interval: 1,
            Key.sound: true,
            Key.hoursEnabled: standard.enabled,
            Key.hoursDays: standard.weekdays.sorted(),
            Key.hoursStart: standard.start,
            Key.hoursEnd: standard.end,
            Key.fridaySalawat: true,
            Key.dailyGoal: 100,
            Key.mindfulDone: false,
            Key.showVirtues: true,
            Key.typingPause: true,
            Key.fatigueGuard: true,
            Key.hijriOffset: 0,
            Key.specialZikr: true,
            Key.appPause: false,
        ])
        translationLanguage = TranslationLanguage(rawValue: d.string(forKey: Key.language) ?? "") ?? .english
        if let data = d.data(forKey: Key.customZikrs),
           let saved = try? JSONDecoder().decode([Zikr].self, from: data) {
            customZikrs = saved
        } else {
            customZikrs = []
        }
        disabledZikrIDs = Set(d.stringArray(forKey: Key.disabledZikrIDs) ?? [])

        let days = (d.array(forKey: Key.hoursDays) ?? []).compactMap { $0 as? Int }.filter { (1...7).contains($0) }
        activeHours = ActiveHours(enabled: d.bool(forKey: Key.hoursEnabled),
                                  weekdays: days.isEmpty ? standard.weekdays : Set(days),
                                  start: Self.clampMinute(d.integer(forKey: Key.hoursStart)),
                                  end: Self.clampMinute(d.integer(forKey: Key.hoursEnd)))
        fridaySalawat = d.bool(forKey: Key.fridaySalawat)
        dailyGoal = max(1, d.integer(forKey: Key.dailyGoal))
        mindfulDone = d.bool(forKey: Key.mindfulDone)
        showVirtues = d.bool(forKey: Key.showVirtues)
        typingPause = d.bool(forKey: Key.typingPause)
        fatigueGuardEnabled = d.bool(forKey: Key.fatigueGuard)
        fatigue = FatigueGuard(day: d.string(forKey: Key.fatigueDay) ?? "", unanswered: d.integer(forKey: Key.fatigueUnanswered))
        hijriOffset = min(max(d.integer(forKey: Key.hijriOffset), Hijri.offsetRange.lowerBound), Hijri.offsetRange.upperBound)
        specialZikr = d.bool(forKey: Key.specialZikr)
        appPauseEnabled = d.bool(forKey: Key.appPause)
        if let data = d.data(forKey: Key.appPauseList),
           let saved = try? JSONDecoder().decode([PausedApp].self, from: data) {
            pausedApps = saved
        } else {
            pausedApps = []
        }
        let theme = AppTheme(rawValue: d.string(forKey: Key.appTheme) ?? "") ?? .sage
        appTheme = theme
        Theme.current = theme

        if let saved = d.dictionary(forKey: Key.history) {
            history = saved.compactMapValues { $0 as? Int }
        } else {
            // First run with history: start it from the count the app already had.
            var seeded: [String: Int] = [:]
            let count = d.integer(forKey: Key.todayCount)
            if let day = d.string(forKey: Key.todayKey), count > 0 { seeded[day] = count }
            history = seeded
            d.set(seeded, forKey: Key.history)
        }
        // The phone link was removed: forget what it saved.
        for old in ["phoneHandoff", "phoneCounts", "phoneLastContact"] { d.removeObject(forKey: old) }
        lastSeenDay = Self.dayKey()
    }

    // MARK: Settings

    var intervalMinutes: Int {
        get { max(1, defaults.integer(forKey: Key.interval)) }
        set { defaults.set(newValue, forKey: Key.interval) }
    }

    /// A fixed number of minutes, or random (5–15 minutes).
    var interval: ReminderInterval {
        get { defaults.bool(forKey: Key.randomInterval) ? .random : .minutes(intervalMinutes) }
        set {
            switch newValue {
            case .random:
                defaults.set(true, forKey: Key.randomInterval)
            case .minutes(let minutes):
                defaults.set(false, forKey: Key.randomInterval)
                intervalMinutes = minutes
            }
        }
    }

    var soundEnabled: Bool {
        get { defaults.bool(forKey: Key.sound) }
        set { defaults.set(newValue, forKey: Key.sound) }
    }

    var doneShortcut: DoneShortcut {
        get { DoneShortcut(rawValue: defaults.string(forKey: Key.shortcut) ?? "") ?? .controlOptionD }
        set { defaults.set(newValue.rawValue, forKey: Key.shortcut) }
    }

    /// The language of the whole interface and of the meanings.
    @Published var translationLanguage: TranslationLanguage {
        didSet { defaults.set(translationLanguage.rawValue, forKey: Key.language) }
    }

    @Published var activeHours: ActiveHours {
        didSet {
            defaults.set(activeHours.enabled, forKey: Key.hoursEnabled)
            defaults.set(activeHours.weekdays.sorted(), forKey: Key.hoursDays)
            defaults.set(activeHours.start, forKey: Key.hoursStart)
            defaults.set(activeHours.end, forKey: Key.hoursEnd)
        }
    }

    /// On Fridays, show salawat for about half of the reminders.
    @Published var fridaySalawat: Bool {
        didSet { defaults.set(fridaySalawat, forKey: Key.fridaySalawat) }
    }

    /// Zikr per day to aim for. Always at least 1.
    @Published var dailyGoal: Int {
        didSet { defaults.set(dailyGoal, forKey: Key.dailyGoal) }
    }

    /// Mindful Done: the card's Done button only works after 2 seconds, so you say the zikr first.
    @Published var mindfulDone: Bool {
        didSet { defaults.set(mindfulDone, forKey: Key.mindfulDone) }
    }

    /// Show a short virtue of the zikr, with its source, under the meaning on the card.
    @Published var showVirtues: Bool {
        didSet { defaults.set(showVirtues, forKey: Key.showVirtues) }
    }

    /// "Wait until I stop typing" (see `TypingPause`).
    @Published var typingPause: Bool {
        didSet { defaults.set(typingPause, forKey: Key.typingPause) }
    }

    /// The chosen colour theme. Night also makes the app's windows dark (see `Theme.applyAppearance`).
    @Published var appTheme: AppTheme {
        didSet {
            defaults.set(appTheme.rawValue, forKey: Key.appTheme)
            Theme.current = appTheme
        }
    }

    private nonisolated static func clampMinute(_ minute: Int) -> Int {
        min(max(minute, 0), 24 * 60 - 1)
    }

    // MARK: Remind less when busy

    /// "Remind less when I'm busy" (see `FatigueGuard`). Turning it off (or on) starts from normal again.
    @Published var fatigueGuardEnabled: Bool {
        didSet {
            defaults.set(fatigueGuardEnabled, forKey: Key.fatigueGuard)
            if fatigueGuardEnabled != oldValue { resetFatigue() }
        }
    }

    /// Today's run of unanswered reminders. Saved, so quitting the app doesn't reset it.
    @Published private(set) var fatigue: FatigueGuard

    /// 0 = as usual, 1 = intervals ×2, 2 = intervals ×3. Always 0 when the setting is off, and on a new day.
    var fatigueLevel: Int {
        fatigueGuardEnabled ? fatigue.level(today: Self.dayKey()) : 0
    }

    /// What the scheduler multiplies the interval by: 1, 2 or 3.
    var intervalScale: Double { Double(fatigueLevel + 1) }

    /// A reminder was closed without Done.
    func recordUnanswered() {
        guard fatigueGuardEnabled else { return }
        saveFatigue(fatigue.recordingUnanswered(today: Self.dayKey()))
    }

    /// Done or "Remind as usual": back to the normal interval.
    func resetFatigue() {
        guard fatigue.unanswered != 0 else { return }
        saveFatigue(.reset(today: Self.dayKey()))
    }

    private func saveFatigue(_ value: FatigueGuard) {
        fatigue = value
        defaults.set(value.day, forKey: Key.fatigueDay)
        defaults.set(value.unanswered, forKey: Key.fatigueUnanswered)
    }

    // MARK: Islamic calendar

    /// Days added to the Umm al-Qura date to match local moon sighting, −2…+2.
    @Published var hijriOffset: Int {
        didSet {
            // Assigning inside didSet doesn't call didSet again, so clamp and save in one go.
            let clamped = min(max(hijriOffset, Hijri.offsetRange.lowerBound), Hijri.offsetRange.upperBound)
            if clamped != hijriOffset { hijriOffset = clamped }
            defaults.set(clamped, forKey: Key.hijriOffset)
        }
    }

    /// On special days, about half of the reminders show that day's zikr (takbir, the Arafah dua, the 'afw dua).
    @Published var specialZikr: Bool {
        didSet { defaults.set(specialZikr, forKey: Key.specialZikr) }
    }

    /// Today's Hijri date, with the adjustment.
    var hijriToday: HijriDate { Hijri.of(Date(), offsetDays: hijriOffset) }

    // MARK: Pause before distracting apps

    /// Show the pause card when one of `pausedApps` comes to the front. Off by default.
    @Published var appPauseEnabled: Bool {
        didSet { defaults.set(appPauseEnabled, forKey: Key.appPause) }
    }

    /// The apps to pause before, in the order they were added.
    @Published private(set) var pausedApps: [PausedApp]

    /// Adds apps that aren't in the list yet (matched by bundle id). Adding the first ones turns the feature on,
    /// since that's clearly what you want. Returns how many were added.
    @discardableResult
    func addPausedApps(_ apps: [PausedApp]) -> Int {
        var known = Set(pausedApps.map(\.bundleID))
        var added = 0
        for app in apps where !known.contains(app.bundleID) {
            pausedApps.append(app)
            known.insert(app.bundleID)
            added += 1
        }
        guard added > 0 else { return 0 }
        savePausedApps()
        if pausedApps.count == added { appPauseEnabled = true }
        return added
    }

    func removePausedApp(_ app: PausedApp) {
        pausedApps.removeAll { $0.bundleID == app.bundleID }
        savePausedApps()
    }

    func isPausedApp(bundleID: String) -> Bool {
        pausedApps.contains { $0.bundleID == bundleID }
    }

    private func savePausedApps() {
        if let data = try? JSONEncoder().encode(pausedApps) {
            defaults.set(data, forKey: Key.appPauseList)
        }
    }

    // MARK: Zikr list

    /// Zikr you added in the app, in the order you added them.
    @Published private(set) var customZikrs: [Zikr]

    /// Zikr (built-in or your own) whose checkbox is off, so they don't appear in reminders.
    @Published private(set) var disabledZikrIDs: Set<String>

    var allZikrs: [Zikr] { ZikrLibrary.builtIn + customZikrs }

    func isEnabled(_ zikr: Zikr) -> Bool { !disabledZikrIDs.contains(zikr.id) }

    var enabledCount: Int { allZikrs.filter { isEnabled($0) }.count }

    /// The zikr that reminders choose from. Never empty.
    var activeZikrs: [Zikr] {
        let active = allZikrs.filter { isEnabled($0) }
        return active.isEmpty ? ZikrLibrary.builtIn : active
    }

    /// Turns a zikr on or off. The last zikr that's on can't be turned off.
    func setEnabled(_ enabled: Bool, for zikr: Zikr) {
        if enabled {
            disabledZikrIDs.remove(zikr.id)
        } else {
            guard isEnabled(zikr), enabledCount > 1 else { return }
            disabledZikrIDs.insert(zikr.id)
        }
        saveDisabled()
    }

    /// Adds a new zikr, or updates one you added before (matched by id).
    func saveZikr(_ zikr: Zikr) {
        if let index = customZikrs.firstIndex(where: { $0.id == zikr.id }) {
            customZikrs[index] = zikr
        } else {
            customZikrs.append(zikr)
        }
        saveCustom()
    }

    /// Adds the zikr whose ids aren't in the list yet (built-in or your own) and skips the rest.
    /// Returns how many were added.
    @discardableResult
    func importZikrs(_ zikrs: [Zikr]) -> Int {
        var known = Set(allZikrs.map(\.id))
        var added = 0
        for zikr in zikrs where !known.contains(zikr.id) {
            customZikrs.append(zikr)
            known.insert(zikr.id)
            added += 1
        }
        if added > 0 { saveCustom() }
        return added
    }

    func deleteZikr(_ zikr: Zikr) {
        customZikrs.removeAll { $0.id == zikr.id }
        disabledZikrIDs.remove(zikr.id)
        if enabledCount == 0 { disabledZikrIDs.removeAll() } // never leave the list with nothing ticked
        saveCustom()
        saveDisabled()
    }

    private func saveCustom() {
        if let data = try? JSONEncoder().encode(customZikrs) {
            defaults.set(data, forKey: Key.customZikrs)
        }
    }

    private func saveDisabled() {
        defaults.set(disabledZikrIDs.sorted(), forKey: Key.disabledZikrIDs)
    }

    // MARK: Counts and history

    /// Zikr completed today; resets to 0 automatically on a new day.
    var todayCount: Int {
        defaults.string(forKey: Key.todayKey) == Self.dayKey() ? defaults.integer(forKey: Key.todayCount) : 0
    }

    var totalCount: Int {
        defaults.integer(forKey: Key.totalCount)
    }

    /// Zikr done per day, by day key (e.g. "2026-11-20"). Only days with at least one are listed.
    @Published private(set) var history: [String: Int]

    /// Records one completed zikr and returns the new count for today.
    @discardableResult
    func recordDone() -> Int {
        let now = Date()
        let day = Self.dayKey(now)
        let today = todayCount + 1
        defaults.set(day, forKey: Key.todayKey)
        defaults.set(today, forKey: Key.todayCount)
        defaults.set(totalCount + 1, forKey: Key.totalCount)
        var updated = history
        updated[day] = today
        history = Self.pruned(updated, now: now)
        defaults.set(history, forKey: Key.history)
        resetFatigue()
        return today
    }

    /// This calendar month so far: how many days had at least one zikr, out of how many days have passed
    /// (today's day of the month, so today is included). A missed day never resets anything.
    var monthConsistency: (activeDays: Int, daysSoFar: Int) {
        Self.monthConsistency(in: history, todayCount: todayCount)
    }

    struct DayCount: Identifiable, Equatable {
        let key: String
        let date: Date
        let count: Int
        var id: String { key }
    }

    /// The last `n` days, oldest first, ending today.
    func lastDays(_ n: Int, now: Date = Date(), calendar: Calendar = .current) -> [DayCount] {
        let today = calendar.startOfDay(for: now)
        return (0..<n).reversed().compactMap { back in
            guard let date = calendar.date(byAdding: .day, value: -back, to: today) else { return nil }
            let key = Self.dayKey(date, calendar: calendar)
            return DayCount(key: key, date: date, count: history[key] ?? 0)
        }
    }

    /// Called every few seconds; lets open windows notice that the day changed at midnight.
    func refreshDay() {
        let day = Self.dayKey()
        guard day != lastSeenDay else { return }
        lastSeenDay = day
        objectWillChange.send()
    }

    // MARK: Days

    /// The key for a day, e.g. "2026-11-20" or "2026-1-5" (not zero-padded).
    nonisolated static func dayKey(_ date: Date = Date(), calendar: Calendar = .current) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return "\(c.year ?? 0)-\(c.month ?? 0)-\(c.day ?? 0)"
    }

    /// The start of the day a day key stands for, or nil if it isn't a valid day key.
    nonisolated static func date(fromDayKey key: String, calendar: Calendar = .current) -> Date? {
        let parts = key.split(separator: "-", omittingEmptySubsequences: false)
        guard parts.count == 3,
              let year = Int(parts[0]), let month = Int(parts[1]), let day = Int(parts[2]),
              (1...9999).contains(year), (1...12).contains(month), (1...31).contains(day)
        else { return nil }
        let components = DateComponents(year: year, month: month, day: day)
        guard components.isValidDate(in: calendar) else { return nil }
        return calendar.date(from: components)
    }

    /// `history` without days older than `historyDays` (and without anything that isn't a day key).
    nonisolated static func pruned(_ history: [String: Int], now: Date, calendar: Calendar = .current) -> [String: Int] {
        guard let oldest = calendar.date(byAdding: .day, value: -(historyDays - 1), to: calendar.startOfDay(for: now))
        else { return history }
        return history.filter { key, _ in
            guard let day = date(fromDayKey: key, calendar: calendar) else { return false }
            return day >= oldest
        }
    }

    /// `activeDays`: days of `today`'s month, up to and including today, with a count above 0.
    /// Today's count is `todayCount`; earlier days come from `history`. `daysSoFar`: today's day of the month.
    nonisolated static func monthConsistency(in history: [String: Int], todayCount: Int, today: Date = Date(),
                                             calendar: Calendar = .current) -> (activeDays: Int, daysSoFar: Int) {
        let daysSoFar = calendar.component(.day, from: today)
        let start = calendar.startOfDay(for: today)
        var activeDays = todayCount > 0 ? 1 : 0
        for back in stride(from: 1, to: daysSoFar, by: 1) {
            guard let day = calendar.date(byAdding: .day, value: -back, to: start) else { continue }
            if (history[dayKey(day, calendar: calendar)] ?? 0) > 0 { activeDays += 1 }
        }
        return (activeDays, daysSoFar)
    }
}
