import SwiftUI
import UniformTypeIdentifiers

/// The zikr list, as on Android (ZikrListActivity.kt): tick which zikr appear in reminders (the last one ticked
/// stays ticked); add, edit or delete your own; export them to a file or import one (the same JSON as the Android
/// and Mac apps). "+ Add zikr" floats at the bottom.
struct ZikrListView: View {
    /// Settings' or Today's "Add zikr": the form opens straight away, over the list the new zikr will join.
    var add = false

    @EnvironmentObject private var store: Store
    @Environment(\.palette) private var palette
    @State private var editing: ZikrListEditing?
    @State private var importing = false
    @State private var toast: String?
    @State private var openedAdd = false

    init(add: Bool = false) {
        self.add = add
    }

    private var s: Strings { store.language.s }

    var body: some View {
        PageScroll {
            VStack(alignment: .leading, spacing: 8) {
                PageTitle(title: s.zikrList)
                Text(s.zikrListHint)
                    .font(.system(size: 15))
                    .foregroundStyle(palette.colors.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack(spacing: 10) {
                Button(action: exportList) { Label(s.export, systemImage: "square.and.arrow.up") }
                    .buttonStyle(.glass)
                Button { importing = true } label: { Label(s.import, systemImage: "square.and.arrow.down") }
                    .buttonStyle(.glass)
            }
            .padding(.top, 2)

            ListsSectionTitle(s.myZikr)
            mine

            ListsSectionTitle(s.builtIn)
            card(ZikrLibrary.builtIn)

            Text(s.zikrInReminders(store.enabledCount, total: store.allZikrs.count))
                .font(.system(size: 14))
                .foregroundStyle(palette.colors.secondary)
                .padding(.leading, 8)
                .padding(.top, 2)
            Color.clear.frame(height: ListsLayout.addButtonRoom)
        }
        .overlay(alignment: .bottom) {
            ListsAddButton(title: s.addZikr) { editing = .new }
        }
        .listsToast($toast)
        .sheet(item: $editing) { editing in
            ZikrListEditor(existing: editing.zikr, language: store.language)
        }
        .fileImporter(isPresented: $importing, allowedContentTypes: [.json, .plainText, .data]) { result in
            importFile(result)
        }
        .task {
            #if DEBUG
            ListsDebug.prepare(store)
            if ListsDebug.toast { toast = s.imported(2) }
            if !openedAdd, let edit = ListsDebug.zikrEditing(store) {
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

    // MARK: The lists

    @ViewBuilder private var mine: some View {
        let custom = store.customZikrs
        if custom.isEmpty {
            Text(s.noZikrYet)
                .font(.system(size: 15))
                .foregroundStyle(palette.colors.secondary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(GlassBackground())
        } else {
            card(custom)
        }
    }

    private func card(_ zikrs: [Zikr]) -> some View {
        let enabledCount = store.enabledCount
        return VStack(spacing: 0) {
            ForEach(Array(zikrs.enumerated()), id: \.element.id) { i, zikr in
                if i > 0 { ListsDivider() }
                ZikrListRow(zikr: zikr, enabledCount: enabledCount) { editing = .edit(zikr) }
            }
        }
        .padding(.vertical, 2)
        .frame(maxWidth: .infinity)
        .background(GlassBackground())
    }

    // MARK: Export and import (the same JSON as the Android and Mac apps)

    /// Your zikr in "zikr-list.json", through the share sheet (Save to Files, AirDrop, Messages…).
    private func exportList() {
        let custom = store.customZikrs
        guard !custom.isEmpty else {
            toast = s.nothingToExport
            return
        }
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("export", isDirectory: true)
        let url = folder.appendingPathComponent("zikr-list.json")
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try ZikrFile.export(custom).write(to: url, options: .atomic)
        } catch {
            toast = s.importFailed // Android shows the same message when the file can't be written
            return
        }
        let saved = s.exported
        ListsShareSheet.present(url) { activity in
            // "Your zikr list was saved." only when it went to Files; other apps show their own confirmation.
            if let activity, activity.rawValue.localizedCaseInsensitiveContains("SaveToFiles") { toast = saved }
        }
    }

    /// Adds the zikr in the chosen file that you don't have yet, and says how many, or why it couldn't be read.
    private func importFile(_ result: Result<URL, Error>) {
        guard case .success(let url) = result else {
            toast = s.importFailed
            return
        }
        let access = url.startAccessingSecurityScopedResource()
        defer { if access { url.stopAccessingSecurityScopedResource() } }
        guard let data = try? Data(contentsOf: url), let contents = ZikrFile.parse(data) else {
            toast = s.importFailed
            return
        }
        let added = store.importZikrs(contents.zikrs)
        if added > 0 { ReminderActions.refresh() }
        toast = s.imported(added)
    }
}

/// One zikr: its check (on in reminders), transliteration and meaning, and the Arabic on the right. Tap a built-in
/// row to tick or untick it; tap your own to edit it.
struct ZikrListRow: View {
    let zikr: Zikr
    let enabledCount: Int
    let onEdit: () -> Void
    @EnvironmentObject private var store: Store
    @Environment(\.palette) private var palette

    var body: some View {
        let enabled = store.isEnabled(zikr)
        let locked = enabled && enabledCount == 1 // the last ticked one stays ticked
        let name = zikr.transliteration.isEmpty ? zikr.arabic : zikr.transliteration
        HStack(spacing: 4) {
            Button { toggle(enabled) } label: {
                ZikrListCheck(on: enabled)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(locked)
            .accessibilityRepresentation {
                Toggle(name, isOn: Binding(get: { enabled }, set: { _ in toggle(enabled) })).disabled(locked)
            }
            Button { if zikr.isBuiltIn { if !locked { toggle(enabled) } } else { onEdit() } } label: {
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 2) {
                        if !zikr.transliteration.isEmpty {
                            Text(zikr.transliteration)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(palette.colors.text)
                        }
                        let meaning = zikr.meaning(store.language)
                        if !meaning.isEmpty {
                            Text(meaning).font(.system(size: 14)).foregroundStyle(palette.colors.secondary)
                        }
                    }
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    if !zikr.arabic.isEmpty {
                        ArabicText(zikr.arabic, size: 20, color: palette.colors.text, alignment: .leading)
                            .frame(maxWidth: 170, alignment: .trailing)
                    }
                }
                .padding(.vertical, 12)
                .padding(.trailing, 18)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(zikr.isBuiltIn ? "" : store.language.s.editZikr)
        }
        .padding(.leading, 6)
        .opacity(enabled ? 1 : 0.5)
    }

    private func toggle(_ enabled: Bool) {
        withAnimation(.easeOut(duration: 0.15)) { store.setEnabled(zikr, !enabled) }
        ReminderActions.refresh()
    }
}

/// The round check of a zikr row: gold with a dark tick when on, an empty ring when off.
struct ZikrListCheck: View {
    @Environment(\.palette) private var palette
    @Environment(\.isEnabled) private var isEnabled
    let on: Bool

    var body: some View {
        ZStack {
            if on {
                Circle().fill(palette.colors.button)
                Image(systemName: "checkmark")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(palette.colors.onButton)
            } else {
                Circle().strokeBorder(palette.colors.secondary.opacity(0.7), lineWidth: 1.6)
            }
        }
        .frame(width: 24, height: 24)
        .opacity(isEnabled ? 1 : 0.55)
    }
}

/// The zikr form to show: a new one, or one of yours.
enum ZikrListEditing: Identifiable {
    case new
    case edit(Zikr)

    var id: String {
        switch self {
        case .new: return "new"
        case .edit(let zikr): return zikr.id
        }
    }

    var zikr: Zikr? {
        if case .edit(let zikr) = self { return zikr }
        return nil
    }
}
