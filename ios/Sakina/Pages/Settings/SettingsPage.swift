import SwiftUI

/// The Settings tab. (Being built; see the Android app's SettingsPage.kt.)
struct SettingsPage: View {
    @EnvironmentObject private var store: Store

    var body: some View {
        PageScroll {
            PageTitle(title: "Settings")
        }
    }
}
