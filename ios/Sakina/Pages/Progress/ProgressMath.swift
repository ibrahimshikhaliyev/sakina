import SwiftUI

/// The Progress tab's arithmetic, apart from the drawing so it can be tested. The same rules as the Android app's
/// ProgressPage.kt, MonthGarden and BarChart.
enum ProgressMath {
    // MARK: The month garden

    /// The garden's rows: the weeks the month touches, Monday first.
    static func gardenRows(firstWeekday: Int, daysInMonth: Int) -> Int {
        (firstWeekday + daysInMonth + 6) / 7
    }

    /// The cell of a day of the month (1 = the 1st): its column (Monday = 0) and row.
    static func gardenCell(day: Int, firstWeekday: Int) -> (column: Int, row: Int) {
        let slot = firstWeekday + day - 1
        return (slot % 7, slot / 7)
    }

    /// How big a day's leaf is, 0.5…1: half for a little zikr, full at the goal (and above it).
    static func leafScale(count: Int, goal: Int) -> Double {
        0.5 + 0.5 * min(Double(count) / Double(max(goal, 1)), 1)
    }

    /// How far a day's leaf has grown when the garden as a whole is at `grow` (0…1). Leaves come up one after
    /// another in the order of the days, each over 30% of the time, easing out with a slight overshoot.
    static func leafGrowth(day: Int, daysInMonth: Int, grow: Double) -> Double {
        let start = Double(day - 1) / Double(max(daysInMonth, 1)) * 0.7
        let t = min(max((grow - start) / 0.3, 0), 1)
        guard t > 0 else { return 0 }
        let u = t - 1
        return 1 + 2.2 * u * u * u + 1.2 * u * u
    }

    /// The days so far in three kinds, for the legend and VoiceOver: at the goal, some zikr, none. Nothing is
    /// ever lost: a missed day is just one empty day.
    static func tally(_ counts: [Int], goal: Int) -> (goal: Int, some: Int, missed: Int) {
        let atGoal = counts.filter { $0 >= goal }.count
        let missed = counts.filter { $0 == 0 }.count
        return (atGoal, counts.count - atGoal - missed, missed)
    }

    /// The column (Monday = 0) of the 1st of `date`'s month.
    static func firstWeekday(of date: Date, calendar: Calendar = .current) -> Int {
        let first = calendar.date(from: calendar.dateComponents([.year, .month], from: date)) ?? date
        return Days.mondayIndex(first, calendar: calendar)
    }

    static func daysInMonth(of date: Date, calendar: Calendar = .current) -> Int {
        calendar.range(of: .day, in: .month, for: date)?.count ?? 30
    }

    /// The month's name as a title: "November", "Ноябрь", "Noyabr", "Kasım".
    static func monthName(_ date: Date, _ language: TranslationLanguage) -> String {
        let f = DateFormatter()
        f.locale = language.locale
        f.dateFormat = "LLLL"
        let name = f.string(from: date)
        guard let first = name.first else { return name }
        return String(first).uppercased(with: language.locale) + name.dropFirst()
    }

    // MARK: History

    /// The labels under the history bars, oldest first, ending today. For a week: the weekday in two letters. For 30
    /// days: the day of the month on today and every fifth day before it, the others empty.
    static func historyLabels(days: Int, weekdaysShort: [String], now: Date = Date(),
                              calendar: Calendar = .current) -> [String] {
        (0..<days).reversed().map { ago in
            let day = calendar.date(byAdding: .day, value: -ago, to: now) ?? now
            if days > 7 {
                return ago % 5 == 0 ? "\(calendar.component(.day, from: day))" : ""
            }
            let index = Days.mondayIndex(day, calendar: calendar)
            return weekdaysShort.indices.contains(index) ? String(weekdaysShort[index].prefix(2)) : ""
        }
    }

    /// The average a day over the days shown, rounded down (as on Android).
    static func average(_ values: [Int]) -> Int {
        values.isEmpty ? 0 : values.reduce(0, +) / values.count
    }

    /// The top of the bar chart's scale: the biggest day or the goal, whichever is higher.
    static func chartTop(_ values: [Int], goal: Int) -> Int {
        max(values.max() ?? 0, goal, 1)
    }
}

extension Palette {
    /// Gold for shapes (goal leaves and bars). In the light themes the text gold is deep enough to read but looks
    /// brown on a leaf, so shapes use a brighter gold, as on Android (`Palette.goldShape`).
    var gardenGold: Color { dark ? colors.gold : Color(hex: "B08A3E") }

    /// The ring of a missed day and the dot of a day still to come.
    var gardenFaint: Color { dark ? .white.opacity(60.0 / 255) : colors.divider }
}
