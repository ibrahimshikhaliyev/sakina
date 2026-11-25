import SwiftUI

/// The adhkar one by one, like stories (Android's AdhkarPage one by one, SwipeCard and Segments): the progress
/// segments, the dhikr's card on a little stack, and ‹ count › under it.
/// Tap the card (or the count) for one more; after the last repetition it moves on by itself after a moment.
/// Swipe the card for the next or previous dhikr; it leans as it's dragged and flies off when let go far enough.
struct AdhkarReader<Header: View>: View {
    @EnvironmentObject private var store: Store
    @EnvironmentObject private var router: AppRouter
    @Environment(\.palette) private var palette
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let round: AdhkarRound
    @Binding var index: Int
    /// The page's header, given "3 / 12" (nil for a list of one).
    @ViewBuilder let header: (String?) -> Header

    /// The card's own motion: dragged, or flying off.
    @State private var cardX: CGFloat = 0
    @State private var cardTilt: Double = 0
    @State private var cardOpacity: Double = 1
    @State private var cardWidth: CGFloat = 340
    /// nil until a drag shows its direction; true when it's sideways (a swipe), false when it's a scroll.
    @State private var swiping: Bool?
    /// A card is flying off: taps wait for the next one.
    @State private var flying = false
    /// Each new card comes in from the side it's coming from.
    @State private var entrance = 0
    @State private var entranceDirection = 1
    /// Moving on by itself after the last repetition; a tap meanwhile moves on at once.
    @State private var advance: Task<Void, Never>?
    @State private var counted = 0
    @State private var sparkles = 0
    @State private var sparklesGold = false

    private var list: [Dhikr] { round.list }
    private var current: Int { min(max(index, 0), list.count - 1) }
    private var s: Strings { store.language.s }
    private var language: TranslationLanguage { store.language }

    var body: some View {
        VStack(spacing: 0) {
            header(list.count > 1 ? "\(current + 1) / \(list.count)" : nil)
            if list.count > 1 {
                AdhkarProgressSegments(fills: list.map(round.fill), current: current) { i in
                    if i != current { go(i, direction: i > current ? 1 : -1) }
                }
                .frame(height: 14)
                .padding(.top, 14)
                .accessibilityElement()
                .accessibilityLabel(round.name(s))
                .accessibilityValue("\(round.doneCount) / \(list.count)")
            }
            stack.padding(.top, 14)
            controls.padding(.top, 12)
            hint.padding(.top, 10)
        }
        .padding(.horizontal, 18)
        .padding(.top, 12)
        .padding(.bottom, 80) // the floating tab bar
        .background(NightSky(moonDay: Hijri.today(offsetDays: store.hijriOffset).day))
        .onDisappear { cancelAdvance() }
        .onChange(of: router.tab) { _, tab in if tab != .adhkar { cancelAdvance() } }
    }

    // MARK: The card

    /// The card, with two faint cards behind it like a stack.
    private var stack: some View {
        ZStack(alignment: .top) {
            GlassBackground(cornerRadius: 28).opacity(0.35)
                .padding(.horizontal, 22).padding(.top, 22)
            GlassBackground(cornerRadius: 28).opacity(0.6)
                .padding(.horizontal, 11).padding(.top, 11).padding(.bottom, 6)
            card.padding(.bottom, 12)
        }
        .frame(maxHeight: .infinity)
    }

    private var card: some View {
        let dhikr = list[current]
        let shape = RoundedRectangle(cornerRadius: 28, style: .continuous)
        let accent = palette.colors.accent
        return ZStack {
            GlassBackground(cornerRadius: 28)
            shape.strokeBorder(LinearGradient(colors: [accent.opacity(palette.dark ? 0.5 : 0.45), accent.opacity(0.22), accent.opacity(0.14)],
                                              startPoint: .top, endPoint: .bottom), lineWidth: 1)
            ScrollView {
                cardBody(dhikr)
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .padding(.bottom, 18)
            }
            .scrollIndicators(.hidden)
            .scrollDisabled(swiping == true)
            .id(dhikr.id) // each dhikr starts at its top
        }
        .clipShape(shape)
        .contentShape(shape)
        .shadow(color: .black.opacity(palette.dark ? 0.3 : 0.07), radius: 14, y: 6)
        .background(GeometryReader { proxy in
            Color.clear
                .onAppear { cardWidth = proxy.size.width }
                .onChange(of: proxy.size.width) { _, width in cardWidth = width }
        })
        .onTapGesture { tap() }
        .simultaneousGesture(swipe)
        .offset(x: cardX)
        .rotationEffect(.degrees(cardTilt))
        .opacity(cardOpacity)
        .keyframeAnimator(initialValue: CardMotion(), trigger: entrance) { content, motion in
            content.offset(x: motion.x).rotationEffect(.degrees(motion.tilt)).opacity(motion.opacity)
        } keyframes: { _ in
            let from = CGFloat(entranceDirection)
            let ease = UnitCurve.bezier(startControlPoint: UnitPoint(x: 0.2, y: 0.8), endControlPoint: UnitPoint(x: 0.3, y: 1))
            KeyframeTrack(\.x) {
                MoveKeyframe(from * cardWidth * 0.35)
                LinearKeyframe(0, duration: 0.32, timingCurve: ease)
            }
            KeyframeTrack(\.tilt) {
                MoveKeyframe(Double(from) * 4)
                LinearKeyframe(0, duration: 0.32, timingCurve: ease)
            }
            KeyframeTrack(\.opacity) {
                MoveKeyframe(0)
                LinearKeyframe(1, duration: 0.32, timingCurve: ease)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint(s.countOne)
        .accessibilityAction { tap() }
        .accessibilityAction(named: plain(s.next)) { step(1) }
        .accessibilityAction(named: plain(s.previous)) { step(-1) }
    }

    /// The list's name and how many times, the Arabic, the transliteration, the meaning, and the virtue.
    private func cardBody(_ dhikr: Dhikr) -> some View {
        let done = round.isDone(dhikr)
        let dark = palette.dark
        return VStack(spacing: 0) {
            HStack(spacing: 8) {
                CapsLabel(language.adhkarCaps(round.name(s)), color: palette.colors.accent, size: 11)
                Spacer(minLength: 8)
                Text(done ? "✓ \(s.done)" : s.times(dhikr.repeatCount))
                    .font(.system(size: 12.5, weight: .bold))
                    .foregroundStyle(done ? palette.bright : palette.colors.secondary)
            }
            ArabicText(dhikr.arabic, size: AdhkarRound.arabicSize(dhikr.arabic),
                       color: dark ? palette.colors.text.mix(palette.colors.accent, 0.1) : palette.colors.text)
                .frame(maxWidth: .infinity)
                .padding(.top, 10)
            Text(dhikr.transliteration)
                .font(.system(size: 13.5).italic())
                .foregroundStyle(palette.colors.secondary)
                .lineSpacing(1.5)
                .padding(.top, 14)
            Text(dhikr.meaning(language))
                .font(.system(size: 14.5))
                .foregroundStyle(dark ? palette.colors.text.mix(palette.colors.secondary, 0.25) : palette.colors.text)
                .lineSpacing(2)
                .padding(.top, 8)
            if let virtue = dhikr.virtue {
                AdhkarVirtueBox(virtue: virtue, language: language).padding(.top, 14)
            }
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity)
    }

    private var swipe: some Gesture {
        DragGesture(minimumDistance: 10, coordinateSpace: .global)
            .onChanged { drag in
                guard !flying else { return }
                let dx = drag.translation.width, dy = drag.translation.height
                if swiping == nil {
                    if abs(dx) > abs(dy) * 1.2 {
                        swiping = true
                    } else if abs(dy) > 10 {
                        swiping = false
                    }
                }
                guard swiping == true else { return }
                let moved = list.count > 1 ? dx : dx * 0.25 // a list of one only gives a little
                cardX = moved
                cardTilt = Double(moved / max(cardWidth, 1)) * 9
            }
            .onEnded { _ in
                defer { swiping = nil }
                guard swiping == true, !flying else { return }
                let direction = cardX < 0 ? 1 : -1
                if abs(cardX) > cardWidth * 0.22, list.count > 1 {
                    let next = (current + direction + list.count) % list.count
                    flyOff(direction) { go(next, direction: direction, flown: true) }
                } else {
                    withAnimation(reduceMotion ? nil : .spring(response: 0.3, dampingFraction: 0.68)) {
                        cardX = 0
                        cardTilt = 0
                    }
                }
            }
    }

    // MARK: ‹ count ›

    private var controls: some View {
        let single = list.count == 1
        return HStack(spacing: 26) {
            Button { step(-1) } label: { Image(systemName: "chevron.left") }
                .buttonStyle(AdhkarCircleButtonStyle())
                .accessibilityLabel(plain(s.previous))
                .opacity(single ? 0 : 1)
                .disabled(single)
            counter
            Button { step(1) } label: { Image(systemName: "chevron.right") }
                .buttonStyle(AdhkarCircleButtonStyle())
                .accessibilityLabel(plain(s.next))
                .opacity(single ? 0 : 1)
                .disabled(single)
        }
        .frame(maxWidth: .infinity)
    }

    /// A round glass pane with the ring: how many said of how many, a tick when done.
    private var counter: some View {
        let dhikr = list[current]
        let n = round.count(dhikr)
        let done = n >= dhikr.repeatCount
        let number = palette.dark ? palette.colors.text.mix(palette.gold, 0.35) : palette.colors.text
        return Button(action: tap) {
            ZStack {
                ProgressRing(fraction: round.fill(dhikr), lineWidth: 4, gold: done)
                    .padding(6)
                if done {
                    Image(systemName: "checkmark")
                        .font(.system(size: 26, weight: .semibold))
                        .foregroundStyle(palette.gold)
                } else {
                    VStack(spacing: 0) {
                        Text("\(n)")
                            .font(.display(String(n).count > 3 ? 20 : 26))
                            .foregroundStyle(number)
                            .contentTransition(.numericText(value: Double(n)))
                            .animation(reduceMotion ? nil : .snappy(duration: 0.2), value: n)
                        Text("/ \(dhikr.repeatCount)")
                            .font(.system(size: 10.5, weight: .medium))
                            .foregroundStyle(palette.colors.secondary)
                    }
                    .offset(y: 3)
                }
            }
            .frame(width: 90, height: 90)
            .background(GlassBackground(cornerRadius: 45))
            .shadow(color: palette.dark ? palette.colors.accent.opacity(0.22) : .black.opacity(0.06), radius: 12)
            .adhkarPop(counted, scale: 1.06)
            .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .overlay(AdhkarSparkles(trigger: sparkles, gold: sparklesGold).frame(width: 300, height: 300))
        .accessibilityLabel(s.countOne)
        .accessibilityValue(done ? s.done : "\(n) / \(dhikr.repeatCount)")
    }

    private var hint: some View {
        let complete = round.isComplete
        let text = complete ? round.completeText(s) : (list.count == 1 ? language.adhkarTapAnywhere : s.swipeHint)
        return Text(text)
            .font(.system(size: 12.5, weight: complete ? .semibold : .regular))
            .foregroundStyle(complete ? palette.bright : palette.colors.secondary)
            .multilineTextAlignment(.center)
            .lineLimit(2)
            .frame(maxWidth: .infinity)
    }

    // MARK: Counting and moving

    private func tap() {
        guard !flying else { return }
        let now = round.refreshed(store)
        if advance != nil { // tapped again while moving on: move on now
            cancelAdvance()
            go(now.firstUnfinished(from: current), direction: 1)
            return
        }
        let dhikr = list[current]
        let n = now.count(dhikr)
        if n >= dhikr.repeatCount { // already finished: go to the next one that isn't
            let next = now.firstUnfinished(from: current)
            if next != current { go(next, direction: 1) }
            return
        }
        store.countAdhkar(dhikr, in: round.set)
        counted += 1
        if n + 1 < dhikr.repeatCount {
            AdhkarHaptics.count()
            return
        }
        // This dhikr is finished.
        let after = round.refreshed(store)
        if after.isComplete { AdhkarHaptics.listDone() } else { AdhkarHaptics.dhikrDone() }
        sparklesGold = after.isComplete
        sparkles += 1
        ReminderActions.refresh() // the wird reminder goes once the wird is finished
        let next = after.firstUnfinished(from: current)
        if next != current {
            advance = Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(700))
                guard !Task.isCancelled else { return }
                advance = nil
                go(next, direction: 1)
            }
        }
    }

    /// The next (+1) or previous (−1) dhikr, round the list.
    private func step(_ direction: Int) {
        guard list.count > 1 else { return }
        go((current + direction + list.count) % list.count, direction: direction)
    }

    /// Shows dhikr `newIndex`: the card flies off (`direction` +1 to the left) and the new one comes in from the
    /// other side. `flown`: it already flew off (swiped).
    private func go(_ newIndex: Int, direction: Int, flown: Bool = false) {
        cancelAdvance()
        guard !flying || flown else { return }
        guard newIndex != current else {
            settle()
            return
        }
        let change = {
            var instant = Transaction()
            instant.disablesAnimations = true
            withTransaction(instant) {
                index = newIndex
                cardX = 0
                cardTilt = 0
                cardOpacity = 1
                if !reduceMotion {
                    entranceDirection = direction
                    entrance += 1
                }
            }
        }
        if flown || reduceMotion { change() } else { flyOff(direction, then: change) }
    }

    /// Flies off to the left (+1) or right (−1), then calls `then`.
    private func flyOff(_ direction: Int, then: @escaping () -> Void) {
        guard !reduceMotion else {
            then()
            return
        }
        flying = true
        withAnimation(.easeOut(duration: 0.19)) {
            cardX = -CGFloat(direction) * cardWidth * 1.15
            cardTilt = -Double(direction) * 10
            cardOpacity = 0
        } completion: {
            flying = false
            then()
        }
    }

    /// Back in place without moving (the same dhikr again).
    private func settle() {
        var instant = Transaction()
        instant.disablesAnimations = true
        withTransaction(instant) {
            cardX = 0
            cardTilt = 0
            cardOpacity = 1
        }
    }

    private func cancelAdvance() {
        advance?.cancel()
        advance = nil
    }

    /// "‹ Previous" and "Next ›" without the arrows, for VoiceOver.
    private func plain(_ text: String) -> String {
        text.trimmingCharacters(in: CharacterSet(charactersIn: "‹›").union(.whitespaces))
    }
}

/// Where the card is as it comes in.
private struct CardMotion {
    var x: CGFloat = 0
    var tilt: Double = 0
    var opacity: Double = 1
}
