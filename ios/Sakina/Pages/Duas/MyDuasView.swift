import SwiftUI

/// My duas and the times when dua is answered. (Being built; see the Android app's Duas.kt, DuaActivity.)
struct MyDuasView: View {
    @EnvironmentObject private var store: Store

    var body: some View {
        PageScroll {
            PageTitle(title: store.language.s.myDuas)
        }
    }
}
