import SwiftUI

/// The Adhkar tab. (Being built; see the Android app's AdhkarPage.kt.)
struct AdhkarPage: View {
    @EnvironmentObject private var store: Store

    var body: some View {
        PageScroll {
            PageTitle(title: "Adhkar")
        }
    }
}
