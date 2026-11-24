# Developer Guide

This guide explains how Sakina for Mac (called Zikr Reminder before) is built and how to change it.
For installing and using the app, see the [README](../README.md).

## Contents

- [Requirements](#requirements)
- [Building](#building)
- [Project structure](#project-structure)
- [How it works](#how-it-works)
- [Recipes for common changes](#recipes-for-common-changes)
- [Testing your changes](#testing-your-changes)
- [Sharing with others](#sharing-with-others)

---

## Requirements

- macOS 13 or newer (the app's minimum, set in `Info.plist` and `build.sh`)
- Xcode Command Line Tools (`xcode-select --install`). The full Xcode app is **not** needed.

The app is plain Swift, AppKit and SwiftUI. It has no dependencies, no Xcode project and no package manager.

---

## Building

```bash
./build.sh            # build into ./build only
./build.sh --install  # build, copy to /Applications, and (re)start the app
```

You can run `build.sh` from any folder, because it switches to the project folder first.

What `build.sh` does:

1. **Compiles** every file in `Sources/` with `swiftc -O` into
   `build/Sakina.app/Contents/MacOS/Sakina`, targeting this Mac's CPU (`uname -m`).
2. **Bundles** the app by copying `Resources/Info.plist` into the app.
3. **Draws the icon** when there's none yet or its drawing code changed: it compiles `scripts/make_icon.swift`
   with `Sources/Brand.swift` into `build/make_icon`, runs it, resizes the image with `sips`, and packs it with
   `iconutil` into `build/AppIcon.icns`. Later builds reuse that file.
4. **Signs** the app ad hoc (`codesign --sign -`) so macOS will run it on this Mac.
5. With `--install`, it quits the running copy, replaces `/Applications/Sakina.app`, removes an old
   `/Applications/Zikr Reminder.app` if there is one (same bundle ID, so the settings carry over), and opens it.

The `build/` folder is in `.gitignore`. You can delete it at any time.

---

## Project structure

```
zikr-reminder/
├── android/                  The Android phone app (separate project, see android/README.md)
├── build.sh                  Build and install script
├── Resources/
│   └── Info.plist            App name, bundle ID, version, menu-bar-only flag
├── Sources/
│   ├── main.swift            Entry point: starts the app with no Dock icon
│   ├── AppDelegate.swift     Menu bar icon, menu, timer, menu actions; wires the features together
│   ├── Brand.swift           The name and the mark ("Still water": a crescent over calm water), the menu bar image
│   ├── Schedule.swift        Active hours, the interval (fixed or random), and ReminderScheduler (when cards appear)
│   ├── TypingPause.swift     "Wait until I stop typing": holds a due card until 4 s without a key press (max 3 min)
│   ├── Fatigue.swift         "Remind less when I'm busy": FatigueGuard (levels ×1 / ×2 / ×3)
│   ├── HotKey.swift          The keyboard shortcut for Done (choices + system-wide hotkey)
│   ├── Reminder.swift        The corner card: model, controller, SwiftUI view, Done animation, Mindful Done, virtue line
│   ├── CardPanel.swift       The floating card window shared by both cards (glass + theme fill), spring slide, fades
│   ├── Ornaments.swift       The eight-pointed star, checkmark, gold dots, goal shimmer, breathing circle
│   ├── AppPause.swift        "Pause before distracting apps": app watcher, rules, the pause card
│   ├── Sunnah.swift          Virtues, the Hijri date and the Islamic calendar's special days (ported from Android)
│   ├── Theme.swift           The four themes (Sage, Sea, Sand, Night) and the colour roles (light and dark)
│   ├── Store.swift           Settings, counters, history, your own zikr (UserDefaults)
│   ├── Strings.swift         Every word of the interface, in English and Russian, plus date/time formatting
│   ├── Zikr.swift            The built-in zikr, picking (Friday salawat, special days), the export/import file format
│   ├── ZikrList.swift        The "Zikr List" window: list, checkboxes, Add / Edit form, Export / Import
│   └── Settings.swift        The "Settings" window: all settings sections, the app chooser, the theme picker, history
├── scripts/
│   └── make_icon.swift       Draws the app icon from Brand.swift's mark (and the Android guide's picture)
└── docs/
    ├── DEVELOPMENT.md        This file
    ├── SOURCES.md            Every religious text and its source, for review (shared with the Android app)
    └── images/               Pictures used in the README
```

---

## How it works

### Overview

```
 app starts ──► next reminder = now + interval × scale   (interval: fixed, or random 5–15 min;
                       │                                  scale: 1, 2 or 3 from FatigueGuard)
        every 2 seconds, tick():
                       │
          a timed pause just ended? ─ yes ──► next = now + interval × scale
          active hours just began? ── yes ──► next = now + interval × scale
          paused? ─────────────────── yes ──► wait
          outside active hours? ───── yes ──► wait (a card on screen stays)
          card (or pause card) up? ── yes ──► wait
          past next reminder time? ── yes ──► typing in the last 4 s? ── yes ──► check every 0.5 s
                       │                              │ no                   until 4 s quiet or 3 min
                       │                              ▼                              │
                       │                      show the card ◄────────────────────────┘
                       │                      (special day? half the cards show its zikr)
   card:  Done ──► count + 1, fatigue reset ──► ✓ draws, gold dots (goal reached: gold glow) ──► fade out ──┐
          ×    ──► fatigue + 1 (3 → ×2, 6 → ×3) ────────────────────────────────────────────► slide out ──┤
                                                                                                         ▼
                                                                                  next = now + interval × scale

   (Mindful Done on: for the first 2 s, Done is disabled and its shortcut does nothing; × always works)

 meanwhile: AppPauseController watches which app comes to the front (while the setting is on)
```

### Startup (`main.swift`)

`main.swift` creates `NSApplication`, attaches `AppDelegate`, and sets the activation policy
to `.accessory`, so the app has no Dock icon and no app menu. `LSUIElement` in `Info.plist`
does the same at launch time.

Everything runs on the main thread. All classes are marked `@MainActor`.

### Scheduling (`Schedule.swift`)

All the "when" logic is in `ReminderScheduler`, which has no UI, so it can be tested on its own.
`AppDelegate` owns one and asks it what to do.

| Property | Meaning |
|---|---|
| `nextDue: Date` | When the next card should appear |
| `pausedUntil: Date?` | `nil` = running. A date = paused until then. `.distantFuture` = paused until the user resumes. |

It reads two settings from `Store` through closures, every time it needs them:

| Type | Meaning |
|---|---|
| `ActiveHours` | `enabled`, `weekdays` (`Calendar` numbers, 1 = Sunday … 7 = Saturday), `start` and `end` in minutes after midnight. `contains(date)` says whether reminders may appear; `nextStart(after:)` says when they begin again. |
| `ReminderInterval` | `.minutes(n)` or `.random`. `nextDelay()` returns the seconds to wait; for `.random`, a new value in 300…900 every time. |

**Active hours rules** (`ActiveHours.contains`):
- Schedule off → always active.
- `start < end` (e.g. 08:00–17:00) → active on the chosen weekdays from `start` up to, not including, `end`.
- `end < start` (e.g. 22:00–02:00) → runs past midnight. The hours belong to the day they **start** on,
  so Friday 22:00–02:00 includes Saturday 01:00.
- `start == end` → 24 hours from `start` on the chosen days.

A repeating `Timer` in `AppDelegate` calls `tick()` every **2 seconds**, which calls
`scheduler.tick(cardShowing:)`. It returns `true` when a card should appear now. In order, it:

1. Ends a timed pause whose time has come, and sets `nextDue = now + interval`.
2. If active hours just began, sets `nextDue = now + interval`. "Just began" means: outside at the last tick
   and inside now, **or** a start time passed since the last tick (the Mac slept through 08:00). So nobody
   gets a card the moment they open the lid in the morning.
3. Returns `true` only if not paused, inside active hours, no card on screen, and `now >= nextDue`.

Checking the clock this way, instead of setting one long timer, means the app behaves correctly after the
Mac sleeps: if a reminder came due during sleep (inside active hours), the next tick shows it.

**Pause and active hours are independent.** A pause doesn't touch the schedule, and the schedule never
ends a pause. `remindersOn()` is `true` only when neither is holding reminders back. It decides the
sleeping-moon icon and the `remindersOn` field the phone sees.

`scheduleNext()` sets `nextDue = now + interval × scale`. `scale` is a third closure (`Store.intervalScale`, from
[`FatigueGuard`](#remind-less-when-busy-fatigueswift)): 1 normally, 2 or 3 while the app is stepping back. Because it's
read at scheduling time, a change applies from the next card. `isDue()` is "reminders on and `now >= nextDue`",
which the typing pause and the pause card use to ask whether a card is still due. `scheduleNext()` runs:
- at launch
- when a card closes, after either Done or skip
- when the interval is changed (unless a card is on screen)
- when a pause ends or the user resumes
- when active hours begin
- after **Remind as Usual** (menu or Settings), unless a card is on screen
- after the pause card closes, if a reminder had become due meanwhile (the pause card already showed a zikr)

`AppDelegate.tick()` doesn't show the card straight away when `tick` returns `true`: it calls `reminderDue()`, which
goes through [`TypingPause`](#waiting-for-a-typing-pause-typingpauseswift) when that setting is on. When `tick` returns
`false` (paused, outside hours, a card is up, or `nextDue` moved), any typing wait is cancelled.

`status()` returns the menu's status lines as `ScheduleStatus` values (paused, outside hours, on screen,
next at, no more until). `AppDelegate.text(for:)` turns them into words. If the next reminder would fall after
active hours end, the menu says *No more reminders until Mon 08:00* instead of a time that won't happen.

### The menu (`AppDelegate.swift`)

`AppDelegate` is the menu's `NSMenuDelegate`. The menu is **rebuilt each time it opens**
(`menuNeedsUpdate`), so the counts, the next reminder time, the checkmarks and the language are always current.
To add or reorder menu items, edit `menuNeedsUpdate`. Every title comes from `Strings` (see below).

Besides the counts and the schedule status, `menuNeedsUpdate` adds:
- `calendarLines`: the Hijri date (`Hijri.format(store.hijriToday, …)`), with " · " and the first yearly special day
  from `IslamicCalendarDays.on(…, weekly: false)` if there is one; and, if `IslamicCalendarDays.fastTomorrow(…,
  includeWeekly: true)` finds one, a "Tomorrow: … — a recommended fast" line (Monday/Thursday use `weekdaysLong`).
  These are disabled info items: the phone sends fasting notifications, the Mac never does.
- *Waiting for a pause in your typing* instead of *Next reminder at …* while `TypingPause.isWaiting`.
- *Reminding less often — you seem busy* and **Remind as Usual** while `store.fatigueLevel > 0`.

The menu bar button shows the Sakina mark (`Brand.menuBarImage`), or the `moon.zzz.fill` SF Symbol while reminders are off
(paused, or outside active hours), followed by today's count. `updateStatusButton()` runs on every tick
but only redraws when the count, the icon or the language changed.

### Languages (`Strings.swift`)

Every word the app shows is in `Strings.swift`:

- `protocol Strings` lists every text: properties for fixed words (`remindNow`) and functions for
  text with numbers (`counts(today:goal:total:)`, `thisMonth(_:of:)`).
- `EnglishStrings` and `RussianStrings` implement it. There are **no default implementations**, so if you
  add a line to the protocol and forget a language, the build fails and points at it.
- `store.translationLanguage.strings` gives the set for the chosen language. Views read it at the top of
  `body`; because `translationLanguage` is `@Published`, open windows switch language straight away.
- `ruPlural(_:_:_:_:)` picks the Russian plural form: 1 день, 2 дня, 5 дней. Pass the same word twice when two
  forms match: `thisMonth` uses `ruPlural(n, "дня", "дней", "дней")` for the genitive after «из»
  (из 1 дня, из 21 дня, but из 2 / 5 / 11 дней).
- `Format` formats times in the Mac's own style (12- or 24-hour) and short weekday names in the chosen language.

`TranslationLanguage` (in `Zikr.swift`) is still the setting itself (`en` / `ru`) and picks each zikr's meaning.

### The card (`Reminder.swift`)

`ReminderController` owns the card window and is the only thing that shows or hides it.

**The window** is a `ReminderPanel` (an `NSPanel` subclass), made by `CardPanel.make` in `CardPanel.swift` (the pause
card uses the same one). It's set up to behave like a notification:

| Setting | Why |
|---|---|
| `.nonactivatingPanel` style | Showing or clicking it doesn't bring the app forward or take focus from your work |
| `.borderless` style + clear background | No title bar; the rounded card is the whole window |
| `level = .statusBar` | Floats above normal windows |
| `.canJoinAllSpaces`, `.fullScreenAuxiliary` | Appears on every desktop and over full-screen apps |
| `hidesOnDeactivate = false` | Stays visible while you work in other apps |

**The background** uses `NSGlassEffectView` (Liquid Glass) on macOS 26 and newer.
On older versions it falls back to a blurred `NSVisualEffectView` with rounded corners. On top of it, the SwiftUI view
draws `CardBackground`: the theme's `card` colour fading into its `page` colour, 93 % opaque, so the chosen theme is
what you see, with just a hint of glass at the edges. `CardPanel.cornerRadius` (22 on macOS 26+, else 18) keeps the
two shapes matched.

**The content** is the SwiftUI `ReminderView`, hosted in `ClickableHostingView`.
That subclass overrides `acceptsFirstMouse` so the **first** click on Done works,
even though the app is in the background.

**Done** uses `PillButtonStyle`, a custom style. The standard `.borderedProminent` button
turns grey when its window isn't focused, which this card never is.

**Colours** come from `Theme` (see [Themes](#themes-themeswift)): the moon uses `Theme.accent`, the Done button and
the ✓ circle `Theme.primary`, the text `Theme.text` and `Theme.secondary`. Gold appears only for completion: the ✨
next to "12 / 100 today" once the goal is reached, the dots after Done, and the goal shimmer.

**The virtue line** (`VirtueText`): `virtue.text(language)` + " —" + the source, in 11 pt `Theme.secondary`.
`sourceSuffix` glues the dash to the source with a no-break space, and for sources up to 32 characters also turns
spaces and hyphens into no-break ones, so "Ат-Таляк 65:3" never splits across lines (longer sources may wrap).

**Mindful Done** (setting `Store.mindfulDone`, off by default). `show(…, mindfulDone:)` calls `startHold`, which
sets `ReminderModel.readyAt` to now + `ReminderModel.mindfulHold` (2 s) and starts a task that sets it back to
`nil` when the time is up (only if it's still the same hold, so an old card's task can't shorten a new card's hold).
While `readyAt` isn't `nil`:
- `ReminderView` draws Done inside a `TimelineView(.animation)` and passes `PillButtonStyle(progress:)` the
  fraction of the 2 s that has passed. The style draws the button twice: a `Theme.soft` pill with `Theme.accent`
  text underneath, and the solid `Theme.primary` pill with white text on top, masked to `progress` of the width
  from the left. So the text is readable all the way. The button is `.disabled(true)`.
- `done()` returns early unless `model.isReady()` (`readyAt` is `nil` or has passed). This covers the keyboard
  shortcut too: the hotkey stays registered, so the key press is still swallowed (it doesn't type into your
  app), but it does nothing. An early press isn't remembered; the user presses again once the button is full.
- `dismiss()` (×, pause) isn't affected.

When `readyAt` goes back to `nil`, the normal button replaces the timeline one; at that point both look the same.

**Showing the card** (`show`):
1. Picks a zikr from `Store.activeZikrs` (the ticked ones, built-in and your own) with
   `ZikrLibrary.pick(from:excluding:fridaySalawat:special:)`. If `special` (today's zikr from
   `IslamicCalendarDays.specialZikr`, passed in by `AppDelegate` when "Special zikr on special days" is on) is given,
   a coin flip returns it. Otherwise: on Fridays, with the setting on and salawat ticked, a coin flip returns salawat
   (`ZikrLibrary.salawatID`); otherwise it picks at random from the other zikr, never the same as last time.
   On other days it's just `random(from:excluding:)`. Empty lines (e.g. no Arabic) are left off the card.
2. With "Show virtues" on, picks the virtue: the special zikr's own virtue for a special zikr, otherwise
   `Virtues.pick(zikrID:lastKey:)` (never the same `Virtues.key` as last time).
3. Resets the model (inside a transaction with animations disabled, so nothing of the last card's Done animation
   carries over), including `reduceMotion` from `CardPanel.reduceMotion` and `arabicShown = false`.
4. Measures the view's height, because longer meanings and virtues wrap.
5. Places the card in the top-right of the **visible area** (below the menu bar) of the screen
   with the mouse pointer, 14 pt in from the edges.
6. `CardPanel.present`: slides it in from 40 pt to the right with `SpringSlide` while fading in (0.3 s), or only
   fades it in with Reduce Motion. 0.15 s later the Arabic fades in (0.7 s, rising 3 pt). Then plays the sound.

**Pressing Done** (`done`): records the zikr in `Store` (which also resets the fatigue count), then animates the
model: `completed` and the new `todayCount` (the label's `.numericText()` transition ticks it up), `checkDrawn`
0 → 1 (the `CheckmarkShape` is drawn with `.trim`), and `burst` 0 → 1 (`GoldDots`). If this Done crossed the daily goal,
`glow` goes 0 → 1 → 0 and `sweep` 0 → 1 (`GoalShimmer`). The Done button and the ✓ mark are both always in the view
and cross-fade, so the trim has a "from" value to animate. After 1.15 s (1.7 s if the goal was reached) the card
fades out (0.4 s). With Reduce Motion: the ✓ just fades in, no dots, no band (the glow still fades in and out).

**Skipping** (×) slides the card out to the right while fading (0.25 s); `dismiss()` (used by Pause) does the same.
`onFinished` reports a `CardOutcome` (`.done`, `.skipped`, `.dismissed`); `AppDelegate` counts `.skipped` towards the
fatigue guard, then schedules the next reminder.

### The keyboard shortcut (`HotKey.swift`)

The card never takes keyboard focus, so a normal key press (like Return) can't reach it.
Instead, `GlobalHotKey` registers a **system-wide hotkey** with Carbon's `RegisterEventHotKey`:

- **No permissions needed.** Unlike `NSEvent.addGlobalMonitorForEvents`, Carbon hotkeys don't
  need Accessibility or Input Monitoring permission, and they consume the key press, so it
  doesn't also go to the app you're typing in.
- **Only while the card is on screen.** `ReminderController.show` registers it, and `hide`
  unregisters it as soon as the card starts leaving. The rest of the time, the key combination
  belongs to other apps as normal.
- **Any keyboard layout.** Shortcuts use physical key codes (`kVK_ANSI_D`, `kVK_Space`, `kVK_Return`),
  so ⌃⌥D is the same key on English and Russian layouts.
- **Conflicts.** `register` returns `false` if the combination can't be taken (e.g. another app
  registered it). When you pick a shortcut in the menu, `AppDelegate.setShortcut` tries it first.
  If it fails, it keeps the previous one and shows an alert. If it fails when a card appears,
  the card just shows no shortcut on the Done button.

The hotkey calls the same `done()` as clicking, so the count, the ✓ and the animation are identical.
With Mindful Done on, that also means it's ignored for the card's first 2 seconds (see [The card](#the-card-reminderswift)).

`DoneShortcut` lists the choices. Each has a key code, Carbon modifier flags, a `symbol`
for the button (`⌃⌥D`) and a `menuTitle`.

### Waiting for a typing pause (`TypingPause.swift`)

`TypingPause` holds a due card back while you type. `AppDelegate.reminderDue()` calls
`typing.wait(stillDue:show:)` when `store.typingPause` is on:

- `secondsSinceKeyPress()` is `CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: .keyDown)`.
  It needs no permission: it says *when* a key was pressed, never which.
- `mayShow(secondsSinceKeyPress:waited:)` is `secondsSinceKeyPress >= quiet (4 s) || waited >= longestWait (180 s)`.
- If it's already true, `show` runs straight away. Otherwise a 0.5 s `Timer` (in `.common` run loop mode) checks
  `stillDue()` (`scheduler.isDue() && no card is up`) and `mayShow`, and ends with either nothing or `show`.
- `cancel()` runs when `tick` says the card isn't due (pause, hours ended…), on Pause, and in `showReminder()` (so
  **Remind Me Now** never waits). `isWaiting` drives the menu's *Waiting for a pause in your typing*.

### Remind less when busy (`Fatigue.swift`)

`FatigueGuard` is a small value type with the same rules as the phone: `day` (a day key) and `unanswered` (cards
closed without Done in a row, that day).

| Function | Result |
|---|---|
| `level(today:)` | `min(unanswered / 3, 2)`, or 0 if `day` isn't today. So 3 → level 1, 6 → level 2 (the most). |
| `intervalScale(today:)` | `level + 1`: 1, 2 or 3 |
| `recordingUnanswered(today:)` | `unanswered + 1` (starting from 0 on a new day) |
| `reset(today:)` | `unanswered = 0` |

`Store` keeps one (`fatigue`, saved as `fatigueDay` / `fatigueUnanswered`, so quitting doesn't reset it) and exposes
`fatigueLevel` (0 when the setting is off), `intervalScale`, `recordUnanswered()` (ignored when the setting is off) and
`resetFatigue()`. `recordDone()` calls `resetFatigue()`. Turning the setting off or on also resets it. On the Mac only
× counts as unanswered (`CardOutcome.skipped`): the card never hides by itself, and a card closed by Pause isn't counted.

### Pause before distracting apps (`AppPause.swift`)

`AppPauseController` observes `NSWorkspace.didActivateApplicationNotification`:

1. It remembers the frontmost bundle id; when another app comes forward, the previous one's `leftAt` is now.
   Your own app (Settings, Zikr List) is ignored.
2. If the pause card is up for a different app, it closes (without hiding anything) and that's all for this event.
3. If the setting is on and the app is in `store.pausedApps`: if you chose Continue for it and you haven't been away
   for more than `awayLimit` (2 min) (`mayReturnWithoutPause(continued:leftAt:now:)`), nothing happens. Otherwise
   the Continue is forgotten and, if `canShow()` (`scheduler.remindersOn() && no reminder card`) and the screen
   isn't locked (`ScreenLock.isLocked()`, from `CGSessionCopyCurrentDictionary()["CGSSessionScreenIsLocked"]`),
   the pause card shows.

The card (`AppPauseView`, 380 pt, centred a little above the middle of the screen with the mouse pointer) uses the
same `CardPanel` window and background as the reminder card. It rises 24 pt with the spring. It shows the header
"Before you open …", a `BreathingCircle`, a random active zikr with its meaning, and `pausePrompt`. After
`buttonsDelay` (5 s) `buttonsShown` fades the buttons in (0.8 s); until then they're transparent and don't take clicks.
**Not now** calls `NSRunningApplication.hide()` on the app; **Continue** adds it to `continued`. The panel never
activates Sakina, so clicking a button doesn't trigger another activation event.

`AppDelegate` treats the pause card like a card on screen (`cardShowing`), so no reminder appears over it, and when it
closes an overdue reminder is rescheduled one interval later.

`PausedApp` (`bundleID`, `name`, `path`) is read from the app bundle chosen in Settings' `NSOpenPanel`
(`allowedContentTypes: [.application]`, starting in `/Applications`, several at once). `Store.addPausedApps` skips
duplicates and turns the setting on when the first apps are added.

### Virtues and the Islamic calendar (`Sunnah.swift`)

Ported **character for character** from the Android app's `Sunnah.kt` (only the parts the Mac uses; the daily wird,
sunnah moments and before-sleep adhkar are phone-only). Every text and source is listed in `docs/SOURCES.md` for
review. **Change a text in both apps or in neither.** A quick way to check they still match is to extract every string
literal from both files and compare them.

- `Source`, `Virtue`: English and Russian text; `text(language)`.
- `Virtues.byZikr`: each built-in zikr's own virtues, keyed by the built-in ids (`builtin.subhanallah`, …).
  `Virtues.general`: virtues of remembrance in general.
  `Virtues.pick(zikrID:lastKey:roll:)`: its own virtue when `roll < 2` (about 2 times in 3) and it has one other than
  `lastKey`, otherwise a general one other than `lastKey`. Your own zikr have no entry, so they always get general ones.
- `Hijri.of(date, offsetDays:)`: shifts `date` by the adjustment (−2…+2, `Store.hijriOffset`), then reads year, month
  and day with `Calendar(identifier: .islamicUmmAlQura)` in the Mac's time zone. Foundation uses ICU, the same tables
  as the phone's `IslamicCalendar(ISLAMIC_UMALQURA)`, so both apps agree (2026-11-20 = 10 Jumada al-Akhirah 1448).
  `Hijri.format` → "10 Jumada al-Akhirah 1448 AH" / "10 Джумада аль-ахира 1448 г. х.".
- `IslamicCalendarDays.all`: 14 `SacredDay`s in order of importance, with the same ids and rules as the phone.
  `matches(hijriDate, weekday)` uses Monday = 0 … Sunday = 6 (`IslamicCalendarDays.weekday`).
  `on(date, offsetDays:, weekly:)` returns the matching days; if one of them is a `noFasting` day (Eid, tashriq),
  every `fast` day is dropped (no "Monday fast" on Eid).
- `fastTomorrow(offsetDays:includeWeekly:)`: the first `fast` day tomorrow. The Mac passes `includeWeekly: true`
  (it's only a menu line).
- `upcoming(offsetDays:count:)`: the next yearly special days from today (one per period, weekly ones left out), for
  Settings' "Coming up".
- `specialZikr(offsetDays:)`: takbir on 1–13 Dhul Hijjah and 1 Shawwal; on 9 Dhul Hijjah a coin flip between the
  Arafah dua and takbir; the 'afw dua from 21 Ramadan; otherwise nil. Each comes with its virtue. Their ids start with
  `special.`, so they never collide with your list.

### Themes (`Theme.swift`)

`AppTheme` (`sage`, `sea`, `sand`, `night`) and `ThemeColors` hold the **same hex values as the Android app's
`Themes.kt`**, in the same order (fill, accent, page, card, text, secondary, divider, soft, gold), light and dark.
Night has one set and `alwaysDark == true`.

`Theme.current` is the chosen theme (set by `Store` at launch and in `appTheme`'s `didSet`). `Theme.primary`,
`accent`, `soft`, `gold`, `page`, `card`, `text`, `secondary`, `divider` are **computed**: each read builds a dynamic
`NSColor(name:dynamicProvider:)` for the current theme, wrapped in `Color(nsColor:)`. The provider picks the light or
dark set from the appearance it's drawn in (always dark for Night). The name includes the theme and role
("zikr.sea.accent"), so after a theme change SwiftUI sees a different colour and redraws. `Theme.nsColor(_:_:)` gives
the AppKit colour (used by the Core Animation star).

`Theme.applyAppearance` sets `NSApp.appearance` to `.darkAqua` for Night and `nil` (follow the Mac) otherwise.
`AppDelegate` subscribes to `store.$appTheme`, so it applies at launch and on every change.

### Card window and calm motion (`CardPanel.swift`, `Ornaments.swift`)

| Piece | How |
|---|---|
| `CardPanel.present` | Places the panel `offset` away from its target with alpha 0, then `SpringSlide.run`. With Reduce Motion: at the target, alpha 0 → 1 over 0.35 s. |
| `SpringSlide` | AppKit window animations only take Bézier curves, so this steps `setFrameOrigin` from a 60 Hz `Timer` for 1 s, following an underdamped spring (`progress(t)`, response 0.55 s, damping 0.78, about 2 % overshoot, so under 1 pt on a 40 pt slide), and fades alpha in over the first 0.3 s. |
| `CardPanel.dismiss` | `NSAnimationContext` fade (and slide, if given an offset), then `orderOut` and the completion |
| `StarBackdrop` | Behind the Arabic: a 116 pt `EightPointStar` (two squares, one turned 45°, and a small circle) in `Theme.accent` at 11 % opacity. Spinning: `SpinningStar`, an `NSViewRepresentable` whose `CAShapeLayer` has a `CABasicAnimation` on `transform.rotation.z` (90 s per turn, forever), so it runs in the window server and costs the app nothing while a card waits. Still (Reduce Motion, and offscreen renders): the SwiftUI shape. |
| `CheckmarkShape` | Three points; drawn with `.trim(from: 0, to: checkDrawn)` |
| `GoldDots` | Six 4 pt dots in `Theme.gold`, from 8 pt to 23 pt from the centre. It's `Animatable` (on `progress`), so its body is evaluated every frame and the fade can stay bright then drop (`1 − p²`). |
| `GoalShimmer` | `Animatable` on `(glow, sweep)`: a gold border and wash at `glow`, and a soft diagonal band crossing the card while `0 < sweep < 1` |
| `BreathingCircle` | `TimelineView(.animation(minimumInterval: 1/30))`; `fullness(after:)` is a cosine ease over 4 s in and 4 s out; scales 0.72 → 1. With Reduce Motion it doesn't scale; the fill and ring brighten and dim. |

`CardPanel.reduceMotion` reads `NSWorkspace.shared.accessibilityDisplayShouldReduceMotion` when a card is shown.

### The Zikr List window (`ZikrList.swift`)

Opened with **Manage Zikr List…** in the menu. It's made of these pieces:

| Type | Role |
|---|---|
| `ZikrListWindowController` | Creates the `NSWindow` once and reuses it. Brings the app forward first, because a menu-bar-only app isn't active by default. Runs the Export / Import panels and their alerts. Keeps the window title in the chosen language. |
| `ZikrListView` | The list: **My Zikr** (`Store.customZikrs`) and **Built-in** (`ZikrLibrary.builtIn`), one checkbox per row, plus edit and delete buttons on your own zikr. **Import…** and **Export…** call back to the controller. |
| `ZikrListUIState` | Which zikr is being edited (`draft`) and which is waiting for delete confirmation (`pendingDelete`) |
| `ZikrDraft` | The form's text while you type. `canSave` requires Arabic or transliteration. `makeZikr()` trims spaces. |
| `ZikrEditorView` | The Add / Edit sheet |

All changes go through `Store` (`saveZikr`, `deleteZikr`, `setEnabled`, `importZikrs`), which saves immediately.
`Store` is an `ObservableObject`, so the list updates as soon as anything changes.

**Export / import** use `ZikrFile` (in `Zikr.swift`). The file is a JSON array of
`{"id", "arabic", "transliteration", "english", "russian"}`, the same format as `customZikrs` and the Android app.
- `ZikrFile.export` writes your own zikr only, pretty-printed with sorted keys.
- `ZikrFile.parse` is forgiving: missing text fields become `""`, a missing id gets a new UUID, a numeric id
  is used as text, and entries with neither Arabic nor transliteration are counted as unusable.
  An unknown `builtin.` id (e.g. a built-in that only Android has) becomes `imported.builtin.…`,
  so it's editable here and still skipped if you import the file again.
- `Store.importZikrs` adds only ids that aren't in the list yet (built-in or your own) and returns how many it added.

**Rules enforced by `Store`:**
- The last ticked zikr can't be unticked (`setEnabled` ignores it).
- If deleting a zikr leaves nothing ticked, everything is ticked again.
- `activeZikrs` is never empty. As a final safety net, it falls back to the built-in list.

### The Settings window (`Settings.swift`)

Opened with **Settings…** (⌘,). Built like the Zikr List window: `SettingsWindowController` creates one
`NSWindow` with an `NSHostingController`, and `SettingsView` is a grouped `Form` bound straight to `Store`
(`$store.activeHours.enabled`, `$store.fridaySalawat`, …).

| Piece | Notes |
|---|---|
| `DayChip` | The weekday buttons. A custom chip (filled with `Theme.primary` when on) instead of `.toggleStyle(.button)`, which looks the same on and off when the window isn't focused. The last day can't be turned off. |
| Mindful Done | A toggle in the **Reminder card** section, bound to `$store.mindfulDone` |
| From / To | `DatePicker(.hourAndMinute)`, converted to and from minutes after midnight |
| Daily goal | A number field plus a stepper, clamped to 1…100,000 |
| Show virtues | A toggle in **Reminder card**, bound to `$store.showVirtues` |
| Interruptions | `$store.typingPause`, `$store.fatigueGuardEnabled`, and (while `fatigueLevel > 0`) a line with a **Remind as Usual** button that calls back to `AppDelegate.remindAsUsual` |
| Islamic calendar | Today's Hijri date, a `Stepper` on `$store.hijriOffset` (−2…+2) labelled by `dateAdjustment(_:)`, `$store.specialZikr`, and "Coming up" from `IslamicCalendarDays.upcoming(count: 4)` (hover for the sunnah and source) |
| Pause before apps | `$store.appPauseEnabled`, one row per `PausedApp` (icon from `NSWorkspace.icon(forFile:)`, ⊖ to remove), and **Add App…**, which calls back to `SettingsWindowController.chooseApps()` (an `NSOpenPanel` sheet) |
| `ThemePicker` | Four swatches drawn with `Theme.color(_:_:theme:)` for that theme (card outside, fill inside, a gold dot), the chosen one ringed in `Theme.accent`; the footer is `themeHint(_:)` |
| `HistoryChart` | Seven bars from `Store.lastDays(7)`, scaled to the highest day, in `Theme.accent` (bars carry no text, and the lighter dark-mode green stays visible on a dark background). Days that reach the goal (and today) are full strength, others 60 %. |
| This month | A `leaf.fill` icon in `Theme.accent` and `thisMonth(_:of:)` from `Store.monthConsistency` |

**Two things that look odd but are on purpose:**

1. **No `@State`.** The views use `ObservableObject` classes (`ReminderModel`, `ZikrListUIState`, `ZikrDraft`, `Store`)
   instead of SwiftUI's `@State`. In the macOS 27 SDK, `@State` is a compiler macro, and the
   Command Line Tools don't ship its plugin, so `@State` fails to build without full Xcode.
   (`@ObservedObject`, `@Published` and `@Environment` are fine.)
2. **A hidden main menu.** `AppDelegate.makeMainMenu()` installs an Edit menu that's never shown.
   Without it, a menu-bar-only app has no key equivalents, so <kbd>⌘</kbd><kbd>C</kbd>/<kbd>V</kbd>/<kbd>X</kbd>/<kbd>A</kbd>/<kbd>Z</kbd>,
   <kbd>⌘</kbd><kbd>W</kbd> and <kbd>⌘</kbd><kbd>,</kbd> wouldn't work in the windows. Pasting Arabic is the main way people fill in the form.

### Storage (`Store.swift`)

Settings and counts are saved in `UserDefaults` under the bundle ID `app.zikrreminder.mac`:

| Key | Type | Meaning |
|---|---|---|
| `intervalMinutes` | Int | Minutes between reminders (default `1`) |
| `randomInterval` | Bool | `true` = Random (5–15 minutes); `intervalMinutes` is kept for when you switch back (default `false`) |
| `soundEnabled` | Bool | Play the chime (default `true`) |
| `translationLanguage` | String | `en` or `ru`: the whole interface and the meanings (default `en`) |
| `doneShortcut` | String | `ctrl-opt-d`, `opt-space`, `ctrl-opt-return`, `shift-cmd-d` or `off` (default `ctrl-opt-d`) |
| `activeHoursEnabled` | Bool | Only remind during active hours (default `true`) |
| `activeHoursDays` | [Int] | `Calendar` weekdays, 1 = Sunday … 7 = Saturday (default `[2, 3, 4, 5, 6]`, Mon–Fri) |
| `activeHoursStart` | Int | Minutes after midnight (default `480`, 08:00) |
| `activeHoursEnd` | Int | Minutes after midnight (default `1020`, 17:00) |
| `fridaySalawat` | Bool | Salawat for about half of Friday's reminders (default `true`) |
| `dailyGoal` | Int | Zikr per day to aim for (default `100`) |
| `mindfulDone` | Bool | Mindful Done: the card's Done works only after 2 seconds (default `false`) |
| `showVirtues` | Bool | Show a virtue under the meaning (default `true`) |
| `typingPause` | Bool | Wait until I stop typing (default `true`) |
| `fatigueGuard` | Bool | Remind less when I'm busy (default `true`) |
| `fatigueDay` | String | The day key `fatigueUnanswered` belongs to |
| `fatigueUnanswered` | Int | Cards closed with × in a row on that day |
| `hijriOffset` | Int | Hijri date adjustment, −2…+2 days (default `0`) |
| `specialZikr` | Bool | Special zikr on special days (default `true`) |
| `appPause` | Bool | Pause before distracting apps (default `false`) |
| `appPauseList` | Data | The apps, as a JSON array of `{"bundleID", "name", "path"}` |
| `appTheme` | String | `sage`, `sea`, `sand` or `night` (default `sage`) |
| `customZikrs` | Data | Your own zikr, as a JSON array of `Zikr` |
| `disabledZikrIDs` | [String] | IDs of unticked zikr, built-in or your own |
| `todayCount` | Int | Zikr done on the day stored in `todayKey` |
| `todayKey` | String | The day `todayCount` belongs to, e.g. `2026-11-20` |
| `totalCount` | Int | All-time total |
| `history` | [String: Int] | Zikr per day, by day key. Only the last 400 days are kept. |

Defaults are registered in `Store.init` with `register(defaults:)`, so they apply until the user changes
something, and nothing is written for settings left at their default.

"Today" resets on its own. `Store.todayCount` returns `0` if `todayKey` isn't today's date,
so nothing has to run at midnight. `recordDone()` updates `todayCount`, `totalCount` and `history` together.

**Day keys** are `"\(year)-\(month)-\(day)"` in the Mac's calendar, **not** zero-padded (`2026-1-5`).
`Store.dayKey(_:)` makes one, `Store.date(fromDayKey:)` reads one back (and rejects anything invalid).

**History** started in version 1.1. The first time 1.1 runs, `history` is created from the existing
`todayCount` / `todayKey`, so today's count isn't lost.

**This month** (version 1.2, replacing the streak) is computed, not stored, so the history format didn't change.
`Store.monthConsistency` returns `(activeDays, daysSoFar)` from
`Store.monthConsistency(in:todayCount:today:calendar:)`:
- `daysSoFar` is today's day of the month (the 20th → 20).
- `activeDays` counts today if `todayCount > 0` (today's count always comes from `todayCount`), plus each earlier
  day of the same month whose `history` entry is above 0.

A missed day is just not counted; nothing resets. On the 1st it starts again from "0 of 1" (or "1 of 1" after the
first Done). The menu line and the Settings window both read it when they're drawn.

To inspect the saved values:

```bash
defaults read app.zikrreminder.mac
```

---

## Recipes for common changes

After any change, run `./build.sh --install` to rebuild and restart the app.

### Add a phrase

**For yourself:** use **Manage Zikr List… → Add Zikr** in the app. No code changes needed.
See [Adding your own zikr](../README.md#adding-your-own-zikr).

**As a built-in zikr** (included for everyone who builds the app): open `Sources/Zikr.swift`
and add an entry to `ZikrLibrary.builtIn`:

```swift
Zikr(id: "builtin.ya-hayyu-ya-qayyum",
     arabic: "يَا حَيُّ يَا قَيُّومُ",
     transliteration: "Ya Hayyu Ya Qayyum",
     english: "O Ever-Living, O Sustainer of all",
     russian: "О Живой, о Вечносущий"),
```

- The `id` must start with `builtin.` and be unique. **Never change an existing id.**
  The app uses ids to remember which zikr are unticked.
- Built-ins should have both `english` and `russian`. Zikr added in the app can leave one empty.
- Long Arabic wraps onto up to three lines (and shrinks if needed). The card grows to fit.

To remove a built-in zikr, delete its entry. Keep at least one, because it's used as the final fallback.

### Change the default interval

In `Sources/Store.swift`, change the `1` in `defaults.register(...)`:

```swift
defaults.register(defaults: [Key.interval: 5, Key.sound: true])
```

This only affects people who have never chosen an interval in the menu.
A choice made in the menu is saved and takes priority.

### Change the interval choices in the menu

In `Sources/AppDelegate.swift`:

```swift
private let intervalChoices = [1, 2, 5, 10, 15, 30, 60]
```

Values are in minutes. Titles come from `every(minutes:)` in `Sources/Strings.swift`, which already handles
whole hours ("2 hours", "Каждые 2 часа").

The random range is `ReminderInterval.randomRange` in `Sources/Schedule.swift` (in seconds: `5 * 60 ... 15 * 60`).
If you change it, also change `randomInterval` in both languages in `Strings.swift`.

### Change the default active hours, goal or other settings

- Active hours: `ActiveHours.standard` in `Sources/Schedule.swift`.
- Goal, Friday salawat: the `register(defaults:)` list in `Store.init` (`Sources/Store.swift`).

Like the interval, these only affect people who haven't changed the setting.

### Add another keyboard shortcut choice

In `Sources/HotKey.swift`, add a case to `DoneShortcut`, e.g. `case controlOptionK = "ctrl-opt-k"`.
The compiler then points to each `switch` that needs a line:

- `symbol`: `"⌃⌥K"`
- `menuTitle`: `"⌃⌥K  (Control-Option-K)"`
- `keyCode`: `UInt32(kVK_ANSI_K)`. Key codes are in `Carbon/HIToolbox/Events.h`.
- `modifiers`: combine `controlKey`, `optionKey`, `shiftKey`, `cmdKey`, e.g. `UInt32(controlKey | optionKey)`

The new choice appears in **Done Shortcut ▸** automatically.

Avoid ⌃Space and ⌃⌥Space (macOS uses them to switch keyboard layouts), ⌘Space (Spotlight), and
plain keys without modifiers, which you might hit while typing just as a card appears.

### Change the sound

In `Sources/Reminder.swift`, inside `show(...)`:

```swift
if playSound { NSSound(named: "Glass")?.play() }
```

You can use any sound in `/System/Library/Sounds`: `Basso`, `Blow`, `Bottle`, `Frog`, `Funk`, `Glass`,
`Hero`, `Morse`, `Ping`, `Pop`, `Purr`, `Sosumi`, `Submarine`, `Tink`.
To preview one, run `afplay /System/Library/Sounds/Tink.aiff`.

### Change the colours

All colours are in `Sources/Theme.swift`, as `ThemeColors` per theme (see [Themes](#themes-themeswift)). They're chosen
to be calm: muted, desaturated colours and warm neutrals calm people down, while saturated colours, orange and red feel
urgent. The values are the same as the Android app's `Themes.kt`; change both if you want them to match, and keep
WCAG AA contrast (white on `fill` ≥ 4.5:1, `accent` and `gold` on `card` ≥ 4.5:1).

| Role | Sage light | Sage dark | Use it for |
|---|---|---|---|
| `Theme.primary` (fill) | `#2E7560` | `#2E7560` | **Fills with white text**: the Done button, the ✓ circle, the weekday chips, `.tint` |
| `Theme.accent` | `#2E7560` | `#86C7AA` | Theme-coloured **text, icons and ornaments**: the moon, the star, the history bars, the leaf |
| `Theme.soft` | `#E3EEE8` | `#1D3329` | Soft backgrounds: the unfilled Done button during Mindful Done, the breathing circle, the Continue button |
| `Theme.gold` | `#8F6B25` | `#D2B36E` | Sparingly, for completion: the ✨ at the goal, the dots after Done, the goal shimmer. Light gold is #8F6B25 because #B08A3E failed AA as text. |
| `Theme.card`, `Theme.page` | `#FFFDF9`, `#F5F3EE` | `#1A211E`, `#0F1412` | The cards' background gradient |
| `Theme.text`, `Theme.secondary` | `#1F2623`, `#68716D` | `#E6EBE8`, `#98A29D` | Text on the cards |

To add a theme, add a case to `AppTheme` (the compiler then asks for its names and `colors(dark:)`), its
`ThemeColors`, and a `themeHint` line in both languages. It appears in the picker automatically.

The Settings and Zikr List windows otherwise use system colours, so they follow light and dark mode by themselves.
The menu bar icon is a template image (`Brand.menuBarImage`, or the sleeping moon while reminders rest) and has
no colour of its own. The app icon has its own colours, in `scripts/make_icon.swift`.

### Change a virtue, a special day or a special zikr

Edit `Sources/Sunnah.swift` **and** `android/app/src/main/java/app/zikrreminder/Sunnah.kt` the same way, and update
`docs/SOURCES.md`. New religious texts should come from the Qur'an, al-Bukhari, Muslim, or hadith graded sahih/hasan,
and be reviewed by someone you trust before release. A virtue for a new built-in zikr goes in `Virtues.byZikr` under
the zikr's id.

### Change the card's size, position or timing

In `ReminderController` (`Sources/Reminder.swift`):

| Property / value | Default | Controls |
|---|---|---|
| `width` | `360` | Card width in points. Also update `.frame(width: 360)` in `ReminderView`. |
| `margin` | `14` | Distance from the screen edges |
| `slide` | `40` | How far the card slides in and out |
| `SpringSlide.response` / `damping` / `duration` | `0.55` / `0.78` / `1.0` | The spring of the slide-in (`CardPanel.swift`) |
| `duration:` in `hide` | `0.4` / `0.25` | Fade out after Done / slide out after × (seconds) |
| `linger` in `done` | 1.15 s (1.7 s at the goal) | How long the ✓ shows before the card leaves |
| `SpinningStar.secondsPerTurn` | `90` | How slowly the star turns |
| `TypingPause.quiet` / `longestWait` | `4` / `180` | Seconds without a key press that count as a pause / the longest wait |
| `AppPauseController.buttonsDelay` / `awayLimit` | `5` / `120` | When the pause card's buttons appear / how long away before it asks again |
| `ReminderModel.mindfulHold` | `2` | Mindful Done: seconds before Done works. Also change `mindfulDoneHint` in both languages. |

To place the card in a different corner, change `targetFrame(size:)`. For example, for the
bottom-right corner, use `y: visible.minY + margin`.

### Change any text in the app

Every word is in `Sources/Strings.swift`, once in `EnglishStrings` and once in `RussianStrings`.
For example, the card's words are `cardTitle`, `todayProgress(_:goal:)`, `doneLabel` and `skipHelp`.

To add a new text, add it to `protocol Strings` first. The build then fails until both languages have it.

The card's layout, fonts and spacing are in `ReminderView` in `Sources/Reminder.swift`.

### Add another translation language

For example, to add Turkish:

1. In `Sources/Zikr.swift`, add a case to `TranslationLanguage`:

   ```swift
   case turkish = "tr"
   ```

   The compiler then lists every `switch` that needs a Turkish line: `displayName` (`"Türkçe"`),
   `strings` (in `Strings.swift`) and `meaning(in:)`. In `meaning(in:)`, choose which language to fall
   back to when the Turkish meaning is empty.
2. In `Sources/Strings.swift`, add `struct TurkishStrings: Strings` and return it from `strings`.
   Copy `EnglishStrings` as a starting point; the compiler lists anything missing. `weekdaysShort` starts on Sunday.
3. In `Zikr`, add the field in four places: a `var turkish: String` property, an `init` parameter,
   a `turkish` case in `CodingKeys`, and a `decodeIfPresent` line in `init(from:)`.
   That last line makes zikr saved before the change still load, with an empty Turkish meaning.
4. Give every entry in `ZikrLibrary.builtIn` a `turkish:` value.
5. In `Sources/ZikrList.swift`, add `turkish` to `ZikrDraft` (property, `init`, `makeZikr()`)
   and a "Turkish meaning:" `TextField` to `ZikrEditorView` (with a `turkishMeaningLabel` in `Strings`).
   Add `"turkish"` to `ZikrFile.parse` so imports read it too.
6. Rebuild. The new language appears in **Language ▸** automatically, because the menu lists `TranslationLanguage.allCases`.

### Change the app icon

The mark itself is `Brand.markPath` in `Sources/Brand.swift`; the tile, colours and glow are in
`scripts/make_icon.swift`. The next build notices the change and redraws the icon:

```bash
./build.sh --install
```

The Android icons (`android/app/src/main/res/drawable/ic_launcher_*.xml` and `ic_notification.xml`) use the same
geometry, so change them together. `build/make_icon android/images/icon.png --android` redraws the picture in
the Android guide.

Finder and Launchpad cache icons, so the new one may take a moment (or a log out and back in) to appear.

### Change the version number

In `Resources/Info.plist`, update `CFBundleShortVersionString` (shown to people, e.g. `1.1`)
and `CFBundleVersion` (build number, e.g. `4`). The current version is **1.3 (4)**.

---

## Testing your changes

**Show a card immediately** without waiting for the timer. Quit the running app first,
because `open` only switches to an app that's already running:

```bash
pkill -x Sakina
open "/Applications/Sakina.app" --args --show-now
```

**Run the build without installing it.** Quit the installed copy first, so you don't get two icons in the menu bar:

```bash
./build.sh
pkill -x Sakina
open "build/Sakina.app" --args --show-now
```

> Turn on **Launch at Login** only from the copy in `/Applications`. Login items remember the
> app's location, and `build/` is replaced on every build.

**Test quickly:** set **Remind Every → 1 minute** in the menu.

**Test active hours** without waiting: open **Settings…** and set **From** / **To** a couple of minutes
from now. The menu status line and the menu bar icon change within 2 seconds of the boundary.

**Test the midnight reset** without waiting for midnight:

```bash
pkill -x Sakina
defaults write app.zikrreminder.mac todayKey "2000-1-1"
open "/Applications/Sakina.app"
```

The count next to the menu bar icon should disappear. Today is back at 0, and All time is unchanged.

**Logic you can test without the UI.** `ReminderScheduler`, `ActiveHours`, `ReminderInterval`,
`Store.monthConsistency(in:todayCount:today:calendar:)`, `ZikrFile.parse`,
`FatigueGuard`, `TypingPause.mayShow`, `Virtues.pick(zikrID:lastKey:roll:)`, `Hijri.of`, `IslamicCalendarDays` (`on`,
`fastTomorrow`, `upcoming`, `specialZikr`), `ZikrLibrary.pick(…, special:, coinFlip:)`, `SpringSlide.progress`,
`BreathingCircle.fullness` and `AppPauseController.mayReturnWithoutPause` take their inputs as
parameters (dates, calendars, data, coin flips). To test them, compile every file in `Sources/` **except `main.swift`**
together with your own `main.swift`:

```bash
swiftc -o /tmp/zikrtest $(ls Sources/*.swift | grep -v main.swift) /path/to/test/main.swift
```

A binary that isn't an app bundle saves its settings under its own name, not `app.zikrreminder.mac`,
so tests can't touch your real data. Remove them afterwards with `defaults delete zikrtest`.
To check views, render them offscreen with `ImageRenderer` or `NSHostingView.cacheDisplay` and look at the PNG.
To render dark mode, give the hosting window `NSAppearance(named: .darkAqua)` as well as `.environment(\.colorScheme, .dark)`.
`cacheDisplay` PNGs are usually in Display P3, so read pixel colours through the image's own colour space.

`ImageRenderer` can't draw `NSViewRepresentable`s, so set the model's `reduceMotion = true` before rendering a card:
the star is then the still SwiftUI shape instead of the Core Animation layer. To check the live layer, put a
`ClickableHostingView` in a panel placed far off screen (e.g. at x = −20000) and inspect `SpinningStarView`'s layer.

**Test the new features by hand:**
- *Typing pause:* set **Remind Every → 1 minute**, keep typing in an editor when it's due, and watch the menu say
  *Waiting for a pause in your typing*; stop typing and the card arrives about 4 s later.
- *Fatigue guard:* close three cards with × (Remind Me Now is quickest); the menu shows *Reminding less often…*.
- *Pause card:* add an app (e.g. Calculator) in Settings, switch to it, wait 5 s for the buttons.
- *Hijri date:* compare the menu with the phone; try the date adjustment in Settings.
- *Themes and Reduce Motion:* pick Night (windows turn dark), and toggle **System Settings → Accessibility → Display →
  Reduce motion** before **Remind Me Now**.

Window animations (the card sliding in and out) only run while the display is awake. With the screen locked or
asleep, a test card's `hide()` never finishes, so `isShowing` stays `true`; use a new `ReminderController` per case.

**Back up before experimenting.** Your own zikr live in the same settings as everything else,
so save a copy before testing anything that could wipe them:

```bash
defaults export app.zikrreminder.mac ~/Desktop/zikr-backup.plist
# …later, to restore (with the app quit):
defaults import app.zikrreminder.mac ~/Desktop/zikr-backup.plist
```

**See the history:**

```bash
defaults read app.zikrreminder.mac history
```

**See what the Zikr List saved:**

```bash
defaults read app.zikrreminder.mac disabledZikrIDs
defaults export app.zikrreminder.mac - | plutil -extract customZikrs raw -o - - | base64 -d | python3 -m json.tool --no-ensure-ascii
```

(`defaults read … customZikrs` shortens long data, which is why the second command uses `plutil`.)

**Start completely fresh.** This also deletes the zikr you added:

```bash
pkill -x Sakina
defaults delete app.zikrreminder.mac
```

---

## Sharing with others

The app is signed **ad hoc**, which is enough to run it on the Mac that built it.
On another Mac, Gatekeeper blocks apps that were downloaded or AirDropped unless they're signed with an
Apple Developer ID and notarized.

The options, from simplest to most involved:

1. **Build it on their Mac** (recommended). Send them the project folder (without `build/`).
   They install the Command Line Tools and run `./build.sh --install`.
2. **Send the built app.** Zip `/Applications/Sakina.app` and send it. On their Mac, after
   moving it to Applications, they need to allow it once in one of two ways:
   - Try to open it, then go to **System Settings → Privacy & Security** and click **Open Anyway**, or
   - Run `xattr -dr com.apple.quarantine "/Applications/Sakina.app"`

   The app is built for the CPU of the Mac that built it. An app built on Apple Silicon won't run on an Intel Mac.
3. **Distribute it properly.** With a paid Apple Developer account, sign with your Developer ID
   (`codesign --sign "Developer ID Application: …" --options runtime`), then notarize with
   `xcrun notarytool` and staple with `xcrun stapler`. After that, it opens on any Mac with no warnings.
