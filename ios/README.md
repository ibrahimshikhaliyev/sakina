<p align="center">
  <img src="Sakina/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png" width="112" alt="Sakina icon">
</p>

<h1 align="center">Sakina for iPhone</h1>

<p align="center"><b><i>Remember Allah, find stillness.</i></b></p>

<p align="center">The iPhone app of Sakina, a twin of the <a href="../android/README.md">Android app</a>. Work in progress.</p>

---

## What you need

- **Xcode** (free, from the Mac App Store), with the **iOS** platform added (Xcode → Settings → Components).
- **XcodeGen**, which makes the Xcode project from [project.yml](project.yml): `brew install xcodegen`.
- To put the app on your iPhone: an **Apple Account** (free is enough) and the iPhone in **Developer Mode**.

## Try it in the iPhone Simulator

```bash
cd ios
xcodegen                     # makes Sakina.xcodeproj from project.yml
open Sakina.xcodeproj        # then pick an iPhone simulator at the top and press ▶ (Run)
```

Run `xcodegen` again after changing `project.yml`. The generated `Sakina.xcodeproj` isn't kept in git.

## Install on your iPhone (free Apple Account)

1. In Xcode: **Settings → Accounts → +**, and sign in with your Apple Account. A *Personal Team* appears.
2. Copy its Team ID into `ios/Signing.local.xcconfig` (not kept in git), as one line:
   `DEVELOPMENT_TEAM = ABCDE12345`, then run `xcodegen` again.
3. Connect the iPhone with a cable, unlock it and tap **Trust**.
4. On the iPhone: **Settings → Privacy & Security → Developer Mode → On** (it restarts).
5. In Xcode, pick your iPhone at the top and press **▶**.
6. The first time, the iPhone says the developer isn't trusted: **Settings → General → VPN & Device
   Management →** your Apple Account **→ Trust**.

With a free account the app stops opening after **7 days**: connect the phone and press ▶ again (your counts and
settings stay). The paid Apple Developer Program ($99 a year, the same one the Mac App Store needs) removes that
limit and allows TestFlight and the App Store.

## Widgets

The same nine as the Android app, for the Home Screen; two also fit the Lock Screen. **Settings → Widgets** in the
app shows each one with your own counts and times.

| Widget | Sizes | What it does |
| --- | --- | --- |
| Current zikr | medium | The zikr of the latest reminder, today's count, and **Done** (counts one without opening the app) |
| Tasbih | small, medium | Tap to count 33 · 33 · 34; ↺ starts again, and so does leaving it for 30 minutes |
| Next prayer | small, medium, Lock Screen | The time left; the medium one adds all of the day's times |
| Prayer times | medium | All six times with icons; the current prayer is filled in and the next one outlined |
| Done button | small | One tap counts one zikr |
| Adhkar | small | Morning or evening adhkar, how many you've read; a tap opens the list |
| Today | small, Lock Screen | A ring towards your daily goal, and days this month |
| Last 7 days | medium | A bar for each day |
| Reminders | small | When the next reminder comes; a tap opens the app to pause or resume |

To add one: touch and hold an empty spot on the Home Screen, tap **Edit**, then **Add Widget**, and find Sakina.
iPhone has no 1 × 1 or 4 × 1 widgets, so Android's smallest ones are the small square here and its wide ones the
medium rectangle.

Done and the tasbih count at once, but the widgets can't plan notifications: after Done on a widget, the pace of
reminders returns to normal the next time the app is opened. Pause and Resume open the app for the same reason.
The widgets have no vibration (iPhone doesn't allow it).

## How it differs from the Android app

iPhone apps can't run in the background or draw over other apps, so a few things work differently:

- **Reminders are notifications, and you don't have to answer them.** iPhone can't put a one-tap Done on a
  notification: a tap opens the app, and its buttons are behind press-and-hold. So when a reminder comes, just say
  the zikr. Next time you open Sakina, Today asks "Did you say them?" about every reminder that came, and counts
  all of them, some, or none. To count one at once without opening the app, press and hold it and choose
  **Done**. (With Mindful Done, a tap opens the reminder card instead.) It doesn't stay on screen until answered; for that, set **Settings → Notifications → Sakina →
  Banner Style → Persistent** on the iPhone.
- **Short intervals can go quiet.** iOS keeps at most 64 scheduled notifications per app, so the app plans the
  coming reminders ahead and plans again whenever you answer one or open the app. With 1 to 10 minutes between
  reminders, they stop after about 60 unanswered ones (an hour at every minute; longer with "remind less when
  busy") until you answer one or open the app. Unanswered reminders also collect in Notification Center.
- **Remind less when busy** works as on Android: the plan assumes no answers (the gaps grow after 3 and 6
  unanswered), and any answer brings the normal pace back.
- **Not yet, or not possible:** the azan (an iPhone alert sound can be 30 seconds at most), the pause before
  distracting apps (needs Apple's Screen Time permission), and the home and car moments (no Wi-Fi or Bluetooth
  events for apps). Bedtime comes at its time rather than when the phone goes on charge.

## For developers

Three folders, each picked up by Xcode as it is (no need to run `xcodegen` after adding a file):

- `Shared/`: built into both the app and the widgets.
  - `Model/`: the zikr, virtues, adhkar, Islamic calendar, duas, prayer times, Qibla and the tasbih counter, ported
    from the Android app's Kotlin (same ids, texts and rules). Foundation only.
  - `Strings/`: every interface text in English, Russian, Azerbaijani and Turkish, ported from Android.
  - `Store/`: settings, counts and history in UserDefaults, with Android's keys. They're kept in the App Group
    `group.app.zikrreminder`, which is how the widgets read them.
  - `Design/`: the eight colour themes (Night & Gold first) and the building blocks of the screens.
  - `Widgets/`: what each widget shows (`WidgetSnapshot`: everything for one moment), its face (`WidgetFaces`) and
    what its buttons do (`WidgetActions`). The app draws the same faces in Settings → Widgets.
- `Sakina/`: the app alone (its screens, and the reminders below).
- `SakinaWidgets/`: the widget extension, which only hands the faces to iOS with the moments they change at.

In `Sakina/`:

- `Sakina/Reminders/`: the plan of reminders and events (`ReminderPlanner`, `NotificationPlan`) and the
  notifications themselves (`Notifier`).
- `Sakina/Design/`: the night sky behind the screens.

Tests: `xcodebuild test -project Sakina.xcodeproj -scheme Sakina -destination 'platform=iOS Simulator,name=iPhone 17'`.

The icon is drawn by `scripts/make_icon.swift --ios` from the same geometry as the Mac and Android icons.
