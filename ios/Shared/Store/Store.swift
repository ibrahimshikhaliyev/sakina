import Combine
import Foundation

/// Settings, counts, history and your own zikr, saved on the phone in UserDefaults.
///
/// A port of the Android app's Store.kt with the same keys and defaults. Every value is read from and written to
/// UserDefaults directly, like Android's SharedPreferences, so the widgets and the notification handlers always
/// see the latest. Writing any value tells SwiftUI views to refresh.
///
/// Left out on purpose, because iPhone can't do them: the locked-phone interval and "stay on screen" (iOS shows
/// notifications its own way), vibrate-only alerts, home Wi-Fi and car Bluetooth moments, and the azan through
/// silent mode.
final class Store: ObservableObject {
    static let shared = Store()

    /// The App Group the app and its widgets share. Without it (e.g. in tests), the app's own defaults.
    static let appGroup = "group.app.zikrreminder"

    let defaults: UserDefaults

    init(defaults: UserDefaults? = nil) {
        self.defaults = defaults ?? UserDefaults(suiteName: Store.appGroup) ?? .standard
        if defaults == nil { moveOldData() }
    }

    /// Before the widgets, the app wasn't in the App Group and iOS kept this data in the app's own folder, under
    /// the group's name. The first time the app runs with the group, everything is copied over (the widgets can't
    /// see the old file, and for them it isn't there).
    private func moveOldData() {
        let old = URL(fileURLWithPath: NSHomeDirectory())
            .appendingPathComponent("Library/Preferences/\(Store.appGroup).plist")
        guard FileManager.default.fileExists(atPath: old.path), defaults.object(forKey: Key.movedToGroup) == nil,
              let values = NSDictionary(contentsOf: old) as? [String: Any] else { return }
        for (key, value) in values where defaults.object(forKey: key) == nil { defaults.set(value, forKey: key) }
        defaults.set(true, forKey: Key.movedToGroup)
        try? FileManager.default.removeItem(at: old)
    }

    // MARK: Reading and writing

    private func set(_ value: Any?, _ key: String) {
        // Views must hear about changes on the main thread; notification answers can arrive on another one.
        if Thread.isMainThread {
            objectWillChange.send()
        } else {
            DispatchQueue.main.async { self.objectWillChange.send() }
        }
        if let value { defaults.set(value, forKey: key) } else { defaults.removeObject(forKey: key) }
    }

    private func bool(_ key: String, _ fallback: Bool) -> Bool {
        defaults.object(forKey: key) == nil ? fallback : defaults.bool(forKey: key)
    }

    private func int(_ key: String, _ fallback: Int) -> Int {
        defaults.object(forKey: key) == nil ? fallback : defaults.integer(forKey: key)
    }

    private func string(_ key: String) -> String? { defaults.string(forKey: key) }

    private func date(_ key: String) -> Date? { defaults.object(forKey: key) as? Date }

    private func json(_ key: String) -> Any? {
        guard let text = string(key), let data = text.data(using: .utf8) else { return nil }
        return try? JSONSerialization.jsonObject(with: data)
    }

    private func setJSON(_ object: Any, _ key: String) {
        guard let data = try? JSONSerialization.data(withJSONObject: object, options: [.sortedKeys]),
              let text = String(data: data, encoding: .utf8) else { return }
        set(text, key)
    }

    /// Today's day key, e.g. "2026-11-25".
    func dayKey(daysAgo: Int = 0, now: Date = Date()) -> String { Days.key(daysAgo: daysAgo, now: now) }

    // MARK: Language and look

    /// Defaults to the phone's language when the app has it (Russian, Azerbaijani, Turkish), otherwise English.
    var language: TranslationLanguage {
        get { TranslationLanguage.fromCode(string(Key.language)) ?? .preferred }
        set { set(newValue.code, Key.language) }
    }

    /// Colour theme (Settings → Appearance). Night & Gold is the default.
    var appTheme: AppTheme {
        get { string(Key.theme).flatMap(AppTheme.init(rawValue:)) ?? .night }
        set { set(newValue.rawValue, Key.theme) }
    }

    // MARK: Reminders

    /// The minutes between reminders. iPhone keeps at most 64 scheduled notifications and the app can only
    /// schedule more when a reminder is answered or the app is opened, so the short ones (1–10 minutes) go quiet
    /// after about 60 unanswered reminders, until then.
    static let intervalChoices = [1, 2, 5, 10, 15, 20, 30, 45, 60, 90, 120]

    var intervalMinutes: Int {
        get { max(Store.intervalChoices[0], int(Key.interval, 30)) }
        set { set(newValue, Key.interval) }
    }

    /// Play the notification sound (off: reminders arrive silently).
    var soundEnabled: Bool {
        get { bool(Key.sound, true) }
        set { set(newValue, Key.sound) }
    }

    /// Done on the reminder works only after 2 seconds, so it can't become an automatic tap.
    var mindfulDone: Bool {
        get { bool(Key.mindful, false) }
        set { set(newValue, Key.mindful) }
    }

    /// On Fridays, salawat comes up for about half of the reminders.
    var fridaySalawat: Bool {
        get { bool(Key.friday, true) }
        set { set(newValue, Key.friday) }
    }

    var dailyGoal: Int {
        get { max(1, int(Key.goal, 100)) }
        set { set(max(1, newValue), Key.goal) }
    }

    /// The zikr on the last reminder, so the next one is different.
    var lastZikrID: String? {
        get { string(Key.lastZikr) }
        set { set(newValue, Key.lastZikr) }
    }

    /// nil = running; a date = paused until then (`.distantFuture` = until resumed).
    var pausedUntil: Date? {
        get { date(Key.pausedUntil).flatMap { $0 > Date() ? $0 : nil } }
        set { set(newValue, Key.pausedUntil) }
    }

    var isPaused: Bool { pausedUntil != nil }

    /// When the next zikr reminder is scheduled (the plan's first), or nil if none is.
    var nextDue: Date? {
        get { date(Key.nextDue) }
        set { set(newValue, Key.nextDue) }
    }

    // MARK: Quiet hours

    var quietWork: QuietPeriod {
        get { QuietPeriod.decode(string(Key.quietWork), fallback: .defaultWork) }
        set { set(newValue.encode(), Key.quietWork) }
    }

    var quietSleep: QuietPeriod {
        get { QuietPeriod.decode(string(Key.quietSleep), fallback: .defaultSleep) }
        set { set(newValue.encode(), Key.quietSleep) }
    }

    /// If `date` is inside quiet hours, when they end (the later end if periods overlap).
    func quietEnd(_ date: Date) -> Date? {
        [quietWork.endIfInside(date), quietSleep.endIfInside(date)].compactMap { $0 }.max()
    }

    // MARK: Remind less when busy

    var lessWhenBusy: Bool {
        get { bool(Key.lessWhenBusy, true) }
        set {
            set(newValue, Key.lessWhenBusy)
            if !newValue { resetFatigue() }
        }
    }

    private var fatigue: FatigueGuard {
        FatigueGuard(day: string(Key.fatigueDay) ?? "", unanswered: int(Key.fatigueMissed, 0))
    }

    /// 0 = as usual, 1 = intervals ×2, 2 = ×3. Starts at 0 every day.
    var fatigueLevel: Int { lessWhenBusy ? fatigue.level(today: dayKey()) : 0 }

    /// Reminders unanswered in a row today (0 on a new day, after Done, or with the setting off).
    var unansweredToday: Int {
        guard lessWhenBusy, fatigue.day == dayKey() else { return 0 }
        return fatigue.unanswered
    }

    /// A reminder went unanswered. Returns true if the app just stepped back to reminding less.
    @discardableResult
    func noteUnanswered() -> Bool {
        guard lessWhenBusy else { return false }
        let before = fatigueLevel
        let after = fatigue.recordingUnanswered(today: dayKey())
        set(after.day, Key.fatigueDay)
        set(after.unanswered, Key.fatigueMissed)
        return after.level(today: dayKey()) > before
    }

    /// Done, or "Remind as usual": back to normal straight away.
    func resetFatigue() {
        set(dayKey(), Key.fatigueDay)
        set(0, Key.fatigueMissed)
    }

    // MARK: Virtues and the Islamic calendar

    /// A rotating virtue (hadith or verse, with its source) under each reminder.
    var showVirtues: Bool {
        get { bool(Key.showVirtues, true) }
        set { set(newValue, Key.showVirtues) }
    }

    /// Key of the virtue on the last reminder (see Virtues.key), so the next one differs.
    var lastVirtueKey: String? {
        get { string(Key.lastVirtue) }
        set { set(newValue, Key.lastVirtue) }
    }

    /// Takbir in Dhul Hijjah, the Arafah dua, the 'afw dua in Ramadan's last ten.
    var specialZikr: Bool {
        get { bool(Key.specialZikr, true) }
        set { set(newValue, Key.specialZikr) }
    }

    /// Days added to the calculated Hijri date (−2…+2) to match local moon sighting.
    var hijriOffset: Int {
        get { min(max(int(Key.hijriOffset, 0), -2), 2) }
        set { set(min(max(newValue, -2), 2), Key.hijriOffset) }
    }

    /// The evening before a recommended fast (Arafah, Ashura, white days…).
    var fastingReminders: Bool {
        get { bool(Key.fasting, true) }
        set { set(newValue, Key.fasting) }
    }

    /// Also before Mondays and Thursdays.
    var mondayThursday: Bool {
        get { bool(Key.monThu, false) }
        set { set(newValue, Key.monThu) }
    }

    /// Minute of the day for the fasting reminder.
    var calendarMinute: Int {
        get { int(Key.calendarMinute, 20 * 60) }
        set { set(newValue, Key.calendarMinute) }
    }

    // MARK: Prayer times

    var prayerLatitude: Double? {
        get { defaults.object(forKey: Key.lat) as? Double }
        set { set(newValue, Key.lat) }
    }

    var prayerLongitude: Double? {
        get { defaults.object(forKey: Key.lon) as? Double }
        set { set(newValue, Key.lon) }
    }

    var placeName: String {
        get { string(Key.place) ?? "" }
        set { set(newValue, Key.place) }
    }

    var hasLocation: Bool { prayerLatitude != nil && prayerLongitude != nil }

    var prayerMethod: PrayerMethod {
        get { string(Key.method).flatMap(PrayerMethod.init(rawValue:)) ?? .mwl }
        set { set(newValue.rawValue, Key.method) }
    }

    var asrHanafi: Bool {
        get { bool(Key.asrHanafi, false) }
        set { set(newValue, Key.asrHanafi) }
    }

    /// Minutes to pause reminders from the start of each prayer; 0 = don't pause.
    var namazPauseMinutes: Int {
        get { int(Key.namazPause, 20) }
        set { set(newValue, Key.namazPause) }
    }

    /// Today's prayer times (Fajr, sunrise…, see PrayerTimes), or nil without a location.
    func prayerTimes(on day: Date = Date()) -> [Date]? {
        PrayerTimes.today(latitude: prayerLatitude, longitude: prayerLongitude, method: prayerMethod,
                          hanafi: asrHanafi, now: day)
    }

    // MARK: Adhkar

    var adhkarEnabled: Bool {
        get { bool(Key.adhkar, true) }
        set { set(newValue, Key.adhkar) }
    }

    var morningMinute: Int {
        get { int(Key.morning, 7 * 60) }
        set { set(newValue, Key.morning) }
    }

    var eveningMinute: Int {
        get { int(Key.evening, 17 * 60 + 30) }
        set { set(newValue, Key.evening) }
    }

    /// Remind of the adhkar a little after Fajr and Asr (needs a location), instead of at fixed times.
    var adhkarAfterPrayer: Bool {
        get { bool(Key.adhkarAfterPrayer, true) }
        set { set(newValue, Key.adhkarAfterPrayer) }
    }

    var morningAfterFajr: Int {
        get { int(Key.afterFajr, 30) }
        set { set(newValue, Key.afterFajr) }
    }

    var eveningAfterAsr: Int {
        get { int(Key.afterAsr, 30) }
        set { set(newValue, Key.afterAsr) }
    }

    /// Adhkar one at a time (tap anywhere, moves on by itself) instead of a list of cards.
    var adhkarFlow: Bool {
        get { bool(Key.adhkarFlow, true) }
        set { set(newValue, Key.adhkarFlow) }
    }

    /// How many times each dhikr has been said today, per list (morning, evening, wird, before sleep).
    /// Saved as {"day": "2026-11-20", "sets": {"m": {id: n}, "e": {…}}}, like Android; a new day starts empty.
    func progress(_ set: AdhkarSet, now: Date = Date()) -> [String: Int] {
        guard let o = json(Key.adhkarProgress) as? [String: Any], o["day"] as? String == dayKey(now: now),
              let counts = (o["sets"] as? [String: Any])?[set.rawValue] as? [String: Any] else { return [:] }
        return counts.compactMapValues { ($0 as? NSNumber)?.intValue }
    }

    func saveProgress(_ set: AdhkarSet, _ progress: [String: Int]) {
        var sets: [String: Any] = [:]
        for other in AdhkarSet.allCases {
            let map = other == set ? progress : self.progress(other)
            if !map.isEmpty { sets[other.rawValue] = map }
        }
        setJSON(["day": dayKey(), "sets": sets], Key.adhkarProgress)
    }

    /// Today's count for a wird item: said in the wird plus in the morning and evening adhkar (the same words
    /// said in the adhkar are said that day too), at most its target.
    func wirdSaid(_ d: Dhikr) -> Int {
        let total = [AdhkarSet.wird, .morning, .evening].reduce(0) { $0 + (progress($1)[d.id] ?? 0) }
        return min(total, d.repeatCount)
    }

    var wirdDone: Int { Wird.list.filter { wirdSaid($0) >= $0.repeatCount }.count }

    /// A reminder in the evening if the wird isn't finished.
    var wirdReminder: Bool {
        get { bool(Key.wirdReminder, true) }
        set { set(newValue, Key.wirdReminder) }
    }

    var wirdMinute: Int {
        get { int(Key.wirdMinute, 21 * 60) }
        set { set(newValue, Key.wirdMinute) }
    }

    /// Before sleep: a reminder at this minute of the day.
    var momentBedtime: Bool {
        get { bool(Key.momentBedtime, true) }
        set { set(newValue, Key.momentBedtime) }
    }

    var bedtimeMinute: Int {
        get { int(Key.bedtimeMinute, 21 * 60 + 30) }
        set { set(newValue, Key.bedtimeMinute) }
    }

    // MARK: Tasbih

    var tasbihAkbarFirst: Bool {
        get { bool(Key.tasbihOrder, false) }
        set { set(newValue, Key.tasbihOrder) }
    }

    /// Free count target; 0 = no target.
    var tasbihFreeTarget: Int {
        get { int(Key.tasbihTarget, 33) }
        set { set(newValue, Key.tasbihTarget) }
    }

    /// Remind of the tasbih after each prayer (needs a location).
    var tasbihAfterPrayer: Bool {
        get { bool(Key.tasbihAfter, true) }
        set { set(newValue, Key.tasbihAfter) }
    }

    // MARK: My duas and times for dua

    /// Your duas, oldest first (answered ones included; they show in their own list).
    var duas: [Dua] {
        guard let array = json(Key.duas) as? [[String: Any]] else { return [] }
        return array.compactMap(Dua.fromJSON)
    }

    /// Adds `dua`, or replaces the one with its id.
    func saveDua(_ dua: Dua) {
        var list = duas
        if let i = list.firstIndex(where: { $0.id == dua.id }) { list[i] = dua } else { list.append(dua) }
        setJSON(list.map { $0.toJSON() }, Key.duas)
    }

    func deleteDua(id: String) {
        setJSON(duas.filter { $0.id != id }.map { $0.toJSON() }, Key.duas)
    }

    /// A quiet notification when the last third of the night begins (for those up for tahajjud).
    var duaLastThird: Bool {
        get { bool(Key.duaThird, false) }
        set { set(newValue, Key.duaThird) }
    }

    /// A notification an hour before Maghrib on Fridays.
    var duaFriday: Bool {
        get { bool(Key.duaFriday, true) }
        set { set(newValue, Key.duaFriday) }
    }

    /// A notification after each adhan: the time until the iqamah.
    var duaAdhan: Bool {
        get { bool(Key.duaAdhan, false) }
        set { set(newValue, Key.duaAdhan) }
    }

    // MARK: Zikr list

    /// Zikr you added, in the order you added them.
    var customZikrs: [Zikr] {
        guard let data = string(Key.custom)?.data(using: .utf8) else { return [] }
        return (try? JSONDecoder().decode([Zikr].self, from: data)) ?? []
    }

    /// Ids of zikr (built-in or your own) that are unticked, so they don't appear.
    var disabledIDs: Set<String> { Set(defaults.stringArray(forKey: Key.disabled) ?? []) }

    var allZikrs: [Zikr] { ZikrLibrary.builtIn + customZikrs }

    /// A zikr by id, including the special-day ones (takbir…) that aren't in the list.
    func findZikr(_ id: String?) -> Zikr? {
        guard let id else { return nil }
        return allZikrs.first { $0.id == id } ?? IslamicCalendarDays.specialZikrs.first { $0.id == id }
    }

    func isEnabled(_ zikr: Zikr) -> Bool { !disabledIDs.contains(zikr.id) }

    var enabledCount: Int {
        let disabled = disabledIDs
        return allZikrs.filter { !disabled.contains($0.id) }.count
    }

    /// The zikr reminders choose from. Never empty.
    var activeZikrs: [Zikr] {
        let disabled = disabledIDs
        let active = allZikrs.filter { !disabled.contains($0.id) }
        return active.isEmpty ? ZikrLibrary.builtIn : active
    }

    /// Turns a zikr on or off. The last zikr that's on can't be turned off.
    func setEnabled(_ zikr: Zikr, _ enabled: Bool) {
        var disabled = disabledIDs
        if enabled {
            disabled.remove(zikr.id)
        } else {
            guard isEnabled(zikr), enabledCount > 1 else { return }
            disabled.insert(zikr.id)
        }
        saveDisabled(disabled)
    }

    /// Adds a new zikr, or updates one you added before (matched by id).
    func saveZikr(_ zikr: Zikr) {
        var list = customZikrs
        if let i = list.firstIndex(where: { $0.id == zikr.id }) { list[i] = zikr } else { list.append(zikr) }
        saveCustom(list)
    }

    func deleteZikr(_ zikr: Zikr) {
        saveCustom(customZikrs.filter { $0.id != zikr.id })
        var disabled = disabledIDs
        disabled.remove(zikr.id)
        if !allZikrs.contains(where: { !disabled.contains($0.id) }) { disabled = [] } // never leave nothing ticked
        saveDisabled(disabled)
    }

    /// Adds zikr from an exported file, skipping ids you already have. Returns how many were added.
    @discardableResult
    func importZikrs(_ incoming: [Zikr]) -> Int {
        var existing = Set(allZikrs.map(\.id))
        var list = customZikrs
        var added = 0
        for zikr in incoming where !existing.contains(zikr.id) && !(zikr.arabic.isEmpty && zikr.transliteration.isEmpty) {
            list.append(zikr)
            existing.insert(zikr.id)
            added += 1
        }
        if added > 0 { saveCustom(list) }
        return added
    }

    private func saveCustom(_ list: [Zikr]) {
        guard let data = try? JSONEncoder().encode(list) else { return }
        set(String(data: data, encoding: .utf8), Key.custom)
    }

    private func saveDisabled(_ ids: Set<String>) {
        set(ids.sorted(), Key.disabled)
    }

    // MARK: Counts and history

    /// Zikr completed today; starts again from 0 on a new day.
    var todayCount: Int { todayCount(now: Date()) }

    /// The count for the day of `now` (a widget drawn ahead for after midnight shows 0).
    func todayCount(now: Date) -> Int {
        string(Key.todayKey) == dayKey(now: now) ? int(Key.todayCount, 0) : 0
    }

    var totalCount: Int { int(Key.total, 0) }

    /// Records one completed zikr and returns the new count for today. (Answering a reminder with Done also ends
    /// "remind less when busy"; counting on the tasbih or in the adhkar doesn't, as on Android.)
    @discardableResult
    func recordDone(now: Date = Date()) -> Int {
        let today = todayCount + 1
        var history = historyMap()
        history[dayKey(now: now)] = today
        set(dayKey(now: now), Key.todayKey)
        set(today, Key.todayCount)
        set(totalCount + 1, Key.total)
        setJSON(Days.pruned(history, keepDays: 400, now: now), Key.history)
        return today
    }

    /// Records `count` zikr said on the day of `date`: today, or an earlier day (reminders that came yesterday and
    /// are confirmed today belong to yesterday).
    func record(_ count: Int, on date: Date, now: Date = Date()) {
        guard count > 0 else { return }
        let day = Days.key(date)
        var history = historyMap()
        if day == dayKey(now: now) {
            let today = todayCount + count
            set(day, Key.todayKey)
            set(today, Key.todayCount)
            history[day] = today
        } else {
            history[day, default: 0] += count
        }
        set(totalCount + count, Key.total)
        setJSON(Days.pruned(history, keepDays: 400, now: now), Key.history)
    }

    /// Takes back one zikr counted by mistake (the tasbih counter's −1).
    func undoDone(now: Date = Date()) {
        let today = todayCount
        guard today > 0 else { return }
        var history = historyMap()
        history[dayKey(now: now)] = today - 1
        set(dayKey(now: now), Key.todayKey)
        set(today - 1, Key.todayCount)
        set(max(0, totalCount - 1), Key.total)
        setJSON(Days.pruned(history, keepDays: 400, now: now), Key.history)
    }

    /// Counts per day (day key → count). Today's entry is at least today's counter.
    func historyMap(now: Date = Date()) -> [String: Int] {
        var map = ((json(Key.history) as? [String: Any]) ?? [:]).compactMapValues { ($0 as? NSNumber)?.intValue }
        let today = todayCount(now: now)
        if today > 0, (map[dayKey(now: now)] ?? 0) < today { map[dayKey(now: now)] = today }
        return map
    }

    /// The last `n` days' counts, oldest first, ending today.
    func lastDays(_ n: Int, now: Date = Date()) -> [Int] {
        let map = historyMap(now: now)
        return (0..<n).reversed().map { map[dayKey(daysAgo: $0, now: now)] ?? 0 }
    }

    /// Counts for each day of this month so far (index 0 = the 1st).
    func thisMonthCounts(now: Date = Date(), calendar: Calendar = .current) -> [Int] {
        let map = historyMap()
        let today = calendar.component(.day, from: now)
        return (1...today).map { map[dayKey(daysAgo: today - $0, now: now)] ?? 0 }
    }

    /// (days this month with at least one zikr, days of the month so far). Forgiving on purpose: a missed day
    /// costs one day, not everything (unlike a streak), and every month is a fresh start.
    var monthConsistency: (activeDays: Int, daysSoFar: Int) { monthConsistency(now: Date()) }

    func monthConsistency(now: Date) -> (activeDays: Int, daysSoFar: Int) {
        Days.monthConsistency(in: historyMap(now: now), todayCount: todayCount(now: now), today: now)
    }

    /// Did zikr before, but none yesterday or today: show a gentle welcome back, never a "lost streak".
    var isReturning: Bool {
        let map = historyMap()
        return totalCount > 0 && (map[dayKey()] ?? 0) == 0 && (map[dayKey(daysAgo: 1)] ?? 0) == 0
    }

    /// The day the daily goal was celebrated (once a day).
    var celebratedDay: String {
        get { string(Key.celebrated) ?? "" }
        set { set(newValue, Key.celebrated) }
    }

    // MARK: Widgets

    /// Whether iOS lets the app notify, as the app last saw it. The widgets can't ask, and without it a reminder
    /// whose time has passed never appeared.
    var notificationsAllowed: Bool {
        get { bool(Key.notificationsAllowed, false) }
        set { if newValue != notificationsAllowed { set(newValue, Key.notificationsAllowed) } }
    }

    /// The Tasbih widget's own round of 33 · 33 · 34: the part, the count in it, and when it was last tapped
    /// (Android's widgetTasbihStep, widgetTasbihCount and widgetTasbihAt).
    var widgetTasbihStep: Int {
        get { int(Key.widgetTasbihStep, 0) }
        set { set(newValue, Key.widgetTasbihStep) }
    }

    var widgetTasbihCount: Int {
        get { int(Key.widgetTasbihCount, 0) }
        set { set(newValue, Key.widgetTasbihCount) }
    }

    var widgetTasbihAt: Date? {
        get { date(Key.widgetTasbihAt) }
        set { set(newValue, Key.widgetTasbihAt) }
    }

    // MARK: Sharing and the tour

    /// The share sheet's last choices: a story (9:16) rather than a post, and the Arabic alone.
    var shareStory: Bool {
        get { bool(Key.shareStory, false) }
        set { set(newValue, Key.shareStory) }
    }

    var shareArabicOnly: Bool {
        get { bool(Key.shareArabicOnly, false) }
        set { set(newValue, Key.shareArabicOnly) }
    }

    /// The welcome tour was shown.
    var tourSeen: Bool {
        get { bool(Key.tourSeen, false) }
        set { set(newValue, Key.tourSeen) }
    }

    // MARK: Keys (the same names as Android's, so the data reads the same)

    private enum Key {
        static let interval = "intervalMinutes"
        static let sound = "soundEnabled"
        static let language = "translationLanguage"
        static let theme = "appTheme"
        static let friday = "fridaySalawat"
        static let mindful = "mindfulDone"
        static let adhkarFlow = "adhkarFlow"
        static let goal = "dailyGoal"
        static let quietWork = "quietWork"
        static let quietSleep = "quietSleep"
        static let pausedUntil = "pausedUntil"
        static let lastZikr = "lastZikrId"
        static let nextDue = "nextDue"
        static let lat = "prayerLat"
        static let lon = "prayerLon"
        static let place = "placeName"
        static let method = "prayerMethod"
        static let asrHanafi = "asrHanafi"
        static let namazPause = "namazPauseMinutes"
        static let tasbihAfter = "tasbihAfterPrayer"
        static let adhkar = "adhkarEnabled"
        static let morning = "adhkarMorning"
        static let evening = "adhkarEvening"
        static let adhkarProgress = "adhkarProgress"
        static let tasbihOrder = "tasbihAkbarFirst"
        static let tasbihTarget = "tasbihFreeTarget"
        static let custom = "customZikrs"
        static let disabled = "disabledZikrIDs"
        static let todayCount = "todayCount"
        static let todayKey = "todayKey"
        static let total = "totalCount"
        static let history = "history"
        static let lessWhenBusy = "lessWhenBusy"
        static let fatigueDay = "fatigueDay"
        static let fatigueMissed = "fatigueMissed"
        static let showVirtues = "showVirtues"
        static let lastVirtue = "lastVirtueKey"
        static let specialZikr = "specialZikr"
        static let hijriOffset = "hijriOffset"
        static let fasting = "fastingReminders"
        static let monThu = "mondayThursday"
        static let calendarMinute = "calendarMinute"
        static let adhkarAfterPrayer = "adhkarAfterPrayer"
        static let afterFajr = "morningAfterFajr"
        static let afterAsr = "eveningAfterAsr"
        static let wirdReminder = "wirdReminder"
        static let wirdMinute = "wirdMinute"
        static let momentBedtime = "momentBedtime"
        static let bedtimeMinute = "bedtimeMinute"
        static let celebrated = "celebratedDay"
        static let duas = "duas"
        static let duaThird = "duaLastThird"
        static let duaFriday = "duaFriday"
        static let duaAdhan = "duaAdhan"
        static let shareStory = "shareStory"
        static let shareArabicOnly = "shareArabicOnly"
        static let tourSeen = "tourSeen"
        static let notificationsAllowed = "notificationsAllowed"
        static let widgetTasbihStep = "widgetTasbihStep"
        static let widgetTasbihCount = "widgetTasbihCount"
        static let widgetTasbihAt = "widgetTasbihAt"
        static let movedToGroup = "movedToGroup"
    }
}
