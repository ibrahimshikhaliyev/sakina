import SwiftUI

/// My duas, as on Android (DuaActivity in Duas.kt): the time for dua now with its hadith, the times for dua (when
/// each comes next, or "now") with why a tap away, your duas to make in them (tap to edit or mark answered), the
/// answered ones, and duas from the Qur'an and sunnah to add with one tap. "+ Add dua" floats at the bottom.
///
/// Sharing a dua as a picture isn't on iPhone yet, so the share buttons are left out.
struct MyDuasView: View {
    /// The time for dua a notification came for: its hadith is shown on top (Android's EXTRA_TIME).
    var time: DuaTime?
    /// "Add dua" on Today or in Settings: the form opens straight away (Android's EXTRA_ADD).
    var add = false

    @EnvironmentObject private var store: Store
    @Environment(\.palette) private var palette
    @Environment(\.dismiss) private var dismiss
    @State private var editing: DuaEditing?
    @State private var shownTime: DuaTime?
    @State private var toast: String?
    @State private var openedAdd = false

    init(time: DuaTime? = nil, add: Bool = false) {
        self.time = time
        self.add = add
    }

    private var s: Strings { store.language.s }
    private var language: TranslationLanguage { store.language }

    var body: some View {
        // Redrawn each minute, so "now" and the next times stay current.
        TimelineView(.everyMinute) { timeline in
            let now = ListsDebug.now ?? timeline.date
            PageScroll {
                VStack(alignment: .leading, spacing: 8) {
                    PageTitle(title: s.myDuas)
                    Text(s.duasIntro)
                        .font(.system(size: 15))
                        .foregroundStyle(palette.colors.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let current = current(now) { nowCard(current) }
                ListsSectionTitle(s.timesForDua, symbol: "clock")
                timesCard(now)
                yourDuas
                suggestions
                Color.clear.frame(height: ListsLayout.addButtonRoom)
            }
        }
        .overlay(alignment: .bottom) {
            ListsAddButton(title: s.addDua) { editing = .new }
        }
        .listsToast($toast)
        .sheet(item: $editing) { editing in
            DuaEditor(existing: editing.dua)
        }
        .alert(shownTime.map { s.duaTimeName($0) } ?? "",
               isPresented: Binding(get: { shownTime != nil }, set: { if !$0 { shownTime = nil } })) {
            Button("OK", role: .cancel) {}
        } message: {
            if let kind = shownTime {
                Text("\(kind.virtue.text(language))\n\n\(kind.virtue.source.text(language))\n\n\(s.duaTimeWhen(kind))")
            }
        }
        .task {
            #if DEBUG
            ListsDebug.prepare(store)
            if !openedAdd, let edit = ListsDebug.duaEditing(store) {
                openedAdd = true
                try? await Task.sleep(for: .milliseconds(400))
                editing = edit
            }
            #endif
            guard add, !openedAdd else { return }
            openedAdd = true
            try? await Task.sleep(for: .milliseconds(350)) // after the page has slid in
            editing = .new
        }
    }

    private var hasLocation: Bool { store.hasLocation && !ListsDebug.noLocation }

    // MARK: The time for dua now

    /// The time a notification came for, if it's now; otherwise the time now (the adhan only with its reminder on).
    private func current(_ now: Date) -> DuaWindow? {
        guard hasLocation else { return nil }
        let window = store.duaListWindows(now: now).first { $0.contains(now) && (time == nil || $0.time == time) }
        guard let window, time != nil || window.time != .adhan || store.duaAdhan else { return nil }
        return window
    }

    /// Its name, until when, and its hadith.
    private func nowCard(_ w: DuaWindow) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 12) {
                IconTile(symbol: w.time.symbol, size: 36)
                VStack(alignment: .leading, spacing: 2) {
                    Text(DuaTimes.name(s, w))
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(palette.colors.text)
                    Text(s.duaUntil(DuaTimes.clock(w.end, language)))
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(palette.bright)
                }
                Spacer(minLength: 8)
                Badge(text: s.badgeNow.uppercased(with: language.locale))
            }
            Text(w.time.virtue.text(language))
                .font(.system(size: 14.5))
                .foregroundStyle(palette.colors.text)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 12)
            Text(w.time.virtue.source.text(language))
                .font(.system(size: 11.5))
                .foregroundStyle(palette.colors.secondary)
                .padding(.top, 6)
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(GlassBackground(highlight: true))
        .padding(.top, 4)
    }

    // MARK: The times for dua

    private func timesCard(_ now: Date) -> some View {
        VStack(spacing: 0) {
            if !hasLocation {
                ListsSettingRow(title: s.duaNeedsLocationTitle, value: s.duaNeedsLocation) { openSettings() }
            } else {
                let windows = store.duaListUpcoming(now: now)
                ForEach(Array(DuaTime.allCases.enumerated()), id: \.element) { i, kind in
                    if i > 0 { ListsDivider() }
                    timeRow(kind, windows[kind], now)
                }
                ListsDivider()
                ListsSettingRow(title: s.duaReminders, value: reminderSummary) { openSettings() }
            }
        }
        .padding(.vertical, 2)
        .glassCard(padding: 0)
    }

    /// One time for dua: when it comes next (or "now"), with its hadith a tap away.
    private func timeRow(_ kind: DuaTime, _ w: DuaWindow?, _ now: Date) -> some View {
        let isNow = w?.contains(now) == true
        let whenText: String = {
            guard let w else { return "" }
            if kind == .adhan, s.prayerNames.indices.contains(w.prayer) {
                return s.duaAdhanNext(s.prayerNames[w.prayer], at: DuaTimes.format(w, language, now: now, startOnly: true))
            }
            return DuaTimes.format(w, language, now: now)
        }()
        return Button { shownTime = kind } label: {
            HStack(spacing: 12) {
                IconTile(symbol: kind.symbol, size: 36)
                    .background(RoundedRectangle(cornerRadius: 36 * 0.32, style: .continuous)
                        .fill(palette.colors.accent.opacity(isNow ? 0.2 : 0)))
                VStack(alignment: .leading, spacing: 2) {
                    Text(s.duaTimeName(kind))
                        .font(.system(size: 15.5))
                        .foregroundStyle(palette.colors.text)
                    if !whenText.isEmpty {
                        Text(whenText)
                            .font(.system(size: 13.5, weight: isNow ? .bold : .regular))
                            .foregroundStyle(isNow ? palette.bright : palette.colors.secondary)
                    }
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                if isNow {
                    Badge(text: s.badgeNow.uppercased(with: language.locale))
                } else {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(palette.colors.secondary.opacity(0.7))
                }
            }
            .padding(.leading, 16)
            .padding(.trailing, 14)
            .padding(.vertical, 13)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// The times whose reminder is on ("Night · Friday"), or Off.
    private var reminderSummary: String {
        let on = DuaTime.allCases.filter { store.duaReminderOn($0) }.map { s.duaTimeShort($0) }
        guard !on.isEmpty else { return s.off }
        let text = on.joined(separator: " · ")
        return text.prefix(1).uppercased(with: language.locale) + text.dropFirst()
    }

    /// Settings, for the location or the reminders. From the Settings tab, back to it; from Today, over to it
    /// (My duas stays open there for when you come back, as on Android).
    private func openSettings() {
        if AppRouter.shared.tab == .settings { dismiss() }
        AppRouter.shared.openSettings(section: "prayer")
    }

    // MARK: Your duas

    @ViewBuilder private var yourDuas: some View {
        let all = store.duas
        let open = all.filter { !$0.answered }
        ListsSectionTitle(s.myDuas, symbol: "hands.sparkles")
        if open.isEmpty {
            Text(s.duaEmpty)
                .font(.system(size: 15))
                .foregroundStyle(palette.colors.secondary)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(GlassBackground())
        }
        ForEach(open) { duaCard($0) }

        let answered = all.filter(\.answered).sorted { ($0.answeredAt ?? .distantPast) > ($1.answeredAt ?? .distantPast) }
        if !answered.isEmpty {
            ListsSectionTitle(s.duasAnswered, symbol: "checkmark")
            ForEach(answered) { duaCard($0) }
        }
    }

    /// A dua of yours: its Arabic, its words, where it's from, and when it was answered. Tap to edit it.
    private func duaCard(_ dua: Dua) -> some View {
        let from = SuggestedDuas.list.first { $0.id == dua.from }
        let wordsInArabic = hasArabic(dua.text) && dua.arabic.isEmpty
        return Button { editing = .edit(dua) } label: {
            VStack(alignment: .leading, spacing: 0) {
                if !dua.arabic.isEmpty {
                    ArabicText(dua.arabic, size: 20, color: palette.colors.text, alignment: .leading)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
                if !dua.text.isEmpty {
                    if wordsInArabic {
                        ArabicText(dua.text, size: 22, color: palette.colors.text, alignment: .leading)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                    } else {
                        Text(dua.text)
                            .font(.system(size: 15.5))
                            .foregroundStyle(palette.colors.text)
                            .lineSpacing(2)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, dua.arabic.isEmpty ? 2 : 6)
                    }
                }
                if let virtue = from?.virtue {
                    Text(virtue.source.text(language))
                        .font(.system(size: 11.5))
                        .foregroundStyle(palette.colors.secondary)
                        .padding(.top, 6)
                }
                if let answeredAt = dua.answeredAt, dua.answered {
                    Label(s.answeredOn(answeredDate(answeredAt)), systemImage: "checkmark")
                        .font(.system(size: 12.5, weight: .bold))
                        .foregroundStyle(palette.gold)
                        .padding(.top, 8)
                }
            }
            .multilineTextAlignment(.leading)
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(GlassBackground())
            .opacity(dua.answered ? 0.78 : 1)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// "12 November 2026", in the app's language.
    private func answeredDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = language.locale
        f.dateFormat = "d MMMM yyyy"
        return f.string(from: date)
    }

    // MARK: Duas from the Qur'an and sunnah

    @ViewBuilder private var suggestions: some View {
        let have = Set(store.duas.map(\.from))
        ListsSectionTitle(s.suggestedDuas, symbol: "book")
        Text(s.suggestedDuasHint)
            .font(.system(size: 13.5))
            .foregroundStyle(palette.colors.secondary)
            .padding(.horizontal, 4)
            .padding(.top, -6)
        ForEach(SuggestedDuas.list) { d in suggestionCard(d, added: have.contains(d.id)) }
    }

    /// A suggested dua: Arabic, transliteration, meaning, virtue and source; + adds it to your duas.
    private func suggestionCard(_ d: Dhikr, added: Bool) -> some View {
        HStack(alignment: .top, spacing: 8) {
            VStack(alignment: .leading, spacing: 0) {
                ArabicText(d.arabic, size: 20, color: palette.colors.text, alignment: .leading)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                Text(d.transliteration)
                    .font(.system(size: 13).italic())
                    .foregroundStyle(palette.colors.secondary)
                    .padding(.top, 6)
                Text(d.meaning(language))
                    .font(.system(size: 14.5))
                    .foregroundStyle(palette.colors.text)
                    .lineSpacing(1.5)
                    .padding(.top, 4)
                if let virtue = d.virtue {
                    Text("\(virtue.text(language)) — \(virtue.source.text(language))")
                        .font(.system(size: 11.5))
                        .foregroundStyle(palette.colors.secondary)
                        .padding(.top, 6)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            addButton(d, added: added)
        }
        .padding(.leading, 20)
        .padding(.trailing, 12)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(GlassBackground())
    }

    /// + (gold) adds the dua; once added, a quiet check.
    private func addButton(_ d: Dhikr, added: Bool) -> some View {
        Button {
            guard !added else { return }
            store.saveDua(Dua(id: UUID().uuidString, text: d.meaning(language), arabic: d.arabic, from: d.id))
            ReminderActions.refresh()
            toast = s.duaAdded
        } label: {
            Image(systemName: added ? "checkmark" : "plus")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(added ? palette.bright : palette.colors.onButton)
                .frame(width: 40, height: 40)
                .background {
                    if added {
                        Circle().fill(palette.dark ? Color.white.opacity(0.06) : palette.colors.soft)
                            .overlay(Circle().strokeBorder(palette.dark ? .white.opacity(0.12) : .clear, lineWidth: 1))
                    } else {
                        Circle().fill(LinearGradient(colors: [palette.colors.button.mix(.white, 0.16), palette.colors.button.mix(.black, 0.06)],
                                                     startPoint: .top, endPoint: .bottom))
                            .overlay(Circle().strokeBorder(.white.opacity(0.25), lineWidth: 1))
                            .shadow(color: palette.colors.button.opacity(palette.dark ? 0.25 : 0.15), radius: 8, y: 2)
                    }
                }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(added ? s.duaAdded : s.add)
    }
}

/// The dua form to show: a new one, or one of yours.
enum DuaEditing: Identifiable {
    case new
    case edit(Dua)

    var id: String {
        switch self {
        case .new: return "new"
        case .edit(let dua): return dua.id
        }
    }

    var dua: Dua? {
        if case .edit(let dua) = self { return dua }
        return nil
    }
}
