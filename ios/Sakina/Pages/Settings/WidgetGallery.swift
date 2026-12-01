import SwiftUI
import WidgetKit

/// Settings → Widgets: how to add a widget, and each of the nine as it looks right now with your own counts and
/// times (Android's list of widgets, which adds one with a tap; an iPhone app can't). The previews are the very
/// faces the widgets draw (Shared/Widgets/); here they only show, their buttons don't count.
struct WidgetGalleryView: View {
    @EnvironmentObject private var store: Store
    @Environment(\.palette) private var palette

    var body: some View {
        let language = store.language
        // Redrawn each minute, so the times left stay current.
        TimelineView(.everyMinute) { timeline in
            let data = WidgetSnapshot(store: store, now: timeline.date)
            PageScroll {
                VStack(alignment: .leading, spacing: 8) {
                    PageTitle(title: language.widgetsTitle)
                    Text(language.widgetsHowTo)
                        .font(.system(size: 15))
                        .foregroundStyle(palette.colors.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                ForEach(kinds) { kind in
                    VStack(alignment: .leading, spacing: 10) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(kind.name(language)).font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(palette.colors.text)
                            Text(kind.about(language)).font(.system(size: 13.5))
                                .foregroundStyle(palette.colors.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        ForEach(kind.families.filter { $0 == .systemSmall || $0 == .systemMedium }, id: \.self) { family in
                            WidgetPreview(kind: kind, family: family, data: data)
                        }
                        CapsLabel(language.widgetSizes(kind), color: palette.colors.secondary, size: 10.5)
                    }
                    .padding(.top, 14)
                }
            }
        }
    }
}

extension WidgetGalleryView {
    /// All nine. For screenshots, `-widgetsFrom prayer` starts the list at one of them (Debug builds only).
    fileprivate var kinds: [WidgetKind] {
        #if DEBUG
        if let first = UserDefaults.standard.string(forKey: "widgetsFrom").flatMap(WidgetKind.init(rawValue:)) {
            return Array(WidgetKind.allCases.drop { $0 != first })
        }
        #endif
        return WidgetKind.allCases
    }
}

/// A widget's face at its Home Screen size, on the widget's own background.
struct WidgetPreview: View {
    @Environment(\.palette) private var palette
    let kind: WidgetKind
    let family: WidgetFamily
    let data: WidgetSnapshot

    /// The sizes on an iPhone 393 points wide (they differ by a few points between iPhones).
    private var size: CGSize {
        family == .systemMedium ? CGSize(width: 338, height: 158) : CGSize(width: 158, height: 158)
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 24, style: .continuous)
        WidgetFace(kind: kind, family: family, data: data)
            .padding(16)
            .frame(width: size.width, height: size.height)
            .background(WidgetBackdrop())
            .clipShape(shape)
            .overlay(shape.strokeBorder(palette.dark ? Color.white.opacity(0.1) : palette.colors.divider, lineWidth: 1))
            .shadow(color: .black.opacity(palette.dark ? 0.3 : 0.08), radius: 10, y: 4)
            .allowsHitTesting(false)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(kind.name(data.language))
    }
}
