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

Run `xcodegen` again after adding or removing files, or after changing `project.yml`. The generated
`Sakina.xcodeproj` isn't kept in git.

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

- `Sakina/Model/`: the zikr, virtues, adhkar, Islamic calendar, duas, prayer times and Qibla, ported from the
  Android app's Kotlin (same ids, texts and rules). Foundation only.
- `Sakina/Strings/`: every interface text in English, Russian, Azerbaijani and Turkish, ported from Android.
- `Sakina/Store/`: settings, counts and history in UserDefaults, with Android's keys.
- `Sakina/Reminders/`: the plan of reminders and events (`ReminderPlanner`, `NotificationPlan`) and the
  notifications themselves (`Notifier`).
- `Sakina/Design/`: the eight colour themes (Night & Gold first).

Tests: `xcodebuild test -project Sakina.xcodeproj -scheme Sakina -destination 'platform=iOS Simulator,name=iPhone 17'`.

The icon is drawn by `scripts/make_icon.swift --ios` from the same geometry as the Mac and Android icons.
