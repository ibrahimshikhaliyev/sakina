import SwiftUI

/// The zikr list: which zikr come up in reminders, your own zikr, export and import. (Being built; see the Android
/// app's ZikrListActivity.kt.)
struct ZikrListView: View {
    @EnvironmentObject private var store: Store

    var body: some View {
        PageScroll {
            PageTitle(title: store.language.s.zikrList)
        }
    }
}
