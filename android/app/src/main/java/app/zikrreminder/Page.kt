package app.zikrreminder

import android.os.Bundle
import android.view.View

/** The tabs of the main screen, in the order of the floating bar. */
enum class Tab(val icon: Int) {
    TODAY(R.drawable.ic_ui_home),
    ADHKAR(R.drawable.ic_ui_book),
    TASBIH(R.drawable.ic_ui_beads),
    PROGRESS(R.drawable.ic_ui_leaf),
    SETTINGS(R.drawable.ic_ui_sliders);

    fun label(s: Strings) = when (this) {
        TODAY -> s.todayTitle
        ADHKAR -> s.tabAdhkar
        TASBIH -> s.tasbih
        PROGRESS -> s.tabProgress
        SETTINGS -> s.settings
    }
}

/** One tab's screen inside MainActivity. Built once, kept while the app is open, shown and hidden. */
interface Page {
    val view: View

    /** Space to keep clear: the status bar on top; the floating bar and navigation bar below. */
    fun applyInsets(top: Int, bottom: Int)

    /** The tab opened, or the app came back to it. */
    fun onShow() {}

    /** Another tab opened, or the app went to the background. */
    fun onHide() {}

    /** Saved data changed while this tab is open (e.g. Done in a notification). */
    fun onStoreChanged() {}

    /** True while the volume buttons count here (so they don't change the volume). */
    val volumeCounts: Boolean get() = false

    /** A volume button was pressed and [volumeCounts] is true. */
    fun onVolumeKey() {}

    /** Keep the screen on while this tab is open (counting). */
    val keepsScreenOn: Boolean get() = false

    fun save(out: Bundle) {}
    fun restore(state: Bundle) {}
}
