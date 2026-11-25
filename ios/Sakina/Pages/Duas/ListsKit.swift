import SwiftUI
import UIKit

// Pieces the Zikr list and My duas share (the Android app's sectionTitle, divider, settingRow, the floating Add
// button, Toast and the AlertDialog forms), in the Night & Gold look.

// MARK: Rows and sections

/// A section heading in gold small capitals, with the section's icon if given (Android's `sectionTitle`).
struct ListsSectionTitle: View {
    @EnvironmentObject private var store: Store
    @Environment(\.palette) private var palette
    let text: String
    var symbol: String?

    init(_ text: String, symbol: String? = nil) {
        self.text = text
        self.symbol = symbol
    }

    var body: some View {
        HStack(spacing: 8) {
            if let symbol {
                Image(systemName: symbol)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(palette.bright.opacity(0.9))
            }
            // Upper case in the app's language first, so a Turkish or Azerbaijani i becomes İ.
            CapsLabel(text.uppercased(with: store.language.locale))
        }
        .padding(.leading, 4) // as Today's section labels
        .padding(.top, 12)
        .accessibilityAddTraits(.isHeader)
    }
}

/// The thin line between rows on a card.
struct ListsDivider: View {
    @Environment(\.palette) private var palette

    var body: some View {
        Rectangle().fill(palette.hairline).frame(height: 1).padding(.horizontal, 18)
    }
}

/// A tappable row with a title, its value underneath, and a chevron (Android's `settingRow`).
struct ListsSettingRow: View {
    @Environment(\.palette) private var palette
    let title: String
    let value: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.system(size: 15.5)).foregroundStyle(palette.colors.text)
                    if !value.isEmpty {
                        Text(value).font(.system(size: 13.5)).foregroundStyle(palette.colors.secondary)
                    }
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(palette.colors.secondary.opacity(0.7))
            }
            .padding(.leading, 18)
            .padding(.trailing, 14)
            .padding(.vertical, 13)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: The floating Add button

enum ListsLayout {
    /// Room for the floating tab bar under the page (48 high, 6 padding inside, 6 below).
    static let tabBarRoom: CGFloat = 66
    /// Room at the end of the page so the last card can scroll up above the Add button.
    static let addButtonRoom: CGFloat = 64
}

/// "+ Add zikr" or "+ Add dua": stays at the bottom of the screen, above the tab bar, while the list scrolls under it.
struct ListsAddButton: View {
    @Environment(\.palette) private var palette
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) { Text(title) }
            .buttonStyle(.gold)
            .shadow(color: .black.opacity(palette.dark ? 0.35 : 0.12), radius: 12, y: 4)
            .padding(.horizontal, 18)
            .padding(.bottom, ListsLayout.tabBarRoom + 8)
    }
}

// MARK: A short message (Android's Toast)

extension View {
    /// Shows `message` near the bottom for a few seconds, then clears it.
    func listsToast(_ message: Binding<String?>) -> some View { modifier(ListsToast(message: message)) }
}

private struct ListsToast: ViewModifier {
    @Environment(\.palette) private var palette
    @Binding var message: String?

    func body(content: Content) -> some View {
        content.overlay(alignment: .bottom) {
            if let text = message {
                let shape = RoundedRectangle(cornerRadius: 18, style: .continuous)
                Text(text)
                    .font(.system(size: 14.5, weight: .medium))
                    .foregroundStyle(palette.colors.text)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                    .background(shape.fill(palette.colors.card.opacity(palette.dark ? 0.96 : 1)))
                    .overlay(shape.strokeBorder(palette.dark ? .white.opacity(0.14) : palette.colors.divider, lineWidth: 1))
                    .shadow(color: .black.opacity(palette.dark ? 0.4 : 0.12), radius: 14, y: 4)
                    .padding(.horizontal, 32)
                    // Above the Add button.
                    .padding(.bottom, ListsLayout.tabBarRoom + 8 + 50 + 14)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                    .allowsHitTesting(false)
                    .task(id: text) {
                        AccessibilityNotification.Announcement(text).post()
                        try? await Task.sleep(for: .seconds(ListsDebug.toastSeconds))
                        if message == text { message = nil }
                    }
            }
        }
        .animation(.easeOut(duration: 0.25), value: message)
    }
}

// MARK: Forms (Android's AlertDialog with a form)

/// A form in a sheet over the night sky: a title and Cancel on top, the fields, and the main button (with Delete
/// beside it when editing) above the keyboard.
struct ListsFormSheet<Fields: View>: View {
    @EnvironmentObject private var store: Store
    @Environment(\.palette) private var palette
    @Environment(\.dismiss) private var dismiss
    let title: String
    let confirm: String
    var onDelete: (() -> Void)?
    let onConfirm: () -> Void
    @ViewBuilder var fields: Fields

    var body: some View {
        let s = store.language.s
        VStack(spacing: 0) {
            // Cancel on the left, clear of tonight's moon in the top right; the title under it.
            VStack(alignment: .leading, spacing: 12) {
                Button(s.cancel) { dismiss() }
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(palette.bright)
                Text(title)
                    .font(.display(28))
                    .foregroundStyle(palette.colors.text)
                    .accessibilityAddTraits(.isHeader)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 22)
            .padding(.top, 24)
            .padding(.bottom, 10)
            ScrollView {
                VStack(alignment: .leading, spacing: 14) { fields }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 8)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
            HStack(spacing: 10) {
                if let onDelete {
                    Button(s.delete, action: onDelete).buttonStyle(.glass)
                }
                Button(confirm, action: onConfirm).buttonStyle(.gold)
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, 12)
        }
        .background(NightSky(moonDay: Hijri.today(offsetDays: store.hijriOffset).day))
        .presentationDragIndicator(.visible)
        .themed()
    }
}

/// A labelled text field on the form: the label in small grey letters above, the field on a soft rounded box.
/// Arabic fields are in Amiri, right to left. `error` shows under the field.
struct ListsFormField: View {
    @Environment(\.palette) private var palette
    let label: String
    @Binding var text: String
    var hint = ""
    var arabic = false
    /// More than one line: the field grows up to this many lines.
    var lines: ClosedRange<Int>?
    var error: String?
    var focused: FocusState<Bool>.Binding?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(.system(size: 13)).foregroundStyle(palette.colors.secondary)
            field
                .font(arabic ? .arabic(22) : .system(size: 16.5))
                .foregroundStyle(palette.colors.text)
                .tint(palette.colors.accent)
                // In right to left, leading is the right side.
                .multilineTextAlignment(.leading)
                .environment(\.layoutDirection, arabic ? .rightToLeft : .leftToRight)
                .padding(.horizontal, 14)
                .padding(.vertical, arabic ? 6 : 12)
                .frame(minHeight: 48)
                .background(RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(palette.dark ? Color.white.opacity(0.06) : palette.colors.soft))
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(error != nil ? palette.bright : (palette.dark ? .white.opacity(0.10) : .clear), lineWidth: 1))
            if let error {
                Label(error, systemImage: "exclamationmark.circle")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(palette.bright)
            }
        }
    }

    @ViewBuilder private var field: some View {
        let prompt = Text(hint).foregroundStyle(palette.colors.secondary.opacity(0.5))
        if let lines {
            focusable(TextField("", text: $text, prompt: prompt, axis: .vertical).lineLimit(lines))
        } else {
            focusable(TextField("", text: $text, prompt: prompt))
        }
    }

    @ViewBuilder private func focusable(_ view: some View) -> some View {
        if let focused { view.focused(focused) } else { view }
    }
}

/// The hint under a form, in small grey letters.
struct ListsFormNote: View {
    @Environment(\.palette) private var palette
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 13))
            .foregroundStyle(palette.colors.secondary)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 4)
    }
}

// MARK: The share sheet

enum ListsShareSheet {
    /// Shows the iPhone's share sheet for `url` over whatever is on screen. `done` gets the chosen activity when
    /// the sharing finished (nil when cancelled).
    static func present(_ url: URL, done: @escaping (UIActivity.ActivityType?) -> Void) {
        let sheet = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        sheet.completionWithItemsHandler = { type, completed, _, error in
            done(completed && error == nil ? (type ?? UIActivity.ActivityType("")) : nil)
        }
        guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first,
              var top = scene.keyWindow?.rootViewController ?? scene.windows.first?.rootViewController else { return }
        while let presented = top.presentedViewController { top = presented }
        sheet.popoverPresentationController?.sourceView = top.view
        top.present(sheet, animated: true)
    }
}
