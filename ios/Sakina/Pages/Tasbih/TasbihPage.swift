import SwiftUI
import UIKit

/// The Tasbih tab, as on Android (TasbihPage.kt): tap anywhere below the choices to count, and a ring of 33 beads
/// turns one bead per count. "After namaz" runs 33 · 33 · 34 (SubhanAllah or Allahu Akbar first); "Free count"
/// counts up to a target of your choice, or without one. Every count also counts towards today, and −1 takes it
/// back; Reset starts again without taking anything back.
///
/// The count stays while other tabs are open or the app is in the background, and comes back if iOS closes the app
/// meanwhile (scene storage, like Android's saved state); closing the app yourself starts afresh. The screen stays
/// on while the tab is open. The volume buttons can't count on iPhone.
struct TasbihPage: View {
    @EnvironmentObject private var store: Store
    @EnvironmentObject private var router: AppRouter
    @Environment(\.palette) private var palette
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @SceneStorage("tasbih.counter") private var counter = TasbihCounter()
    /// Bumped to swell the number (each count) or the whole ring (a part done).
    @State private var numberPop = 0
    @State private var ringPop = 0
    @State private var burst: TasbihBurst?

    /// The free count's arabic: "Remember Allah with much remembrance" (al-Ahzab 33:41).
    private static let freeArabic = "اذْكُرُوا اللَّهَ ذِكْرًا كَثِيرًا"
    private static let freeTransliteration = "Udhkurullaha dhikran kathira"
    /// The turn of the ring and everything that changes with a count (Android: 420 ms, a quick start).
    private static let turn = Animation.timingCurve(0.2, 0.9, 0.25, 1, duration: 0.42)

    private var s: Strings { store.language.s }

    private var steps: [TasbihStep] { steps(free: counter.free) }

    private func steps(free: Bool) -> [TasbihStep] {
        free ? TasbihStep.free(target: store.tasbihFreeTarget) : TasbihStep.afterNamaz(akbarFirst: store.tasbihAkbarFirst)
    }

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(spacing: 0) {
                    choices
                    counterArea(ring: ringSize(proxy.size.height))
                }
                // At least the screen's height, so the buttons sit above the tab bar and the whole page counts.
                .frame(minHeight: proxy.size.height, idealHeight: proxy.size.height, alignment: .top)
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)
        }
        .background(NightSky(moonDay: Hijri.today(offsetDays: store.hijriOffset).day))
        .onAppear {
            TasbihHaptics.prepare()
            keepAwake()
            #if DEBUG
            applyLaunchOptions()
            #endif
        }
        .onChange(of: router.tab) { _, _ in keepAwake() }
        .onChange(of: scenePhase) { _, _ in keepAwake() }
    }

    /// The ring's size: Android's 296 pt, smaller on short screens so the page still fits.
    private func ringSize(_ height: CGFloat) -> CGFloat {
        min(296, max(216, height - 450))
    }

    // MARK: The title and the choices

    private var choices: some View {
        VStack(spacing: 0) {
            PageTitle(title: s.tasbih)
            TasbihModePicker(titles: [s.afterNamaz, s.freeCount], selected: counter.free ? 1 : 0) { i in
                counter = TasbihCounter(free: i == 1)
            }
            .padding(.top, 14)
            optionMenu
                .padding(.top, 4)
        }
        .padding(.horizontal, 18)
        .padding(.top, 12)
    }

    /// "SubhanAllah first (33 · 33 · 34) ›" or "Target: 33 ›": a menu of the choices; picking one starts again.
    private var optionMenu: some View {
        let target = store.tasbihFreeTarget
        let title = counter.free ? "\(s.target): \(target == 0 ? s.noTarget : "\(target)")"
            : (store.tasbihAkbarFirst ? s.akbarFirst : s.subhanFirst)
        return Menu {
            if counter.free {
                Section(s.target) {
                    Picker(s.target, selection: Binding(get: { store.tasbihFreeTarget }, set: { value in
                        store.tasbihFreeTarget = value
                        counter = TasbihCounter(free: true)
                    })) {
                        ForEach(TasbihStep.freeTargets, id: \.self) { t in
                            Text(t == 0 ? s.noTarget : "\(t)").tag(t)
                        }
                    }
                }
            } else {
                Section(s.order) {
                    Picker(s.order, selection: Binding(get: { store.tasbihAkbarFirst }, set: { value in
                        store.tasbihAkbarFirst = value
                        counter = TasbihCounter(free: false)
                    })) {
                        Text(s.subhanFirst).tag(false)
                        Text(s.akbarFirst).tag(true)
                    }
                }
            }
        } label: {
            Text("\(title)  ›")
                .font(.system(size: 13.5, weight: .medium))
                .foregroundStyle(palette.bright)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, 12)
                .frame(maxWidth: .infinity, minHeight: 40)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(counter.free ? s.target : s.order)
        .accessibilityValue(title)
    }

    // MARK: Counting: the parts, the ring, the words and the buttons

    private func counterArea(ring: CGFloat) -> some View {
        let all = steps
        let current = counter.current(all)
        return VStack(spacing: 0) {
            progress(all, current)
                .padding(.top, 2)
            ringView(all, current, size: ring)
                .padding(.top, 4)
            words(current)
            Spacer(minLength: 14)
            controls
                .padding(.top, 2)
        }
        .padding(.horizontal, 18)
        .padding(.bottom, 82) // the floating tab bar
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
        .onTapGesture { tap() }
    }

    /// After namaz: the three parts with a thin bar each, the current one named. Free count: "12 of 33" or the round.
    @ViewBuilder private func progress(_ all: [TasbihStep], _ current: TasbihStep) -> some View {
        if all.count > 1 {
            HStack(alignment: .top, spacing: 8) {
                ForEach(all.indices, id: \.self) { i in
                    let step = all[i]
                    let done = counter.finished || i < counter.step
                    let on = !counter.finished && i == counter.step
                    VStack(spacing: 7) {
                        ThinBar(fraction: done ? 1 : on ? Double(counter.count) / Double(step.target) : 0, height: 3)
                        Text((on ? "\(step.zikr?.transliteration ?? "") · \(step.target)" : "\(step.target)").uppercased())
                            .font(.system(size: 10.5, weight: .bold))
                            .tracking(0.7)
                            .foregroundStyle(done || on ? palette.bright : palette.colors.secondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(all.map { "\($0.zikr?.transliteration ?? "") \($0.target)" }.joined(separator: ", "))
            .accessibilityValue(s.ofGoal(counter.finished ? all.count : counter.step + 1, goal: all.count))
        } else {
            let target = current.target
            Text(target > 0 ? s.ofGoal(counter.count, goal: target) : s.round(counter.count / TasbihStep.beads + 1))
                .font(.system(size: 12.5, weight: .bold))
                .foregroundStyle(palette.colors.secondary)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 22)
        }
    }

    private func ringView(_ all: [TasbihStep], _ current: TasbihStep, size: CGFloat) -> some View {
        let scale = size / 296
        let target = current.target
        let finished = counter.finished
        let numberColor = palette.dark ? palette.colors.text.mix(palette.tasbihGold, 0.35) : palette.colors.text
        return ZStack {
            TasbihBeadRing(shown: Double(counter.beads), glow: counter.glow(all), position: counter.beads,
                           lit: counter.lit, done: finished)
            VStack(spacing: 4) {
                Text(finished ? s.mashaAllah : "\(counter.count)")
                    .font(.display((finished ? 38 : counter.count >= 1000 ? 62 : 88) * scale))
                    .foregroundStyle(numberColor)
                    .shadow(color: palette.dark ? palette.colors.accent.opacity(0.45) : .clear, radius: 12)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .contentTransition(.identity)
                    .keyframeAnimator(initialValue: 1.0, trigger: numberPop) { content, value in
                        content.scaleEffect(value)
                    } keyframes: { _ in
                        CubicKeyframe(1.05, duration: 0.09)
                        SpringKeyframe(1.0, duration: 0.22, spring: .bouncy)
                    }
                Text(finished ? all.map { "\($0.target)" }.joined(separator: " · ") : target > 0 ? "/ \(target)" : s.counted)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(palette.colors.secondary)
                    .contentTransition(.identity)
            }
            .padding(.horizontal, 40 * scale)
        }
        .frame(width: size, height: size)
        .keyframeAnimator(initialValue: 1.0, trigger: ringPop) { content, value in
            content.scaleEffect(value)
        } keyframes: { _ in
            CubicKeyframe(1.04, duration: 0.09)
            SpringKeyframe(1.0, duration: 0.22, spring: .bouncy)
        }
        .overlay {
            if let burst { TasbihSparkles(burst: burst).id(burst.id) }
        }
        .frame(maxWidth: .infinity)
        // For VoiceOver: the ring is the counter.
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(s.countOne)
        .accessibilityValue(finished ? "\(s.mashaAllah). \(s.tasbihComplete)"
            : "\(target > 0 ? s.ofGoal(counter.count, goal: target) : "\(counter.count)"), \(current.zikr?.transliteration ?? Self.freeTransliteration)")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { tap() }
    }

    /// The words being said: Arabic, transliteration, meaning. A new part's words come in from a little below.
    private func words(_ current: TasbihStep) -> some View {
        let zikr = current.zikr
        let arabicColor = palette.dark ? palette.colors.text.mix(palette.colors.accent, 0.12) : palette.colors.text
        return ZStack {
            VStack(spacing: 2) {
                ArabicText(zikr?.arabic ?? Self.freeArabic, size: 34, color: arabicColor)
                Text(zikr?.transliteration ?? Self.freeTransliteration)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(palette.colors.text)
                Text(zikr?.meaning(store.language) ?? Self.keepingReferenceTogether(s.freeVerseMeaning))
                    .font(.system(size: 13.5))
                    .foregroundStyle(palette.colors.secondary)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
            .id(counter.free ? -1 : counter.step)
            .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 8)), removal: .opacity))
        }
    }

    /// "… (Al-Ahzab 33:41)" with the reference on one line when it wraps.
    private static func keepingReferenceTogether(_ text: String) -> String {
        guard let open = text.lastIndex(of: "(") else { return text }
        let reference = text[open...].replacingOccurrences(of: " ", with: "\u{00A0}")
            .replacingOccurrences(of: "-", with: "\u{2011}") // a hyphen that doesn't break
        return String(text[..<open]) + reference
    }

    private var controls: some View {
        HStack(spacing: 8) {
            Button(action: undo) {
                Image(systemName: "arrow.uturn.backward")
            }
            .buttonStyle(TasbihCircleButtonStyle())
            .accessibilityLabel(s.undoOne)
            Text(counter.finished ? s.tasbihComplete : store.language.tasbihTapHint)
                .font(.system(size: 12.5, weight: .bold))
                .foregroundStyle(counter.finished ? palette.bright : palette.colors.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
            Button(action: reset) {
                Image(systemName: "arrow.counterclockwise")
            }
            .buttonStyle(TasbihCircleButtonStyle(glow: counter.finished))
            .accessibilityLabel(s.reset)
        }
    }

    // MARK: Actions

    /// Counts one (and one towards today), turns the ring, and buzzes; a part done swells the ring with sparkles.
    /// After finishing, a tap starts again.
    private func tap() {
        var next = counter
        let result = next.tap(steps)
        if result == .restarted {
            counter = next
            return
        }
        store.recordDone()
        TasbihHaptics.play(result)
        withAnimation(reduceMotion ? nil : Self.turn) { counter = next }
        guard !reduceMotion else { return }
        if result == .stepDone || result == .finished {
            ringPop += 1
            let sparkles = TasbihBurst(gold: result == .finished)
            burst = sparkles
            DispatchQueue.main.asyncAfter(deadline: .now() + TasbihBurst.duration + 0.1) {
                if burst?.id == sparkles.id { burst = nil }
            }
        } else {
            numberPop += 1
        }
    }

    /// −1: takes back the last count, from today's count too.
    private func undo() {
        var next = counter
        if next.undo(steps) { store.undoDone() }
        withAnimation(reduceMotion ? nil : Self.turn) { counter = next }
    }

    private func reset() {
        counter.reset()
    }

    /// The screen stays on while counting here (Android's keepsScreenOn). The Adhkar tab keeps it on as well.
    private func keepAwake() {
        if router.tab == .tasbih && scenePhase == .active {
            UIApplication.shared.isIdleTimerDisabled = true
        } else if router.tab != .adhkar {
            UIApplication.shared.isIdleTimerDisabled = false
        }
    }

    #if DEBUG
    private func applyLaunchOptions() {
        let (state, taps) = TasbihLaunchOptions.take(store: store)
        guard var next = state else { return }
        for _ in 0..<taps {
            if next.tap(steps(free: next.free)) != .restarted { store.recordDone() }
        }
        counter = next
    }
    #endif
}
