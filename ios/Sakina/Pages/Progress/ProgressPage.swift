import SwiftUI

/// The Progress tab. (Being built; see the Android app's ProgressPage.kt.)
struct ProgressPage: View {
    @EnvironmentObject private var store: Store

    var body: some View {
        PageScroll {
            PageTitle(title: "Progress")
        }
    }
}
