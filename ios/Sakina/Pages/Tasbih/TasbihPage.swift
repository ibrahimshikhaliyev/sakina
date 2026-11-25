import SwiftUI

/// The Tasbih tab. (Being built; see the Android app's TasbihPage.kt.)
struct TasbihPage: View {
    @EnvironmentObject private var store: Store

    var body: some View {
        PageScroll {
            PageTitle(title: "Tasbih")
        }
    }
}
