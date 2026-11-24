import AppKit
import Combine
import SwiftUI
import UniformTypeIdentifiers

// Note: like ZikrList.swift, this file uses no @State (the Command Line Tools can't build it).
// All state lives in `Store`, an ObservableObject.

// MARK: - Window

/// The "Settings" window, opened from the menu bar with "Settings…" (⌘,).
@MainActor
final class SettingsWindowController {
    private let store: Store
    private let onFatigueReset: () -> Void
    private var window: NSWindow?
    private var titleObserver: AnyCancellable?

    /// `onFatigueReset` does what "Remind as Usual" in the menu does.
    init(store: Store, onFatigueReset: @escaping () -> Void) {
        self.store = store
        self.onFatigueReset = onFatigueReset
    }

    func show() {
        if window == nil {
            let view = SettingsView(store: store,
                                    onAddApps: { [weak self] in self?.chooseApps() },
                                    onFatigueReset: onFatigueReset)
            let controller = NSHostingController(rootView: view)
            let window = NSWindow(contentViewController: controller)
            window.styleMask = [.titled, .closable, .miniaturizable, .resizable]
            window.setContentSize(NSSize(width: 540, height: 760))
            window.isReleasedWhenClosed = false
            window.center()
            titleObserver = store.$translationLanguage.sink { [weak window] language in
                window?.title = language.strings.settingsTitle
            }
            self.window = window
        }
        // The app has no Dock icon, so bring it forward explicitly.
        if #available(macOS 14.0, *) { NSApp.activate() } else { NSApp.activate(ignoringOtherApps: true) }
        window?.makeKeyAndOrderFront(nil)
    }

    /// The Open panel for "Pause before distracting apps", starting in /Applications. Several apps at once are fine.
    private func chooseApps() {
        guard let window else { return }
        let s = store.translationLanguage.strings
        let panel = NSOpenPanel()
        panel.directoryURL = URL(fileURLWithPath: "/Applications", isDirectory: true)
        panel.allowedContentTypes = [.application]
        panel.allowsMultipleSelection = true
        panel.canChooseDirectories = false
        panel.treatsFilePackagesAsDirectories = false
        panel.message = s.chooseAppsMessage
        panel.prompt = s.add
        panel.beginSheetModal(for: window) { [weak self] response in
            guard response == .OK else { return }
            let urls = panel.urls
            MainActor.assumeIsolated {
                guard let self else { return }
                let own = Bundle.main.bundleIdentifier
                let apps = urls.compactMap(PausedApp.init(url:)).filter { $0.bundleID != own }
                self.store.addPausedApps(apps)
            }
        }
    }
}

// MARK: - View

struct SettingsView: View {
    @ObservedObject var store: Store
    var onAddApps: () -> Void = {}
    var onFatigueReset: () -> Void = {}

    /// Monday first, in `Calendar` weekday numbers.
    private let weekOrder = [2, 3, 4, 5, 6, 7, 1]

    var body: some View {
        let s = store.translationLanguage.strings
        Form {
            Section {
                Toggle(s.activeHoursToggle, isOn: $store.activeHours.enabled)
                Group {
                    LabeledContent(s.days) {
                        HStack(spacing: 4) {
                            ForEach(weekOrder, id: \.self) { day in
                                DayChip(title: s.weekdaysShort[day - 1], isOn: weekday(day))
                            }
                        }
                    }
                    DatePicker(s.from, selection: time(\.start), displayedComponents: .hourAndMinute)
                    DatePicker(s.to, selection: time(\.end), displayedComponents: .hourAndMinute)
                }
                .disabled(!store.activeHours.enabled)
                .opacity(store.activeHours.enabled ? 1 : 0.5)
            } header: {
                Text(s.activeHours)
            } footer: {
                footnote(hoursHint(s))
            }

            Section {
                Toggle(s.mindfulDone, isOn: $store.mindfulDone)
                Toggle(s.showVirtues, isOn: $store.showVirtues)
            } header: {
                Text(s.reminderCard)
            } footer: {
                footnote(s.mindfulDoneHint + " " + s.showVirtuesHint)
            }

            Section {
                Toggle(s.waitForTyping, isOn: $store.typingPause)
                Toggle(s.remindLessWhenBusy, isOn: $store.fatigueGuardEnabled)
                if store.fatigueLevel > 0 {
                    HStack {
                        Label(s.remindingLess, systemImage: "leaf")
                            .foregroundStyle(.secondary)
                        Spacer()
                        Button(s.remindAsUsual, action: onFatigueReset)
                    }
                }
            } header: {
                Text(s.interruptions)
            } footer: {
                footnote(s.interruptionsHint)
            }

            Section {
                LabeledContent(s.zikrPerDay) {
                    HStack(spacing: 6) {
                        TextField(s.zikrPerDay, value: goal, format: .number)
                            .labelsHidden()
                            .multilineTextAlignment(.trailing)
                            .frame(width: 70)
                        Stepper(s.zikrPerDay, value: goal, in: 1...10_000, step: 10)
                            .labelsHidden()
                    }
                }
            } header: {
                Text(s.dailyGoal)
            } footer: {
                footnote(s.dailyGoalHint)
            }

            Section {
                Toggle(s.fridaySalawatToggle, isOn: $store.fridaySalawat)
            } header: {
                Text(s.fridaySalawat)
            } footer: {
                footnote(s.fridaySalawatHint)
            }

            calendarSection(s)

            appPauseSection(s)

            Section {
                ThemePicker(store: store)
            } header: {
                Text(s.appearance)
            } footer: {
                footnote(s.themeHint(store.appTheme))
            }

            Section {
                VStack(alignment: .leading, spacing: 10) {
                    Text(s.last7Days)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                    HistoryChart(days: store.lastDays(7), goal: store.dailyGoal, weekdayNames: s.weekdaysShort)
                }
                .padding(.vertical, 4)
                let month = store.monthConsistency
                Label {
                    Text(s.thisMonth(month.activeDays, of: month.daysSoFar)).fontWeight(.semibold)
                } icon: {
                    Image(systemName: "leaf.fill").foregroundStyle(Theme.accent)
                }
            } header: {
                Text(s.history)
            } footer: {
                footnote(s.thisMonthHint)
            }

            // At the foot: the icon, the name, the motto and the version.
            Section {
                HStack(spacing: 14) {
                    Image(nsImage: NSApp.applicationIconImage)
                        .resizable()
                        .frame(width: 52, height: 52)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(Brand.name).font(.title3.weight(.semibold))
                        Text(s.motto).foregroundStyle(.secondary)
                        if let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String {
                            Text(s.versionLine(version)).font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
                .padding(.vertical, 2)
            }
        }
        .formStyle(.grouped)
        .frame(minWidth: 480, idealWidth: 540, minHeight: 420, idealHeight: 760)
    }

    // MARK: Islamic calendar

    private func calendarSection(_ s: Strings) -> some View {
        let language = store.translationLanguage
        return Section {
            LabeledContent(s.hijriDateLabel) {
                Text(Hijri.format(store.hijriToday, language))
                    .foregroundStyle(Theme.accent)
                    .fontWeight(.medium)
            }
            Stepper(value: $store.hijriOffset, in: Hijri.offsetRange) {
                Text(s.dateAdjustment(store.hijriOffset))
            }
            Toggle(s.specialZikrToggle, isOn: $store.specialZikr)
            VStack(alignment: .leading, spacing: 6) {
                Text(s.comingUp)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                ForEach(IslamicCalendarDays.upcoming(offsetDays: store.hijriOffset, count: 4), id: \.day.id) { item in
                    HStack(alignment: .firstTextBaseline) {
                        Text(item.day.name(language))
                            .fontWeight(item.inDays == 0 ? .semibold : .regular)
                        Spacer(minLength: 12)
                        Text(s.inDays(item.inDays))
                            .foregroundStyle(item.inDays == 0 ? Theme.accent : .secondary)
                            .monospacedDigit()
                    }
                    .help(item.day.note(language) + " — " + item.day.source.text(language))
                }
            }
            .padding(.vertical, 2)
        } header: {
            Text(s.islamicCalendar)
        } footer: {
            footnote(s.islamicCalendarHint)
        }
    }

    // MARK: Pause before distracting apps

    private func appPauseSection(_ s: Strings) -> some View {
        Section {
            Toggle(s.appPauseToggle, isOn: $store.appPauseEnabled)
            if store.pausedApps.isEmpty {
                Text(s.noPausedApps)
                    .foregroundStyle(.secondary)
            }
            ForEach(store.pausedApps) { app in
                HStack(spacing: 8) {
                    Image(nsImage: NSWorkspace.shared.icon(forFile: app.path))
                        .resizable()
                        .frame(width: 20, height: 20)
                    Text(app.name)
                    Spacer()
                    Button {
                        store.removePausedApp(app)
                    } label: {
                        Image(systemName: "minus.circle")
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.borderless)
                    .help(s.removeAppHelp)
                    .accessibilityLabel(s.removeAppHelp + ": " + app.name)
                }
                .opacity(store.appPauseEnabled ? 1 : 0.6)
            }
            HStack {
                Spacer()
                Button(s.addApp, action: onAddApps)
            }
        } header: {
            Text(s.appPause)
        } footer: {
            footnote(s.appPauseHint)
        }
    }

    private func footnote(_ text: String) -> some View {
        Text(text)
            .font(.footnote)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func hoursHint(_ s: Strings) -> String {
        let hours = store.activeHours
        guard hours.enabled else { return s.activeHoursHint }
        if hours.start == hours.end { return s.activeHoursHint + " " + s.allDayHint }
        if hours.start > hours.end { return s.activeHoursHint + " " + s.overnightHint }
        return s.activeHoursHint
    }

    // MARK: Bindings

    /// A weekday's toggle. At least one day always stays on.
    private func weekday(_ day: Int) -> Binding<Bool> {
        Binding(get: { store.activeHours.weekdays.contains(day) },
                set: { on in
                    if on {
                        store.activeHours.weekdays.insert(day)
                    } else if store.activeHours.weekdays.count > 1 {
                        store.activeHours.weekdays.remove(day)
                    }
                })
    }

    /// Minutes after midnight, shown as a time of day.
    private func time(_ keyPath: WritableKeyPath<ActiveHours, Int>) -> Binding<Date> {
        Binding(get: {
                    let minutes = store.activeHours[keyPath: keyPath]
                    return Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: Date()) ?? Date()
                },
                set: { date in
                    let c = Calendar.current.dateComponents([.hour, .minute], from: date)
                    store.activeHours[keyPath: keyPath] = (c.hour ?? 0) * 60 + (c.minute ?? 0)
                })
    }

    private var goal: Binding<Int> {
        Binding(get: { store.dailyGoal },
                set: { store.dailyGoal = min(max($0, 1), 100_000) })
    }
}

// MARK: - Day chip

/// A weekday button: green when the day is on. Looks the same whether or not the window is focused.
struct DayChip: View {
    let title: String
    @Binding var isOn: Bool

    var body: some View {
        Button { isOn.toggle() } label: {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(isOn ? Color.white : Color.primary)
                .frame(minWidth: 36, minHeight: 24)
                .padding(.horizontal, 2)
                .background(RoundedRectangle(cornerRadius: 6).fill(isOn ? Theme.primary : Color.primary.opacity(0.08)))
                .contentShape(RoundedRectangle(cornerRadius: 6))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

// MARK: - History chart

/// Seven small bars, one per day, with today on the right. The bars use `Theme.accent`, not `primary`:
/// they carry no text, and the lighter dark-mode green keeps them visible on a dark background.
struct HistoryChart: View {
    let days: [Store.DayCount]
    let goal: Int
    /// Sunday first, like `Strings.weekdaysShort`.
    let weekdayNames: [String]

    private let barHeight: CGFloat = 90

    var body: some View {
        let top = CGFloat(max(days.map(\.count).max() ?? 0, 1))
        HStack(alignment: .bottom, spacing: 10) {
            ForEach(days) { day in
                let isToday = day.id == days.last?.id
                VStack(spacing: 4) {
                    Text("\(day.count)")
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(.secondary)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(day.count == 0 ? Color.secondary.opacity(0.2)
                              : Theme.accent.opacity(day.count >= goal || isToday ? 1 : 0.6))
                        .frame(height: day.count == 0 ? 3 : max(4, barHeight * CGFloat(day.count) / top))
                    Text(weekdayNames[Calendar.current.component(.weekday, from: day.date) - 1])
                        .font(.caption)
                        .fontWeight(isToday ? .semibold : .regular)
                        .foregroundStyle(isToday ? .primary : .secondary)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .frame(height: barHeight + 40, alignment: .bottom)
    }
}

// MARK: - Theme picker

/// Four round swatches, one per theme, drawn in that theme's colours as they look right now (light or dark):
/// the card colour outside, the fill colour inside, and a dot of its gold. The chosen one has a ring.
struct ThemePicker: View {
    @ObservedObject var store: Store

    var body: some View {
        let language = store.translationLanguage
        HStack(spacing: 0) {
            ForEach(AppTheme.allCases) { theme in
                let selected = theme == store.appTheme
                Button {
                    store.appTheme = theme
                } label: {
                    VStack(spacing: 8) {
                        ZStack {
                            Circle().fill(Theme.color(\.card, "card", theme: theme))
                            Circle()
                                .strokeBorder(selected ? Theme.accent : Color.secondary.opacity(0.35),
                                              lineWidth: selected ? 3 : 1)
                            Circle()
                                .fill(Theme.color(\.fill, "fill", theme: theme))
                                .padding(13)
                            Circle()
                                .fill(Theme.color(\.gold, "gold", theme: theme))
                                .frame(width: 10, height: 10)
                                .offset(x: 11, y: -11)
                        }
                        .frame(width: 52, height: 52)
                        Text(theme.displayName(language))
                            .font(.system(size: 12, weight: selected ? .semibold : .regular))
                            .foregroundStyle(selected ? Theme.accent : Color.primary)
                    }
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(theme.displayName(language))
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .padding(.vertical, 6)
    }
}
