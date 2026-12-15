package app.zikrreminder

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.content.pm.PackageManager
import android.graphics.drawable.ColorDrawable
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Bundle
import android.view.Gravity
import android.view.KeyEvent
import android.view.View
import android.view.WindowManager
import android.view.animation.DecelerateInterpolator
import android.widget.FrameLayout
import android.window.OnBackInvokedCallback
import android.window.OnBackInvokedDispatcher

/**
 * The app's one main screen: five tabs (Today, Adhkar, Tasbih, Progress, Settings) under a floating bar.
 * Notifications, widgets and shortcuts open it on a tab with [intent] / [adhkar].
 */
class MainActivity : Activity() {
    companion object {
        const val EXTRA_TAB = "tab"
        private const val EXTRA_SECTION = "section"
        private const val EXTRA_HISTORY_DAYS = "historyDays"
        private const val REQUEST_NOTIFICATIONS = 1
        private const val REQUEST_TOUR = 2

        fun intent(context: Context, tab: Tab): Intent =
            Intent(context, MainActivity::class.java).putExtra(EXTRA_TAB, tab.name)

        /** Opens Settings scrolled to [section] (a tip's Try it). */
        fun settings(context: Context, section: SettingsSection): Intent =
            intent(context, Tab.SETTINGS).putExtra(EXTRA_SECTION, section.name)

        /** Opens Progress with the history of the last [days] (7 or 30), e.g. from the 30-day widget. */
        fun progress(context: Context, days: Int): Intent =
            intent(context, Tab.PROGRESS).putExtra(EXTRA_HISTORY_DAYS, days)

        /** Opens the Adhkar tab on a list ([set]), on morning or evening, or on one sunnah moment's [dhikr]. */
        fun adhkar(context: Context, set: AdhkarSet? = null, evening: Boolean? = null, dhikr: String? = null): Intent =
            intent(context, Tab.ADHKAR).apply {
                set?.let { putExtra(AdhkarActivity.EXTRA_SET, it.name) }
                evening?.let { putExtra(AdhkarActivity.EXTRA_EVENING, it) }
                dhikr?.let { putExtra(AdhkarActivity.EXTRA_DHIKR, it) }
            }
    }

    lateinit var store: Store
        private set
    private lateinit var pageHost: GlassLayer
    private lateinit var nav: FloatingNav
    private val pages = mutableMapOf<Tab, Page>()
    private var tab = Tab.TODAY
    private var current: Page? = null
    private var insetTop = 0
    private var insetBottom = 0
    private var savedPages: Bundle? = null
    private var resumed = false
    private val onChange = SharedPreferences.OnSharedPreferenceChangeListener { _, _ -> current?.onStoreChanged() }
    private var backToToday: OnBackInvokedCallback? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        store = Store(this)
        store.forgetMacLink()
        if (store.adoptNightGoldOnce()) Themes.applyNightMode(this, store.appTheme)
        val tour = store.wantsTour() // before scheduling: a scheduled reminder means the app was used before
        Notifier.createChannels(this)
        Scheduler.ensureScheduled(this, store)
        Shortcuts.update(this)

        // The sky, the pages on it, and the glass tab bar that shows them blurred (Glass.kt).
        val root = GlassRoot(this)
        pageHost = GlassLayer(this)
        root.addView(pageHost, FrameLayout.LayoutParams(MATCH, MATCH))
        root.layer = pageHost
        // Soft fades where the pages scroll under the status bar and under the floating bar.
        val page = Palette.page(this)
        val topFade = View(this).apply {
            background = GradientDrawable(GradientDrawable.Orientation.TOP_BOTTOM, intArrayOf(withAlpha(page, 0.94f), withAlpha(page, 0f)))
        }
        val bottomFade = View(this).apply {
            background = GradientDrawable(GradientDrawable.Orientation.TOP_BOTTOM, intArrayOf(withAlpha(page, 0f), withAlpha(page, 0.9f)))
        }
        root.addView(topFade, FrameLayout.LayoutParams(MATCH, dp(40), Gravity.TOP))
        root.addView(bottomFade, FrameLayout.LayoutParams(MATCH, dp(110), Gravity.BOTTOM))
        nav = FloatingNav(this, Tab.entries.map { it.icon to it.label(store.s) }) { show(Tab.entries[it]) }
        root.addView(nav, FrameLayout.LayoutParams(MATCH, dp(64), Gravity.BOTTOM).apply { setMargins(dp(16), 0, dp(16), dp(16)) })
        setContentView(root)
        window.setBackgroundDrawable(ColorDrawable(Palette.page(this)))
        window.edgeToEdge(root)
        window.systemBarsFor(this)
        root.setOnApplyWindowInsetsListener { _, insets ->
            @Suppress("DEPRECATION")
            insetTop = insets.systemWindowInsetTop
            @Suppress("DEPRECATION")
            insetBottom = insets.systemWindowInsetBottom
            (nav.layoutParams as FrameLayout.LayoutParams).bottomMargin = insetBottom + dp(14)
            topFade.layoutParams.height = insetTop + dp(18)
            bottomFade.layoutParams.height = insetBottom + dp(110)
            nav.requestLayout()
            topFade.requestLayout()
            bottomFade.requestLayout()
            pages.values.forEach { it.applyInsets(insetTop, bottomSpace()) }
            insets
        }

        savedPages = savedInstanceState?.getBundle("pages")
        val restored = savedInstanceState?.getString("tab")?.let { runCatching { Tab.valueOf(it) }.getOrNull() }
        if (restored != null) show(restored, animate = false) else handle(intent, animate = false)

        // The very first start: the welcome tour, and Android's notification question only after it.
        if (tour && savedInstanceState == null) startActivityForResult(TourActivity.intent(this, all = false), REQUEST_TOUR)
        else askForNotifications()
    }

    private fun askForNotifications() {
        if (Build.VERSION.SDK_INT >= 33 &&
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
        ) {
            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), REQUEST_NOTIFICATIONS)
        }
    }

    /** Settings, scrolled to [section] (a tip's Try it). */
    fun openSettings(section: SettingsSection) {
        (page(Tab.SETTINGS) as SettingsPage).reveal(section)
        show(Tab.SETTINGS)
    }

    /** What pages keep free at the bottom: the floating bar above the navigation bar. */
    private fun bottomSpace() = insetBottom + dp(14 + 64 + 20)

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handle(intent, animate = true)
    }

    /** Opens the tab (and adhkar list) an intent asks for; otherwise Today. */
    private fun handle(intent: Intent?, animate: Boolean) {
        val wanted = intent?.getStringExtra(EXTRA_TAB)?.let { runCatching { Tab.valueOf(it) }.getOrNull() }
        if (wanted == Tab.ADHKAR && intent != null) {
            val set = intent.getStringExtra(AdhkarActivity.EXTRA_SET)?.let { runCatching { AdhkarSet.valueOf(it) }.getOrNull() }
            val evening = if (intent.hasExtra(AdhkarActivity.EXTRA_EVENING)) intent.getBooleanExtra(AdhkarActivity.EXTRA_EVENING, false) else null
            if (set != null || evening != null) (page(Tab.ADHKAR) as AdhkarPage).open(set, evening, intent.getStringExtra(AdhkarActivity.EXTRA_DHIKR))
        }
        val section = intent?.getStringExtra(EXTRA_SECTION)?.let { runCatching { SettingsSection.valueOf(it) }.getOrNull() }
        if (wanted == Tab.SETTINGS && section != null) {
            intent?.removeExtra(EXTRA_SECTION) // only once, not again after a rotation
            (page(Tab.SETTINGS) as SettingsPage).reveal(section)
        }
        if (wanted == Tab.PROGRESS && intent?.hasExtra(EXTRA_HISTORY_DAYS) == true) {
            (page(Tab.PROGRESS) as ProgressPage).showHistory(intent.getIntExtra(EXTRA_HISTORY_DAYS, 7))
            intent.removeExtra(EXTRA_HISTORY_DAYS) // only once, not again after a rotation
        }
        show(wanted ?: if (current == null) Tab.TODAY else tab, animate)
    }

    /** Opens the Adhkar tab on [set] (from the Today tiles). */
    fun openAdhkar(set: AdhkarSet) {
        (page(Tab.ADHKAR) as AdhkarPage).open(set, null, null)
        show(Tab.ADHKAR)
    }

    private fun page(t: Tab): Page = pages.getOrPut(t) {
        val page = when (t) {
            Tab.TODAY -> TodayPage(this)
            Tab.ADHKAR -> AdhkarPage(this)
            Tab.TASBIH -> TasbihPage(this)
            Tab.PROGRESS -> ProgressPage(this)
            Tab.SETTINGS -> SettingsPage(this)
        }
        savedPages?.getBundle(t.name)?.let { page.restore(it) }
        page.applyInsets(insetTop, bottomSpace())
        page.view.visibility = View.GONE
        pageHost.addView(page.view, FrameLayout.LayoutParams(MATCH, MATCH))
        page
    }

    fun show(t: Tab, animate: Boolean = true) {
        val next = page(t)
        val previous = current
        if (previous === next) return
        if (resumed) previous?.onHide()
        previous?.view?.visibility = View.GONE
        tab = t
        current = next
        next.view.visibility = View.VISIBLE
        if (animate && animationsOn) {
            next.view.alpha = 0f
            next.view.translationY = dpf(10f)
            next.view.animate().alpha(1f).translationY(0f).setDuration(260).setInterpolator(DecelerateInterpolator(1.6f)).start()
        }
        nav.select(t.ordinal, animate)
        if (next.keepsScreenOn) window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        else window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        if (resumed) next.onShow()
        updateBack()
    }

    override fun onResume() {
        super.onResume()
        resumed = true
        store.addListener(onChange) // e.g. Done pressed in the notification while the app is open
        current?.onShow()
        Widgets.updateAll(this)
        MomentWatch.setUp(this)
        AppPause.update(this)
    }

    override fun onPause() {
        resumed = false
        store.removeListener(onChange)
        current?.onHide()
        super.onPause()
    }

    override fun onSaveInstanceState(outState: Bundle) {
        super.onSaveInstanceState(outState)
        outState.putString("tab", tab.name)
        outState.putBundle("pages", Bundle().apply {
            pages.forEach { (t, p) -> putBundle(t.name, Bundle().also { p.save(it) }) }
        })
    }

    // MARK: Back: other tabs go back to Today; Today leaves the app.

    private fun updateBack() {
        if (Build.VERSION.SDK_INT < 33) return
        val callback = backToToday ?: OnBackInvokedCallback { show(Tab.TODAY) }.also { backToToday = it }
        if (tab != Tab.TODAY) onBackInvokedDispatcher.registerOnBackInvokedCallback(OnBackInvokedDispatcher.PRIORITY_DEFAULT, callback)
        else onBackInvokedDispatcher.unregisterOnBackInvokedCallback(callback)
    }

    @Deprecated("Deprecated in Java")
    override fun onBackPressed() {
        if (tab != Tab.TODAY) show(Tab.TODAY) else @Suppress("DEPRECATION") super.onBackPressed()
    }

    // MARK: Volume buttons count on the Tasbih and Adhkar tabs.

    private fun isVolume(keyCode: Int) = keyCode == KeyEvent.KEYCODE_VOLUME_UP || keyCode == KeyEvent.KEYCODE_VOLUME_DOWN

    override fun onKeyDown(keyCode: Int, event: KeyEvent): Boolean {
        val page = current
        if (isVolume(keyCode) && page != null && page.volumeCounts) {
            if (event.repeatCount == 0) page.onVolumeKey()
            return true
        }
        return super.onKeyDown(keyCode, event)
    }

    override fun onKeyUp(keyCode: Int, event: KeyEvent): Boolean =
        if (isVolume(keyCode) && current?.volumeCounts == true) true else super.onKeyUp(keyCode, event)

    /** The phone's sound picker (Settings → Azan sound) answered. */
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == REQUEST_TOUR) askForNotifications()
        (pages[Tab.SETTINGS] as? SettingsPage)?.onActivityResult(requestCode, resultCode, data)
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        if (requestCode == REQUEST_NOTIFICATIONS) pages[Tab.TODAY]?.onStoreChanged()
        else (pages[Tab.SETTINGS] as? SettingsPage)?.onRequestPermissionsResult(requestCode, permissions, grantResults)
    }
}
