import SwiftUI
import WidgetKit

// Sakina's widgets for the Home Screen and the Lock Screen. What each one shows is in Shared/Widgets/ (the app
// draws the same faces in Settings → Widgets); this file only hands them to iOS.

@main
struct SakinaWidgetsBundle: WidgetBundle {
    var body: some Widget {
        ZikrWidget()
        TasbihWidget()
        PrayerWidget()
        TimesWidget()
        DoneWidget()
        AdhkarWidget()
        ProgressWidget()
        WeekWidget()
        StatusWidget()
    }
}

struct ZikrWidget: SakinaWidget { static let kind = WidgetKind.zikr }
struct TasbihWidget: SakinaWidget { static let kind = WidgetKind.tasbih }
struct PrayerWidget: SakinaWidget { static let kind = WidgetKind.prayer }
struct TimesWidget: SakinaWidget { static let kind = WidgetKind.times }
struct DoneWidget: SakinaWidget { static let kind = WidgetKind.done }
struct AdhkarWidget: SakinaWidget { static let kind = WidgetKind.adhkar }
struct ProgressWidget: SakinaWidget { static let kind = WidgetKind.progress }
struct WeekWidget: SakinaWidget { static let kind = WidgetKind.week }
struct StatusWidget: SakinaWidget { static let kind = WidgetKind.status }

/// One of the nine: its name and description in the app's language, its sizes and its face.
protocol SakinaWidget: Widget {
    static var kind: WidgetKind { get }
}

extension SakinaWidget {
    var body: some WidgetConfiguration {
        let language = Store.shared.language
        return StaticConfiguration(kind: Self.kind.rawValue, provider: SakinaProvider()) { entry in
            WidgetView(kind: Self.kind, data: entry.data)
        }
        .configurationDisplayName(Self.kind.name(language))
        .description(Self.kind.about(language))
        .supportedFamilies(Self.kind.families)
    }
}

struct SakinaEntry: TimelineEntry {
    let date: Date
    let data: WidgetSnapshot
}

/// Tells iOS what the widgets show now and at each coming moment they change by themselves (the next prayer,
/// midnight…). When the app or a widget button changes something, the timeline is asked for again.
struct SakinaProvider: TimelineProvider {
    private func entry(_ date: Date) -> SakinaEntry {
        SakinaEntry(date: date, data: WidgetSnapshot(store: .shared, now: date))
    }

    func placeholder(in context: Context) -> SakinaEntry { entry(Date()) }

    func getSnapshot(in context: Context, completion: @escaping (SakinaEntry) -> Void) {
        completion(entry(Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SakinaEntry>) -> Void) {
        let now = Date()
        let dates = [now] + WidgetSnapshot.changeDates(store: .shared, now: now)
        completion(Timeline(entries: dates.map(entry), policy: .atEnd))
    }
}

/// A face on its background, in the theme chosen in the app (light or dark with the phone, for the themes that
/// follow it).
struct WidgetView: View {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.widgetFamily) private var family
    let kind: WidgetKind
    let data: WidgetSnapshot

    var body: some View {
        let palette = Palette(theme: data.theme, systemDark: scheme == .dark)
        WidgetFace(kind: kind, family: family, data: data)
            .environment(\.palette, palette)
            .widgetURL(kind.link(data))
            .containerBackground(for: .widget) {
                WidgetBackdrop().environment(\.palette, palette)
            }
    }
}
