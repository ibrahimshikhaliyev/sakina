import SwiftUI

// The pieces of the Settings page, as on Android (Ui.kt): a section heading with its icon in small gold capitals,
// glass cards of rows split by hairlines, rows with a title and the current value, switches, time pickers, the
// quiet hours editor, the theme swatches and the Still water mark at the foot.

/// A section: its heading, then its rows on one glass card.
struct SettingsSection<Content: View>: View {
    let title: String
    let symbol: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            SettingsHeading(title: title, symbol: symbol)
            SettingsCard { content }
        }
        .padding(.top, 12)
    }
}

/// A section heading: the section's icon and its name in small capitals.
struct SettingsHeading: View {
    @Environment(\.palette) private var palette
    let title: String
    let symbol: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: symbol)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(palette.bright.opacity(0.9))
                .frame(width: 18)
            CapsLabel(title)
        }
        .padding(.leading, 8)
        .accessibilityAddTraits(.isHeader)
    }
}

/// Rows on a glass card, edge to edge (the rows pad themselves).
struct SettingsCard<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) { content }
            .glassCard(padding: 0)
    }
}

/// The thin line between two rows.
struct RowDivider: View {
    @Environment(\.palette) private var palette

    var body: some View {
        Rectangle().fill(palette.hairline).frame(height: 1).padding(.horizontal, 18)
    }
}

/// A short explanation inside a card.
struct RowHint: View {
    @Environment(\.palette) private var palette
    let text: String
    var top: CGFloat = 0
    var bottom: CGFloat = 12

    var body: some View {
        Text(text)
            .font(.system(size: 13))
            .foregroundStyle(palette.colors.secondary)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 18)
            .padding(.top, top)
            .padding(.bottom, bottom)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// A row's title with its value (or explanation) under it.
struct RowTexts: View {
    @Environment(\.palette) private var palette
    let title: String
    var value: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.system(size: 15.5))
                .foregroundStyle(palette.colors.text)
                .fixedSize(horizontal: false, vertical: true)
            if let value, !value.isEmpty {
                Text(value)
                    .font(.system(size: 13.5))
                    .foregroundStyle(palette.colors.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .multilineTextAlignment(.leading)
    }
}

/// A tappable row: the title, its current value under it, and a chevron (or the up-down one of a menu).
struct ValueRow: View {
    @Environment(\.palette) private var palette
    let title: String
    var value: String?
    var chevron = "chevron.right"
    var busy = false

    var body: some View {
        HStack(spacing: 10) {
            RowTexts(title: title, value: value)
            if busy {
                ProgressView().tint(palette.bright)
            } else {
                Image(systemName: chevron)
                    .font(.system(size: 12.5, weight: .semibold))
                    .foregroundStyle(palette.colors.secondary.opacity(0.7))
            }
        }
        .padding(.leading, 18)
        .padding(.trailing, 16)
        .padding(.vertical, 13)
        .contentShape(Rectangle())
    }
}

/// A row that opens a menu of choices, the chosen one ticked (Android's single-choice dialog).
struct ChoiceRow<Value: Hashable>: View {
    let title: String
    let options: [Value]
    @Binding var selection: Value
    var value: String?
    let name: (Value) -> String

    var body: some View {
        Menu {
            Picker(title, selection: $selection) {
                ForEach(options, id: \.self) { option in
                    Text(name(option)).tag(option)
                }
            }
        } label: {
            ValueRow(title: title, value: value ?? name(selection), chevron: "chevron.up.chevron.down")
        }
        .buttonStyle(.plain)
    }
}

/// A switch with its title and an explanation, in the theme's colours.
struct SwitchRow: View {
    @Environment(\.palette) private var palette
    let title: String
    var hint: String?
    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            RowTexts(title: title, value: hint)
        }
        .tint(palette.colors.button)
        .padding(.leading, 18)
        .padding(.trailing, 16)
        .padding(.vertical, 12)
    }
}

/// A time of day (minutes after midnight) with the iPhone's time picker.
struct TimeRow: View {
    @Environment(\.palette) private var palette
    let title: String
    @Binding var minute: Int

    var body: some View {
        HStack(spacing: 10) {
            RowTexts(title: title)
            DatePicker(title, selection: SettingsTime.date(for: $minute), displayedComponents: .hourAndMinute)
                .labelsHidden()
                .tint(palette.colors.accent)
        }
        .padding(.leading, 18)
        .padding(.trailing, 14)
        .padding(.vertical, 8)
    }
}

enum SettingsTime {
    /// A minute of the day as the phone shows times ("21:30" or "9:30 PM").
    static func text(_ minute: Int) -> String {
        Fmt.time(Days.at(Date(), daysAhead: 0, minute: minute))
    }

    /// A minute of the day as today's date at that time, for the time picker.
    static func date(for minute: Binding<Int>) -> Binding<Date> {
        Binding(
            get: { Days.at(Date(), daysAhead: 0, minute: minute.wrappedValue) },
            set: { date in
                let c = Calendar.current.dateComponents([.hour, .minute], from: date)
                minute.wrappedValue = (c.hour ?? 0) * 60 + (c.minute ?? 0)
            })
    }
}

// MARK: Quiet hours

/// The start, end and weekdays of a quiet period (Android's Change hours dialog, here in the card).
struct QuietPeriodEditor: View {
    @Environment(\.palette) private var palette
    let s: Strings
    @Binding var period: QuietPeriod

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            TimeRow(title: s.start, minute: $period.start)
            TimeRow(title: s.end, minute: $period.end)
            VStack(alignment: .leading, spacing: 8) {
                Text(s.daysTitle).font(.system(size: 15.5)).foregroundStyle(palette.colors.text)
                HStack(spacing: 5) {
                    ForEach(0..<7, id: \.self) { day in
                        dayChip(day)
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 6)
            .padding(.bottom, 14)
        }
    }

    private func dayChip(_ day: Int) -> some View {
        let on = period.isDayOn(day)
        let shape = RoundedRectangle(cornerRadius: 11, style: .continuous)
        return Button {
            period = SettingsLogic.toggling(day, in: period)
        } label: {
            Text(s.weekdaysShort[day])
                .font(.system(size: 12.5, weight: .bold))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .foregroundStyle(on ? palette.bright : palette.colors.secondary)
                .frame(maxWidth: .infinity, minHeight: 36)
                .background {
                    if on {
                        shape.fill(palette.colors.accent.opacity(palette.dark ? 0.16 : 0.12))
                            .overlay(shape.strokeBorder(palette.bright.opacity(0.55), lineWidth: 1))
                    } else {
                        shape.strokeBorder(palette.hairline, lineWidth: 1)
                    }
                }
                .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(s.weekdaysShort[day])
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}

// MARK: Appearance

/// A circle in a theme's colours with its name (as Android's themeSwatch): the theme's card colour outside, its
/// fill colour inside, a dot of its buttons (gold where they're the fill colour); the chosen one has a ring.
struct ThemeSwatch: View {
    @Environment(\.palette) private var palette
    let theme: AppTheme
    let language: TranslationLanguage
    let selected: Bool

    var body: some View {
        // Light themes as they look now (dark too while an always-dark theme is on), as on Android.
        let colors = theme.colors(dark: theme.alwaysDark || palette.dark)
        VStack(spacing: 8) {
            ZStack {
                Circle().fill(colors.card)
                Circle().strokeBorder(selected ? palette.colors.accent : palette.hairline, lineWidth: selected ? 3 : 1)
                Circle().fill(colors.fill).padding(13)
                Circle().fill(colors.button != colors.fill ? colors.button : colors.gold)
                    .frame(width: 8, height: 8)
                    .offset(x: 11, y: -11)
            }
            .frame(width: 56, height: 56)
            .shadow(color: selected && palette.dark ? palette.colors.accent.opacity(0.35) : .clear, radius: 8)
            Text(theme.displayName(language))
                .font(.system(size: 13.5, weight: selected ? .bold : .regular))
                .foregroundStyle(selected ? palette.bright : palette.colors.text)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }
}

// MARK: The mark

/// "Still water": a crescent over calm water and its reflection, on the 108-unit icon grid (Brand.swift on the Mac,
/// ic_launcher_monochrome on Android), fitted into the frame.
struct SakinaMark: Shape {
    func path(in rect: CGRect) -> Path {
        let k = min(rect.width, rect.height) / 108
        let origin = CGPoint(x: rect.midX - 54 * k, y: rect.midY - 54 * k)
        // At scale 1 around the grid's centre the mark sits 6 units higher than in the Mac's icon.
        func place(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: origin.x + x * k, y: origin.y + (y - 6) * k) }
        var path = Path()

        // The crescent: the edge of the outer circle that lies outside the inner one, then back along the inner one.
        let o = CGPoint(x: 54, y: 44), outer: CGFloat = 13.5
        let i = CGPoint(x: 59.5, y: 39.5), inner: CGFloat = 11.5
        let d = hypot(i.x - o.x, i.y - o.y)
        let towardInner = atan2(i.y - o.y, i.x - o.x)
        let half = acos((d * d + outer * outer - inner * inner) / (2 * d) / outer)
        let steps = 72
        for n in 0...steps {
            let a = towardInner + half + (2 * .pi - 2 * half) * CGFloat(n) / CGFloat(steps)
            let p = place(o.x + outer * cos(a), o.y + outer * sin(a))
            n == 0 ? path.move(to: p) : path.addLine(to: p)
        }
        let first = towardInner + half, last = towardInner - half
        var from = atan2(o.y + outer * sin(last) - i.y, o.x + outer * cos(last) - i.x)
        let to = atan2(o.y + outer * sin(first) - i.y, o.x + outer * cos(first) - i.x)
        while from < to { from += 2 * .pi }
        for n in 1...steps {
            let a = from + (to - from) * CGFloat(n) / CGFloat(steps)
            path.addLine(to: place(i.x + inner * cos(a), i.y + inner * sin(a)))
        }
        path.closeSubpath()

        // The reflection: three lines with round ends, shorter as they go down.
        let w: CGFloat = 3.1
        for (y, length) in [(66.0, 25.0), (73.0, 13.0), (79.5, 6.5)] as [(CGFloat, CGFloat)] {
            let left = place(54 - length, y), right = place(54 + length, y)
            path.addRoundedRect(in: CGRect(x: left.x - w * k / 2, y: left.y - w * k / 2,
                                           width: right.x - left.x + w * k, height: w * k),
                                cornerSize: CGSize(width: w * k / 2, height: w * k / 2))
        }
        return path
    }
}
