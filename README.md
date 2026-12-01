<p align="center">
  <img src="docs/images/icon.png" width="128" alt="Sakina icon">
</p>

<h1 align="center">Sakina</h1>

<p align="center"><b><i>Remember Allah, find stillness.</i></b></p>

<p align="center">A small Mac app that reminds you to remember Allah while you work.</p>

> أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ
>
> "Verily, in the remembrance of Allah do hearts find rest." (Ar-Ra'd 13:28)

When you're busy working, it's easy to go hours without remembering Allah. Sakina
(سكينة, the tranquillity that comes down on those who remember Allah) lives quietly in your menu bar. Every minute, or at whatever interval you choose, a card slides
into the top-right corner of your screen with a zikr phrase and its meaning in **English or Russian**.
Say it, press **Done**, and get back to work. The app counts how many you've done today, keeps
your daily history, shows on how many days this month you remembered, and only reminds you during the hours you choose.
It waits until you stop typing, steps back when you're busy, shows a short virtue of each zikr with its source,
knows the Hijri calendar, and can ask you to pause for a breath before you open a distracting app.

<p align="center">
  <img src="docs/images/reminder-card.png" width="400" alt="The reminder card in English">
  <img src="docs/images/reminder-card-ru.png" width="400" alt="The reminder card in Russian">
</p>

> 📱 **Sakina is also on Android phones** (made for Samsung Galaxy): see the **[Android guide](android/README.md)**.

---

## Contents

- [Install](#install)
- [How to use](#how-to-use)
  - [The reminder card](#the-reminder-card)
  - [Pressing Done with the keyboard](#pressing-done-with-the-keyboard)
  - [Mindful Done](#mindful-done)
  - [Virtues](#virtues)
  - [The menu bar menu](#the-menu-bar-menu)
  - [Choosing how often](#choosing-how-often)
  - [Choosing the language](#choosing-the-language)
  - [The Settings window](#the-settings-window)
  - [Active hours](#active-hours)
  - [Daily goal](#daily-goal)
  - [History and this month](#history-and-this-month)
  - [Friday salawat](#friday-salawat)
  - [Waiting until you stop typing](#waiting-until-you-stop-typing)
  - [Reminding less when you're busy](#reminding-less-when-youre-busy)
  - [Islamic calendar](#islamic-calendar)
  - [Pause before distracting apps](#pause-before-distracting-apps)
  - [Themes](#themes)
  - [Calm motion](#calm-motion)
  - [Adding your own zikr](#adding-your-own-zikr)
  - [Choosing which zikr appear](#choosing-which-zikr-appear)
  - [Exporting and importing your zikr list](#exporting-and-importing-your-zikr-list)
  - [Pausing for meetings and calls](#pausing-for-meetings-and-calls)
  - [Starting automatically when you log in](#starting-automatically-when-you-log-in)
  - [Your counts](#your-counts)
- [The phrases](#the-phrases)
- [Good to know](#good-to-know)
- [Troubleshooting](#troubleshooting)
- [Uninstall](#uninstall)
- [For developers](#for-developers)
- [License](#license)

---

## Install

### Requirements

- macOS 13 Ventura or newer
- Xcode Command Line Tools, to build the app. If you don't have them, run:

  ```bash
  xcode-select --install
  ```

### Build and install

```bash
cd ~/Desktop/Personal_projects/zikr-reminder
./build.sh --install
```

This builds the app, copies it to `/Applications/Sakina.app` and starts it.
The Sakina mark, a crescent over still water, appears in your menu bar.

**Coming from Zikr Reminder?** That was this app's old name. `./build.sh --install` removes the old
`Zikr Reminder.app` and keeps your counts, history, settings and own zikr. If it started at login, turn on
**Launch at Login** in the menu again.

The app has no Dock icon and no window. It runs entirely from the menu bar.
After it's installed, you can also open it from **Launchpad**, or with **Spotlight**
(press <kbd>⌘</kbd> <kbd>Space</kbd> and type "Sakina").

---

## How to use

### The reminder card

When it's time, a card slides in at the top right of your screen and a soft chime plays:

| Part of the card | What it does |
|---|---|
| **Arabic text** | The zikr to say |
| **Transliteration** | How to pronounce it, e.g. *SubhanAllah* |
| **Meaning** | What it means, in English or Russian ([see below](#choosing-the-language)) |
| **Virtue** (small text) | A short virtue of this zikr from the Qur'an or an authentic hadith, with its source, e.g. *«Тому, кто уповает на Аллаха, достаточно Его». — Ат-Таляк 65:3* ([see below](#virtues)) |
| **"12 / 100 today"** | How many zikr you've completed today, out of your [daily goal](#daily-goal). The ✨ turns gold when you reach the goal. |
| **Done** | Click it, or press <kbd>⌃</kbd> <kbd>⌥</kbd> <kbd>D</kbd>, after you've said the zikr. It adds one to your count, a ✓ draws itself, and the card fades away. The button shows the current shortcut. With [Mindful Done](#mindful-done) on, it fills up for 2 seconds first. |
| **×** (top right) | Skips this reminder without counting it |

Behind the Arabic there's a faint eight-pointed star that turns very slowly. The card's colours follow the
[theme](#themes) you choose.

The card **waits for you**. It doesn't disappear on its own, so you can finish your sentence first.
It also doesn't arrive in the middle of a sentence: if you're typing when it's due, it waits until you stop
([see below](#waiting-until-you-stop-typing)).

The **next reminder is timed from when you close the card**, not from when it appeared.
If you're set to 1 minute and you press Done at 10:00:30, the next card comes at about 10:01:30.
Reminders never pile up on top of each other.

### Pressing Done with the keyboard

You don't have to reach for the mouse. While the card is on screen, press
**<kbd>⌃</kbd> <kbd>⌥</kbd> <kbd>D</kbd>** (Control + Option + D) to press Done, whatever app you're typing in.
It works exactly like clicking: the count goes up, the ✓ shows, and the card slides away.

- The shortcut is shown on the Done button, e.g. **Готово ⌃⌥D**.
- It works with **any keyboard layout**. On a Russian layout, press the same physical key
  (the one labelled **В**).
- It's only active **while the card is on screen**. The rest of the time, <kbd>⌃</kbd><kbd>⌥</kbd><kbd>D</kbd>
  does whatever it normally does in your other apps.
- No special permissions are needed.

**To choose a different shortcut:** open the menu → **Done Shortcut** → pick one:

| Shortcut | Keys |
|---|---|
| **⌃⌥D** (default) | Control + Option + D |
| **⌥Space** | Option + Space |
| **⌃⌥↩** | Control + Option + Return |
| **⇧⌘D** | Shift + Command + D |
| **Off** | No shortcut; click Done with the mouse |

If another app already uses the shortcut you pick, the app tells you so. Choose a different one.

### Mindful Done

It's easy to press Done out of habit without really saying the zikr. **Mindful Done** slows that down a little.
It's off by default. To turn it on, open **Settings…** → **Reminder card** → **Mindful Done**.

- Each time a card appears, the Done button starts pale and fills with green from left to right over **2 seconds**.
  Only then does it work. The text stays readable the whole time.
- The keyboard shortcut is **ignored** during those 2 seconds. An early press does nothing and isn't saved for later,
  so press it again once the button is full. It still doesn't type anything into the app you're working in.
- **×** (skip) always works straight away.
- Cards from **Remind Me Now** behave the same way.

### Virtues

Under the meaning, the card shows a short **virtue** of the zikr in small grey text, with where it comes from:

> “The most beloved words to Allah: SubhanAllahi wa bihamdihi.” — Muslim 2731
>
> «Тому, кто уповает на Аллаха, достаточно Его». — Ат-Таляк 65:3

- They come only from the Qur'an, Sahih al-Bukhari and Sahih Muslim, or hadith graded *sahih* or *hasan* by
  al-Albani. They're the same texts as in the Android app, in English and Russian. Every text and its source
  is listed in [docs/SOURCES.md](docs/SOURCES.md), so someone you trust can check them.
- About two cards in three show a virtue of that zikr itself; the others show a general virtue of remembering Allah.
  The same one never comes twice in a row.
- Zikr you added yourself get the general ones.
- Long virtues make the card a little taller; that's normal.

It's on by default. To turn it off, open **Settings…** → **Reminder card** → **Show virtues**.

### The menu bar menu

Click the Sakina mark (the crescent over water) in the menu bar to open the menu:

| Menu item | What it does |
|---|---|
| **Today: 12 / 100  All time: 340** | Your count for today out of your [daily goal](#daily-goal), and your all-time total (information only) |
| **This month: 18 of 20 days** | On how many days this month you've done at least one zikr, out of the days so far, today included ([see below](#history-and-this-month)) |
| **10 Jumada al-Akhirah 1448 AH** | Today's [Hijri date](#islamic-calendar). On a special day its name follows, e.g. *1 Dhul Hijjah 1448 AH · The ten days of Dhul Hijjah*. |
| **Tomorrow: Ashura (10 Muharram) — a recommended fast** | Only the day before a recommended fast, e.g. *Tomorrow is Monday — a recommended fast* (information only) |
| **Next reminder at 10:05** | When the next card will appear. It can also say *Paused*, *Reminder is on screen*, *Waiting for a pause in your typing*, *Outside active hours — back Mon 08:00*, or *No more reminders until Mon 08:00*. |
| **Reminding less often — you seem busy** | Only after you've closed several cards in a row without Done ([see below](#reminding-less-when-youre-busy)) |
| **Remind as Usual** | Appears with the line above. Goes back to your normal interval straight away. |
| **Remind Me Now** | Shows a card right away, even outside active hours. This also ends a pause. |
| **Remind Every ▸** | How often to remind you: 1, 2, 5, 10, 15, 30 or 60 minutes, or **Random (5–15 minutes)** |
| **Language ▸** | The language of the whole app (menu, windows, card and meanings): **English** or **Русский** |
| **Done Shortcut ▸** | The keyboard shortcut for Done: ⌃⌥D, ⌥Space, ⌃⌥↩, ⇧⌘D or Off ([see above](#pressing-done-with-the-keyboard)) |
| **Manage Zikr List…** | Opens a window where you add your own zikr, choose which ones appear, and export or import your list |
| **Settings…** (<kbd>⌘</kbd> <kbd>,</kbd>) | Opens the [Settings window](#the-settings-window): active hours, the card, interruptions, daily goal, Friday salawat, Islamic calendar, pause before apps, appearance and your history |
| **Pause for 30 Minutes** | Stops reminders for 30 minutes, then they resume by themselves |
| **Pause for 1 Hour** | Stops reminders for 1 hour, then they resume by themselves |
| **Pause Until I Resume** | Stops reminders until you choose **Resume Reminders** |
| **Resume Reminders** | Appears only while paused. Turns reminders back on. |
| **Play Sound** | Turns the chime on or off (✓ = on) |
| **Launch at Login** | Starts the app automatically when you log in (✓ = on) |
| **Quit Sakina** | Closes the app (<kbd>⌘</kbd> <kbd>Q</kbd> while the menu is open) |

The number next to the mark is your count for today. It's hidden while the count is 0.
The mark becomes a sleeping moon with *zzz* (🌙💤) while reminders are paused or you're outside your [active hours](#active-hours).

### Choosing how often

Open the menu → **Remind Every** → pick an interval. The new interval applies straight away,
counting from the moment you choose it.

The default is **1 minute**. If that's too often while you're concentrating, try 5 or 10 minutes.
You can change it at any time.

**Random (5–15 minutes)** is at the bottom of the list. With it, each next card comes at a random
time between 5 and 15 minutes after you close the previous one, so reminders don't feel like a clock.

### Choosing the language

Open the menu → **Language** → pick **English** or **Русский** (Russian).

This changes the language of **the whole app**:
- the **menu** and its submenus, e.g. *Remind Me Now* → *Напомнить сейчас*
- the **Zikr List** and **Settings** windows, and any messages the app shows
- the **meaning** of each zikr, e.g. *Glory be to Allah* → *Пречист Аллах*
- the **words on the card**:

  | English | Русский |
  |---|---|
  | Time to remember Allah | Время поминать Аллаха |
  | 12 / 100 today | Сегодня: 12 / 100 |
  | Done | Готово |
  | Skip this one (hover over ×) | Пропустить |

The Arabic text and the Latin transliteration stay the same in both languages.

The menu and the windows change straight away. The card changes from the **next** card.
The default is English. Your choice is saved.

### The Settings window

Open the menu → **Settings…**, or press <kbd>⌘</kbd> <kbd>,</kbd> while the menu or one of the app's windows is open.

<p align="center">
  <img src="docs/images/settings.png" width="460" alt="The Settings window">
</p>

It has these sections, explained below:

| Section | What's in it |
|---|---|
| **Active hours** | [When reminders may come](#active-hours) |
| **Reminder card** | [Mindful Done](#mindful-done) and [Show virtues](#virtues) |
| **Interruptions** | [Wait until I stop typing](#waiting-until-you-stop-typing) and [Remind less when I'm busy](#reminding-less-when-youre-busy) |
| **Daily goal** | [Zikr per day](#daily-goal) |
| **Friday salawat** | [More salawat on Fridays](#friday-salawat) |
| **Islamic calendar** | [The Hijri date, its adjustment, special zikr and what's coming up](#islamic-calendar) |
| **Pause before distracting apps** | [The apps to pause before](#pause-before-distracting-apps) |
| **Appearance** | [The colour theme](#themes) |
| **History** | [The last 7 days and this month](#history-and-this-month) |
| *(at the bottom)* | The app's icon, its name, its motto *Remember Allah, find stillness* and its version |

(The picture above is from version 1.2, before the new sections.)
Every change is saved straight away. There's no Save button.

### Active hours

Reminders only come during your active hours. By default that's **Monday to Friday, 08:00–17:00**.

To change them, open **Settings…** → **Active hours**:

| Setting | What it does |
|---|---|
| **Only remind me during active hours** | On (default): reminders follow the days and times below. Off: reminders come at any time. |
| **Days** | Click a day to turn it on (green) or off. At least one day stays on. |
| **From** / **To** | When reminders start and stop on those days |

Good to know:
- **Outside active hours, no new cards appear.** A card that's already on screen stays until you close it.
- **When active hours begin, the first card comes one interval later.** With 5 minutes, that's about 08:05.
  If your Mac was asleep at 08:00, it's one interval after you wake it.
- The menu shows when reminders come back, e.g. *Outside active hours — back Mon 08:00*, and the menu bar shows a moon with *zzz*.
- **Evening or night hours work too.** If **To** is earlier than **From** (e.g. 22:00 to 02:00), the hours run
  past midnight and belong to the day they start on.
- **Remind Me Now** still works outside active hours.
- Active hours and **Pause** are separate. A pause doesn't change your active hours, and active hours don't end a pause.

### Daily goal

Your daily goal is how many zikr you'd like to do each day. The default is **100**.

You see your progress in the menu (*Today: 12 / 100*) and on the card (*12 / 100 today*).
To change it, open **Settings…** → **Daily goal**, then type a number or use the arrows.

The goal is just for you. When you reach it, the ✨ on the card turns gold. Nothing else happens, and you can keep going.

### History and this month

The app remembers how many zikr you did on each day, for the last 400 days.

- **Settings…** → **History** shows the last 7 days as bars, with today on the right.
  Days where you reached your goal are solid green; other days are lighter.
- Under the bars, and in the menu, you see **this month** so far, e.g. *This month: 18 of 20 days*
  (*В этом месяце: 18 из 20 дней*): the days this calendar month with at least one zikr, out of the
  days that have passed, today included.
- It's forgiving on purpose. A streak drops to 0 after one missed day; here a missed day simply isn't
  counted, and nothing resets. Each month starts fresh on the 1st.
- Today counts as soon as you do your first zikr.

If you used the app before history was added, today's count so far is kept as today's history.

### Friday salawat

On Fridays, the app shows **Allahumma salli 'ala Muhammad** (salawat) for about half of your reminders.
The rest are your other ticked zikr, as usual.

This is on by default. To turn it off, open **Settings…** → **Friday salawat**.
It only works while salawat is ticked in your [Zikr List](#choosing-which-zikr-appear).
"Friday" follows your Mac's date and time zone.

### Waiting until you stop typing

A card that pops up while you're typing breaks your train of thought, and an Enter you meant for your editor
might land in the wrong place. So when a reminder is due while you're typing, the card **waits until you stop**:

- It appears once you haven't pressed a key for **4 seconds**. The app checks twice a second.
- It never waits longer than **3 minutes**. After that it appears anyway, so a long typing session can't
  swallow your reminders.
- Only the keyboard counts. Moving the mouse or scrolling while you read is a fine moment for a card.
- While it waits, the menu says *Waiting for a pause in your typing*.
- **Remind Me Now** never waits.
- No permission is needed: macOS only tells the app *when* a key was last pressed, never *which* key.

It's on by default. To turn it off, open **Settings…** → **Interruptions** → **Wait until I stop typing**.

### Reminding less when you're busy

If you close cards with **×** one after another, you're probably in the middle of something. Instead of
keeping up the same pace, the app steps back for a while:

| What happened | Next reminders |
|---|---|
| 3 cards in a row closed with × | Half as often (your interval × 2) |
| 3 more in a row | A third as often (× 3). It goes no further. |
| You press **Done** once | Back to your normal interval |
| A new day starts | Back to normal |

For example, with 5 minutes you'd get a card every 10 minutes after three skips, and every 15 after six.

While it's stepping back, the menu says *Reminding less often — you seem busy*, with **Remind as Usual** under it
to go back to normal straight away (the same button is in **Settings…** → **Interruptions**).

Closing a card because you chose **Pause** doesn't count; only ×.
It's on by default. To turn it off, open **Settings…** → **Interruptions** → **Remind less when I'm busy**.

### Islamic calendar

The app knows the **Hijri date** (the Umm al-Qura calendar, the same one the Android app uses):

- The menu shows today's date, e.g. *10 Jumada al-Akhirah 1448 AH* (*10 Джумада аль-ахира 1448 г. х.*),
  followed by the day's name on special days, e.g. *· The ten days of Dhul Hijjah*.
- The evening before a recommended fast, the menu also says so, e.g. *Tomorrow: Ashura (10 Muharram) — a recommended fast*
  or *Tomorrow is Monday — a recommended fast*. This is information only: your phone sends the fasting reminders,
  so the Mac never notifies you about them.

**Special zikr on special days.** On these days, about half of your reminders show that day's zikr, with its virtue:

| When | Zikr |
|---|---|
| 1–13 Dhul Hijjah, and Eid al-Fitr | Takbir: *Allahu akbar, Allahu akbar, la ilaha illallah…* |
| The day of Arafah (9 Dhul Hijjah) | The dua of Arafah, or takbir |
| The last ten nights of Ramadan | *Allahumma innaka 'afuwwun tuhibbul-'afwa fa'fu 'anni* |

The rest of the reminders are your usual zikr. This is on by default; turn it off with
**Settings…** → **Islamic calendar** → **Special zikr on special days**.

**If your local moon sighting differs.** The calculated calendar can be a day off from the moon sighting where you
live. In **Settings…** → **Islamic calendar**, use **Date adjustment** to move the date by up to 2 days either way.
The new date shows right above it. Use the same adjustment in the Android app so they agree.

The same section lists what's **coming up**, e.g. *Ramadan — in 80 days*. Hover over a day to see its sunnah and source.

### Pause before distracting apps

Sometimes you open an app out of habit, not because you need it. You can ask Sakina for a short pause first.
It's off until you choose some apps.

**To set it up:** open **Settings…** → **Pause before distracting apps** → **Add App…**, and choose one or more apps
(for example a messenger, a video app or a browser you get lost in). Adding the first app turns the pause on.
To remove an app, click ⊖ next to it. **Pause before opening these apps** turns it off without losing your list.

**What happens:** when you switch to one of those apps, a calm card appears in the middle of the screen, with a
softly breathing circle (4 seconds in, 4 seconds out), a zikr and its meaning, and *Take a breath. Say it once.*
After **5 seconds** two buttons fade in:

| Button | What it does |
|---|---|
| **Not now** | Hides that app, so you're back where you were |
| **Continue to …** | Lets you use the app |

Once you continue, the app **doesn't ask again while you're using it**: switching away and back is fine.
It asks again only after you've been away from that app for **more than 2 minutes**.

It never appears outside your [active hours](#active-hours), while reminders are paused, while a reminder card is
on screen, or while your screen is locked. If you switch to another app while it's showing, it simply goes away.

### Themes

Choose the app's colours in **Settings…** → **Appearance**. There are four calm themes, the same as in the Android app:

| Theme | Colours |
|---|---|
| **Sage** (*Шалфей*, default) | Calm, muted green with warm white |
| **Sea** (*Море*) | Teal: blue-green, the hues people find most calming |
| **Sand** (*Песок*) | Warm sand with olive: soft and cosy |
| **Night** (*Ночь*) | Deep navy with gold, always dark. Gentle on the eyes in the evening. |

Each swatch shows the theme's own colours. The theme colours the reminder card, the pause card, the Done button,
the weekday chips and the history bars. Sage, Sea and Sand follow your Mac's light or dark appearance; **Night**
makes the app's cards, windows and menu dark even when your Mac is light. The Settings window changes straight
away; the card changes from the next one.

### Calm motion

The app moves gently, never flashily:

- The card **slides in with a soft spring** and fades in; the Arabic follows a moment later.
- The **eight-pointed star** behind the Arabic turns once every 90 seconds, so slowly you may not notice it moving.
- On **Done**, a ✓ draws itself, a few small gold dots drift out from it, today's count ticks up, and the card fades.
- When that Done **reaches your daily goal**, a short gold glow passes over the card.
- The pause card's circle breathes in and out.

If you turn on **Reduce motion** (**System Settings → Accessibility → Display**), the app uses simple fades instead:
nothing slides, turns, draws or drifts, and the circle brightens and dims instead of growing.

### Adding your own zikr

Open the menu → **Manage Zikr List…**. The **Zikr List** window opens:

<p align="center">
  <img src="docs/images/zikr-list.png" width="520" alt="The Zikr List window">
</p>

Zikr you add appear under **My Zikr** at the top. The ones that come with the app are under **Built-in**.

**To add a zikr:**

1. Click **Add Zikr** (top right).
2. Fill in the form:

   <p align="center">
     <img src="docs/images/add-zikr.png" width="440" alt="The Add Zikr form">
   </p>

   | Field | Required? | Example |
   |---|---|---|
   | **Arabic** | Arabic *or* transliteration | يَا حَيُّ يَا قَيُّومُ |
   | **Transliteration** | Arabic *or* transliteration | Ya Hayyu Ya Qayyum |
   | **English meaning** | Optional | O Ever-Living, O Sustainer of all |
   | **Russian meaning** | Optional | О Живой, о Вечносущий |

3. Click **Add**, or press <kbd>Return</kbd>.

Your zikr is saved straight away and appears in your reminders from now on.

**Tips:**
- **No Arabic keyboard?** Copy the Arabic text from a website or a Quran app and paste it into
  the Arabic field with <kbd>⌘</kbd> <kbd>V</kbd>.
- **One meaning is enough.** If you fill in only the English meaning, the card shows it even when
  Русский is selected, and the other way round.
- **Long phrases are fine.** The card wraps long Arabic onto up to three lines and grows to fit.
- Lines you leave empty are simply left off the card.

**To edit a zikr you added:** click the ✏️ pencil on its row, change it, and click **Save**.

**To delete a zikr you added:** click the 🗑 bin on its row, then click **Delete** to confirm.

Built-in zikr can't be edited or deleted, but you can turn them off (see below).

> **Tip:** to move your zikr to another Mac or to your phone, use [Export and Import](#exporting-and-importing-your-zikr-list).

### Choosing which zikr appear

Each zikr in the Zikr List has a **checkbox**:

- ☑ **Ticked:** the zikr can appear in your reminders.
- ☐ **Unticked:** it won't appear. The row is greyed out, but nothing is deleted. Tick it again any time.

This works for both built-in zikr and your own. For example, to be reminded **only of the zikr you
added**, untick all the built-in ones.

The bottom of the window shows how many are on, e.g. *11 of 12 zikr in your reminders*.
At least one zikr must stay ticked, so the last one can't be unticked.

### Exporting and importing your zikr list

You can save the zikr you added to a file, and add zikr from a file. Use this to back up your list,
to move it to another Mac, or to share it with the Android app (it uses the same file format).

**To export:** open **Manage Zikr List…** → **Export…**, choose where to save, and click **Save**.
The file is called `zikr-list.json` by default. It contains only the zikr **you added**, not the built-in ones.
(**Export…** is greyed out until you've added at least one.)

**To import:** open **Manage Zikr List…** → **Import…**, choose a file, and click **Open**.

- Import **adds** zikr. It never deletes or changes the ones you have.
- A zikr that's already in your list is skipped, so importing the same file twice is safe.
- Missing fields are fine. For example, a zikr with only Arabic and English is added with an empty Russian meaning.
- Entries with neither Arabic nor transliteration are skipped.
- When it's done, the app tells you how many zikr were added, and how many were skipped.

Imported zikr are ticked, and you can edit or delete them like any zikr you added.

The file is plain JSON, a list of zikr like this:

```json
[
  {
    "arabic" : "يَا حَيُّ يَا قَيُّومُ",
    "english" : "O Ever-Living, O Sustainer of all",
    "id" : "6A1F0C2E-5B7D-4E8A-9C3B-2D4F6E8A0B1C",
    "russian" : "О Живой, о Вечносущий",
    "transliteration" : "Ya Hayyu Ya Qayyum"
  }
]
```

### Pausing for meetings and calls

The card appears on top of everything, including screen shares and presentations.
Before a meeting, open the menu and choose one of the pause options.

While paused, the menu bar icon changes to a 🌙 moon with *zzz*. Timed pauses end by themselves.
After that, the first reminder comes one full interval later.

For your regular working day, you don't need to pause: set your [active hours](#active-hours) instead.

> **Note:** macOS Focus and Do Not Disturb **don't** silence this app, because the card is
> the app's own window, not a system notification. Use **Pause** instead.

### Starting automatically when you log in

**Launch at Login** is off when you first install the app. Without it, the app stops
when you restart your Mac and doesn't come back until you open it again.

To turn it on, open the menu → **Launch at Login**.

macOS may show a "Login Item Added" notification. That's normal. You can also see and manage it in
**System Settings → General → Login Items & Extensions**.

### Your counts

- **Today** goes up by one every time you press **Done**, and starts again from 0 at midnight.
- **All time** is the total since you installed the app.
- Pressing **×** (skip) doesn't count.
- Each day's count is also kept in your [history](#history-and-this-month).
- Counts are saved on your Mac and are kept when you quit, restart or update the app.

---

## The phrases

The app comes with these 10 zikr. Each card shows one of your ticked zikr, built-in or your own,
chosen at random. The same zikr never comes twice in a row (except salawat on Fridays, see [Friday salawat](#friday-salawat),
and the special zikr of [special days](#islamic-calendar)).

| Arabic | Transliteration | English | Русский |
|---|---|---|---|
| سُبْحَانَ اللَّهِ | SubhanAllah | Glory be to Allah | Пречист Аллах |
| الْحَمْدُ لِلَّهِ | Alhamdulillah | All praise is due to Allah | Хвала Аллаху |
| اللَّهُ أَكْبَرُ | Allahu Akbar | Allah is the Greatest | Аллах Велик |
| لَا إِلَٰهَ إِلَّا اللَّهُ | La ilaha illallah | There is no god but Allah | Нет божества, кроме Аллаха |
| أَسْتَغْفِرُ اللَّهَ | Astaghfirullah | I seek forgiveness from Allah | Прошу прощения у Аллаха |
| سُبْحَانَ اللَّهِ وَبِحَمْدِهِ | SubhanAllahi wa bihamdihi | Glory be to Allah and praise be to Him | Пречист Аллах и хвала Ему |
| سُبْحَانَ اللَّهِ الْعَظِيمِ | SubhanAllahil-Azim | Glory be to Allah, the Magnificent | Пречист Аллах Великий |
| لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ | La hawla wa la quwwata illa billah | There is no power nor strength except with Allah | Нет силы и мощи ни у кого, кроме Аллаха |
| اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ | Allahumma salli 'ala Muhammad | O Allah, send blessings upon Muhammad | О Аллах, благослови Мухаммада |
| حَسْبُنَا اللَّهُ وَنِعْمَ الْوَكِيلُ | Hasbunallahu wa ni'mal wakil | Allah is sufficient for us, and He is the best Disposer of affairs | Нам достаточно Аллаха, и как прекрасен Он как Попечитель |

To add your own, see [Adding your own zikr](#adding-your-own-zikr).

---

## Good to know

- **It doesn't interrupt your typing.** The card appears without taking keyboard focus, so you
  can keep typing in your editor until you're ready. Then press <kbd>⌃</kbd><kbd>⌥</kbd><kbd>D</kbd>
  without leaving the keyboard.
- **Calm colours.** Each [theme](#themes) uses one muted colour and, only when you reach your daily goal, a touch of gold.
  There's no red or orange, and the card follows your Mac's light or dark appearance (Night is always dark).
- **Calm motion.** Gentle springs and fades, and simple fades only if you turn on Reduce motion ([see above](#calm-motion)).
- **It shows on the screen you're using.** With more than one display, the card appears on the
  screen where your mouse pointer is.
- **It works everywhere.** The card shows on every desktop (Space) and on top of full-screen apps.
- **After sleep:** if a reminder came due while your Mac was asleep, it appears a few seconds after you wake it.
  If your active hours began while it was asleep, the first card comes one interval after you wake it.
- **Privacy:** the app makes no network connections, has no account and collects nothing. Your settings,
  counts and history stay on your Mac.
- **Permissions:** the app doesn't ask for notification, accessibility or keyboard permissions.
  [Waiting until you stop typing](#waiting-until-you-stop-typing) only asks macOS how long ago a key was pressed,
  which needs no permission.

---

## Troubleshooting

**I don't see the Sakina mark in the menu bar.**
- Make sure the app is running. Open it from Launchpad or Spotlight.
- On a MacBook with a notch, menu bar icons can hide behind the notch when there are too many.
  Quit a few other menu bar apps, or hold <kbd>⌘</kbd> and drag icons to rearrange them.
- On newer macOS versions, check **System Settings → Menu Bar** and make sure Sakina is allowed.

**Reminders stopped appearing.**
- Open the menu and read the status line under your counts.
  - *Paused*: choose **Resume Reminders**.
  - *Outside active hours — back Mon 08:00*: that's your [active hours](#active-hours) at work.
    Change the days or times in **Settings…**, or turn **Only remind me during active hours** off.
- Check that **Remind Every** is set to the interval you expect.
- Try **Remind Me Now**. If a card appears, the app is working.

**Reminders come later than my interval.**
- If you were typing, the card waits until you stop for 4 seconds (at most 3 minutes). The menu says
  *Waiting for a pause in your typing*. You can turn this off in **Settings…** → **Interruptions**.
- If the menu says *Reminding less often — you seem busy*, you closed several cards in a row with ×.
  Choose **Remind as Usual**, or press Done on the next card.

**The pause card doesn't appear when I open an app.**
- Check **Settings…** → **Pause before distracting apps**: the toggle is on and the app is in the list.
- It only appears during your active hours, not while paused, and not while a reminder card is on screen.
- If you chose **Continue to …** recently, it won't ask again until you've been away from that app for 2 minutes.

**The Hijri date is a day off.**
Use **Settings…** → **Islamic calendar** → **Date adjustment** to match the moon sighting where you live.

**There were no reminders after 17:00, or at the weekend.**
That's the default [active hours](#active-hours): Monday to Friday, 08:00–17:00. Change them in **Settings…**.

**The app doesn't start after I restart my Mac.**
Turn on **Launch at Login** in the menu. If it still doesn't start, open
**System Settings → General → Login Items & Extensions** and make sure Sakina is listed and allowed.

**I want to reset my counts.**
Quit the app from its menu, then run this in Terminal and open the app again:

```bash
defaults delete app.zikrreminder.mac
```

> ⚠️ This resets **everything**: your counts, settings, **the zikr you added**, and your
> ticked/unticked choices. Make a backup first if you want to keep your zikr (see below).

**I want to back up my zikr list (or move it to another Mac).**
For just your zikr, use [Export…](#exporting-and-importing-your-zikr-list) in the Zikr List window.

To back up **everything** the app saves (your zikr, settings, counts and history) in one file:

```bash
defaults export app.zikrreminder.mac ~/Desktop/zikr-backup.plist
```

To restore it, quit the app, then run this and open the app again:

```bash
defaults import app.zikrreminder.mac ~/Desktop/zikr-backup.plist
```

**The keyboard shortcut doesn't press Done.**
- The shortcut only works while a card is on screen. Try **Remind Me Now**, then press it.
- Look at the Done button. If it shows no shortcut, the shortcut is **Off**, or another app has
  taken it since you chose it. Pick a shortcut (or a different one) under **Done Shortcut** in the menu.

**⌘V doesn't paste in the Add Zikr form.**
Click inside the field first, so the cursor is blinking there, then press <kbd>⌘</kbd> <kbd>V</kbd>.
You can also right-click the field and choose **Paste**.

**The Zikr List or Settings window disappeared behind other windows.**
The app has no Dock icon, so you can't click it to bring the window back.
Choose **Manage Zikr List…** or **Settings…** from the menu bar menu again, and the window comes to the front.

**Someone else's Mac says the app "can't be opened" or "is damaged".**
The app is signed only for the Mac that built it. The easiest fix is to build it on their Mac
with `./build.sh --install`. See [Sharing with others](docs/DEVELOPMENT.md#sharing-with-others).

---

## Uninstall

1. Open the menu and turn **off** Launch at Login (if it's on).
2. Choose **Quit Sakina**.
3. Delete **Sakina** from your Applications folder.
4. Optionally, remove its saved settings, counts, history and your own zikr:

   ```bash
   defaults delete app.zikrreminder.mac
   ```

---

## For developers

To change the phrases, colours, sound, or anything else, see the
**[developer guide](docs/DEVELOPMENT.md)**. It covers the project structure, how the app
works, and step-by-step recipes for common changes.

To publish a new Android version to F-Droid, Huawei AppGallery and Samsung Galaxy Store, see
**[publishing](docs/PUBLISHING.md)**.

## License

Sakina is free software under the [GNU General Public License v3.0](LICENSE). The Amiri font is under the
SIL Open Font License, and the built-in azan recording is in the public domain (CC0).
Privacy: Sakina collects nothing ([privacy policy](PRIVACY.md)).
