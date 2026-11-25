import SwiftUI

/// Adds a zikr (`existing` nil) or edits one of yours: the Arabic, the transliteration, and the meaning in the
/// app's language and in English, plus any language it already has a meaning in (Android's ZikrListActivity.edit).
struct ZikrListEditor: View {
    let existing: Zikr?
    /// The meaning fields: the app's language first, then English and the languages with a meaning saved.
    private let shown: [TranslationLanguage]
    @EnvironmentObject private var store: Store
    @Environment(\.dismiss) private var dismiss
    @State private var arabic: String
    @State private var transliteration: String
    @State private var meanings: [TranslationLanguage: String]
    @State private var showError = ListsDebug.formError
    @State private var confirmingDelete = false
    @FocusState private var focused: Bool

    init(existing: Zikr?, language: TranslationLanguage) {
        self.existing = existing
        let wanted = TranslationLanguage.allCases.filter {
            $0 == language || $0 == .english || !(existing?.meaningOnly($0) ?? "").isEmpty
        }
        shown = wanted.filter { $0 == language } + wanted.filter { $0 != language }
        _arabic = State(initialValue: existing?.arabic ?? "")
        _transliteration = State(initialValue: existing?.transliteration ?? "")
        _meanings = State(initialValue: Dictionary(uniqueKeysWithValues: shown.map { ($0, existing?.meaningOnly($0) ?? "") }))
    }

    var body: some View {
        let s = store.language.s
        ListsFormSheet(title: existing == nil ? s.addZikr.withoutPlus : s.editZikr,
                       confirm: existing == nil ? s.add : s.save,
                       onDelete: existing == nil ? nil : { confirmingDelete = true },
                       onConfirm: save) {
            VStack(alignment: .leading, spacing: 16) {
                ListsFormField(label: s.arabic, text: $arabic, hint: "سُبْحَانَ اللَّهِ", arabic: true,
                               error: showError ? s.formError : nil, focused: $focused)
                ListsFormField(label: s.transliteration, text: $transliteration, hint: "e.g. SubhanAllah")
                ForEach(shown) { language in
                    ListsFormField(label: s.meaningIn(language), text: meaning(language),
                                   hint: language.pick("e.g. Glory be to Allah", "напр. Пречист Аллах",
                                                       "məs. Allah pakdır", "örn. Allah münezzehtir"))
                }
            }
            .glassCard(padding: 16)
            ListsFormNote(text: s.formHint)
        }
        .onChange(of: arabic) { _, _ in showError = false }
        .onChange(of: transliteration) { _, _ in showError = false }
        .alert(s.deleteTitle, isPresented: $confirmingDelete) {
            Button(s.delete) {
                if let existing { store.deleteZikr(existing) }
                ReminderActions.refresh()
                dismiss()
            }
            Button(s.cancel, role: .cancel) {}
        } message: {
            if let existing { Text(s.deleteMessage(existing.transliteration.isEmpty ? existing.arabic : existing.transliteration)) }
        }
        .task {
            // A new zikr: the keyboard straight away, as on Android.
            if existing == nil && !ListsDebug.active {
                try? await Task.sleep(for: .milliseconds(450))
                focused = true
            }
        }
    }

    private func meaning(_ language: TranslationLanguage) -> Binding<String> {
        Binding(get: { meanings[language] ?? "" }, set: { meanings[language] = $0 })
    }

    /// The typed meaning, or the saved one for a language without a field.
    private func typed(_ language: TranslationLanguage) -> String {
        meanings[language].map { $0.trimmingCharacters(in: .whitespacesAndNewlines) } ?? existing?.meaningOnly(language) ?? ""
    }

    private func save() {
        let zikr = Zikr(id: existing?.id ?? UUID().uuidString,
                        arabic: arabic.trimmingCharacters(in: .whitespacesAndNewlines),
                        transliteration: transliteration.trimmingCharacters(in: .whitespacesAndNewlines),
                        english: typed(.english), russian: typed(.russian),
                        azerbaijani: typed(.azerbaijani), turkish: typed(.turkish))
        if zikr.arabic.isEmpty && zikr.transliteration.isEmpty {
            withAnimation { showError = true }
            return
        }
        store.saveZikr(zikr)
        ReminderActions.refresh() // a new zikr is on in reminders straight away
        dismiss()
    }
}
