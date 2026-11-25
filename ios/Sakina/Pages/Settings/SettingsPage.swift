import CoreLocation
import SwiftUI
import UserNotifications

/// The Settings tab, as on Android (SettingsPage.kt), in the same order: the zikr list and your duas, reminders,
/// quiet hours, the daily goal, prayer times, adhkar, times for dua, the Islamic calendar, appearance and language,
/// and at the foot the mark, the motto and the version. On iPhone the reminders section also shows whether
/// notifications are allowed, with the way to iPhone Settings; "Before sleep" (the only Sunnah moment iPhone can
/// do, at a set time) and the adhkar layout (a link on Android's Adhkar page) sit in the adhkar section.
///
/// Left out, because iPhone can't do them or does them itself: the locked-phone interval, "stay on screen",
/// vibration-only alerts, the home Wi-Fi and car moments, the pause before apps, the azan, the app icon's
/// shortcuts and the quick panel button, the battery, full-screen and exact-alarm notices, and the feature tour
/// (not on iPhone yet). The widgets have their own page with a preview of each (an iPhone app can't add one to
/// the Home Screen itself, so the page says how).
struct SettingsPage: View {
    @EnvironmentObject private var store: Store
    @EnvironmentObject private var router: AppRouter
    @Environment(\.palette) private var palette
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var finder = LocationFinder()

    @State private var notificationStatus: UNAuthorizationStatus?
    @State private var editingWork = SettingsLaunch.openQuiet == "work"
    @State private var editingSleep = SettingsLaunch.openQuiet == "sleep"
    @State private var choosingLocation = false
    @State private var enteringCoordinates = false
    @State private var latitudeText = ""
    @State private var longitudeText = ""
    @State private var locationProblem: LocationFinder.Failure?

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                PageScroll {
                    PageTitle(title: s.settings)
                        .padding(.top, 22)
                    zikrList
                    myDuas
                    reminders.id(Section.reminders)
                    quietHours.id(Section.quiet)
                    goal
                    prayer.id(Section.prayer)
                    adhkar.id(Section.adhkar)
                    timesForDua.id(Section.dua)
                    calendar.id(Section.calendar)
                    appearance.id(Section.appearance)
                    widgets
                    languageSection
                    foot
                }
                .task {
                    if SettingsLaunch.locate { useMyLocation() }
                    guard let section = SettingsLaunch.section else { return }
                    try? await Task.sleep(for: .milliseconds(250))
                    proxy.scrollTo(section, anchor: .top)
                }
                .onChange(of: router.settingsSection) { _, name in
                    // Asked for from another tab (e.g. Today's "Set up prayer times").
                    guard let section = name.flatMap(Section.init(rawValue:)) else { return }
                    router.settingsSection = nil
                    Task {
                        try? await Task.sleep(for: .milliseconds(250))
                        withAnimation { proxy.scrollTo(section, anchor: .top) }
                    }
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .task(id: "\(scenePhase)-\(router.tab)") { // on coming back to the app, and on opening this tab
            notificationStatus = await Notifier.shared.authorizationStatus()
        }
        .alert(s.location, isPresented: Binding(get: { locationProblem != nil }, set: { if !$0 { locationProblem = nil } }),
               presenting: locationProblem) { problem in
            if problem == .denied {
                Button(s.openSettings) { open(UIApplication.openSettingsURLString) }
            }
            Button(s.enterCoordinates) { startEnteringCoordinates() }
            Button(s.cancel, role: .cancel) {}
        } message: { _ in
            Text(s.locationFailed)
        }
    }

    private var s: Strings { store.language.s }
    private var language: TranslationLanguage { store.language }

    /// Sections a screenshot can open at (`-settingsSection prayer`).
    enum Section: String {
        case reminders, quiet, prayer, adhkar, dua, calendar, appearance
    }

    // MARK: Saving

    /// A setting as a binding: saved at once, and the reminders planned again (after a short pause, so a time
    /// picker's wheel doesn't plan once per step).
    private func bind<T>(_ path: ReferenceWritableKeyPath<Store, T>, replan: Bool = true) -> Binding<T> {
        Binding(
            get: { store[keyPath: path] },
            set: { value in
                withAnimation(.easeInOut(duration: 0.2)) { store[keyPath: path] = value }
                if replan { SettingsReplan.soon() }
            })
    }

    private func time(_ minute: Int) -> String { SettingsTime.text(minute) }

    private func open(_ url: String) {
        if let url = URL(string: url) { UIApplication.shared.open(url) }
    }

    // MARK: Widgets

    private var widgets: some View {
        SettingsSection(title: language.widgetsTitle, symbol: "square.grid.2x2") {
            NavigationLink { WidgetGalleryView() } label: {
                ValueRow(title: language.widgetsRow, value: language.widgetsRowHint)
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: Zikr list and My duas (first, as on Android, so they're easy to see and add to)

    private var zikrList: some View {
        SettingsSection(title: s.zikrList, symbol: "list.bullet") {
            NavigationLink { ZikrListView() } label: {
                ValueRow(title: SettingsLogic.zikrPreview(custom: store.customZikrs, builtIn: ZikrLibrary.builtIn,
                                                           isEnabled: store.isEnabled),
                         value: s.zikrInReminders(store.enabledCount, total: store.allZikrs.count))
            }
            .buttonStyle(.plain)
            NavigationLink(s.addZikr) { ZikrListView(add: true) }
                .buttonStyle(.gold)
                .padding([.horizontal, .bottom], 16)
        }
    }

    private var myDuas: some View {
        let open = store.duas.filter { !$0.answered }
        return SettingsSection(title: s.myDuas, symbol: "hands.sparkles") {
            NavigationLink { MyDuasView() } label: {
                ValueRow(title: SettingsLogic.duaPreview(open) ?? s.myDuas, value: s.duaCount(open.count))
            }
            .buttonStyle(.plain)
            NavigationLink(s.addDua) { MyDuasView(add: true) }
                .buttonStyle(.gold)
                .padding([.horizontal, .bottom], 16)
        }
    }

    // MARK: Reminders

    private var reminders: some View {
        VStack(alignment: .leading, spacing: 10) {
            SettingsHeading(title: s.sectionReminders, symbol: "bell")
            notificationsCard
            SettingsCard {
                ChoiceRow(title: s.interval, options: SettingsLogic.including(store.intervalMinutes, in: Store.intervalChoices),
                          selection: bind(\.intervalMinutes)) { s.intervalValue($0) }
                RowDivider()
                ChoiceRow(title: s.alert, options: [true, false], selection: bind(\.soundEnabled)) {
                    $0 ? s.alertSound : s.alertSilent
                }
                RowDivider()
                SwitchRow(title: s.mindfulDone, hint: s.mindfulDoneHint, isOn: bind(\.mindfulDone))
                RowDivider()
                SwitchRow(title: s.fridaySalawat, hint: s.fridaySalawatHint, isOn: bind(\.fridaySalawat))
                RowDivider()
                SwitchRow(title: s.showVirtues, hint: s.showVirtuesHint, isOn: bind(\.showVirtues))
                RowDivider()
                SwitchRow(title: s.lessWhenBusy, hint: s.lessWhenBusyHint, isOn: bind(\.lessWhenBusy))
            }
        }
        .padding(.top, 12)
    }

    /// iPhone only: whether Sakina may notify, the way to iPhone Settings, and how to keep reminders on screen.
    private var notificationsCard: some View {
        let status = notificationStatus
        let denied = status == .denied
        let (symbol, text): (String, String) = {
            switch status {
            case .authorized, .ephemeral: return ("bell.badge", language.notificationsAllowed)
            case .provisional: return ("bell", language.notificationsQuietly)
            case .denied: return ("bell.slash", language.notificationsDenied)
            case .notDetermined: return ("bell", language.notificationsNotAsked)
            default: return ("bell", "")
            }
        }()
        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                IconTile(symbol: symbol, size: 38)
                VStack(alignment: .leading, spacing: 2) {
                    Text(language.notificationsTitle)
                        .font(.system(size: 15.5, weight: .semibold))
                        .foregroundStyle(palette.colors.text)
                    Text(text)
                        .font(.system(size: 13.5))
                        .foregroundStyle(denied ? palette.bright : palette.colors.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            if !denied {
                Text(language.persistentBannerTip)
                    .font(.system(size: 13))
                    .foregroundStyle(palette.colors.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if status == .notDetermined {
                Button(s.allow) {
                    Task {
                        await Notifier.shared.requestPermission()
                        notificationStatus = await Notifier.shared.authorizationStatus()
                        ReminderActions.refresh()
                    }
                }
                .buttonStyle(.gold)
            } else {
                Button(language.openIphoneSettings) { open(UIApplication.openNotificationSettingsURLString) }
                    .buttonStyle(denied ? .gold : .glass)
            }
        }
        .glassCard(padding: 16, highlight: denied)
    }

    // MARK: Quiet hours

    private var quietHours: some View {
        SettingsSection(title: s.sectionQuiet, symbol: "moon") {
            RowHint(text: s.quietHint, top: 14, bottom: 2)
            quietPeriod(s.quietWork, bind(\.quietWork), editing: $editingWork)
            RowDivider()
            quietPeriod(s.quietSleep, bind(\.quietSleep), editing: $editingSleep)
        }
    }

    @ViewBuilder
    private func quietPeriod(_ title: String, _ period: Binding<QuietPeriod>, editing: Binding<Bool>) -> some View {
        SwitchRow(title: title, hint: SettingsLogic.describe(period.wrappedValue, s, time: time), isOn: period.enabled)
        Button {
            withAnimation(.easeInOut(duration: 0.2)) { editing.wrappedValue.toggle() }
        } label: {
            ValueRow(title: s.changeHours, chevron: editing.wrappedValue ? "chevron.up" : "chevron.down")
        }
        .buttonStyle(.plain)
        if editing.wrappedValue {
            QuietPeriodEditor(s: s, period: period)
                .transition(.opacity)
        }
    }

    // MARK: Daily goal

    private var goal: some View {
        SettingsSection(title: s.sectionGoal, symbol: "target") {
            ChoiceRow(title: s.dailyGoal, options: SettingsLogic.including(store.dailyGoal, in: SettingsLogic.goals),
                      selection: bind(\.dailyGoal)) { s.zikrCount($0) }
        }
    }

    // MARK: Prayer times

    private var prayer: some View {
        SettingsSection(title: s.sectionPrayer, symbol: "sun.max") {
            Button { choosingLocation = true } label: {
                ValueRow(title: s.location, value: store.hasLocation ? store.placeName : s.locationNotSet,
                         busy: finder.busy)
            }
            .buttonStyle(.plain)
            .disabled(finder.busy)
            .confirmationDialog(s.location, isPresented: $choosingLocation, titleVisibility: .visible) {
                Button(s.useMyLocation) { useMyLocation() }
                Button(s.enterCoordinates) { startEnteringCoordinates() }
                Button(s.cancel, role: .cancel) {}
            }
            .alert(s.enterCoordinates, isPresented: $enteringCoordinates) {
                TextField(s.latitude, text: $latitudeText).keyboardType(.numbersAndPunctuation)
                TextField(s.longitude, text: $longitudeText).keyboardType(.numbersAndPunctuation)
                Button(s.save) { saveCoordinates() }
                Button(s.cancel, role: .cancel) {}
            }
            RowDivider()
            ChoiceRow(title: s.method, options: PrayerMethod.allCases, selection: bind(\.prayerMethod)) {
                $0.displayName(language)
            }
            RowDivider()
            ChoiceRow(title: s.asr, options: [false, true], selection: bind(\.asrHanafi)) {
                $0 ? s.asrHanafi : s.asrStandard
            }
            RowDivider()
            ChoiceRow(title: s.pauseForNamaz,
                      options: SettingsLogic.including(store.namazPauseMinutes, in: SettingsLogic.namazPauses),
                      selection: bind(\.namazPauseMinutes)) { $0 > 0 ? s.minutes($0) : s.off }
            RowDivider()
            SwitchRow(title: s.tasbihAfterNamaz, hint: s.tasbihAfterNamazHint, isOn: bind(\.tasbihAfterPrayer))
        }
    }

    private func useMyLocation() {
        Task {
            switch await finder.locate() {
            case .success(let location): applyLocation(location.coordinate.latitude, location.coordinate.longitude)
            case .failure(let failure): locationProblem = failure
            }
        }
    }

    private func startEnteringCoordinates() {
        latitudeText = SettingsLogic.coordinateText(store.prayerLatitude)
        longitudeText = SettingsLogic.coordinateText(store.prayerLongitude)
        enteringCoordinates = true
    }

    private func saveCoordinates() {
        if let c = SettingsLogic.coordinates(latitudeText, longitudeText) {
            applyLocation(c.latitude, c.longitude)
        } else {
            locationProblem = .unavailable
        }
    }

    /// Saves the place (named by its coordinates until the phone names it, as on Android) and plans again.
    private func applyLocation(_ latitude: Double, _ longitude: Double) {
        store.prayerLatitude = latitude
        store.prayerLongitude = longitude
        store.placeName = SettingsLogic.coordinateName(latitude, longitude)
        ReminderActions.refresh()
        let language = store.language
        Task {
            let name = await LocationFinder.placeName(CLLocation(latitude: latitude, longitude: longitude), language: language)
            if let name, store.prayerLatitude == latitude, store.prayerLongitude == longitude {
                store.placeName = name
            }
        }
    }

    // MARK: Adhkar and wird, and before sleep

    private var adhkar: some View {
        SettingsSection(title: s.sectionAdhkar, symbol: "book") {
            SwitchRow(title: s.adhkarReminders, isOn: bind(\.adhkarEnabled))
            RowDivider()
            ChoiceRow(title: s.adhkarTiming, options: [true, false], selection: bind(\.adhkarAfterPrayer)) {
                $0 ? s.adhkarAfterPrayer : s.adhkarFixed
            }
            if store.adhkarAfterPrayer {
                if !store.hasLocation { RowHint(text: s.adhkarNeedsLocation) }
                RowDivider()
                ChoiceRow(title: s.morning, options: SettingsLogic.including(store.morningAfterFajr, in: SettingsLogic.afterPrayer),
                          selection: bind(\.morningAfterFajr)) { s.afterFajr($0) }
                RowDivider()
                ChoiceRow(title: s.evening, options: SettingsLogic.including(store.eveningAfterAsr, in: SettingsLogic.afterPrayer),
                          selection: bind(\.eveningAfterAsr)) { s.afterAsr($0) }
            } else {
                RowDivider()
                TimeRow(title: s.morning, minute: bind(\.morningMinute))
                RowDivider()
                TimeRow(title: s.evening, minute: bind(\.eveningMinute))
            }
            RowDivider()
            SwitchRow(title: s.wirdReminder, hint: s.wirdReminderHint(time(store.wirdMinute)), isOn: bind(\.wirdReminder))
            if store.wirdReminder {
                TimeRow(title: s.reminderTime, minute: bind(\.wirdMinute))
            }
            RowDivider()
            // On Android a Sunnah moment that waits for the phone to go on charge; on iPhone, at its time.
            SwitchRow(title: s.momentBedtime, hint: language.bedtimeAtHint(time(store.bedtimeMinute)),
                      isOn: bind(\.momentBedtime))
            if store.momentBedtime {
                TimeRow(title: s.reminderTime, minute: bind(\.bedtimeMinute))
            }
            RowDivider()
            ChoiceRow(title: language.adhkarShowAs, options: [true, false], selection: bind(\.adhkarFlow, replan: false)) {
                $0 ? s.oneByOne : s.asList
            }
        }
    }

    // MARK: Times for dua

    private var timesForDua: some View {
        SettingsSection(title: s.timesForDua, symbol: "clock") {
            if !store.hasLocation { RowHint(text: s.duaNeedsLocation, top: 12, bottom: 2) }
            SwitchRow(title: s.duaTimeName(.friday), hint: s.duaFridayHint, isOn: bind(\.duaFriday))
            RowDivider()
            SwitchRow(title: s.duaTimeName(.lastThird), hint: s.duaLastThirdHint, isOn: bind(\.duaLastThird))
            RowDivider()
            SwitchRow(title: s.duaTimeName(.adhan), hint: s.duaAdhanHint, isOn: bind(\.duaAdhan))
        }
    }

    // MARK: Islamic calendar

    private var calendar: some View {
        let now = Date()
        return SettingsSection(title: s.sectionCalendar, symbol: "calendar") {
            ChoiceRow(title: s.hijriAdjust, options: SettingsLogic.hijriOffsets, selection: bind(\.hijriOffset)) { offset in
                "\(s.daysOffset(offset)) · \(Hijri.format(Hijri.of(now, offsetDays: offset), language))"
            }
            RowHint(text: s.hijriAdjustHint)
            RowDivider()
            SwitchRow(title: s.fastingReminders, hint: s.fastingRemindersHint(time(store.calendarMinute)),
                      isOn: bind(\.fastingReminders))
            if store.fastingReminders {
                SwitchRow(title: s.mondayThursday, hint: s.mondayThursdayHint, isOn: bind(\.mondayThursday))
                TimeRow(title: s.reminderTime, minute: bind(\.calendarMinute))
            }
            RowDivider()
            SwitchRow(title: s.specialZikr, hint: s.specialZikrHint, isOn: bind(\.specialZikr))
        }
    }

    // MARK: Appearance and language

    private var appearance: some View {
        SettingsSection(title: s.sectionAppearance, symbol: "paintpalette") {
            VStack(spacing: 10) {
                // Two rows of four: light or dark with the phone, then always dark.
                ForEach([Array(AppTheme.allCases.prefix(4)), Array(AppTheme.allCases.suffix(4))], id: \.self) { row in
                    HStack(spacing: 0) {
                        ForEach(row) { theme in
                            Button { store.appTheme = theme } label: {
                                ThemeSwatch(theme: theme, language: language, selected: theme == store.appTheme)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(theme.displayName(language))
                            .accessibilityAddTraits(theme == store.appTheme ? .isSelected : [])
                        }
                    }
                }
                Text(s.themeHint(store.appTheme))
                    .font(.system(size: 14))
                    .foregroundStyle(palette.colors.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 8)
                    .padding(.top, 2)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 16)
        }
    }

    private var languageSection: some View {
        SettingsSection(title: s.language, symbol: "globe") {
            ChoiceRow(title: s.language, options: TranslationLanguage.allCases, selection: Binding(
                get: { store.language },
                set: { chosen in
                    guard chosen != store.language else { return }
                    store.language = chosen
                    Notifier.shared.registerCategories() // Done and Skip in the new language
                    ReminderActions.refresh() // and every planned notification's text
                })) { $0.displayName }
        }
    }

    // MARK: The foot: the mark, the name, the motto and the version

    private var foot: some View {
        VStack(spacing: 0) {
            SakinaMark()
                .fill(palette.gold)
                .frame(width: 76, height: 76)
                .accessibilityHidden(true)
            Text("Sakina")
                .font(.display(26))
                .foregroundStyle(palette.gold)
                .padding(.top, -14)
            Text(s.motto)
                .font(.system(size: 14.5))
                .foregroundStyle(palette.colors.secondary)
                .multilineTextAlignment(.center)
                .padding(.top, 6)
            if let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String {
                Text(s.versionLine(version))
                    .font(.system(size: 12.5))
                    .foregroundStyle(palette.colors.secondary)
                    .padding(.top, 10)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 26)
        .padding(.bottom, 8)
        .accessibilityElement(children: .combine)
    }
}

/// Plans the reminders again a moment after the last change, so dragging a time picker plans once.
@MainActor
enum SettingsReplan {
    private static var pending: Task<Void, Never>?

    static func soon() {
        pending?.cancel()
        pending = Task {
            try? await Task.sleep(for: .milliseconds(500))
            guard !Task.isCancelled else { return }
            ReminderActions.refresh()
        }
    }
}

/// Launch arguments for screenshots of Settings (Debug builds only): `-settingsSection prayer` opens the page at
/// a section, `-settingsQuiet work` (or sleep) opens that quiet period's hours, `-settingsLocate YES` taps
/// "Use my location" (set the Simulator's location with `xcrun simctl location`).
enum SettingsLaunch {
    static var locate: Bool {
        #if DEBUG
        UserDefaults.standard.bool(forKey: "settingsLocate")
        #else
        false
        #endif
    }

    static var section: SettingsPage.Section? {
        #if DEBUG
        UserDefaults.standard.string(forKey: "settingsSection").flatMap(SettingsPage.Section.init(rawValue:))
        #else
        nil
        #endif
    }

    static var openQuiet: String? {
        #if DEBUG
        UserDefaults.standard.string(forKey: "settingsQuiet")
        #else
        nil
        #endif
    }
}
