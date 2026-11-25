import SwiftUI

/// Adds a dua (`existing` nil) or edits one: its words, its Arabic if any, answered, delete (Android's
/// DuaActivity.edit).
struct DuaEditor: View {
    let existing: Dua?
    @EnvironmentObject private var store: Store
    @Environment(\.palette) private var palette
    @Environment(\.dismiss) private var dismiss
    @State private var text: String
    @State private var arabic: String
    @State private var answered: Bool
    @State private var showError = ListsDebug.formError
    @State private var confirmingDelete = false
    @FocusState private var focused: Bool

    init(existing: Dua?) {
        self.existing = existing
        _text = State(initialValue: existing?.text ?? "")
        _arabic = State(initialValue: existing?.arabic ?? "")
        _answered = State(initialValue: existing?.answered ?? false)
    }

    var body: some View {
        let s = store.language.s
        ListsFormSheet(title: existing == nil ? s.addDua.withoutPlus : s.editDua,
                       confirm: existing == nil ? s.add : s.save,
                       onDelete: existing == nil ? nil : { confirmingDelete = true },
                       onConfirm: save) {
            VStack(alignment: .leading, spacing: 16) {
                ListsFormField(label: s.duaText, text: $text, hint: s.duaTextHint, lines: 2...8,
                               error: showError ? s.duaFormError : nil, focused: $focused)
                ListsFormField(label: s.duaArabic, text: $arabic, hint: "رَبِّ زِدْنِي عِلْمًا", arabic: true, lines: 1...6)
                if existing != nil {
                    Toggle(isOn: $answered) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(s.duaAnsweredSwitch).font(.system(size: 15.5)).foregroundStyle(palette.colors.text)
                            Text(s.duaAnsweredHint).font(.system(size: 13.5)).foregroundStyle(palette.colors.secondary)
                        }
                    }
                    .tint(palette.colors.button)
                    .padding(.top, 4)
                }
            }
            .glassCard(padding: 16)
        }
        .onChange(of: text) { _, _ in showError = false }
        .onChange(of: arabic) { _, _ in showError = false }
        .alert(s.duaDeleteMessage, isPresented: $confirmingDelete) {
            Button(s.delete) {
                if let existing { store.deleteDua(id: existing.id) }
                ReminderActions.refresh()
                dismiss()
            }
            Button(s.cancel, role: .cancel) {}
        }
        .task {
            // A new dua: the keyboard straight away, as on Android.
            if existing == nil && !ListsDebug.active {
                try? await Task.sleep(for: .milliseconds(450))
                focused = true
            }
        }
    }

    private func save() {
        let words = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let arabicText = arabic.trimmingCharacters(in: .whitespacesAndNewlines)
        if words.isEmpty && arabicText.isEmpty {
            withAnimation { showError = true }
            return
        }
        var dua = existing ?? Dua(id: UUID().uuidString, text: "")
        dua.text = words
        dua.arabic = arabicText
        // Marked answered now: today's date; already answered: its date stays.
        dua.answeredAt = answered ? (dua.answered ? dua.answeredAt : Date()) : nil
        store.saveDua(dua)
        ReminderActions.refresh() // the notifications count your open duas
        dismiss()
    }
}

extension String {
    /// "+ Add dua" as a form's title: "Add dua" (Android's removePrefix("+").trim()).
    var withoutPlus: String {
        (hasPrefix("+") ? String(dropFirst()) : self).trimmingCharacters(in: .whitespaces)
    }
}
