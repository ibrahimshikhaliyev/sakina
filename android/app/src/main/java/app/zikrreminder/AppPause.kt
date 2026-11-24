package app.zikrreminder

import android.app.AppOpsManager
import android.app.Notification
import android.app.PendingIntent
import android.app.Service
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.content.pm.ServiceInfo
import android.graphics.PixelFormat
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import android.os.Process
import android.provider.Settings
import android.view.ContextThemeWrapper
import android.view.Gravity
import android.view.KeyEvent
import android.view.View
import android.view.WindowManager
import android.widget.FrameLayout
import android.widget.ScrollView

/**
 * Pause before distracting apps: when one of the chosen apps opens, "Zikr time" comes first: one zikr, said a
 * few times (tap the circle to count). Then "Not now" goes back to the home screen; "Continue"
 * opens the app, and it won't ask again until you've been away from that app (or locked the phone) for half a
 * minute.
 *
 * How: a small foreground service (AppWatchService) checks once a second, while the screen is on, which app
 * was last opened (Usage access — only app names and times, nothing on the screen), and draws the pause on top
 * of it (Display over other apps). Not Accessibility: Google Play Protect blocks apps installed from a file
 * that use Accessibility, SMS or notification access.
 */
object AppPause {
    private const val AWAY_MS = 30_000L

    private var current: String? = null
    private val leftAt = mutableMapOf<String, Long>()
    private val allowed = mutableSetOf<String>()

    fun hasUsageAccess(context: Context): Boolean {
        val ops = context.getSystemService(AppOpsManager::class.java)
        val mode = ops.unsafeCheckOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS, Process.myUid(), context.packageName)
        return mode == AppOpsManager.MODE_ALLOWED ||
            (mode == AppOpsManager.MODE_DEFAULT &&
                context.checkSelfPermission(android.Manifest.permission.PACKAGE_USAGE_STATS) == PackageManager.PERMISSION_GRANTED)
    }

    fun canShowOnTop(context: Context) = Settings.canDrawOverlays(context)

    /** Both permissions are given. */
    fun ready(context: Context) = hasUsageAccess(context) && canShowOnTop(context)

    private fun shouldRun(context: Context): Boolean {
        val store = Store(context)
        return store.appPause && store.pauseApps.isNotEmpty() && ready(context)
    }

    /** Starts or stops the watching service to match the settings. Safe to call often. */
    fun update(context: Context) {
        val intent = Intent(context, AppWatchService::class.java)
        if (shouldRun(context)) {
            // Allowed from the background too: the app is exempt from battery optimisation, or it's at boot.
            runCatching { context.startForegroundService(intent) }
        } else {
            context.stopService(intent)
        }
    }

    /** The status bar, the keyboard and this app don't count as switching apps. */
    private fun passing(context: Context, pkg: String): Boolean {
        if (pkg == context.packageName || pkg == "com.android.systemui" || pkg == "android") return true
        val keyboard = Settings.Secure.getString(context.contentResolver, Settings.Secure.DEFAULT_INPUT_METHOD)
        return keyboard != null && keyboard.substringBefore('/') == pkg
    }

    /** [pkg] came to the front. True if the pause should show now. */
    fun onAppInFront(context: Context, pkg: String): Boolean {
        if (passing(context, pkg) || pkg == current) return false
        val now = System.currentTimeMillis()
        current?.let { leftAt[it] = now }
        current = pkg
        val store = Store(context)
        if (!store.appPause || pkg !in store.pauseApps) return false
        if (pkg in allowed && now - (leftAt[pkg] ?: now) < AWAY_MS) return false // back after a moment away
        allowed.remove(pkg)
        return true
    }

    /**
     * The screen went off: that counts as leaving the app in front (the lock screen isn't an app). So unlocking
     * straight back into it asks again, unless the phone was locked only briefly.
     */
    fun onScreenOff() {
        current?.let { leftAt[it] = System.currentTimeMillis() }
        current = null
    }

    /** "Continue": let this app be until you leave it for a while. */
    fun allow(pkg: String) {
        allowed += pkg
        leftAt.remove(pkg)
    }

    fun appName(context: Context, pkg: String): String = runCatching {
        val pm = context.packageManager
        pm.getApplicationLabel(pm.getApplicationInfo(pkg, 0)).toString()
    }.getOrDefault(pkg)

    /** Apps with a launcher icon (except this one), for choosing. (label, package), sorted by label. */
    fun launcherApps(context: Context): List<Pair<String, String>> {
        val pm = context.packageManager
        val intent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        return pm.queryIntentActivities(intent, 0)
            .map { it.activityInfo.packageName }
            .distinct()
            .filter { it != context.packageName }
            .map { appName(context, it) to it }
            .sortedBy { it.first.lowercase() }
    }
}

/**
 * Watches which app is opened, once a second while the screen is on (asleep otherwise), and shows the pause
 * over the chosen apps. Runs as a quiet foreground service; its notification can be swiped away.
 */
class AppWatchService : Service() {
    companion object {
        private const val POLL_MS = 1_000L
        private const val NOTIFICATION_ID = 20
    }

    private val handler = Handler(Looper.getMainLooper())
    private var lastQuery = 0L
    private var ticking = false
    private var overlay: View? = null
    private var overlayPkg: String? = null

    private val tick = object : Runnable {
        override fun run() {
            poll()
            handler.postDelayed(this, POLL_MS)
        }
    }

    private val screen = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            if (intent.action == Intent.ACTION_SCREEN_OFF) {
                AppPause.onScreenOff()
                stopTicking()
            } else {
                startTicking()
            }
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        goForeground()
        val filter = IntentFilter().apply {
            addAction(Intent.ACTION_SCREEN_ON)
            addAction(Intent.ACTION_SCREEN_OFF)
            addAction(Intent.ACTION_USER_PRESENT)
        }
        if (Build.VERSION.SDK_INT >= 33) registerReceiver(screen, filter, RECEIVER_NOT_EXPORTED) else registerReceiver(screen, filter)
        lastQuery = System.currentTimeMillis() - 3_000
        if (getSystemService(PowerManager::class.java).isInteractive) startTicking()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        goForeground() // also refreshes the list of apps in the notification
        if (!Store(this).appPause || !AppPause.ready(this)) stopSelf()
        return START_STICKY
    }

    override fun onDestroy() {
        stopTicking()
        runCatching { unregisterReceiver(screen) }
        hideOverlay()
        super.onDestroy()
    }

    private fun goForeground() {
        val store = Store(this)
        val s = store.s
        val apps = store.pauseApps.map { AppPause.appName(this, it) }.sortedBy { it.lowercase() }.joinToString(", ")
        val open = PendingIntent.getActivity(
            this, 30, MainActivity.intent(this, Tab.SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val notification = Notification.Builder(this, Notifier.CHANNEL_WATCH)
            .setSmallIcon(R.drawable.ic_notification)
            .setColor(Palette.green(this))
            .setContentTitle(s.sectionAppPause)
            .setContentText(s.appPauseWatching(apps))
            .setContentIntent(open)
            .setOngoing(true)
            .build()
        if (Build.VERSION.SDK_INT >= 34) {
            startForeground(NOTIFICATION_ID, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE)
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }
    }

    private fun startTicking() {
        if (ticking) return
        ticking = true
        lastQuery = maxOf(lastQuery, System.currentTimeMillis() - 3_000)
        handler.post(tick)
    }

    private fun stopTicking() {
        ticking = false
        handler.removeCallbacks(tick)
    }

    /** The newest app opened since the last check. */
    private fun poll() {
        val now = System.currentTimeMillis()
        val events = getSystemService(UsageStatsManager::class.java).queryEvents(lastQuery, now)
        lastQuery = now
        var latest: String? = null
        val event = UsageEvents.Event()
        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            if (event.eventType == UsageEvents.Event.ACTIVITY_RESUMED) latest = event.packageName
        }
        latest ?: return
        // Went somewhere else while the pause was up (home button, recents): take it away.
        if (overlay != null && latest != overlayPkg && latest != packageName) hideOverlay()
        if (AppPause.onAppInFront(this, latest)) showOverlay(latest)
    }

    private fun showOverlay(pkg: String) {
        if (overlay != null || !AppPause.canShowOnTop(this)) return
        val ui = ContextThemeWrapper(this, R.style.Theme_Zikr)
        val view = PauseScreen.build(
            ui, pkg,
            onNotNow = {
                Store(this).notePauseClosed()
                goHome()
                hideOverlay()
            },
            onContinue = {
                AppPause.allow(pkg)
                hideOverlay()
            },
        )
        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT, WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT,
        )
        runCatching {
            getSystemService(WindowManager::class.java).addView(view, params)
            overlay = view
            overlayPkg = pkg
            view.alpha = 0f
            view.animate().alpha(1f).setDuration(if (animationsOn) 260 else 0).start()
        }
    }

    private fun hideOverlay() {
        val view = overlay ?: return
        overlay = null
        overlayPkg = null
        runCatching { getSystemService(WindowManager::class.java).removeView(view) }
    }

    private fun goHome() {
        runCatching {
            startActivity(Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
        }
    }
}

/**
 * The pause itself, "Zikr time": one zikr and a circle to tap each time you say it. Once it's said
 * [Store.pauseZikrTimes] times, the circle turns gold with a check and the two choices appear. Each time counts
 * towards today, like the tasbih.
 */
object PauseScreen {
    /** The whole screen. Back means "Not now". */
    fun build(context: Context, pkg: String, onNotNow: () -> Unit, onContinue: () -> Unit): View {
        val store = Store(context)
        val language = store.translationLanguage
        val s = language.s
        val app = AppPause.appName(context, pkg)
        val zikr = ZikrLibrary.random(store.activeZikrs, store.lastZikrId)
        val target = store.pauseZikrTimes.coerceAtLeast(1)

        val root = object : FrameLayout(context) {
            override fun dispatchKeyEvent(event: KeyEvent): Boolean {
                if (event.keyCode == KeyEvent.KEYCODE_BACK) {
                    if (event.action == KeyEvent.ACTION_UP) onNotNow()
                    return true
                }
                return super.dispatchKeyEvent(event)
            }
        }.apply {
            setBackgroundColor(Palette.page(context))
            isFocusableInTouchMode = true
        }
        val content = context.vertical().apply {
            gravity = Gravity.CENTER_HORIZONTAL
            setPadding(context.dp(16), context.dp(48), context.dp(16), context.dp(40))
        }
        val scroll = ScrollView(context).apply { addView(content) }
        root.addView(scroll, FrameLayout.LayoutParams(MATCH, MATCH))

        with(context) {
            content.addView(display(s.zikrTime, 30f).apply { gravity = Gravity.CENTER })
            content.addView(label(s.pauseBefore(app), 15f, Palette.secondary(this)).apply { gravity = Gravity.CENTER }.lp(top = 6))

            val circle = ZikrCircle(this, target).apply {
                contentDescription = s.countOne
            }
            content.addView(circle.lp(top = 20, width = dp(250), height = dp(250)))

            if (zikr.arabic.isNotEmpty()) {
                content.addView(arabic(zikr.arabic, 30f).lp(top = 18))
            }
            content.addView(label(zikr.transliteration, 18f, bold = true).apply { gravity = Gravity.CENTER }.lp(top = 4))
            content.addView(label(zikr.meaning(language), 14f, Palette.secondary(this)).apply { gravity = Gravity.CENTER }.lp(top = 2, start = 16, end = 16))
            content.addView(label(s.pauseHint(target), 15f).apply { gravity = Gravity.CENTER }.lp(top = 18, start = 16, end = 16))

            val buttons = vertical().lp(top = 26)
            buttons.addView(pillButton(s.notNow, primary = true) { onNotNow() })
            buttons.addView(pillButton(s.continueTo(app), primary = false) { onContinue() }.lp(top = 10))
            val closed = store.pauseClosedToday
            if (closed > 0) {
                buttons.addView(label(s.closedToday(closed), 13f, Palette.secondary(this)).apply { gravity = Gravity.CENTER }.lp(top = 14))
            }
            content.addView(buttons)
            // The choices come once the zikr is said (Back still means "Not now" before that).
            buttons.visibility = View.INVISIBLE
            circle.setOnClickListener {
                if (circle.done) return@setOnClickListener
                store.recordDone()
                if (!circle.tap()) {
                    vibrate(20)
                    return@setOnClickListener
                }
                // Done: the circle turns gold and draws its check, a few sparkles, then the choices.
                vibrate(250)
                Widgets.updateAll(this)
                Sparkles.burst(root, circle, gold = true)
                root.postDelayed({
                    buttons.visibility = View.VISIBLE
                    buttons.enter()
                    scroll.post { scroll.smoothScrollTo(0, content.height) }
                }, if (animationsOn) 650 else 0)
            }
            circle.enter(delay = 80)
        }
        root.post { root.requestFocus() }
        return root
    }
}
