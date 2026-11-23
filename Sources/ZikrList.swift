import AppKit
import Combine
import SwiftUI
import UniformTypeIdentifiers

// Note: this file uses ObservableObject classes instead of SwiftUI's @State, because @State is a
// compiler macro in the macOS 27 SDK and the Command Line Tools don't include its plugin.

// MARK: - Window

/// The "Zikr List" window, opened from the menu bar with "Manage Zikr List…".
@MainActor
final class ZikrListWindowController {
    private let store = Store.shared
    private var window: NSWindow?
    private let ui = ZikrListUIState()
    private var titleObserver: AnyCancellable?

    func show() {
        if window == nil {
            let view = ZikrListView(store: store, ui: ui,
                                    onExport: { [weak self] in self?.exportList() },
                                    onImport: { [weak self] in self?.importList() })
            let controller = NSHostingController(rootView: view)
            let window = NSWindow(contentViewController: controller)
            window.styleMask = [.titled, .closable, .miniaturizable, .resizable]
            window.setContentSize(NSSize(width: 680, height: 640))
            window.isReleasedWhenClosed = false
            window.center()
            titleObserver = store.$translationLanguage.sink { [weak window] language in
                window?.title = language.strings.zikrListTitle
            }
            self.window = window
        }
        // The app has no Dock icon, so bring it forward explicitly.
        if #available(macOS 14.0, *) { NSApp.activate() } else { NSApp.activate(ignoringOtherApps: true) }
        window?.makeKeyAndOrderFront(nil)
    }

    // MARK: Export / import

    /// Saves the zikr you added to a JSON file (see `ZikrFile`).
    private func exportList() {
        guard let window else { return }
        let s = store.translationLanguage.strings
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "zikr-list.json"
        panel.allowedContentTypes = [.json]
        panel.canCreateDirectories = true
        panel.beginSheetModal(for: window) { [weak self] response in
            guard response == .OK, let url = panel.url else { return }
            MainActor.assumeIsolated {
                guard let self else { return }
                do {
                    try ZikrFile.export(self.store.customZikrs).write(to: url, options: .atomic)
                } catch {
                    self.alert(s.exportFailed, error.localizedDescription)
                }
            }
        }
    }

    /// Adds the zikr from a JSON file that aren't in the list yet.
    private func importList() {
        guard let window else { return }
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.json, .plainText]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.beginSheetModal(for: window) { [weak self] response in
            guard response == .OK, let url = panel.url else { return }
            MainActor.assumeIsolated { self?.importFile(url) }
        }
    }

    private func importFile(_ url: URL) {
        let s = store.translationLanguage.strings
        guard let data = try? Data(contentsOf: url), let contents = ZikrFile.parse(data) else {
            alert(s.importFailed, s.importFailedInfo)
            return
        }
        let added = store.importZikrs(contents.zikrs)
        alert(s.imported(added: added),
              s.importSkipped(existing: contents.zikrs.count - added, unusable: contents.unusable))
    }

    /// Shows an alert on the window, after any open/save sheet has gone.
    private func alert(_ title: String, _ message: String) {
        let s = store.translationLanguage.strings
        DispatchQueue.main.async { [weak self] in
            MainActor.assumeIsolated {
                guard let window = self?.window else { return }
                let alert = NSAlert()
                alert.messageText = title
                alert.informativeText = message
                alert.addButton(withTitle: s.ok)
                alert.beginSheetModal(for: window)
            }
        }
    }
}

/// What the list window is currently doing: editing a zikr, or asking before a delete.
@MainActor
final class ZikrListUIState: ObservableObject {
    @Published var draft: ZikrDraft?
    @Published var pendingDelete: Zikr?
}

/// The text in the Add / Edit form while you type.
@MainActor
final class ZikrDraft: ObservableObject, Identifiable {
    let id: String
    let isNew: Bool
    @Published var arabic: String
    @Published var transliteration: String
    @Published var english: String
    @Published var russian: String

    init(zikr: Zikr, isNew: Bool) {
        id = zikr.id
        self.isNew = isNew
        arabic = zikr.arabic
        transliteration = zikr.transliteration
        english = zikr.english
        russian = zikr.russian
    }

    private func clean(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// A zikr needs at least the Arabic or the transliteration.
    var canSave: Bool {
        !clean(arabic).isEmpty || !clean(transliteration).isEmpty
    }

    func makeZikr() -> Zikr {
        Zikr(id: id, arabic: clean(arabic), transliteration: clean(transliteration),
             english: clean(english), russian: clean(russian))
    }
}

// MARK: - List

struct ZikrListView: View {
    @ObservedObject var store: Store
    @ObservedObject var ui: ZikrListUIState
    var onExport: () -> Void = {}
    var onImport: () -> Void = {}

    var body: some View {
        let s = store.translationLanguage.strings
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Text(s.zikrListHint)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer()
                Button(s.importList, action: onImport)
                    .help(s.importHelp)
                Button(s.exportList, action: onExport)
                    .disabled(store.customZikrs.isEmpty)
                    .help(store.customZikrs.isEmpty ? s.nothingToExport : s.exportHelp)
                Button {
                    ui.draft = ZikrDraft(zikr: Zikr(arabic: "", transliteration: "", english: "", russian: ""),
                                         isNew: true)
                } label: {
                    Label(s.addZikr, systemImage: "plus")
                }
                .buttonStyle(.borderedProminent)
                .tint(Theme.primary)
                .controlSize(.large)
            }
            .padding(16)

            Divider()

            List {
                Section(s.myZikr) {
                    if store.customZikrs.isEmpty {
                        Text(LocalizedStringKey(s.noCustomZikr)) // LocalizedStringKey renders the **bold**
                            .foregroundStyle(.secondary)
                            .padding(.vertical, 6)
                    }
                    ForEach(store.customZikrs) { row($0) }
                }
                Section(s.builtIn) {
                    ForEach(ZikrLibrary.builtIn) { row($0) }
                }
            }
            .listStyle(.inset)

            Divider()

            Text(s.zikrInReminders(store.enabledCount, of: store.allZikrs.count))
                .font(.callout)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
        }
        .frame(minWidth: 520, idealWidth: 620, minHeight: 400, idealHeight: 640)
        .sheet(item: $ui.draft) { draft in
            ZikrEditorView(draft: draft, strings: s,
                           onCancel: { ui.draft = nil },
                           onSave: {
                               store.saveZikr(draft.makeZikr())
                               ui.draft = nil
                           })
        }
        .alert(s.deleteTitle,
               isPresented: Binding(get: { ui.pendingDelete != nil },
                                    set: { if !$0 { ui.pendingDelete = nil } }),
               presenting: ui.pendingDelete) { zikr in
            Button(s.delete, role: .destructive) { store.deleteZikr(zikr) }
            Button(s.cancel, role: .cancel) {}
        } message: { zikr in
            Text(s.deleteMessage(zikr.transliteration.isEmpty ? zikr.arabic : zikr.transliteration))
        }
    }

    private func row(_ zikr: Zikr) -> some View {
        let s = store.translationLanguage.strings
        let enabled = store.isEnabled(zikr)
        let meaning = zikr.meaning(in: store.translationLanguage)
        return HStack(spacing: 12) {
            Toggle("", isOn: Binding(get: { store.isEnabled(zikr) },
                                     set: { store.setEnabled($0, for: zikr) }))
                .toggleStyle(.checkbox)
                .labelsHidden()
                .disabled(enabled && store.enabledCount == 1)
                .help(enabled ? s.shownInReminders : s.notShownInReminders)

            VStack(alignment: .leading, spacing: 2) {
                if !zikr.transliteration.isEmpty {
                    Text(zikr.transliteration).fontWeight(.semibold)
                }
                if !meaning.isEmpty {
                    Text(meaning).font(.callout).foregroundStyle(.secondary)
                }
            }

            Spacer(minLength: 12)

            if !zikr.arabic.isEmpty {
                Text(zikr.arabic)
                    .font(.system(size: 18))
                    .lineLimit(2)
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: 240, alignment: .trailing)
            }

            if !zikr.isBuiltIn {
                Button { ui.draft = ZikrDraft(zikr: zikr, isNew: false) } label: { Image(systemName: "pencil") }
                    .buttonStyle(.borderless)
                    .help(s.edit)
                Button { ui.pendingDelete = zikr } label: { Image(systemName: "trash") }
                    .buttonStyle(.borderless)
                    .help(s.delete)
            }
        }
        .padding(.vertical, 4)
        .opacity(enabled ? 1 : 0.5)
    }
}

// MARK: - Add / edit form

struct ZikrEditorView: View {
    @ObservedObject var draft: ZikrDraft
    var strings: Strings
    var onCancel: () -> Void
    var onSave: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(draft.isNew ? strings.addZikr : strings.editZikr)
                .font(.title3.weight(.semibold))

            Form {
                LabeledContent(strings.arabicLabel) {
                    TextField(strings.arabicLabel, text: $draft.arabic, prompt: Text(verbatim: "سُبْحَانَ اللَّهِ"))
                        .labelsHidden()
                        .font(.system(size: 18)) // bigger Arabic text, normal-size label
                        .multilineTextAlignment(.trailing)
                }
                TextField(strings.transliterationLabel, text: $draft.transliteration, prompt: Text(verbatim: "SubhanAllah"))
                TextField(strings.englishMeaningLabel, text: $draft.english, prompt: Text(verbatim: "Glory be to Allah"))
                TextField(strings.russianMeaningLabel, text: $draft.russian, prompt: Text(verbatim: "Пречист Аллах"))
            }

            Text(strings.formHint)
                .font(.callout)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            HStack {
                Spacer()
                Button(strings.cancel, action: onCancel)
                    .keyboardShortcut(.cancelAction)
                Button(draft.isNew ? strings.add : strings.save, action: onSave)
                    .keyboardShortcut(.defaultAction)
                    .disabled(!draft.canSave)
            }
        }
        .padding(20)
        .frame(width: 500)
    }
}
