import AppKit
import SwiftUI

// MARK: - Model

@MainActor
final class ReminderModel: ObservableObject {
    @Published var zikr: Zikr = ZikrLibrary.builtIn[0]
    /// A short virtue under the meaning, or nil ("Show virtues" off).
    @Published var virtue: Virtue?
    @Published var todayCount = 0
    @Published var goal = 100
    @Published var completed = false
    @Published var language: TranslationLanguage = .english
    /// Shortcut shown on the Done button, e.g. "⌃⌥D". Empty when there's none.
    @Published var shortcutHint = ""
    /// Mindful Done: when Done starts to work. Nil = it works now (or Mindful Done is off).
    @Published var readyAt: Date?

    /// Reduce Motion is on: only fades (no sliding, spinning, drawing or drifting).
    @Published var reduceMotion = false
    /// The Arabic fades in just after the card arrives.
    @Published var arabicShown = true
    /// Done: the checkmark draws itself (0 → 1) and the gold dots drift out (0 → 1).
    @Published var checkDrawn: CGFloat = 0
    @Published var burst: CGFloat = 0
    /// Daily goal reached by this Done: the gold glow (0 → 1 → 0) and the band of light (0 → 1).
    @Published var glow: Double = 0
    @Published var sweep: CGFloat = 0
    var cornerRadius: CGFloat = 18

    /// How long Mindful Done keeps Done unavailable after a card appears, in seconds.
    static let mindfulHold: TimeInterval = 2

    /// False during Mindful Done's first 2 seconds. Checked for clicks and the keyboard shortcut alike.
    func isReady(at now: Date = Date()) -> Bool {
        readyAt.map { now >= $0 } ?? true
    }
}

/// How a card went away. Only `skipped` counts towards "Remind less when I'm busy".
enum CardOutcome {
    case done
    /// Closed with ×.
    case skipped
    /// Closed by the app, e.g. because you chose Pause.
    case dismissed
}

// MARK: - Controller

/// Shows the notification-style card in the top-right corner of the screen.
@MainActor
final class ReminderController {
    /// Called after the card has gone away.
    var onFinished: ((CardOutcome) -> Void)?
    private(set) var isShowing = false

    private let model = ReminderModel()
    private var panel: ReminderPanel?
    private var hosting: ClickableHostingView<ReminderView>?
    private var lastZikr: Zikr?
    private var lastVirtueKey: String?
    private var isHiding = false
    private var holdTask: Task<Void, Never>?
    /// Counts cards, so a delayed step of an old card (e.g. the Arabic fading in) can't touch a new one.
    private var generation = 0

    private let hotKey = GlobalHotKey()

    private let width: CGFloat = 360
    private let margin: CGFloat = 14
    private let slide: CGFloat = 40

    init() {
        hotKey.onPress = { [weak self] in self?.done() }
    }

    /// `special` is today's special zikr (takbir, the Arafah dua, the 'afw dua) with its virtue, or nil; when given,
    /// about half of the cards show it.
    func show(todayCount: Int, goal: Int, playSound: Bool, language: TranslationLanguage, shortcut: DoneShortcut,
              mindfulDone: Bool, showVirtues: Bool, special: (zikr: Zikr, virtue: Virtue)?) {
        guard !isShowing else { return }
        isShowing = true
        isHiding = false
        generation += 1
        let card = generation

        // The shortcut is only taken while the card is on screen.
        model.shortcutHint = hotKey.register(shortcut) ? shortcut.symbol : ""

        let zikr = ZikrLibrary.pick(from: Store.shared.activeZikrs, excluding: lastZikr,
                                    fridaySalawat: Store.shared.fridaySalawat, special: special?.zikr)
        lastZikr = zikr
        var virtue: Virtue?
        if showVirtues {
            virtue = zikr.id == special?.zikr.id ? special?.virtue
                : Virtues.pick(zikrID: zikr.id, lastKey: lastVirtueKey)
            lastVirtueKey = virtue.map(Virtues.key)
        }
        let reduceMotion = CardPanel.reduceMotion

        // A fresh card: no leftovers from the last one's Done animation.
        var still = Transaction()
        still.disablesAnimations = true
        withTransaction(still) {
            model.zikr = zikr
            model.virtue = virtue
            model.todayCount = todayCount
            model.goal = goal
            model.completed = false
            model.language = language
            model.reduceMotion = reduceMotion
            model.arabicShown = false
            model.checkDrawn = 0
            model.burst = 0
            model.glow = 0
            model.sweep = 0
            model.cornerRadius = CardPanel.cornerRadius
        }
        startHold(mindfulDone)

        let panel = self.panel ?? makePanel()
        self.panel = panel
        hosting?.rootView = makeView()

        // Measure with a throwaway view so the real one never fights its frame.
        let height = ceil(NSHostingView(rootView: makeView()).fittingSize.height)
        let target = targetFrame(size: NSSize(width: width, height: height))
        CardPanel.present(panel, at: target, from: CGVector(dx: slide, dy: 0), reduceMotion: reduceMotion)

        // The Arabic follows a moment later, softly.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
            MainActor.assumeIsolated {
                guard let self, self.generation == card else { return }
                withAnimation(.easeOut(duration: 0.7)) { self.model.arabicShown = true }
            }
        }

        if playSound { NSSound(named: "Glass")?.play() }
    }

    /// Switches the Done shortcut. Returns false if it can't be used (e.g. another app already uses it).
    func changeShortcut(to shortcut: DoneShortcut) -> Bool {
        let ok = hotKey.register(shortcut)
        if isShowing && !isHiding && !model.completed {
            model.shortcutHint = ok ? shortcut.symbol : ""
        } else {
            hotKey.unregister() // that was only a test; it's registered again when the next card shows
        }
        return ok
    }

    /// Closes the card without counting it, e.g. when you pause reminders.
    func dismiss() {
        guard isShowing, !model.completed else { return }
        hide(.dismissed)
    }

    /// The × button.
    private func skip() {
        guard isShowing, !model.completed else { return }
        hide(.skipped)
    }

    /// Mindful Done: Done only works once `ReminderModel.mindfulHold` seconds have passed.
    /// The button shows the countdown by filling up; `readyAt` going back to nil swaps in the normal button.
    private func startHold(_ on: Bool) {
        holdTask?.cancel()
        holdTask = nil
        guard on else {
            model.readyAt = nil
            return
        }
        let readyAt = Date().addingTimeInterval(ReminderModel.mindfulHold)
        model.readyAt = readyAt
        holdTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(ReminderModel.mindfulHold * 1_000_000_000))
            guard !Task.isCancelled, let self, self.model.readyAt == readyAt else { return }
            self.model.readyAt = nil
        }
    }

    /// Counts the zikr, then: the checkmark draws itself, a few gold dots drift out, today's count ticks up, and —
    /// if this one reached the daily goal — a short gold glow passes over the card. Then the card fades away.
    private func done() {
        // During Mindful Done's 2 seconds, a click can't happen (the button is disabled) and the
        // keyboard shortcut is ignored: it stays registered, so the key press doesn't leak into
        // the app you're typing in, but it does nothing. Press it again once the button is full.
        guard isShowing, !model.completed, model.isReady() else { return }
        let before = Store.shared.todayCount
        let count = Store.shared.recordDone()
        let reachedGoal = before < model.goal && count >= model.goal
        let reduceMotion = model.reduceMotion
        let card = generation

        withAnimation(.easeOut(duration: 0.25)) {
            model.completed = true
            model.todayCount = count
        }
        if reduceMotion {
            model.checkDrawn = 1 // it simply fades in with the rest
        } else {
            withAnimation(.easeOut(duration: 0.4).delay(0.1)) { model.checkDrawn = 1 }
            withAnimation(.easeOut(duration: 0.9).delay(0.25)) { model.burst = 1 }
        }
        if reachedGoal {
            withAnimation(.easeOut(duration: 0.45)) { model.glow = 1 }
            if !reduceMotion { withAnimation(.easeInOut(duration: 1.2)) { model.sweep = 1 } }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) { [weak self] in
                MainActor.assumeIsolated {
                    guard let self, self.generation == card else { return }
                    withAnimation(.easeIn(duration: 0.8)) { self.model.glow = 0 }
                }
            }
        }
        let linger = reachedGoal ? 1.7 : 1.15
        Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(linger * 1_000_000_000))
            guard let self, self.generation == card else { return }
            self.hide(.done)
        }
    }

    private func hide(_ outcome: CardOutcome) {
        guard let panel, isShowing, !isHiding else { return }
        isHiding = true
        hotKey.unregister() // give the key combination back to other apps
        // After Done the card just fades; skipping slides it away as before. Reduce Motion: always just a fade.
        let offset = outcome == .done || model.reduceMotion ? CGVector.zero : CGVector(dx: slide, dy: 0)
        CardPanel.dismiss(panel, by: offset, duration: outcome == .done ? 0.4 : 0.25) { [weak self] in
            self?.isHiding = false
            self?.isShowing = false
            self?.onFinished?(outcome)
        }
    }

    private func makeView() -> ReminderView {
        ReminderView(model: model,
                     onDone: { [weak self] in self?.done() },
                     onSkip: { [weak self] in self?.skip() })
    }

    private func targetFrame(size: NSSize) -> NSRect {
        let visible = CardPanel.activeScreen().visibleFrame
        return NSRect(x: visible.maxX - size.width - margin,
                      y: visible.maxY - size.height - margin,
                      width: size.width, height: size.height)
    }

    private func makePanel() -> ReminderPanel {
        let hosting = ClickableHostingView(rootView: makeView())
        self.hosting = hosting
        return CardPanel.make(width: width, hosting: hosting)
    }
}

// MARK: - View

struct ReminderView: View {
    @ObservedObject var model: ReminderModel
    var onDone: () -> Void
    var onSkip: () -> Void

    var body: some View {
        let s = model.language.strings
        VStack(spacing: 12) {
            HStack(spacing: 6) {
                Image(systemName: "moon.stars.fill")
                    .foregroundStyle(Theme.accent)
                Text(s.cardTitle)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.secondary)
                Spacer(minLength: 8)
                Button(action: onSkip) {
                    Image(systemName: "xmark")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(Theme.secondary)
                        .frame(width: 20, height: 20)
                        .background(Circle().fill(Theme.text.opacity(0.07)))
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .help(s.skipHelp)
                .opacity(model.completed ? 0 : 1)
            }

            // Any of these can be empty for a zikr you added; empty lines are left out.
            VStack(spacing: 4) {
                if !model.zikr.arabic.isEmpty {
                    Text(model.zikr.arabic)
                        .font(.system(size: 30, weight: .medium))
                        .foregroundStyle(Theme.text)
                        .lineLimit(3)
                        .minimumScaleFactor(0.6)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.vertical, 2)
                        .opacity(model.arabicShown ? 1 : 0)
                        .offset(y: model.arabicShown || model.reduceMotion ? 0 : 3)
                        .background { StarBackdrop(spinning: !model.reduceMotion) }
                }
                if !model.zikr.transliteration.isEmpty {
                    Text(model.zikr.transliteration)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Theme.text)
                        .fixedSize(horizontal: false, vertical: true)
                }
                let meaning = model.zikr.meaning(in: model.language)
                if !meaning.isEmpty {
                    Text(meaning)
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let virtue = model.virtue {
                    VirtueText(virtue: virtue, language: model.language)
                        .padding(.top, 6)
                }
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)

            HStack {
                Label {
                    Text(s.todayProgress(model.todayCount, goal: model.goal))
                        .foregroundStyle(Theme.secondary)
                        .contentTransition(.numericText())
                } icon: {
                    // Gold, sparingly: only once today's goal is reached.
                    Image(systemName: "sparkles")
                        .foregroundStyle(model.todayCount >= model.goal ? Theme.gold : Theme.secondary)
                }
                .font(.system(size: 12, weight: .medium))
                Spacer()
                // Both stay in place and cross-fade, so the checkmark's drawing can be animated.
                ZStack(alignment: .trailing) {
                    doneButton(s)
                        .opacity(model.completed ? 0 : 1)
                        .allowsHitTesting(!model.completed)
                    doneMark(s)
                        .opacity(model.completed ? 1 : 0)
                        .accessibilityHidden(!model.completed)
                }
            }
        }
        .padding(16)
        .frame(width: 360)
        .background(CardBackground(cornerRadius: model.cornerRadius))
        .overlay(GoalShimmer(glow: model.glow, sweep: model.sweep, cornerRadius: model.cornerRadius,
                             reduceMotion: model.reduceMotion))
    }

    /// After Done: a filled circle whose checkmark draws itself, with a few gold dots drifting out from behind it.
    private func doneMark(_ s: Strings) -> some View {
        HStack(spacing: 7) {
            ZStack {
                if !model.reduceMotion {
                    GoldDots(progress: model.burst)
                }
                Circle()
                    .fill(Theme.primary)
                    .frame(width: 22, height: 22)
                CheckmarkShape()
                    .trim(from: 0, to: model.checkDrawn)
                    .stroke(Color.white, style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round))
                    .frame(width: 22, height: 22)
            }
            Text(s.doneLabel)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.accent)
        }
        .frame(height: 30)
        .padding(.trailing, 6)
    }

    /// With Mindful Done, the button fills up over 2 seconds and is disabled until it's full.
    @ViewBuilder
    private func doneButton(_ s: Strings) -> some View {
        if let readyAt = model.readyAt {
            TimelineView(.animation) { context in
                let left = readyAt.timeIntervalSince(context.date) / ReminderModel.mindfulHold
                pill(s, progress: 1 - min(max(left, 0), 1))
                    .disabled(true)
            }
        } else {
            pill(s, progress: 1)
        }
    }

    private func pill(_ s: Strings, progress: Double) -> some View {
        Button(action: onDone) {
            HStack(spacing: 8) {
                Text(s.doneLabel)
                if !model.shortcutHint.isEmpty {
                    Text(model.shortcutHint)
                        .font(.system(size: 12, weight: .medium))
                        .opacity(0.75)
                }
            }
        }
        .buttonStyle(PillButtonStyle(progress: progress))
    }
}

/// A virtue in small secondary text, with its source after a dash: “…” — Muslim 2698.
struct VirtueText: View {
    let virtue: Virtue
    let language: TranslationLanguage

    /// Sources up to this long never break across lines ("Муслим, 2698" stays whole); longer ones may.
    static let unbreakableSource = 32

    /// The text after the virtue: a dash glued to the source by a no-break space, so a line never ends with the
    /// dash, and a short source with no-break spaces and hyphens inside, so "Ат-Таляк 65:3" never splits.
    static func sourceSuffix(_ source: String) -> String {
        let glued = source.count <= unbreakableSource
            ? source.replacingOccurrences(of: " ", with: "\u{00A0}").replacingOccurrences(of: "-", with: "\u{2011}")
            : source
        return " —\u{00A0}" + glued
    }

    var body: some View {
        var line = AttributedString(virtue.text(language))
        var source = AttributedString(Self.sourceSuffix(virtue.source.text(language)))
        source.foregroundColor = Theme.secondary.opacity(0.8)
        line.append(source)
        return Text(line)
            .font(.system(size: 11))
            .foregroundStyle(Theme.secondary)
            .lineSpacing(1.5)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// A solid theme-coloured button that looks the same whether or not the window is focused.
///
/// `progress` below 1 is Mindful Done's countdown: the button starts soft with accent text,
/// and the solid fill with white text fills it from the left. The text is readable all the way.
struct PillButtonStyle: ButtonStyle {
    /// 0…1. 1 = a normal, solid button.
    var progress: Double = 1

    func makeBody(configuration: Configuration) -> some View {
        ZStack {
            if progress < 1 {
                pill(configuration.label, text: Theme.accent, fill: Theme.soft)
            }
            pill(configuration.label, text: .white, fill: Theme.primary.opacity(configuration.isPressed ? 0.75 : 1))
                .mask {
                    GeometryReader { geometry in
                        Rectangle().frame(width: geometry.size.width * min(max(progress, 0), 1))
                    }
                }
        }
        .contentShape(Capsule())
    }

    private func pill(_ label: Configuration.Label, text: Color, fill: Color) -> some View {
        label
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(text)
            .padding(.horizontal, 24)
            .frame(height: 30)
            .background(Capsule().fill(fill))
    }
}
