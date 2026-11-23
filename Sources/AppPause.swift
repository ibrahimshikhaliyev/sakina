import AppKit
import SwiftUI

/// An app you'd like a pause before (Settings → Pause before distracting apps).
struct PausedApp: Codable, Equatable, Identifiable {
    let bundleID: String
    /// The name shown in Settings and on the pause card when the app doesn't report its own.
    var name: String
    /// Where it was when you chose it, for its icon in Settings.
    var path: String

    var id: String { bundleID }

    /// Reads an app bundle chosen in the Open panel. Nil if it isn't an app with a bundle id.
    init?(url: URL) {
        guard let bundle = Bundle(url: url), let id = bundle.bundleIdentifier else { return nil }
        bundleID = id
        var display = FileManager.default.displayName(atPath: url.path)
        if display.hasSuffix(".app") { display = String(display.dropLast(4)) }
        name = display
        path = url.path
    }

    init(bundleID: String, name: String, path: String) {
        self.bundleID = bundleID
        self.name = name
        self.path = path
    }
}

/// Watches which app comes to the front and, for the apps you chose, shows the pause card first.
///
/// The rules:
/// - Only while the setting is on, reminders are on (inside active hours, not paused), no reminder card is up,
///   and the screen isn't locked.
/// - **Not now** hides the app (`NSRunningApplication.hide()`), so you land back where you were.
/// - **Continue** lets you stay. Coming back to that app doesn't ask again until you've been away from it for more
///   than `awayLimit` (2 minutes), so switching back and forth while you use it is never interrupted.
/// - Switching to another app while the card is up closes it without hiding anything.
@MainActor
final class AppPauseController {
    /// How long you must be away from an app you continued to, before it asks again.
    nonisolated static let awayLimit: TimeInterval = 2 * 60
    /// The buttons appear after this many seconds: enough for one calm breath and one zikr.
    static let buttonsDelay: TimeInterval = 5

    /// Called as the pause card starts to go away (before its fade-out, so no reminder can slip in meanwhile).
    var onClose: (() -> Void)?
    private(set) var isShowing = false
    /// The card is fading out; the panel can't be reused until it's gone.
    private var isClosing = false

    private let store: Store
    private let canShow: () -> Bool
    private let model = AppPauseModel()
    private var panel: ReminderPanel?
    private var hosting: ClickableHostingView<AppPauseView>?
    private var observer: NSObjectProtocol?
    private var lastZikr: Zikr?
    private var generation = 0

    /// The app the card is about.
    private var pausedApp: NSRunningApplication?
    /// The bundle id of the app at the front, to know which one you just left.
    private var frontID: String?
    /// Apps you chose Continue for, and when you last left each app.
    private var continued = Set<String>()
    private var leftAt: [String: Date] = [:]

    private let width: CGFloat = 380

    /// `canShow` says whether anything may appear now (reminders on, no reminder card up).
    init(store: Store, canShow: @escaping () -> Bool) {
        self.store = store
        self.canShow = canShow
        frontID = NSWorkspace.shared.frontmostApplication?.bundleIdentifier
        observer = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main
        ) { [weak self] note in
            let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
            MainActor.assumeIsolated { self?.activated(app) }
        }
    }

    // MARK: Deciding

    /// Whether an app you continued to may come back without a pause: you left it at `leftAt` (nil = never left)
    /// and `now` is within `awayLimit` of that.
    nonisolated static func mayReturnWithoutPause(continued: Bool, leftAt: Date?, now: Date) -> Bool {
        guard continued else { return false }
        guard let leftAt else { return true }
        return now.timeIntervalSince(leftAt) <= awayLimit
    }

    private func activated(_ app: NSRunningApplication?, now: Date = Date()) {
        let id = app?.bundleIdentifier
        if let previous = frontID, previous != id { leftAt[previous] = now }
        frontID = id

        // Your own windows (Settings, Zikr List) don't count as leaving: the pause card never activates the app.
        guard let app, let id, id != Bundle.main.bundleIdentifier else { return }

        // You went somewhere else while the card was up: it's no longer needed.
        if isShowing, pausedApp?.bundleIdentifier != id {
            close(hiding: false)
            return
        }

        guard store.appPauseEnabled, store.isPausedApp(bundleID: id), !isShowing, !isClosing else { return }
        if Self.mayReturnWithoutPause(continued: continued.contains(id), leftAt: leftAt[id], now: now) { return }
        continued.remove(id)
        guard canShow(), !ScreenLock.isLocked() else { return }
        show(for: app)
    }

    // MARK: Showing

    private func show(for app: NSRunningApplication) {
        isShowing = true
        pausedApp = app
        generation += 1
        let card = generation

        let pool = store.activeZikrs
        let zikr = ZikrLibrary.random(from: pool, excluding: lastZikr)
        lastZikr = zikr
        let name = app.localizedName ?? store.pausedApps.first { $0.bundleID == app.bundleIdentifier }?.name ?? ""
        let reduceMotion = CardPanel.reduceMotion

        var still = Transaction()
        still.disablesAnimations = true
        withTransaction(still) {
            model.zikr = zikr
            model.appName = name
            model.language = store.translationLanguage
            model.reduceMotion = reduceMotion
            model.startedAt = Date()
            model.buttonsShown = false
            model.cornerRadius = CardPanel.cornerRadius
        }

        let panel = self.panel ?? makePanel()
        self.panel = panel
        hosting?.rootView = makeView()

        let height = ceil(NSHostingView(rootView: makeView()).fittingSize.height)
        let visible = CardPanel.activeScreen().visibleFrame
        let target = NSRect(x: visible.midX - width / 2, y: visible.midY - height / 2 + visible.height * 0.08,
                            width: width, height: height)
        CardPanel.present(panel, at: target, from: CGVector(dx: 0, dy: -24), reduceMotion: reduceMotion)

        DispatchQueue.main.asyncAfter(deadline: .now() + Self.buttonsDelay) { [weak self] in
            MainActor.assumeIsolated {
                guard let self, self.isShowing, self.generation == card else { return }
                withAnimation(.easeIn(duration: 0.8)) { self.model.buttonsShown = true }
            }
        }
    }

    /// Not now: hide the app and go back to what you were doing.
    private func notNow() {
        close(hiding: true)
    }

    /// Continue: stay in the app; it won't ask again until you've been away from it for a while.
    private func continueToApp() {
        if let id = pausedApp?.bundleIdentifier {
            continued.insert(id)
            leftAt[id] = nil
        }
        close(hiding: false)
    }

    private func close(hiding: Bool) {
        guard isShowing, let panel else { return }
        isShowing = false
        isClosing = true
        if hiding, let app = pausedApp {
            app.hide()
            if let id = app.bundleIdentifier { leftAt[id] = Date() }
        }
        pausedApp = nil
        onClose?()
        CardPanel.dismiss(panel, duration: 0.35) { [weak self] in
            self?.isClosing = false
        }
    }

    private func makeView() -> AppPauseView {
        AppPauseView(model: model,
                     onNotNow: { [weak self] in self?.notNow() },
                     onContinue: { [weak self] in self?.continueToApp() })
    }

    private func makePanel() -> ReminderPanel {
        let hosting = ClickableHostingView(rootView: makeView())
        self.hosting = hosting
        return CardPanel.make(width: width, hosting: hosting)
    }
}

/// Whether the Mac's screen is locked (or the login window is showing). Nothing should pop up then.
enum ScreenLock {
    static func isLocked() -> Bool {
        guard let session = CGSessionCopyCurrentDictionary() as? [String: Any] else { return false }
        return (session["CGSSessionScreenIsLocked"] as? Bool) == true
            || (session["CGSSessionScreenIsLocked"] as? Int) == 1
    }
}

// MARK: - View

@MainActor
final class AppPauseModel: ObservableObject {
    @Published var zikr: Zikr = ZikrLibrary.builtIn[0]
    @Published var appName = ""
    @Published var language: TranslationLanguage = .english
    @Published var reduceMotion = false
    @Published var startedAt = Date()
    /// The two buttons fade in after `AppPauseController.buttonsDelay` seconds.
    @Published var buttonsShown = false
    var cornerRadius: CGFloat = 18
}

/// The pause card: a breathing circle, one zikr with its meaning, a gentle prompt, and (after 5 seconds) the choice.
struct AppPauseView: View {
    @ObservedObject var model: AppPauseModel
    var onNotNow: () -> Void
    var onContinue: () -> Void

    var body: some View {
        let s = model.language.strings
        VStack(spacing: 14) {
            Text(s.pauseHeader(model.appName))
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Theme.secondary)

            BreathingCircle(startedAt: model.startedAt, reduceMotion: model.reduceMotion)
                .padding(.vertical, 2)

            VStack(spacing: 4) {
                if !model.zikr.arabic.isEmpty {
                    Text(model.zikr.arabic)
                        .font(.system(size: 28, weight: .medium))
                        .foregroundStyle(Theme.text)
                        .lineLimit(3)
                        .minimumScaleFactor(0.6)
                        .fixedSize(horizontal: false, vertical: true)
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
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)

            Text(s.pausePrompt)
                .font(.system(size: 13))
                .foregroundStyle(Theme.accent)

            HStack(spacing: 10) {
                Button(action: onContinue) {
                    Text(s.continueTo(model.appName))
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
                .buttonStyle(QuietButtonStyle())

                Button(action: onNotNow) { Text(s.notNow) }
                    .buttonStyle(PillButtonStyle())
                    .help(s.notNowHelp(model.appName))
            }
            .opacity(model.buttonsShown ? 1 : 0)
            .allowsHitTesting(model.buttonsShown)
            .accessibilityHidden(!model.buttonsShown)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 18)
        .frame(width: 380)
        .background(CardBackground(cornerRadius: model.cornerRadius))
    }
}

/// The secondary choice: soft background, theme-coloured text. Same size as `PillButtonStyle`.
struct QuietButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(Theme.accent)
            .padding(.horizontal, 18)
            .frame(height: 30)
            .background(Capsule().fill(Theme.soft.opacity(configuration.isPressed ? 0.6 : 1)))
            .contentShape(Capsule())
    }
}
