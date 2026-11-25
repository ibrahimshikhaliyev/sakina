import Foundation

/// One notification to schedule: a zikr reminder or one of the day's events.
struct PlannedNotification: Equatable {
    enum Kind: String {
        case reminder, morning, evening, wird, bedtime, fast, tasbih, dua
    }

    let kind: Kind
    let date: Date
    var title: String
    var subtitle = ""
    var body = ""
    /// No sound and no banner over what you're doing (still in Notification Center and on the Lock Screen).
    var quiet = false
    /// For answering it: the zikr and virtue of a reminder, the adhkar list, the prayer.
    var info: [String: String] = [:]

    /// Unique and stable for the same kind at the same minute.
    var id: String { "\(kind.rawValue)-\(Int(date.timeIntervalSince1970))" }
}

/// Everything to schedule from now on, in time order: the zikr reminders (ReminderPlanner) and the prayer and
/// adhkar events, with the Android app's rules (Events in Scheduler.kt). iPhone keeps at most 64 scheduled
/// notifications per app, so only the first `limit` are kept; the plan is made again whenever the app runs.
///
/// Not on iPhone (yet): the azan (comes with prayer times) and the moments that need Wi-Fi, Bluetooth or charging
/// (bedtime comes at its time instead of when the phone goes on charge).
enum NotificationPlan {
    static let limit = 60

    static func make(store: Store, now: Date = Date(), calendar: Calendar = .current) -> [PlannedNotification] {
        var list = events(store: store, now: now, calendar: calendar)
        list += reminders(store: store, now: now, calendar: calendar, limit: limit)
        return Array(list.filter { $0.date > now }.sorted { $0.date < $1.date }.prefix(limit))
    }

    // MARK: Zikr reminders

    static func reminders(store: Store, now: Date, calendar: Calendar, limit: Int) -> [PlannedNotification] {
        let settings = ReminderPlanner.Settings(
            intervalMinutes: store.intervalMinutes,
            lessWhenBusy: store.lessWhenBusy,
            unansweredToday: store.unansweredToday,
            pausedUntil: store.pausedUntil,
            quietEnd: { store.quietEnd($0) },
            prayerPauses: prayerPauses(store: store, now: now, calendar: calendar))
        let language = store.language
        let pool = store.activeZikrs
        var lastID = store.lastZikrID
        var lastVirtue = store.lastVirtueKey

        return ReminderPlanner.times(from: now, settings: settings, limit: limit, calendar: calendar).map { at in
            let special = store.specialZikr
                ? IslamicCalendarDays.specialZikr(offsetDays: store.hijriOffset, now: at, calendar: calendar)?.zikr : nil
            let zikr = ZikrLibrary.pick(from: pool, lastID: lastID, fridaySalawat: store.fridaySalawat,
                                        special: special, date: at, calendar: calendar)
            let virtue = store.showVirtues ? Virtues.forReminder(zikr, lastKey: lastVirtue) : nil
            lastID = zikr.id
            if let virtue { lastVirtue = Virtues.key(virtue) }
            return reminder(zikr: zikr, virtue: virtue, at: at, language: language)
        }
    }

    /// One zikr reminder. Like Android: the Arabic as the title, then the transliteration and the meaning; the
    /// virtue below.
    static func reminder(zikr: Zikr, virtue: Virtue?, at: Date, language: TranslationLanguage) -> PlannedNotification {
        let hasArabic = !zikr.arabic.isEmpty
        var body = [zikr.meaning(language)].filter { !$0.isEmpty }
        if let virtue { body.append("\(virtue.text(language)) — \(virtue.source.text(language))") }
        var info = ["zikr": zikr.id]
        if let virtue { info["virtue"] = Virtues.key(virtue) }
        return PlannedNotification(
            kind: .reminder, date: at,
            title: hasArabic ? zikr.arabic : zikr.transliteration,
            subtitle: hasArabic ? zikr.transliteration : "",
            body: body.joined(separator: "\n\n"),
            info: info)
    }

    /// Reminders pause for the namaz from each prayer's start (none without a location or with the pause off).
    static func prayerPauses(store: Store, now: Date, calendar: Calendar) -> [DateInterval] {
        guard store.namazPauseMinutes > 0 else { return [] }
        let length = TimeInterval(store.namazPauseMinutes * 60)
        return (-1...3).flatMap { day -> [DateInterval] in
            let date = Days.at(now, daysAhead: day, minute: 12 * 60, calendar: calendar)
            guard let times = store.prayerTimes(on: date) else { return [] }
            return PrayerTimes.prayers.map { DateInterval(start: times[$0], duration: length) }
        }
    }

    // MARK: Prayer and adhkar events

    static func events(store: Store, now: Date, calendar: Calendar) -> [PlannedNotification] {
        let language = store.language
        let s = language.s
        let quiet = { (date: Date) in store.quietEnd(date) != nil }
        /// If `time` falls in quiet hours, their end, as long as that's before `limit`; otherwise `time` itself.
        func afterQuiet(_ time: Date, before limit: Date) -> Date {
            guard let end = store.quietEnd(time), end < limit else { return time }
            return end
        }

        var list: [PlannedNotification] = []
        for day in 0...2 {
            let dayStart = Days.at(now, daysAhead: day, minute: 0, calendar: calendar)
            let dayEnd = Days.at(now, daysAhead: day + 1, minute: 0, calendar: calendar).addingTimeInterval(-60)
            func at(_ minute: Int) -> Date { Days.at(dayStart, daysAhead: 0, minute: minute, calendar: calendar) }
            let times = store.prayerTimes(on: at(12 * 60))

            if let times, store.tasbihAfterPrayer {
                let delay = TimeInterval((store.namazPauseMinutes > 0 ? store.namazPauseMinutes : 15) * 60)
                for p in PrayerTimes.prayers {
                    let time = times[p].addingTimeInterval(delay)
                    guard !quiet(time) else { continue }
                    list.append(PlannedNotification(kind: .tasbih, date: time,
                                                     title: "\(s.tasbihNotifTitle) · \(s.prayerNames[p])",
                                                     body: s.tasbihNotifText, info: ["prayer": String(p)]))
                }
            }

            if store.adhkarEnabled {
                // A reminder that lands in quiet hours (e.g. Asr during work) moves to when they end, while it's
                // still the time for those adhkar (before Dhuhr / Isha).
                let followPrayer = store.adhkarAfterPrayer && times != nil
                let morning = followPrayer
                    ? times![PrayerTimes.fajr].addingTimeInterval(TimeInterval(store.morningAfterFajr * 60))
                    : at(store.morningMinute)
                let evening = followPrayer
                    ? times![PrayerTimes.asr].addingTimeInterval(TimeInterval(store.eveningAfterAsr * 60))
                    : at(store.eveningMinute)
                let morningAt = afterQuiet(morning, before: times?[PrayerTimes.dhuhr] ?? at(12 * 60))
                let eveningAt = afterQuiet(evening, before: times?[PrayerTimes.isha] ?? dayEnd)
                if !quiet(morningAt) {
                    list.append(PlannedNotification(kind: .morning, date: morningAt, title: s.morningAdhkar,
                                                    body: s.adhkarNotifText, info: ["set": AdhkarSet.morning.rawValue]))
                }
                if !quiet(eveningAt) {
                    list.append(PlannedNotification(kind: .evening, date: eveningAt, title: s.eveningAdhkar,
                                                    body: s.adhkarNotifText, info: ["set": AdhkarSet.evening.rawValue]))
                }
            }

            if store.fastingReminders {
                let time = afterQuiet(at(store.calendarMinute), before: dayEnd)
                if !quiet(time), let fast = IslamicCalendarDays.fastTomorrow(
                    offsetDays: store.hijriOffset, mondayThursday: store.mondayThursday, now: time, calendar: calendar) {
                    list.append(PlannedNotification(kind: .fast, date: time, title: s.tomorrowIs(fast.name(language)),
                                                    body: "\(fast.note(language))\n\(fast.source.text(language))"))
                }
            }

            // The wird reminder only while it isn't finished: finishing it in the app makes a new plan without it.
            if store.wirdReminder, day > 0 || store.wirdDone < Wird.list.count {
                let time = afterQuiet(at(store.wirdMinute), before: dayEnd)
                if !quiet(time) {
                    let done = day == 0 ? store.wirdDone : 0
                    list.append(PlannedNotification(kind: .wird, date: time, title: s.wird,
                                                    body: s.wirdProgress(done, total: Wird.list.count),
                                                    info: ["set": AdhkarSet.wird.rawValue]))
                }
            }

            if store.momentBedtime {
                let time = at(store.bedtimeMinute)
                if !quiet(time) {
                    list.append(PlannedNotification(kind: .bedtime, date: time, title: s.bedtimeTitle,
                                                    body: "بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا\n\(s.bedtimeText)",
                                                    info: ["set": AdhkarSet.sleep.rawValue]))
                }
            }
        }

        // Times for dua. The last third of the night always comes quietly; the Friday hour comes quietly in quiet
        // hours (it's often in work hours); after an adhan, nothing in quiet hours.
        let mine = store.duas.filter { !$0.answered }.count
        let windows = DuaTimes.windows(latitude: store.prayerLatitude, longitude: store.prayerLongitude,
                                       method: store.prayerMethod, hanafi: store.asrHanafi, now: now, calendar: calendar)
        for w in windows where w.time.enabled(lastThird: store.duaLastThird, friday: store.duaFriday, adhan: store.duaAdhan) {
            let time = w.time == .adhan ? w.start.addingTimeInterval(DuaTimes.afterAdhan) : w.start
            let inQuiet = quiet(time)
            if w.time == .adhan && inQuiet { continue }
            var title = s.duaTimeName(w.time)
            if w.time == .adhan, w.prayer >= 0 { title += " · \(s.prayerNames[w.prayer])" }
            var body = "\(w.time.virtue.text(language))\n\(w.time.virtue.source.text(language))"
            if mine > 0 { body += "\n\n\(s.duaNotifYours(mine))" }
            list.append(PlannedNotification(kind: .dua, date: time, title: title, subtitle: s.duaNotifText(w.time),
                                            body: body, quiet: w.time == .lastThird || inQuiet,
                                            info: ["dua": w.time.rawValue]))
        }
        return list
    }
}
