import SwiftUI

/// "5 reminders came while you were away. Did you say them?" at the top of Today.
///
/// Nobody has to answer a reminder when it comes (on iPhone that would mean leaving the app you're in, or pressing
/// and holding the notification). Say the zikr, carry on, and count them here with one tap: all of them, only
/// some, or none.
struct WaitingRemindersCard: View {
    @EnvironmentObject private var store: Store
    @EnvironmentObject private var router: AppRouter
    @Environment(\.palette) private var palette
    /// "Only some of them": how many to count (nil: all).
    @State private var some: Int?

    var body: some View {
        let waiting = store.waitingReminders
        let total = waiting.count
        let language = store.language
        let count = min(some ?? total, total)
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                IconTile(symbol: "bell.badge", size: 40)
                VStack(alignment: .leading, spacing: 3) {
                    Text(language.waitingTitle(total))
                        .font(.system(size: 16.5, weight: .semibold))
                        .foregroundStyle(palette.colors.text)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(names(waiting))
                        .font(.system(size: 13))
                        .foregroundStyle(palette.colors.secondary)
                        .lineLimit(2)
                }
            }
            Text(language.waitingQuestion(total))
                .font(.display(22))
                .foregroundStyle(palette.bright)

            if some != nil {
                HStack(spacing: 14) {
                    stepButton("minus", enabled: count > 1) { some = max(1, count - 1) }
                    Text("\(count)")
                        .font(.display(30))
                        .foregroundStyle(palette.colors.text)
                        .frame(minWidth: 44)
                        .contentTransition(.numericText(value: Double(count)))
                    stepButton("plus", enabled: count < total) { some = min(total, count + 1) }
                    Spacer()
                }
            }

            HStack(spacing: 10) {
                Button(language.waitingYes(count)) {
                    let today = store.confirmWaiting(count: count)
                    some = nil
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                    router.doneCount = today
                    ReminderActions.refresh()
                }
                .buttonStyle(.gold)
                Button(language.waitingNo) {
                    store.skipWaiting()
                    some = nil
                    ReminderActions.refresh()
                }
                .buttonStyle(.glass)
            }
            HStack {
                if total > 1, some == nil {
                    Button(language.waitingSome) { withAnimation { some = max(1, total - 1) } }
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundStyle(palette.bright)
                }
                Spacer()
            }
            Text(language.waitingHint)
                .font(.system(size: 12.5))
                .foregroundStyle(palette.colors.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .glassCard(highlight: true)
        .animation(.easeInOut(duration: 0.2), value: some)
    }

    /// The zikr that came, each once, most recent first: "SubhanAllah · Alhamdulillah · …".
    private func names(_ waiting: [WaitingReminder]) -> String {
        var seen = Set<String>()
        let names = waiting.reversed().compactMap { reminder -> String? in
            guard seen.insert(reminder.zikr).inserted, let zikr = store.findZikr(reminder.zikr) else { return nil }
            return zikr.transliteration.isEmpty ? zikr.arabic : zikr.transliteration
        }
        return names.prefix(3).joined(separator: " · ") + (names.count > 3 ? " …" : "")
    }

    private func stepButton(_ symbol: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(palette.colors.text)
                .frame(width: 44, height: 44)
                .background(Circle().fill(palette.dark ? Color.white.opacity(0.08) : palette.colors.soft))
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.4)
    }
}

// iPhone-only texts (Android answers each reminder on its notification). Russian, Azerbaijani and Turkish are
// drafts to check.
extension TranslationLanguage {
    func waitingTitle(_ n: Int) -> String {
        pick(n == 1 ? "1 reminder came while you were away" : "\(n) reminders came while you were away",
             "Пока вас не было, " + ruPlural(n, one: "пришло \(n) напоминание", few: "пришло \(n) напоминания", many: "пришло \(n) напоминаний"),
             "Siz olmayanda \(n) xatırlatma gəldi",
             "Siz yokken \(n) hatırlatma geldi")
    }

    func waitingQuestion(_ n: Int) -> String {
        pick(n == 1 ? "Did you say it?" : "Did you say them?",
             n == 1 ? "Вы произнесли его?" : "Вы произнесли их?",
             n == 1 ? "Onu dediniz?" : "Onları dediniz?",
             n == 1 ? "Onu söylediniz mi?" : "Onları söylediniz mi?")
    }

    func waitingYes(_ n: Int) -> String {
        pick("Yes, count \(n)", "Да, засчитать \(n)", "Bəli, \(n) say", "Evet, \(n) say")
    }

    var waitingNo: String { pick("No, skip", "Нет, пропустить", "Xeyr, keç", "Hayır, geç") }

    var waitingSome: String { pick("Only some of them", "Только часть", "Yalnız bir qismini", "Yalnızca bir kısmını") }

    var waitingHint: String {
        pick("You don't need to answer a reminder when it comes. Say the zikr, then count them here.",
             "Не нужно отвечать на напоминание сразу. Произнесите зикр, а посчитайте их здесь.",
             "Xatırlatmaya dərhal cavab vermək lazım deyil. Zikri deyin, sonra burada sayın.",
             "Hatırlatmayı anında yanıtlamanız gerekmez. Zikri söyleyin, sonra burada sayın.")
    }

    /// Under the next reminder's time, so a new user knows what to do when one comes.
    func reminderTip(done: String) -> String {
        pick("When a reminder comes, just say the zikr. Next time you open Sakina, it asks and counts them. To count at once, press and hold the reminder and choose \(done).",
             "Когда придёт напоминание, просто произнесите зикр. При следующем открытии Sakina спросит и посчитает их. Чтобы засчитать сразу, нажмите и удерживайте напоминание и выберите «\(done)».",
             "Xatırlatma gələndə sadəcə zikri deyin. Sakina-nı növbəti dəfə açanda soruşub sayacaq. Dərhal saymaq üçün xatırlatmanı basıb saxlayın və «\(done)» seçin.",
             "Hatırlatma gelince zikri söylemeniz yeter. Sakina'yı bir sonraki açışınızda sorar ve sayar. Hemen saymak için hatırlatmaya basılı tutup «\(done)» seçin.")
    }
}
