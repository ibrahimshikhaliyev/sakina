import SwiftUI

/// The five tabs under the floating glass tab bar, and the reminder card when a reminder is opened.
struct RootView: View {
    @EnvironmentObject private var store: Store
    @EnvironmentObject private var router: AppRouter
    /// A screen opened at start with `-open` (for screenshots).
    @State private var showLaunchScreen = LaunchOptions.openScreen != nil

    var body: some View {
        ZStack(alignment: .bottom) {
            // Every tab stays alive (and keeps its scroll position and navigation) while another is shown.
            ForEach(AppRouter.Tab.allCases, id: \.self) { tab in
                page(tab)
                    .opacity(router.tab == tab ? 1 : 0)
                    .allowsHitTesting(router.tab == tab)
                    .accessibilityHidden(router.tab != tab)
            }
            FloatingTabBar()
                .padding(.horizontal, 16)
                .padding(.bottom, 6)
        }
        .overlay(alignment: .top) {
            if let count = router.doneCount {
                DoneToast(count: count)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .task {
                        try? await Task.sleep(for: .seconds(2.5))
                        withAnimation { router.doneCount = nil }
                    }
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: router.doneCount)
        .sheet(item: $router.reminder) { reminder in
            ReminderCardView(reminder: reminder)
        }
        .fullScreenCover(isPresented: $showLaunchScreen) {
            NavigationStack {
                Group {
                    switch LaunchOptions.openScreen {
                    case "myDuas": MyDuasView()
                    case "widgets": WidgetGalleryView()
                    default: ZikrListView()
                    }
                }
                .toolbar { Button("✕") { showLaunchScreen = false } }
            }
            .themed()
        }
        .themed()
        .onOpenURL { router.open(url: $0) }
        .task {
            if !LaunchOptions.noPermissionPrompt { await Notifier.shared.requestPermission() }
        }
        .onChange(of: store.language) { _, _ in Notifier.shared.registerCategories() }
    }

    @ViewBuilder private func page(_ tab: AppRouter.Tab) -> some View {
        switch tab {
        case .today: TodayPage()
        case .adhkar: AdhkarPage()
        case .tasbih: TasbihPage()
        case .progress: ProgressPage()
        case .settings: SettingsPage()
        }
    }
}

/// "✓ Done · 13 / 100 today", shown for a moment at the top after a reminder was tapped.
struct DoneToast: View {
    @EnvironmentObject private var store: Store
    @Environment(\.palette) private var palette
    let count: Int

    var body: some View {
        let s = store.language.s
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill").foregroundStyle(palette.gold)
            Text("\(s.done) · \(s.todayOfGoal(count, goal: store.dailyGoal))")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(palette.colors.text)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .background(GlassBackground(cornerRadius: 22, highlight: true))
        .shadow(color: .black.opacity(0.3), radius: 12, y: 4)
        .padding(.top, 8)
        .accessibilityAddTraits(.isStaticText)
    }
}

extension AppRouter.Tab {
    var symbol: String {
        switch self {
        case .today: return "house"
        case .adhkar: return "book"
        case .tasbih: return "circle.hexagonpath"
        case .progress: return "leaf"
        case .settings: return "slider.horizontal.3"
        }
    }

    func label(_ s: Strings) -> String {
        switch self {
        case .today: return s.todayTitle
        case .adhkar: return s.tabAdhkar
        case .tasbih: return s.tasbih
        case .progress: return s.tabProgress
        case .settings: return s.settings
        }
    }
}

/// The floating tab bar: a frosted glass bar above the page. The open tab grows and shows its name on a
/// gold-tinted glass pill; the others are icons only.
struct FloatingTabBar: View {
    @EnvironmentObject private var store: Store
    @EnvironmentObject private var router: AppRouter
    @Environment(\.palette) private var palette
    @Namespace private var pill

    var body: some View {
        let s = store.language.s
        let active = palette.dark ? palette.colors.accent.mix(.white, 0.25) : palette.colors.accent
        HStack(spacing: 4) {
            ForEach(AppRouter.Tab.allCases, id: \.self) { tab in
                let selected = router.tab == tab
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) { router.tab = tab }
                } label: {
                    HStack(spacing: 7) {
                        Image(systemName: tab.symbol)
                            .font(.system(size: 19, weight: .regular))
                        if selected {
                            Text(tab.label(s))
                                .font(.system(size: 13, weight: .bold))
                                .lineLimit(1)
                                .fixedSize()
                                .transition(.opacity)
                        }
                    }
                    .foregroundStyle(selected ? active : palette.colors.secondary.opacity(0.9))
                    .frame(maxWidth: selected ? .infinity : 52, minHeight: 48)
                    .padding(.horizontal, selected ? 10 : 0)
                    .background {
                        if selected {
                            GlassBackground(cornerRadius: 24, highlight: true)
                                .matchedGeometryEffect(id: "pill", in: pill)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tab.label(s))
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .padding(6)
        .background(GlassBackground(cornerRadius: 30))
        .shadow(color: .black.opacity(palette.dark ? 0.35 : 0.1), radius: 16, y: 6)
    }
}

/// Options for trying the app in the Simulator and taking screenshots, given as launch arguments, e.g.
/// `xcrun simctl launch booted app.zikrreminder -startTab tasbih -demoData YES -noPermissionPrompt YES`.
enum LaunchOptions {
    private static var defaults: UserDefaults { .standard }

    /// The tab to open at start: today, adhkar, tasbih, progress or settings.
    static var startTab: AppRouter.Tab? {
        switch defaults.string(forKey: "startTab") {
        case "today": return .today
        case "adhkar": return .adhkar
        case "tasbih": return .tasbih
        case "progress": return .progress
        case "settings": return .settings
        default: return nil
        }
    }

    /// Don't ask for notification permission (it would cover the screen).
    static var noPermissionPrompt: Bool {
        // Also while the unit tests run: they start the app, and an unanswered prompt would stay on the Simulator.
        defaults.bool(forKey: "noPermissionPrompt") || ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
    }

    /// Fill in a few weeks of counts and some adhkar progress, for screenshots (Debug builds only).
    static var demoData: Bool { defaults.bool(forKey: "demoData") }

    /// Open pages scrolled to the bottom (`-scroll bottom`), to see their end in a screenshot.
    static var scrollToBottom: Bool { defaults.string(forKey: "scroll") == "bottom" }

    /// The app's language for this run: en, ru, az or tr.
    static var language: TranslationLanguage? { TranslationLanguage.fromCode(defaults.string(forKey: "language")) }

    /// The colour theme for this run, by Android's name: NIGHT, EMERALD, DUSK, MOON, SAGE, SEA, SAND or SKY.
    static var theme: AppTheme? { defaults.string(forKey: "theme").flatMap(AppTheme.init(rawValue:)) }

    /// An adhkar list to open at start, by its code: m, e, w, s or x (`-adhkarSet m`).
    static var adhkarSet: AdhkarSet? { defaults.string(forKey: "adhkarSet").flatMap(AdhkarSet.init(rawValue:)) }

    /// A screen to open over the tabs at start: zikrList, myDuas or widgets (`-open zikrList`).
    static var openScreen: String? { defaults.string(forKey: "open") }
}
