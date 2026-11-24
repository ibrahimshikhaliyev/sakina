#!/usr/bin/env python3
"""
Writes docs/SOURCES.md from android/app/src/main/java/app/zikrreminder/Sunnah.kt, so the list a reviewer
checks is exactly what the apps show. Run it after changing any religious text:

    python3 android/scripts/sources_doc.py
"""
import os
import re

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
KT = os.path.join(ROOT, "android/app/src/main/java/app/zikrreminder/Sunnah.kt")
ADHKAR = os.path.join(ROOT, "android/app/src/main/java/app/zikrreminder/Adhkar.kt")
OUT = os.path.join(ROOT, "docs/SOURCES.md")

src = open(KT, encoding="utf-8").read()
adhkar_src = open(ADHKAR, encoding="utf-8").read()

STRING = r'"((?:[^"\\]|\\.)*)"'


def unescape(s):
    return s.replace('\\n', ' / ').replace('\\"', '"').replace("\\$", "$")


def call_body(text, start):
    """The text inside the parentheses that open at text[start] == '('."""
    depth, i, in_str = 0, start, False
    while i < len(text):
        c = text[i]
        if in_str:
            if c == "\\":
                i += 1
            elif c == '"':
                in_str = False
        elif c == '"':
            in_str = True
        elif c == "(":
            depth += 1
        elif c == ")":
            depth -= 1
            if depth == 0:
                return text[start + 1:i]
        i += 1
    raise ValueError("unbalanced")


def strings(body):
    return [unescape(m) for m in re.findall(STRING, body)]


LANGS = ("en", "ru", "az", "tr")
SOURCE_CALL = r"Source\(\s*" + r",\s*".join([STRING] * 4) + r",?\s*\)"

# Named sources: val NAME = Source("en", "ru", "az", "tr")
SOURCES = {m.group(1): tuple(unescape(g) for g in m.groups()[1:])
           for m in re.finditer(r"val (\w+) = " + SOURCE_CALL, src)}


def source_of(body):
    """The last Source in a call: Src.NAME or Source("en", "ru", "az", "tr"), as (en, ru, az, tr)."""
    found = None
    for m in re.finditer(r"Src\.(\w+)|" + SOURCE_CALL, body):
        found = SOURCES[m.group(1)] if m.group(1) else tuple(unescape(g) for g in m.groups()[1:])
    return found


def virtue_at(text, start):
    body = call_body(text, start)
    s = strings(body)
    return {"en": s[0], "ru": s[1], "az": s[2], "tr": s[3], "src": source_of(body)}


NAMED_VIRTUES = {}
for m in re.finditer(r"val (\w+) = Virtue\(", src):
    NAMED_VIRTUES[m.group(1)] = virtue_at(src, m.end() - 1)


def virtues_in(body):
    """Virtue(...) calls and named virtues in a list body, in order."""
    out = []
    for m in re.finditer(r"Virtue\(|\b(FOUR_WORDS|SUN_RISES_OVER|FILLS_SCALE|TASBIH_FATIMA)\b", body):
        if m.group(1):
            out.append(NAMED_VIRTUES[m.group(1)])
        else:
            out.append(virtue_at(body, m.end() - 1))
    return out


def block(name):
    """The body of `object NAME { ... }`."""
    m = re.search(r"object " + name + r" \{", src)
    i, depth = m.end(), 1
    while depth:
        if src[i] == "{":
            depth += 1
        elif src[i] == "}":
            depth -= 1
        i += 1
    return src[m.end():i - 1]


def texts(t, extra=None):
    """Russian, *English*, then Azerbaijani and Turkish, each on its own line."""
    out = f"- {t['ru']}  \n  *{t['en']}*  \n  🇦🇿 {t['az']}  \n  🇹🇷 {t['tr']}"
    if extra:
        out += "  \n  " + extra
    return out


def sources_line(src_tuple):
    en, ru, az, tr = src_tuple
    return f"**{ru}** · {en} · {az} · {tr}"


def quote(v):
    return texts(v, sources_line(v["src"]))


lines = []
w = lines.append
w("# Religious texts and their sources")
w("")
w("Everything below is generated from `android/app/src/main/java/app/zikrreminder/Sunnah.kt` by "
  "`android/scripts/sources_doc.py`. It is exactly what the phone (and, for virtues and the calendar in English and Russian, the Mac) shows.")
w("")
w("**How texts were chosen.** Only the Qur'an, Sahih al-Bukhari and Sahih Muslim, or hadith graded sahih or hasan by "
  "Shaykh al-Albani — as collected in *Hisn al-Muslim* (Sa'id al-Qahtani), which follows his gradings. Hadith numbers: "
  "al-Bukhari and Muslim as in Fath al-Bari and Muhammad Fu'ad 'Abd al-Baqi; the Sunan as on sunnah.com. "
  "Nothing is included for days without an established sunnah (15 Sha'ban, Rajab, the Mawlid, the night of Isra and "
  "Mi'raj). Attributes of Allah are translated literally (e.g. «удивляется» for يعجب), without interpretation.")
w("")
w("**Translations.** Qur'an verses: Sahih International (English), Elmir Kuliev (Russian), Vasim Məmmədəliyev and "
  "Ziya Bünyadov (Azerbaijani) and the Diyanet İşleri meal (Turkish). Məmmədəliyev–Bünyadov is shown without its "
  "explanatory brackets and in today's spelling (*mömin*, not *mö’min*), the way the Russian leaves out Kuliev's "
  "brackets. Hadith and duas in Azerbaijani and Turkish were translated for the app from the Arabic, following the "
  "English and Russian; they need the same check by someone you trust.")
w("")
w("**Please have someone you trust check every text, translation and number before relying on it.** "
  "To change something, edit `Sunnah.kt` (and the same text in `Sources/Sunnah.swift` for the Mac), then run the script.")
w("")
w("Each entry: Russian as shown in the app, *English as shown in the app*, 🇦🇿 Azerbaijani, 🇹🇷 Turkish, then "
  "**source in Russian** · English · Azerbaijani · Turkish.")
w("")

# Virtues by zikr
w("## 1. Virtues on reminders")
w("")
w("Rotated under each reminder (Settings → Reminders → Show virtues): the zikr's own virtue about two times in three, "
  "otherwise a general one.")
w("")
vb = block("Virtues")
for m in re.finditer(r'"(builtin\.[\w-]+)" to listOf\(', vb):
    body = call_body(vb, m.end() - 1)
    w(f"### `{m.group(1)}`")
    w("")
    for v in virtues_in(body):
        w(quote(v))
    w("")
gm = re.search(r"val general: List<Virtue> = listOf\(", vb)
w("### Any zikr (also your own)")
w("")
for v in virtues_in(call_body(vb, gm.end() - 1)):
    w(quote(v))
w("")


def dhikrs(body):
    out = []
    for m in re.finditer(r"Dhikr\(", body):
        b = call_body(body, m.end() - 1)
        s = strings(b)
        if "joinToString" in b:  # Arabic built from Adhkar.kt: id, 3 adhkar ids, the separator, then the texts
            s = [s[0], ""] + s[5:]
        rep = re.search(r"repeat = (\d+)", b)
        vm = re.search(r"virtue = (Virtue\(|(TASBIH_FATIMA))", b)
        virtue = None
        if vm:
            virtue = NAMED_VIRTUES[vm.group(2)] if vm.group(2) else virtue_at(b, vm.end() - 1)
        out.append({"id": s[0], "ar": s[1], "translit": s[2], "en": s[3], "ru": s[4], "az": s[5], "tr": s[6],
                    "repeat": rep.group(1) if rep else "1", "virtue": virtue})
    return out


def short(text, n=60):
    return text if len(text) <= n else text[:n].rsplit(" ", 1)[0] + "…"


def write_dhikr(d):
    w(f"### {short(d['translit'])} — ×{d['repeat']}")
    w("")
    if len(d["translit"]) > 60:
        w(f"*{d['translit']}*")
        w("")
    if d["ar"].strip():
        w(f"> {d['ar']}")
        w("")
    w(texts(d))
    if d["virtue"]:
        w(quote(d["virtue"]))
    w("")


w("## 2. Daily wird")
w("")
w("Counts said in the morning and evening adhkar (same words) are added to the day's wird.")
w("")
for d in dhikrs(block("Wird")):
    write_dhikr(d)

w("## 3. Sunnah moments")
w("")
for d in dhikrs(block("Moments")):
    write_dhikr(d)

w("## 4. Before sleep")
w("")
w("Ayat al-Kursi and the three Quls use the same Arabic and translations as the morning/evening adhkar (`Adhkar.kt`).")
w("")
sleep = block("SleepAdhkar")
kursi = re.search(r"kursi\.copy\(\s*virtue = Virtue\(", sleep)
w("### Ayat al-Kursi — ×1")
w("")
w(quote(virtue_at(sleep, kursi.end() - 1)))
w("")
for d in dhikrs(sleep):
    if d["id"] == "three-quls":
        d["ar"] = ""  # the three surahs, as in Adhkar.kt
    write_dhikr(d)

w("## 5. Islamic calendar")
w("")
w("Hijri dates are calculated with the Umm al-Qura calendar (ICU on both phone and Mac) and can be moved −2…+2 days "
  "in Settings to match local moon sighting.")
w("")
cal = block("IslamicCalendarDays")
w("### Zikr shown on special days")
w("")
for m in re.finditer(r"val (TAKBIR|ARAFAH_DUA|AFW_DUA) = Zikr\(", cal):
    s = strings(call_body(cal, m.end() - 1))
    w(f"#### {short(s[2])}")
    w("")
    w(f"> {s[1]}")
    w("")
    w(texts({"en": s[3], "ru": s[4], "az": s[5], "tr": s[6]}))
    vname = {"TAKBIR": "TAKBIR_VIRTUE", "ARAFAH_DUA": "ARAFAH_VIRTUE", "AFW_DUA": "AFW_VIRTUE"}[m.group(1)]
    vm = re.search(r"val " + vname + r" = Virtue\(", cal)
    w(quote(virtue_at(cal, vm.end() - 1)))
    w("")
w("When: takbir on 1–13 Dhul Hijjah and on Eid al-Fitr; on 9 Dhul Hijjah the Arafah dua or takbir; "
  "the 'afw dua from 21 Ramadan. About half of reminders on those days.")
w("")
w("### Special days")
w("")
w("A fasting reminder comes the evening before days marked *fast* (Mondays and Thursdays only if turned on; "
  "for the white days and the six of Shawwal only before the first day). No fasting reminder for a day on which "
  "fasting is not allowed.")
w("")
for m in re.finditer(r"SacredDay\(", cal):
    b = call_body(cal, m.end() - 1)
    s = strings(b)
    if len(s) < 9:
        continue
    flags = [f for f in ("fast", "noFasting", "weekly") if re.search(r"\b" + f + r" = true", b)]
    when = re.search(r"\{ (d|_), (_|w) -> (.*?) \}", cal[m.end() + len(b):m.end() + len(b) + 200])
    w(f"#### {s[2]} — {s[1]} — {s[3]} — {s[4]}" + (f" ({', '.join(flags)})" if flags else ""))
    w("")
    if when:
        w(f"`{when.group(3)}`")
        w("")
    w(texts({"en": s[5], "ru": s[6], "az": s[7], "tr": s[8]}, sources_line(source_of(b))))
    w("")

w("## 6. Times for dua")
w("")
w("Shown in My duas and in the reminder for each time (Settings → Times for dua). The times come from the prayer "
  "times: the night from Maghrib to Fajr (its last third ends at Fajr), the hour before Maghrib on Fridays, and from "
  "each adhan until the iqamah (counted as 20 minutes).")
w("")
dua_times = block("DuaTimeTexts")
names = {"LAST_THIRD": "The last third of the night", "FRIDAY": "The last hour of Friday",
         "ADHAN": "Between the adhan and the iqamah"}
for m in re.finditer(r"val (\w+) = Virtue\(", dua_times):
    w(f"### {names[m.group(1)]}")
    w("")
    w(quote(virtue_at(dua_times, m.end() - 1)))
    w("")

w("## 7. Duas to add to My duas")
w("")
w("Offered under *From the Qur'an and sunnah* in My duas; + adds one to your list.")
w("")
for d in dhikrs(block("SuggestedDuas")):
    w(f"### {short(d['translit'])}")
    w("")
    if len(d["translit"]) > 60:
        w(f"*{d['translit']}*")
        w("")
    w(f"> {d['ar']}")
    w("")
    w(texts(d))
    if d["virtue"]:
        w(quote(d["virtue"]))
    w("")

open(OUT, "w", encoding="utf-8").write("\n".join(lines).rstrip() + "\n")
print("Wrote", os.path.relpath(OUT, ROOT))
