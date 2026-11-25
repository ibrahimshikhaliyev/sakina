import SwiftUI

/// The reminder, opened from its notification or with Remind me now (Android's ReminderActivity): the zikr in large
/// Arabic, its transliteration and meaning, the virtue with its source, today's count, and Done / Skip.
/// With Mindful Done, Done works only after 2 seconds, so you say the zikr first.
struct ReminderCardView: View {
    let reminder: AppRouter.OpenReminder
    @EnvironmentObject private var store: Store
    @Environment(\.palette) private var palette
    @Environment(\.dismiss) private var dismiss
    @State private var ready = false
    @State private var answered = false

    var body: some View {
        let s = store.language.s
        let language = store.language
        let zikr = store.findZikr(reminder.zikrID) ?? ZikrLibrary.builtIn[0]
        let virtue = store.showVirtues ? Virtues.byKey(reminder.virtueKey) : nil
        VStack(spacing: 0) {
            Spacer(minLength: 20)
            VStack(spacing: 14) {
                CapsLabel(s.todayOfGoal(store.todayCount, goal: store.dailyGoal), color: palette.colors.secondary)
                if !zikr.arabic.isEmpty {
                    ArabicText(zikr.arabic, size: 38, color: palette.colors.text)
                }
                if !zikr.transliteration.isEmpty {
                    Text(zikr.transliteration)
                        .font(.display(21, weight: .semibold))
                        .foregroundStyle(palette.bright)
                        .multilineTextAlignment(.center)
                }
                Text(zikr.meaning(language))
                    .font(.system(size: 16))
                    .foregroundStyle(palette.colors.secondary)
                    .multilineTextAlignment(.center)
                if let virtue {
                    VStack(spacing: 6) {
                        Text(virtue.text(language))
                            .font(.system(size: 14))
                            .foregroundStyle(palette.colors.text.opacity(0.85))
                        Text(virtue.source.text(language))
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(palette.colors.secondary)
                    }
                    .multilineTextAlignment(.center)
                    .glassCard(padding: 16, cornerRadius: 20)
                    .padding(.top, 8)
                }
            }
            .padding(.horizontal, 24)
            Spacer(minLength: 20)
            VStack(spacing: 10) {
                Button {
                    answered = true
                    ReminderActions.done(reminder)
                    dismiss()
                } label: {
                    ZStack {
                        Text(s.done)
                        if store.mindfulDone && !ready {
                            // A thin line fills under the label while the 2 seconds pass.
                            VStack { Spacer(); ProgressView(timerInterval: Date()...Date().addingTimeInterval(2), countsDown: false)
                                .progressViewStyle(.linear).labelsHidden().tint(palette.colors.onButton).opacity(0.5) }
                                .padding(.bottom, 6)
                        }
                    }
                }
                .buttonStyle(.gold)
                .disabled(store.mindfulDone && !ready)
                Button(s.skip) {
                    answered = true
                    ReminderActions.skip(reminder)
                    dismiss()
                }
                .buttonStyle(.glass)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 20)
        }
        .background(NightSky(moonDay: Hijri.today(offsetDays: store.hijriOffset).day))
        .presentationDragIndicator(.visible)
        .task {
            try? await Task.sleep(for: .seconds(2))
            ready = true
        }
        .onDisappear {
            // Swiped down without an answer: like a reminder left unanswered.
            if !answered { ReminderActions.skip(reminder) }
        }
        .themed()
    }
}
