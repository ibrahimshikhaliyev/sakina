<p align="center">
  <img src="../docs/images/icon.png" width="112" alt="Zikr Reminder icon">
</p>

<h1 align="center">Zikr Reminder for Android</h1>

<p align="center">The phone version of Zikr Reminder, made for Samsung Galaxy phones (works on any Android 10+ phone).</p>

At your interval, a reminder pops up at the top of the screen with a zikr: the Arabic, the transliteration
and its meaning. Say it, then **tap the reminder**. While you're using the phone it **stays at the top until
you answer**, so you never have to pull down the notification panel.

Beyond reminders, the app has a **tasbih counter**, **morning and evening adhkar** (after Fajr and Asr),
**100 a day** (four zikr, a hundred times each), the **adhkar before sleep**, **duas at sunnah moments** (leaving and coming home, the car,
bedtime), an **Islamic calendar** with fasting reminders, a **pause before distracting apps**, **prayer times**
with a pause during namaz, **home screen widgets**, a **daily goal** with a **month garden** and **history**,
**quiet hours** for work and sleep, a **Qibla compass** and the **azan**. It **reminds less when
you're busy** and shows the **virtue of each zikr** with its source. The whole app is in **English or Russian**.

Every hadith and verse the app shows, with its source, is listed in [docs/SOURCES.md](../docs/SOURCES.md),
so someone you trust can check them.

<p align="center">
  <img src="images/notification.png" width="300" alt="The reminder notification">
  &nbsp;&nbsp;
  <img src="images/main-screen.png" width="300" alt="The main screen">
</p>

---

## Contents

- [Install on your phone](#install-on-your-phone)
- [Try it on your Mac first](#try-it-on-your-mac-first)
- [First start](#first-start)
- [Samsung settings for reliable reminders](#samsung-settings-for-reliable-reminders)
- [The reminder](#the-reminder)
- [The main screen](#the-main-screen)
- [Quiet hours (work and sleep)](#quiet-hours-work-and-sleep)
- [Tasbih counter](#tasbih-counter)
- [Morning and evening adhkar](#morning-and-evening-adhkar)
- [100 a day](#100-a-day)
- [Before sleep](#before-sleep)
- [Sunnah moments: home, car, bedtime](#sunnah-moments-home-car-bedtime)
- [Islamic calendar](#islamic-calendar)
- [Pause before distracting apps](#pause-before-distracting-apps)
- [Prayer times](#prayer-times)
- [Widgets, shortcuts and the Pause button](#widgets-shortcuts-and-the-pause-button)
- [Daily goal, days this month and history](#daily-goal-days-this-month-and-history)
- [Calm colours and themes](#calm-colours-and-themes)
- [Calm animations](#calm-animations)
- [Your own zikr, export and import](#your-own-zikr-export-and-import)
- [All settings](#all-settings)
- [How it differs from the Mac app](#how-it-differs-from-the-mac-app)
- [Troubleshooting](#troubleshooting)
- [Updating and uninstalling](#updating-and-uninstalling)
- [For developers](#for-developers)

---

## Install on your phone

The app isn't on the Play Store, so you install the app file (`ZikrReminder.apk`) yourself.

### Option A: send the file to your phone (easiest)

1. On your Mac, the file is at `~/Desktop/Personal_projects/zikr-reminder/android/ZikrReminder.apk`.
2. Send it to your phone, e.g. to yourself in **Telegram → Saved Messages**, via **Google Drive**, or copy it
   over a USB cable into the phone's *Download* folder.
3. On the phone, tap the file. When Android says it can't install apps from this source, tap **Settings**,
   turn on **Allow from this source**, go back and tap **Install** (or **Update**).
4. If **Google Play Protect** warns about an unknown app, tap **More details → Install anyway**.

> If the phone refuses and mentions **Auto Blocker**, turn it off for a moment
> (**Settings → Security and privacy → Auto Blocker**), install, then turn it back on.

### Option B: USB cable with developer mode

1. **Settings → About phone → Software information** → tap **Build number** 7 times.
2. **Settings → Developer options** → turn on **USB debugging**.
3. Connect the phone to the Mac and tap **Allow** on the phone.
4. On the Mac: `cd ~/Desktop/Personal_projects/zikr-reminder/android && ./build-apk.sh --install`

---

## Try it on your Mac first

To try a new version before putting it on your phone, run in Terminal:

```bash
cd ~/Desktop/Personal_projects/zikr-reminder/android
./try-on-mac.sh
```

A virtual Android phone opens in a window, with the latest app installed and open. The first start takes about
a minute. Use it like a phone:

- **Click** = tap, **drag** = swipe or scroll, **click and hold** = long-press. Your Mac keyboard types.
- The **toolbar next to the phone** has the volume buttons, Home, Back and screen rotation. **⋯** at the bottom
  of it opens more settings, e.g. the phone's location.
- **Widgets**: in the app, **⚙ Settings → Widgets and shortcuts**, tap one, then **Add**. Or click and hold an
  empty spot on the home screen → **Widgets**.
- **Quick panel**: drag down from the top edge of the phone screen.
- **Dark mode**: drag the quick panel down twice and tap **Dark theme**, or use the phone's Settings → Display.

The virtual phone keeps its own counts and settings, separate from your real phone. Close its window to stop it.
`./try-on-mac.sh --build` builds the app from the code first.

---

## First start

1. A short **welcome tour**: three cards on what a reminder is, how the app treats your day and where things
   are. Swipe or tap through, or **Skip**. It appears only once.
2. **Allow notifications** when asked (after the tour).
3. Tap **Allow** on any cards that appear on the main screen:
   - **Keep the reminder on screen**: turn on *Full screen notifications*, so the reminder waits at the top.
   - **Keep reminders on time**: lets the app run in the background, so Samsung doesn't delay reminders.
4. Open **⚙ Settings** and check:
   - **Quiet hours.** By default the phone is quiet **Mon–Fri 08:00–17:00** (your Mac reminds you at work)
     and **every night 23:00–06:00**. Change them to match your day.
   - **Prayer times → Location.** Tap **Use my location** (or enter coordinates) to turn on prayer times.
   - **Language**: English or Русский.
5. Optional: add [widgets](#widgets-shortcuts-and-the-pause-button) from **⚙ Settings → Widgets and shortcuts**.

**Did you know?** From the next day, Today shows **one tip a day** about a feature you don't use yet (pause
before apps, sunnah moments, adhkar one by one, prayer times, the Islamic calendar, widgets). **×** hides it
until tomorrow, **Try it** opens where it's set up, and after six tips there are no more. To see everything
again at any time: **⚙ Settings → Features → Feature tour**. People who used the app before this tour skip
it and only get the tips.

---

## Samsung settings for reliable reminders

| Setting | Where | Why |
|---|---|---|
| **Battery: Unrestricted** | The app's **Allow** card, or **Settings → Apps → Zikr Reminder → Battery → Unrestricted** | Otherwise Samsung can delay or stop reminders |
| **Never sleeping apps** | **Settings → Battery → Background usage limits → Never auto sleeping apps → +** | Extra protection from Samsung's "sleeping apps" |
| **Full screen notifications: On** | The app's **Allow** card, or **Settings → Apps → Zikr Reminder → Notifications** | Lets the reminder stay on screen until you answer |
| **Pop-up style: Detailed** (recommended) | **Settings → Notifications → Notification pop-up style → Detailed** | Shows the zikr and the Готово / Пропустить buttons in the pop-up. With *Brief*, tapping the small bubble still counts. |

---

## The reminder

| Part | What it is |
|---|---|
| **Title** | The zikr in Arabic |
| **Text** | The transliteration and the meaning |
| **Сегодня: 12 / 100** | Today's count and your daily goal |
| **Tap anywhere on it** | Counts it, the same as Готово. The easiest way. |
| **Готово / Done** | Counts it, shows ✓ for a moment, and the reminder goes away |
| **Пропустить / Skip** | Closes it without counting. Swiping it sideways does the same. |

- While you're using the phone, the reminder **stays at the top until you answer**. To get it out of the
  way, **swipe it up**. It moves to the notification panel.
- When the phone is locked, the reminder waits on the lock screen and never turns the screen on. While it's
  locked, reminders follow their own interval (**When the phone is locked**): by default one every 30 minutes, so
  homework, work or time with family isn't interrupted every few minutes. It can also be shorter than usual.
  Once you unlock the phone, your usual interval applies again.
- If you ignore a reminder, it's replaced by a new zikr at the next interval, so reminders don't pile up.
- On **Fridays**, salawat comes up in about half of the reminders (you can turn this off). On
  [special days](#islamic-calendar), about half show that day's zikr instead: takbir in the first days of
  Dhul Hijjah, the dua of Arafah, the dua for Laylat al-Qadr.
- **Virtues.** Expand the reminder (or open its card) to see a short hadith or verse about that zikr, with its
  source, e.g. *«…ему запишется тысяча благих дел…» — Муслим, 2698*. They rotate, so a familiar zikr keeps its
  meaning. Turn off in **⚙ Settings → Reminders → Show virtues**.
- **Reminds less when you're busy.** If **3 reminders in a row** go unanswered (skipped, swiped away or
  ignored), the gap **doubles** for the rest of the day; after 3 more it **triples**. One Готово brings it back
  to normal, and every day starts normal. The main screen then says *Reminding less often — you seem busy ·
  Remind as usual ›* (tap to go back at once). Turn off in **⚙ Settings → Reminders → Remind less when I'm busy**.

<p align="center">
  <img src="images/reminder-card.png" width="300" alt="The reminder card with a virtue and its source">
</p>

**Mindful Готово** (optional, **⚙ Settings → Reminders**). When it's on, tapping the reminder opens a card
where **Готово fills with green over 2 seconds** and only then works, so answering doesn't become an
automatic tap. You have time to actually say the zikr. The notification then has only **Пропустить**.

---

## The main screen

From top to bottom:

- Under the title: today's **Hijri date** with a small picture of **tonight's moon**, and the day's name if
  it's a special one (e.g. *· Friday*, *· The ten days of Dhul Hijjah*).
- **Today**: a ring that fills towards your daily goal (it turns gold when you reach it), your all-time total
  and **🌿 This month: 17 of 20 days** (days with at least one zikr).
- After a break of a day or more it says *Welcome back. Start with one zikr — that's enough.*, never that
  you've lost anything.
- **Status**: when the next reminder comes, or *Paused* / *Quiet hours until 17:00*.
- **Remind me now** and **Pause** (30 minutes, 1 hour, or until you resume).
- **Tasbih counter**, **Morning adhkar**, **Evening adhkar**, **100 a day** (with *2 of 4 done today*) and
  **Before sleep**.
- **Islamic calendar**: the next special days, e.g. *The white days · in 3 days*. Tap one for what the sunnah
  is and its source.
- **Prayer times** for today, with the next prayer in green.
- **This month**: the [month garden](#calm-animations), a leaf for each day.
- **History** of the last 7 or 30 days.
- **⚙ Settings** (top right, and at the bottom).

---

## Quiet hours (work and sleep)

**⚙ Settings → Quiet hours** has two periods. The phone gives **no reminders, tasbih or adhkar
notifications** during either of them:

| Period | Default | Why |
|---|---|---|
| **Work** | Mon–Fri, 08:00–17:00 | You're at the laptop, and the Mac app reminds you there |
| **Sleep** | Every day, 23:00–06:00 | So the phone doesn't disturb your sleep |

Turn each one on or off with its switch. Tap **Change hours** to set the start, end and days.
When quiet hours end, the first reminder comes one interval later. A sleep period like 23:00–06:00 runs
past midnight; that's fine.

---

## Tasbih counter

<p align="center">
  <img src="images/tasbih.png" width="300" alt="Tasbih counter">
</p>

Open **Tasbih counter** on the main screen (or tap **Open counter** on the reminder after namaz).

- **Tap anywhere** on the screen, or press **either volume button**, to count. You can count without looking,
  even with the phone in your pocket. A short vibration on each tap, a long one when a set is done.
- **After namaz**: 33 SubhanAllah → 33 Alhamdulillah → 34 Allahu Akbar. Tap the line under the buttons to
  switch the order to **Allahu Akbar first (34 · 33 · 33)**.
- **Free count**: count up to 33, 99, 100, 500, 1000, or with no target.
- **−1** takes back a mistaken tap. **Reset** starts again.
- Every tap also counts towards **today's total**. The screen stays on while the counter is open.

---

## Morning and evening adhkar

<p align="center">
  <img src="images/adhkar.png" width="300" alt="Adhkar, one by one">
</p>

Open **Morning adhkar** or **Evening adhkar** on the main screen. It opens **one by one**:

- One dhikr per screen: the Arabic, the transliteration and the meaning, with a ring showing how many times
  you've said it (×1, ×3, ×7, ×10, ×100).
- **Tap anywhere** or press **a volume button** each time you say it. After the last time the ring turns gold,
  and a moment later the next dhikr appears by itself. Tap again to move on at once.
- **‹ Previous** / **Next ›** to move around. The top line shows where you are and how many are finished.
- Tap **As a list** (top right) to see every dhikr as a card instead: tap a card each time you say it.
  **One by one** switches back.

Your progress is kept for the day, in either view. The screen stays on.

The list (from *Hisn al-Muslim*): Ayat al-Kursi, Al-Ikhlas, Al-Falaq, An-Nas, Sayyid al-Istighfar,
*Bismillahil-ladhi la yadurru…*, *Raditu billahi rabba…*, *Hasbiyallahu…*,
*La ilaha illallahu wahdahu…*, *SubhanAllahi wa bihamdihi* ×100, plus *Astaghfirullaha wa atubu ilayh* ×100
(morning) and *A'udhu bi-kalimatillahit-tammati…* (evening). Qur'an translations: Kuliev (Russian),
Sahih International (English).

**Reminders** follow the prayer times: **30 minutes after Fajr** (morning) and **30 minutes after Asr**
(evening), the times of the morning and evening adhkar. If that falls in quiet hours (for example Asr during
work), the reminder comes when the quiet hours end, as long as it's still before Dhuhr (morning) or Isha
(evening). Change it in **⚙ Settings → Adhkar**: 0–90 minutes after the prayer, or **At set times**
(07:00 and 17:30 by default). Without a location (Prayer times), the set times are used.

---

## 100 a day

<p align="center">
  <img src="images/wird.png" width="300" alt="100 a day">
</p>

Four sunnah zikr, each said a hundred times a day as in an authentic hadith (traditionally called a *wird*).
In the Adhkar switcher it's **×100**. They're counted the same calm way as the adhkar (tap anywhere or
press a volume button):

| Zikr | Times | Virtue |
|---|---|---|
| *SubhanAllah* | 100 | A thousand good deeds written, or a thousand sins removed (Muslim 2698) |
| *SubhanAllahi wa bihamdihi* | 100 | Sins forgiven even if like the foam of the sea (al-Bukhari 6405, Muslim 2691) |
| *La ilaha illallahu wahdahu…* | 100 | Like freeing ten slaves; protection from Shaytan until evening (al-Bukhari 6403, Muslim 2691) |
| *Astaghfirullaha wa atubu ilayh* | 100 | "I repent to Him a hundred times a day" (Muslim 2702) |

What you already said in the morning or evening adhkar (the same words) **counts towards them**, so
nothing is said twice by accident. Progress is kept for the day.

**Reminder:** at **21:00** if they aren't finished (**⚙ Settings → Adhkar → “100 a day” reminder**).

---

## Before sleep

**Main screen → Before sleep**, or tap the [bedtime reminder](#sunnah-moments-home-car-bedtime): Ayat al-Kursi,
the last two verses of al-Baqarah, the three Quls (blow into your palms and wipe over your body, three
times), *SubhanAllah* 33, *Alhamdulillah* 33, *Allahu akbar* 34, and *Bismika Allahumma amutu wa ahya*,
each with its virtue and source.

---

## Sunnah moments: home, car, bedtime

A short dua at the moment it's sunnah (**⚙ Settings → Sunnah moments**). They come even in quiet hours,
because they follow something you just did. Tap the notification to see the full dua; **Готово** counts it.

| Moment | How the phone notices | Dua |
|---|---|---|
| **Coming home** | It joins your home Wi-Fi | *Bismillah* and *As-salamu 'alaykum* (Muslim 2018; An-Nur 24:61) |
| **Leaving home** | About a minute after it switches from the home Wi-Fi to mobile data | *Bismillah, tawakkaltu 'alallah…* (Abu Dawud 5095) |
| **Getting into the car** | It connects to the car's Bluetooth | The dua for riding, *Subhanal-ladhi sakhkhara lana hadha…* (Abu Dawud 2602) |
| **Before sleep** | You put it on charge after 21:30 (on by default) | Opens [Before sleep](#before-sleep) |

**Setting up home:** be at home on your Wi-Fi and turn on **Leaving and coming home**. Android only tells apps
the Wi-Fi's name if they have location access, so the app explains and asks: allow location, then choose
**Allow all the time** (so it works while the app is closed). The app **never uses or sends your location**;
it only compares the Wi-Fi name. Location must be on in the quick panel.

- **Leaving** needs **mobile data on** (Android can't wake an app when Wi-Fi disconnects, only when mobile
  data takes over). A Wi-Fi drop shorter than a minute isn't counted as leaving, and coming back within
  15 minutes isn't counted as coming home.
- **The car:** turn on **Getting into the car** and choose the car from your paired Bluetooth devices
  (Android asks for **Nearby devices**). It won't repeat if the car reconnects within 10 minutes.
- **Before sleep:** one reminder a night, between your chosen time (20:00–23:30) and 04:00, the first time
  the phone is charging.

---

## Islamic calendar

<p align="center">
  <img src="images/calendar-garden.png" width="300" alt="The Islamic calendar, prayer times and the month garden">
</p>

The **Hijri date** (Umm al-Qura calculation) is on the main screen. If your community started the month a day
earlier or later by the moon, adjust it in **⚙ Settings → Islamic calendar → Hijri date** (−2…+2 days).

| Days | What the app does |
|---|---|
| **1–8 Dhul Hijjah**, the ten best days | Takbir in about half of reminders |
| **9 Dhul Hijjah, Arafah** | Fasting reminder the evening before; the dua of Arafah or takbir in reminders |
| **10–13 Dhul Hijjah**, Eid and tashriq | Takbir continues; no fasting reminders |
| **Ramadan** / **last ten nights** | Shown on the main screen; the dua for Laylat al-Qadr in reminders from the 21st |
| **1 Shawwal**, Eid al-Fitr | Takbir; the evening reminder for the **six days of Shawwal** |
| **9 and 10 Muharram**, Tasu'a and Ashura | Fasting reminders the evening before |
| **13–15 of each month**, the white days | Fasting reminder before the 13th (not in Ramadan or Dhul Hijjah) |
| **Mondays and Thursdays** | Fasting reminder the evening before, if you turn it on |
| **Fridays** | More salawat in reminders; the calendar reminds of Surat al-Kahf |

Fasting reminders come at **20:00** (change the time or turn them off in **⚙ Settings → Islamic calendar**).
Days without an established sunnah (15 Sha'ban, Rajab, the Mawlid, Isra and Mi'raj) are deliberately left
out. Every text and source is in [docs/SOURCES.md](../docs/SOURCES.md).

---

## Pause before distracting apps

<p align="center">
  <img src="images/pause.png" width="300" alt="The pause screen before an app">
</p>

Choose apps (e.g. Instagram, TikTok, YouTube) in **⚙ Settings → Pause before apps**. When you open one,
a calm screen comes first: a **breathing circle** (*Вдох… Выдох…*), one zikr, and *Take a breath and say it
once.* After 5 seconds:

- **Не сейчас / Not now** goes back to the home screen. The screen counts these: *You chose “Not now”
  3 times today 🌿*.
- **Открыть … / Continue** opens the app. It asks again only after you've been away from that app for more
  than 2 minutes.

**Turning it on** (once): the app asks for two permissions, one at a time, and opens the right page for each.
Turn the switch on for Zikr Reminder and come back:

1. **Usage access** (*Доступ к истории использования*): so the app can see *which* app you open. Nothing
   else: not what's on the screen, not your messages.
2. **Display over other apps** (*Поверх других приложений*): so the pause can appear on top of that app.

While it's on, a quiet notification *Pause before apps · On for Instagram, YouTube* stays in the notification
panel (Android requires one for anything that keeps watching; you can swipe it away). It checks once a second
only while the screen is on, and sleeps when the screen is off.

If Android says **Restricted setting**, open **Settings → Apps → Zikr Reminder → ⋮ (top right) → Allow
restricted settings** and try again.

*Why not Accessibility?* Version 2.3 first used Accessibility, but Google Play Protect blocks installing apps
that use Accessibility, SMS or notification access when they come from Telegram, WhatsApp or a browser.

---

## Prayer times

Set your location in **⚙ Settings → Prayer times → Location** (**Use my location** or **Enter
coordinates**). Then:

- **Today's times** appear on the main screen: Fajr, sunrise, Dhuhr, Asr, Maghrib, Isha.
- **Pause during namaz** (default 20 minutes): from the start of each prayer, reminders pause, so they
  don't pop up while you pray.
- **Tasbih reminder after namaz**: when the pause ends, a reminder to do your tasbih, with
  **Open counter**.
- **Azan** at the start of each prayer (below).
- **Qibla**: the row under the times opens a compass (below).

Choose the **calculation method** your community uses: Muslim World League, Russia (Spiritual
Administration of Muslims), Turkey (Diyanet), ISNA, Egypt, Umm al-Qura, Karachi, Tehran or Jafari. Also
choose **Asr**: Standard (Shafi'i, Maliki, Hanbali) or Hanafi.

> Times are calculated on the phone, with no internet. They match common online calculators (e.g. AlAdhan)
> to the minute for Fajr, sunrise, Dhuhr, Maghrib and Isha, and within 1–3 minutes for Asr. Your local
> mosque's timetable may differ by a few minutes. Always follow your mosque.

### Azan

At each prayer time the phone plays the azan, with a notification **Азан · Зухр** and a **Стоп** button.
Tapping or swiping away the notification stops it too. Set it up in **⚙ Settings → Prayer times**:

- **Azan**: which prayers (all five at first). Untick any you don't want, e.g. Dhuhr and Asr at work.
- **Azan sound**: the built-in azan, or **Choose from phone…** for any sound on the phone (to use your
  favourite muezzin, copy the recording into the phone's *Notifications* or *Alarms* folder first; on Samsung
  the sound list also has a **+** to add a file).
- **Fajr sound**: the built-in recording is the usual azan, without «ас-саляту хайрун мин ан-наум», so Fajr can
  have its own sound, e.g. a Fajr azan saved on the phone.
- **Even on silent**: off, the azan follows the phone's sound mode (on silent or Do Not Disturb it stays
  quiet); on, it plays like an alarm.
- **Listen to the azan**: hear it now.

The azan plays in quiet hours too (Fajr is often inside them); use the phone's silent mode, or untick a prayer,
to keep it quiet. If the phone was off at the prayer time, it doesn't play late.

> The built-in recording is [“Beautiful adhan”](https://commons.wikimedia.org/wiki/File:Beautiful_adhan.ogg)
> by Adam-synagda on Wikimedia Commons, dedicated to the public domain (CC0 1.0).

### Qibla

The **Кибла** row under the prayer times shows the direction from your location ("152° from north") and the
distance to Makkah. Tap it for a compass: the dial turns with the phone and the Kaaba sits on its rim. Turn
until the Kaaba reaches the mark at the top; it glows and the phone gives a short tap. Lying flat, the top of
the phone points the way; held upright, its back.

- The direction is calculated on the phone along the great circle (the shortest way over the Earth), and the
  compass is corrected from magnetic to true north for your location.
- Keep the phone away from metal, magnets and magnetic cases. If it asks for calibration, move it in a figure of
  eight.
- A phone without a compass shows the dial with north at the top and the Qibla's angle from north.

---

## Widgets, shortcuts and the Pause button

<p align="center">
  <img src="images/widgets.png" width="300" alt="Tasbih, Готово, Today, Reminders, Next prayer and Adhkar widgets">
  &nbsp;&nbsp;
  <img src="images/widget.png" width="300" alt="The Current zikr widget">
</p>
<p align="center">
  <img src="images/widget-times.png" width="300" alt="The Prayer times widget">
  &nbsp;&nbsp;
  <img src="images/widget-week.png" width="300" alt="The Last 7 days widget">
</p>

### Adding a widget

The easy way: **⚙ Settings → Widgets and shortcuts**, tap a widget, then **Add** (Samsung asks
*Add to Home screen?*). Or the usual way: touch and hold an empty spot on the home screen → **Widgets** →
**Zikr Reminder**. Touch and hold a widget to move or resize it.

### The widgets

| Widget | Size | What it shows | Tap |
|---|---|---|---|
| **Current zikr** | 4×2 | The current zikr, today's count / goal and a big **Готово** button | Готово counts one zikr (or answers a waiting reminder) |
| **Tasbih** | 2×2 | A ring counting 33 · 33 · 34 (SubhanAllah, Alhamdulillah, Allahu Akbar) | Anywhere: count one. **↺**: start again |
| **Next prayer** | 4×1 | The next prayer, its time and a live countdown. Make it **taller** to see all of the day's times | Opens the app |
| **Prayer times** | 4×1 | All six times in a row with icons; the next prayer is a solid green pill | Opens the app |
| **Готово button** | 1×1 | A round button with today's count | Counts one zikr (or answers a waiting reminder) |
| **Adhkar** | 4×1 | Morning adhkar in the morning, evening adhkar in the evening, and how many you've read | Opens that list |
| **Today** | 2×2 | A ring towards your daily goal (gold when reached), and days this month | Opens the app |
| **Last 7 days** | 4×2 | A bar for each day; today is on the right | Opens the app |
| **Reminders** | 2×1 | When the next reminder comes (or *Paused until* / *Quiet until*) | **⏸** pause (30 min / 1 hour / until you resume), **▶** resume |

- A **dot** after *Готово* means a reminder is waiting.
- **Tasbih widget**: every tap also counts towards today, with a short buzz, and a longer buzz at the end of
  each 33. If you leave it for 30 minutes, it starts again from the beginning. The order (SubhanAllah first or
  Allahu Akbar first) is the same as in the tasbih counter.
- **Adhkar widget**: it shows the morning adhkar from 2 hours before the morning reminder until halfway to the
  evening reminder, and the evening adhkar the rest of the day.
- Widgets update by themselves: when you count, at each prayer time, at midnight, and when a pause or quiet
  hours end.
- If you make the Tasbih, Today or Next prayer widget smaller, it switches to a compact version.
- The widgets follow your phone's light or dark mode.

### Shortcuts on the app icon

Touch and hold the **Zikr Reminder** icon for **Тасбих**, **Утренние азкары**, **Вечерние азкары** and
**Напомнить сейчас** (shows a reminder card right away). Drag one onto the home screen to make it its own icon.

<p align="center">
  <img src="images/shortcuts.png" width="300" alt="Shortcuts on the app icon">
</p>

### Pause button in the quick panel

**⚙ Settings → Widgets and shortcuts → Pause button in the quick panel → Add tile**. It appears in the panel
you get by swiping down from the top of the screen (or add it yourself: open the panel, tap **✎** and drag
**Зикр** in).

- **On** (coloured) while reminders run, with the next reminder time underneath.
- Tap it to **pause** (30 minutes / 1 hour / until you resume). It turns **off** and shows *Пауза*.
- Tap it again to **resume**.

<p align="center">
  <img src="images/quick-panel.png" width="300" alt="The Зикр button in the quick panel">
</p>

---

## Daily goal, days this month and history

- **Daily goal** (default 100) in **⚙ Settings → Daily goal**. The ring on the main screen, the reminder
  and the widgets all show your progress. When you reach it, the ring turns gold: *Goal reached — MashaAllah!*
- **Days this month**: on how many days this month you did at least one zikr, e.g. *17 of 20 days*. It
  replaces the old "streak": missing a day costs one day, not everything, and every month starts fresh.
  *The most beloved deeds to Allah are the most consistent, even if small* (Bukhari, Muslim).
- **The month garden**: this month as a calendar where a leaf grows for each day with zikr, gold when you
  reached the goal ([more](#calm-animations)).
- **History**: a bar chart of the last **7** or **30** days, with your goal as a dashed line and your
  daily average. Today is the darker bar.

Everything counts: reminders, the Готово and Tasbih widgets, the tasbih counter and the adhkar.

---

## Calm colours and themes

**⚙ Settings → Appearance** has eight themes in two rows. Tap a circle to switch; the app, the widgets and the
reminder change at once.

| Theme | Colours | Feels |
|---|---|---|
| **Шалфей / Sage** | Muted green, warm white | Calm and natural |
| **Море / Sea** | Teal (blue-green), cool white | The most calming hues in studies |
| **Песок / Sand** | Olive on warm sand | Soft and cosy |
| **Небо / Sky** | Dusty blue, pearl white | Light and airy |
| **Ночь / Night** (default) | Navy with gold, **always dark** | Gentle on the eyes in the evening |
| **Изумруд / Emerald** | Deep green with gold, **always dark** | Like the green and gold of old Qur'an bindings |
| **Сумерки / Dusk** | Violet with lavender, **always dark** | Twilight, soft |
| **Луна / Moon** | Blue-black with silver, **always dark** | Cool and quiet |

The first row follows your phone's light/dark mode; the second is always dark (the whole app, including
dialogs, on Android 12+).

Cards and the tab bar are **frosted glass** over a night sky: on Android 12+ they show a soft, blurred copy of
what's behind them (the sky's colours, and the page scrolling under the tab bar), and the reminder card blurs
the app behind it. In the dark, faint stars cover the sky. Older phones get the same look on a solid fill.

All themes use colours chosen to calm rather than excite:

- **Muted sage green** instead of a bright green. Green and blue-green are the hues people most often find
  restful, and how *saturated* a colour is affects arousal more than which colour it is. Green is also the
  colour of Paradise in the Qur'an (Al-Kahf 18:31, Al-Insan 76:21).
- **Warm off-white** pages and cards instead of pure white, which glares on a bright screen.
- **Dark mode** in a soft green-tinted dark grey instead of pure black. White text on pure black can blur
  ("halation"), especially for people with astigmatism.
- **Gold**, used only for things completed (the daily goal, a finished tasbih or adhkar), as a quiet reward.
  (In Night and Emerald, gold is also the main accent.)
- **No red or orange.** They signal urgency and alarm, the opposite of what zikr is for.
- Every text colour in every theme meets the WCAG AA contrast guideline (4.5:1 or more; body text 7:1 or more).
  White on the Sage green is 5.5:1; the old green was 4.2:1, slightly too low.

---

## Calm animations

Small, slow movements that make the app feel alive without hurrying you. Only geometric and plant shapes are
used.

- **The reminder card** comes down softly; the Arabic fades in over a faint **eight-pointed star** that turns
  very slowly. On **Готово** a **checkmark draws itself** and the card floats away. When that Готово reaches
  your daily goal, the check is gold with a few **gold sparkles** (once a day).
- **The main screen**: cards rise into place, the **ring fills and the number counts up**, and when you've
  reached the goal, gold sparkles (once a day).
- **The month garden**: a calendar of this month where a **leaf grows for each day with zikr** (bigger the
  closer to your goal, **gold** when you reached it). Missed days stay empty; nothing wilts or is lost, and
  every month is a new garden.
- **Tasbih and adhkar**: the ring swells a little with each count; finishing a step sends up a few sparkles
  (gold when everything is done); the next dhikr slides in.
- **The moon** next to the Hijri date shows the moon as it is tonight.
- **Screens** rise and fade in; closing them sinks and fades.

If **Remove animations** is on in Android's accessibility settings, everything stays still.

---

## Your own zikr, export and import

**⚙ Settings → Zikr list**, the first card in Settings. It shows the ticked zikr by name and has an
**+ Add zikr** button that opens the list with the form already open.

- **Tick or untick** zikr to choose which ones appear (at least one must stay ticked).
- **Add zikr** (the button stays at the bottom of the list while you scroll): Arabic and/or transliteration,
  plus English and/or Russian meanings.
  To enter Arabic without an Arabic keyboard, copy it from a Quran app, then long-press the field → **Paste**.
- Tap your own zikr to **edit** or **delete** it.
- **Export** saves your own zikr to a file (`zikr-list.json`). **Import** adds zikr from such a file and
  skips ones you already have. The file format is the same as the Mac app's, so you can move your list
  between the phone and the Mac (e.g. send the file to yourself in Telegram).

---

## All settings

| Section | Setting | What it does |
|---|---|---|
| Zikr list | **Zikr list**, **+ Add zikr** | Choose, add, export and import zikr ([details](#your-own-zikr-export-and-import)) |
| Reminders | **How often** | Every 1, 2, 5, 10, 15, 30 or 60 minutes, or **random every 5–15 minutes** |
| | **When the phone is locked** | Every 15, 20, 30, 45, 60, 90 or 120 minutes, or **same as usual**; longer or shorter than **How often**. Until you choose: 30 minutes if **How often** is shorter, otherwise same as usual |
| | **Alert** | Sound and vibration / vibration only / silent |
| | **Stay on screen until answered** | The reminder waits at the top while you use the phone |
| | **Mindful Готово** | Tapping the reminder opens a card; Готово works after 2 seconds ([details](#the-reminder)) |
| | **More salawat on Fridays** | On Jumu'ah, salawat in about half of the reminders |
| | **Show virtues** | A hadith or verse about the zikr under each reminder |
| | **Remind less when I'm busy** | After 3 unanswered reminders in a row, ×2 then ×3 the gap for the day |
| Quiet hours | **Work**, **Sleep** | No reminders during these hours ([details](#quiet-hours-work-and-sleep)) |
| Daily goal | **Daily goal** | 33 to 1000 a day |
| Prayer times | **Location, method, Asr** | For calculating prayer times |
| | **Pause reminders during namaz** | Off, 10, 15, 20, 30 or 45 minutes |
| | **Tasbih reminder after namaz** | On / off |
| | **Azan**, **Azan sound**, **Fajr sound**, **Even on silent** | [Details](#azan) |
| Adhkar | **Morning and evening reminders** | On / off; **after Fajr and Asr** (0–90 min) or **at set times** |
| | **“100 a day” reminder** | At 21:00 (or your time) if 100 a day isn't finished |
| Sunnah moments | **Leaving and coming home**, **Getting into the car**, **Before sleep** | [Details](#sunnah-moments-home-car-bedtime) |
| Islamic calendar | **Hijri date** | Adjust by −2…+2 days for local moon sighting |
| | **Fasting reminders**, **Mondays and Thursdays**, time | [Details](#islamic-calendar) |
| | **Special zikr on special days** | Takbir, the dua of Arafah, the dua for Laylat al-Qadr |
| Pause before apps | **On / off**, **Apps** | [Details](#pause-before-distracting-apps) |
| Widgets and shortcuts | **Widget list** | Tap one to add it to the home screen ([details](#widgets-shortcuts-and-the-pause-button)) |
| | **Pause button in the quick panel** | Adds the **Зикр** button to the quick panel (Android 13+) |
| Appearance | **Theme** | Шалфей, Море, Песок, Небо, Ночь, Изумруд, Сумерки or Луна ([details](#calm-colours-and-themes)) |
| Language | **Language** | English or Русский, for the whole app |
| Features | **Feature tour** | The welcome tour and all six tips again, each with **Try it** |

---

## How it differs from the Mac app

| | Mac | Phone |
|---|---|---|
| Reminder | Card in the top-right corner | Pop-up at the top that stays until answered |
| Done | Button or keyboard shortcut | Tap the reminder, its Готово button, or a widget |
| When it reminds | Mon–Fri 08:00–17:00 (*active hours*) | Outside quiet hours |
| Extras | Settings window, history, Hijri date, pause before apps, waits until you stop typing | Tasbih counter, adhkar, 100 a day, before sleep, sunnah moments, fasting reminders, prayer times, 9 widgets, icon shortcuts, quick panel button, month garden, history, pause before apps |
| Counts and zikr list | Saved on the Mac | Saved on the phone. Lists can be moved with export/import. |

---

## Troubleshooting

**No reminders appear.**
Check the status line on the main screen: it may say *Paused* or *Quiet hours until …*. Tap
**Remind me now** to test. Then check the [Samsung settings](#samsung-settings-for-reliable-reminders).

**Prayer times look wrong.**
Check the **location**, **calculation method** and **Asr** setting. If your phone's time zone is wrong,
the times will be shifted too.

**"Couldn't get your location".**
Turn on Location in the quick settings, or use **Enter coordinates** (e.g. from Google Maps:
long-press a place to see its coordinates).

**The reminder is in my way.**
Swipe it **up**, **Pause**, or turn off **Stay on screen until answered**.

**A widget is grey or doesn't react to taps.**
Open the app once. Android greys out and freezes an app's widgets after **Force stop** (or if Samsung put the
app to sleep). Opening the app brings them back. To prevent it, see the
[Samsung settings](#samsung-settings-for-reliable-reminders).

**Leaving home isn't noticed.**
It needs mobile data on, location on, and location access **Allow all the time** (⚙ Settings → Sunnah moments
shows the switch off if the permission is missing). Coming home only needs the Wi-Fi to connect.

**Pause before apps doesn't appear.**
Open **⚙ Settings → Pause before apps**: if it says *Two permissions needed*, tap it. Also check the apps are
chosen and that Samsung isn't putting Zikr Reminder to sleep ([Samsung settings](#samsung-settings-for-reliable-reminders)).

**"App blocked to protect your device" (Google Play Protect) when installing.**
Versions before the final 2.3 used Accessibility for *Pause before apps*, which Play Protect blocks for apps
installed from a file. The current version doesn't; install it again from the new file.

**The Hijri date is a day off.**
Adjust it in **⚙ Settings → Islamic calendar → Hijri date**.

**"Add" doesn't appear when I tap a widget in Settings.**
Some home screens don't support adding widgets from apps. Touch and hold an empty spot on the home screen →
**Widgets** → **Zikr Reminder** instead.

---

## Updating and uninstalling

**Updating:** install the new `ZikrReminder.apk` the same way as before. It installs over the old
version and keeps your counts, history, settings and zikr list.

> Updates must be built on **the same Mac**, because the app is signed with a key stored there
> (`~/.android/debug.keystore`). Otherwise Android refuses the update and you'd have to uninstall first,
> which deletes your data. **Export** your zikr list first to be safe.

**Uninstalling:** long-press the app icon → **Uninstall**. This deletes all its data.

---

## For developers

### Build

Requires Java 21, the Android SDK and Gradle (installed with Homebrew on this Mac):

```bash
brew install openjdk@21 gradle
brew install --cask android-commandlinetools
sdkmanager "platform-tools" "platforms;android-36" "build-tools;36.1.0"
```

```bash
./build-apk.sh            # builds android/ZikrReminder.apk
./build-apk.sh --install  # also installs it on a phone connected by USB
./try-on-mac.sh           # opens the emulator (AVD zikr_test, Pixel 7, Android 16) with the APK installed
```

### Project structure

```
android/app/src/main/
├── AndroidManifest.xml        Permissions, screens, receivers, widget
├── java/app/zikrreminder/
│   ├── Strings.kt             Every UI string in English and Russian (abstract class → missing = compile error)
│   ├── Zikr.kt                Zikr model, built-in zikr, language enum, Friday salawat pick
│   ├── Store.kt               SharedPreferences: settings, quiet periods, counts, history, prayer/adhkar/azan settings
│   ├── Scheduler.kt           Reminder alarm (quiet hours, random interval, pauses) + Events (prayer/adhkar alarm)
│   ├── Notifier.kt            Notification channels; reminder, ✓, tasbih and adhkar notifications
│   ├── Receivers.kt           Alarm / Done / Skip / widget handling; restart after reboot
│   ├── PrayerTimes.kt         Prayer time calculation and methods
│   ├── Adhkar.kt              Morning/evening adhkar texts; AdhkarSet (morning, evening, wird, sleep, moment)
│   ├── Sunnah.kt              Virtues, wird, sunnah moments, sleep adhkar, Hijri date, special days (see docs/SOURCES.md)
│   ├── MomentWatch.kt         Home Wi-Fi, car Bluetooth and bedtime detection (jobs + receivers)
│   ├── AppPause.kt            Pause before apps: usage-access watcher service and the pause overlay
│   ├── Motion.kt              Animations: sparkles, star, breathing circle, moon, month garden, checkmark
│   ├── MainActivity.kt        Main screen
│   ├── SettingsActivity.kt    Settings
│   ├── ZikrListActivity.kt    Zikr list, add/edit form, export/import
│   ├── Tour.kt                Welcome tour (TourActivity), daily tips (Tips), the cards (Features)
│   ├── TasbihActivity.kt      Tasbih counter
│   ├── AdhkarActivity.kt      One-by-one counter for adhkar, wird, before sleep and moments
│   ├── ReminderActivity.kt    Reminder card (full-screen intent, and the "Remind me now" shortcut)
│   ├── Widgets.kt             Widget coordinator (redraw all, refresh alarm) + Готово, Reminders, Adhkar, Today, 7-day widgets
│   ├── ZikrWidget.kt          Current zikr widget
│   ├── TasbihWidget.kt        Tasbih widget and the 33·33·34 steps shared with the counter
│   ├── PrayerWidget.kt        Next prayer widget (countdown) and Prayer times widget (row with icons)
│   ├── Shortcuts.kt           Icon shortcuts, ActionActivity (pause dialog / remind now), PauseTile (quick panel)
│   ├── Ui.kt, Views.kt        Calm palette (Palette), view helpers, progress ring, bar chart
└── res/                       Theme, icons, widget layouts (layout/widget_*.xml) and info (xml/widget_*_info.xml)
```

### How it works

- **No extra libraries.** Only Android's built-in components (no AndroidX, no Compose), so it inherits
  the phone's look (One UI on Samsung) and builds from the command line. Screens are built in code.
- **Reminder alarm.** One exact alarm (`setExactAndAllowWhileIdle`, `USE_EXACT_ALARM`). `Scheduler.reschedule`
  sets it to *now (or pause end) + interval*; if that lands in quiet hours it moves to *quiet end + interval*.
  When it fires, `ReminderReceiver` skips if paused or quiet, and otherwise posts the reminder and sets the
  next alarm.
- **Locked interval.** With one set, each alarm decides by the phone's state (`Notifier.isPhoneInUse`: screen on
  and unlocked): in use, a reminder is due at `nextDue`; locked, at `Store.lockedDue` (last reminder + locked
  interval). Not due: nothing is posted, it doesn't count as unanswered, and `Scheduler.recheck` sets the alarm by
  `nextCheck`: the sooner due time, or the shorter of the two intervals from now, never inside a pause or quiet
  hours. Checking instead of catching the lock and unlock means no service and no permanent notification.
- **Quiet periods** are stored as `enabled,daysMask,startMinute,endMinute` (Monday = bit 0). If end < start,
  the period runs overnight and belongs to the day it starts.
- **Staying on screen.** While the phone is unlocked and interactive, the reminder gets a full-screen intent,
  so Android shows a heads-up that stays until answered. Locked or screen off: no full-screen intent.
- **Tap = Done.** The content intent is the Done broadcast; `Store.reminderPending` prevents double counting.
- **Events.** A second alarm handles prayer starts (sets `pausedUntil`), the tasbih reminder (prayer start +
  pause length, or +15 min), and the morning/evening adhkar. `Events.handleDue` handles every event due
  since `lastEventAt` (skipping ones more than 30 minutes old) and schedules the next one.
- **Prayer times** use the PrayTimes.org formulas (sun declination, equation of time), with the angle-based
  rule for high latitudes. Verified against AlAdhan for Moscow (MWL and Russia methods) and Istanbul (Hanafi).
- **History** is a JSON map `dayKey → count` (last 400 days) in `history`; day keys use the Mac app's format
  (`2026-11-20`, not zero-padded).
- **Widgets.** Every provider extends `BaseWidget`; any update redraws all of them (`Widgets.updateAll`), which
  is called whenever counts, the schedule or settings change. A non-waking `RTC` alarm (`ACTION_WIDGET_REFRESH`)
  redraws them at the next moment something changes on its own: a prayer time, midnight, the morning/evening
  adhkar switch, or the end of quiet hours or a pause. Rings and bars are `ProgressBar`s with ring/clip
  drawables; the countdown is a `Chronometer` counting down. On Android 12+ the Tasbih, Today and Next prayer
  widgets pass a size → layout map so the launcher picks the compact or full layout.
- **Quick panel button** (`PauseTile`, a `TileService`) and the Reminders widget share
  `ReminderActions.pauseDialog`. **Shortcuts** are dynamic (`ShortcutManager`) so their labels follow the in-app
  language; they're refreshed at start, after an update and on a language change.
- **Colours and themes.** `Themes.kt` defines each theme's colours (light and dark); `Palette` in Ui.kt returns
  the current theme's: `green(c)` for fills with white text, `accent(c)` for text/icons/rings, `gold(c)` for
  completed states. Night is always dark via `UiModeManager.setApplicationNightMode` (Android 12+).
  **Widgets** are drawn by the home screen, so they're recoloured when built: `scripts/widget_roles.py`
  (run by `build-apk.sh`) reads the widget layouts and generates `WidgetRoles.kt` (which view is text, accent,
  ring, card, fill…), and `Widgets.inflate` sends (light, dark) colour pairs with `RemoteViews.setColorInt` /
  `setColorStateList`, so the home screen picks by its own dark mode. Before Android 12 widgets keep the
  layouts' default Sage colours.
- **Religious texts** live in `Sunnah.kt` (the Mac has the same virtues and calendar in `Sources/Sunnah.swift`).
  `scripts/sources_doc.py` regenerates `docs/SOURCES.md` from it; run it after any change to a text.
- **Fatigue guard.** `Store.noteUnanswered()` is called when Skip/swipe arrives or when an alarm finds the last
  reminder still pending; every 3 in a row raise `fatigueLevel` (max 2), and `nextIntervalMillis()` multiplies
  by `1 + level`. Готово resets it; it's stored per day.
- **Adhkar times** come from `Events.adhkarTimes` (Fajr/Asr + offset, or the set times). A time inside quiet
  hours moves to their end if that's still before Dhuhr/Isha. The same event alarm also fires the evening
  fasting reminder (`IslamicCalendarDays.fastTomorrow`) and the wird reminder.
- **Hijri dates** use `android.icu.util.IslamicCalendar` with `ISLAMIC_UMALQURA`, shifted by `hijriOffset` days.
- **Sunnah moments** (`MomentWatch`): coming home is a `registerNetworkCallback(…, PendingIntent)` for Wi-Fi,
  which wakes the app on connect; it then compares `WifiManager.connectionInfo.ssid` (needs fine + background
  location). Leaving is a `JobScheduler` job that needs a **cellular** network — not satisfied while Wi-Fi is
  the default network — followed by an exact alarm a minute later that confirms the home Wi-Fi is gone.
  Startup code only ever marks "home", never "away", because the clock sync (`TIME_SET`) when Wi-Fi drops
  re-runs it. The car is a manifest receiver for `BluetoothDevice.ACTION_ACL_CONNECTED` (exempt from the
  implicit-broadcast limits; needs `BLUETOOTH_CONNECT`). Bedtime is a job with `setRequiresCharging(true)` and
  a minimum latency until tonight's window.
- **Pause before apps** (`AppPause.kt`) must not use Accessibility, SMS or notification access: Google Play
  Protect's fraud protection blocks sideloaded apps that request them. Instead `AppWatchService`, a
  foreground service (`specialUse`), polls `UsageStatsManager.queryEvents` once a second while the screen is
  on (`ACTIVITY_RESUMED` = the app in front; needs Usage access) and draws `PauseScreen` as a
  `TYPE_APPLICATION_OVERLAY` window (needs Display over other apps; an overlay, not an activity, because
  Android 15 only lets overlay apps start activities from the background while an overlay is visible). The
  status bar, keyboard and this app don't count as switching; going elsewhere removes the overlay.
  `AppPause.update` starts/stops the service from app start, boot and Settings.
- **Animations** are plain `ValueAnimator`s and custom views in `Motion.kt`, all skipped when
  `ValueAnimator.areAnimatorsEnabled()` is false. Gold for shapes (`Palette.goldShape`) is brighter than gold for
  text in light mode, so a gold leaf doesn't look brown.
- **Storage**: SharedPreferences `zikr`. Adhkar progress is `{"day", "sets": {"m"|"e"|"w"|"s"|"x": {id: n}}}`
  (older single-list progress is still read). `customZikrs` uses the same JSON as the Mac app, which is also the
  export/import format.
