import AppKit
import Combine
import ServiceManagement

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let store = Store.shared
    private let reminder = ReminderController()
    private let zikrList = ZikrListWindowController()
    private let scheduler = ReminderScheduler(hours: { Store.shared.activeHours },
                                              interval: { Store.shared.interval },
                                              scale: { Store.shared.intervalScale })
    private let typing = TypingPause()
    private var appPause: AppPauseController!
    private var themeObserver: AnyCancellable?
    private var settings: SettingsWindowController!
    private var statusItem: NSStatusItem!
    private var ticker: Timer?
    /// What the menu bar button shows now, so it's only redrawn when something changes.
    private var shownButton = ""

    private let intervalChoices = [1, 2, 5, 10, 15, 30, 60]

    private var strings: Strings { store.translationLanguage.strings }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.mainMenu = makeMainMenu()
        // Night makes the app's windows dark; the other themes follow the Mac.
        themeObserver = store.$appTheme.sink { theme in
            MainActor.assumeIsolated { Theme.applyAppearance(theme) }
        }
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        let menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu
        updateStatusButton()

        settings = SettingsWindowController(store: store, onFatigueReset: { [weak self] in
            self?.remindAsUsual()
        })

        reminder.onFinished = { [weak self] outcome in
            guard let self else { return }
            // Skipping counts towards "Remind less when I'm busy" (Done already reset it in `recordDone`).
            if outcome == .skipped { self.store.recordUnanswered() }
            self.scheduler.scheduleNext()
            self.updateStatusButton()
        }

        appPause = AppPauseController(store: store, canShow: { [weak self] in
            guard let self else { return false }
            return self.scheduler.remindersOn() && !self.reminder.isShowing
        })
        appPause.onClose = { [weak self] in
            // The pause card already showed a zikr: an overdue reminder waits one more interval instead of
            // popping up right after it.
            guard let self, self.scheduler.isDue() else { return }
            self.scheduler.scheduleNext()
        }

        ticker = Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.tick() }
        }
        ticker?.tolerance = 1

        if CommandLine.arguments.contains("--show-now") { showReminder() }
        if CommandLine.arguments.contains("--settings") { settings.show() }
    }

    // MARK: Scheduling

    private var cardShowing: Bool { reminder.isShowing || appPause.isShowing }

    private func tick() {
        store.refreshDay()
        if scheduler.tick(cardShowing: cardShowing) {
            reminderDue()
        } else {
            typing.cancel() // paused, outside active hours, a card is up, or the time moved on
        }
        updateStatusButton() // picks up the midnight reset and active hours starting or ending
    }

    /// A reminder is due. With "Wait until I stop typing" on, it waits for a pause in your typing first.
    private func reminderDue() {
        guard store.typingPause else {
            showReminder()
            return
        }
        typing.wait(stillDue: { [weak self] in
            guard let self else { return false }
            return self.scheduler.isDue() && !self.cardShowing
        }, show: { [weak self] in
            self?.showReminder()
        })
    }

    private func showReminder() {
        typing.cancel()
        let special = store.specialZikr ? IslamicCalendarDays.specialZikr(offsetDays: store.hijriOffset) : nil
        reminder.show(todayCount: store.todayCount, goal: store.dailyGoal, playSound: store.soundEnabled,
                      language: store.translationLanguage, shortcut: store.doneShortcut,
                      mindfulDone: store.mindfulDone, showVirtues: store.showVirtues, special: special)
    }

    // MARK: Menu bar icon

    private func updateStatusButton() {
        guard let button = statusItem.button else { return }
        let count = store.todayCount
        let resting = !scheduler.remindersOn() // paused, or outside active hours
        let key = "\(count) \(resting) \(store.translationLanguage.rawValue)"
        guard key != shownButton else { return }
        shownButton = key

        let symbol = resting ? "moon.zzz.fill" : "moon.stars.fill"
        let image = NSImage(systemSymbolName: symbol, accessibilityDescription: "Zikr Reminder")
            ?? NSImage(systemSymbolName: "moon.fill", accessibilityDescription: "Zikr Reminder")
        image?.isTemplate = true
        button.image = image
        button.imagePosition = .imageLeading
        button.title = count > 0 ? " \(count)" : ""
        button.toolTip = strings.statusTooltip(today: count)
    }

    // MARK: Menu

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        let s = strings

        menu.addItem(infoItem(s.counts(today: store.todayCount, goal: store.dailyGoal, total: store.totalCount)))
        let month = store.monthConsistency
        menu.addItem(infoItem(s.thisMonth(month.activeDays, of: month.daysSoFar)))
        for line in calendarLines(s) {
            menu.addItem(infoItem(line))
        }
        for line in scheduler.status(cardShowing: reminder.isShowing) {
            if case .next = line, typing.isWaiting {
                menu.addItem(infoItem(s.waitingForTyping))
            } else {
                menu.addItem(infoItem(text(for: line, s)))
            }
        }
        if store.fatigueLevel > 0 {
            menu.addItem(infoItem(s.remindingLess))
            menu.addItem(actionItem(s.remindAsUsual, #selector(remindAsUsual)))
        }
        menu.addItem(.separator())

        menu.addItem(actionItem(s.remindNow, #selector(remindNow)))

        let interval = store.interval
        let intervalMenu = NSMenu()
        for minutes in intervalChoices {
            let item = actionItem(s.every(minutes: minutes), #selector(setInterval(_:)))
            item.tag = minutes
            item.state = interval == .minutes(minutes) ? .on : .off
            intervalMenu.addItem(item)
        }
        intervalMenu.addItem(.separator())
        let random = actionItem(s.randomInterval, #selector(setInterval(_:)))
        random.tag = 0 // 0 = random
        random.state = interval == .random ? .on : .off
        intervalMenu.addItem(random)
        menu.addItem(submenuItem(s.remindEvery, intervalMenu))

        let languageMenu = NSMenu()
        for language in TranslationLanguage.allCases {
            let item = actionItem(language.displayName, #selector(setLanguage(_:)))
            item.representedObject = language.rawValue
            item.state = language == store.translationLanguage ? .on : .off
            languageMenu.addItem(item)
        }
        menu.addItem(submenuItem(s.language, languageMenu))

        let shortcutMenu = NSMenu()
        for shortcut in DoneShortcut.allCases {
            if shortcut == .off { shortcutMenu.addItem(.separator()) }
            let item = actionItem(shortcut.menuTitle(s), #selector(setShortcut(_:)))
            item.representedObject = shortcut.rawValue
            item.state = shortcut == store.doneShortcut ? .on : .off
            shortcutMenu.addItem(item)
        }
        menu.addItem(submenuItem(s.doneShortcut, shortcutMenu))

        menu.addItem(actionItem(s.manageZikrList, #selector(openZikrList)))
        menu.addItem(actionItem(s.settings, #selector(openSettings), key: ","))
        menu.addItem(.separator())

        if scheduler.isPaused {
            menu.addItem(actionItem(s.resume, #selector(resume)))
        } else {
            for (title, minutes) in [(s.pause30Minutes, 30), (s.pause1Hour, 60), (s.pauseUntilResumed, -1)] {
                let item = actionItem(title, #selector(pause(_:)))
                item.tag = minutes
                menu.addItem(item)
            }
        }
        menu.addItem(.separator())

        let sound = actionItem(s.playSound, #selector(toggleSound))
        sound.state = store.soundEnabled ? .on : .off
        menu.addItem(sound)

        let login = actionItem(s.launchAtLogin, #selector(toggleLaunchAtLogin))
        login.state = SMAppService.mainApp.status == .enabled ? .on : .off
        menu.addItem(login)
        menu.addItem(.separator())

        let quote = NSMenuItem()
        quote.attributedTitle = NSAttributedString(
            string: s.quote,
            attributes: [.font: NSFont.systemFont(ofSize: 11), .foregroundColor: NSColor.secondaryLabelColor])
        quote.isEnabled = false
        menu.addItem(quote)
        menu.addItem(.separator())

        menu.addItem(actionItem(s.quit, #selector(quit), key: "q"))
    }

    /// The Hijri date (with today's special day, if any), and tomorrow's recommended fast, if any.
    /// Information only: the phone sends the fasting reminders, so the Mac never notifies.
    private func calendarLines(_ s: Strings) -> [String] {
        let language = store.translationLanguage
        let offset = store.hijriOffset
        var date = Hijri.format(store.hijriToday, language)
        if let special = IslamicCalendarDays.on(Date(), offsetDays: offset, weekly: false).first {
            date += " · " + special.name(language)
        }
        var lines = [date]
        if let fast = IslamicCalendarDays.fastTomorrow(offsetDays: offset, includeWeekly: true) {
            if fast.weekly, let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Date()) {
                lines.append(s.fastTomorrowWeekday(s.weekdaysLong[Calendar.current.component(.weekday, from: tomorrow) - 1]))
            } else {
                lines.append(s.fastTomorrow(fast.name(language)))
            }
        }
        return lines
    }

    private func text(for status: ScheduleStatus, _ s: Strings) -> String {
        switch status {
        case .paused(let until):
            return until.map { s.pausedUntil(Format.time($0)) } ?? s.paused
        case .outsideHours(let back):
            guard let back else { return s.outsideHoursNoDays }
            return s.outsideHours(day: Format.weekday(back, s), time: Format.time(back))
        case .onScreen:
            return s.reminderOnScreen
        case .next(let date):
            return s.nextReminder(at: Format.time(date))
        case .noMoreUntil(let back):
            guard let back else { return s.outsideHoursNoDays }
            return s.noMoreReminders(day: Format.weekday(back, s), time: Format.time(back))
        }
    }

    /// A menu-bar-only app has no menus of its own, so ⌘C / ⌘V / ⌘A / ⌘Z / ⌘W / ⌘, wouldn't work
    /// in the app's windows. This menu is never shown; it just makes those shortcuts work.
    private func makeMainMenu() -> NSMenu {
        let main = NSMenu()

        let appItem = NSMenuItem()
        let appMenu = NSMenu()
        appMenu.addItem(actionItem("Settings…", #selector(openSettings), key: ","))
        appMenu.addItem(withTitle: "Close Window", action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        appItem.submenu = appMenu
        main.addItem(appItem)

        let editItem = NSMenuItem()
        let edit = NSMenu(title: "Edit")
        edit.addItem(withTitle: "Undo", action: Selector(("undo:")), keyEquivalent: "z")
        edit.addItem(withTitle: "Redo", action: Selector(("redo:")), keyEquivalent: "Z")
        edit.addItem(.separator())
        edit.addItem(withTitle: "Cut", action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        edit.addItem(withTitle: "Copy", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        edit.addItem(withTitle: "Paste", action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        edit.addItem(withTitle: "Select All", action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")
        editItem.submenu = edit
        main.addItem(editItem)

        return main
    }

    private func infoItem(_ title: String) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: nil, keyEquivalent: "")
        item.isEnabled = false
        return item
    }

    private func actionItem(_ title: String, _ action: Selector, key: String = "") -> NSMenuItem {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: key)
        item.target = self
        return item
    }

    private func submenuItem(_ title: String, _ submenu: NSMenu) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: nil, keyEquivalent: "")
        item.submenu = submenu
        return item
    }

    private func showAlert(_ title: String, _ message: String) {
        if #available(macOS 14.0, *) { NSApp.activate() } else { NSApp.activate(ignoringOtherApps: true) }
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = message
        alert.addButton(withTitle: strings.ok)
        alert.runModal()
    }

    // MARK: Actions

    /// Shows a card now, even outside active hours and while you type. Also ends a pause.
    @objc private func remindNow() {
        scheduler.clearPause()
        showReminder()
        updateStatusButton()
    }

    /// Ends "Remind less when I'm busy" for now: the next reminder comes one normal interval from now.
    @objc private func remindAsUsual() {
        store.resetFatigue()
        if !cardShowing { scheduler.scheduleNext() }
    }

    @objc private func setInterval(_ sender: NSMenuItem) {
        store.interval = sender.tag == 0 ? .random : .minutes(sender.tag)
        if !cardShowing { scheduler.scheduleNext() }
    }

    @objc private func setShortcut(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String,
              let shortcut = DoneShortcut(rawValue: raw) else { return }
        let previous = store.doneShortcut
        if reminder.changeShortcut(to: shortcut) {
            store.doneShortcut = shortcut
        } else {
            _ = reminder.changeShortcut(to: previous)
            showAlert(strings.shortcutTaken(shortcut.symbol), strings.shortcutTakenInfo)
        }
    }

    @objc private func openZikrList() {
        zikrList.show()
    }

    @objc private func openSettings() {
        settings.show()
    }

    /// Menus and windows change straight away; the card changes from the next one.
    @objc private func setLanguage(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String,
              let language = TranslationLanguage(rawValue: raw) else { return }
        store.translationLanguage = language
        updateStatusButton()
    }

    @objc private func pause(_ sender: NSMenuItem) {
        scheduler.pause(minutes: sender.tag < 0 ? nil : sender.tag)
        typing.cancel()
        reminder.dismiss()
        updateStatusButton()
    }

    @objc private func resume() {
        scheduler.resume()
        updateStatusButton()
    }

    @objc private func toggleSound() {
        store.soundEnabled.toggle()
    }

    @objc private func toggleLaunchAtLogin() {
        let service = SMAppService.mainApp
        do {
            if service.status == .enabled {
                try service.unregister()
            } else {
                try service.register()
            }
        } catch {
            showAlert(strings.launchAtLoginFailed, error.localizedDescription)
        }
        if service.status == .requiresApproval {
            SMAppService.openSystemSettingsLoginItems()
        }
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }
}
