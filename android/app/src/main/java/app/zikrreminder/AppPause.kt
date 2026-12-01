package app.zikrreminder

import android.animation.ObjectAnimator
import android.app.AppOpsManager
import android.app.Notification
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.res.ColorStateList
import android.content.pm.PackageManager
import android.content.pm.ServiceInfo
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.drawable.GradientDrawable
import android.graphics.drawable.Icon
import android.graphics.drawable.RippleDrawable
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import android.os.Process
import android.os.SystemClock
import android.provider.Settings
import android.view.ContextThemeWrapper
import android.view.Gravity
import android.view.KeyEvent
import android.view.View
import android.view.WindowManager
import android.widget.FrameLayout
import android.view.animation.DecelerateInterpolator
import android.widget.ScrollView

/**
 * Pause before distracting apps: when one of the chosen apps opens, "Zikr time" comes first: one zikr, said a
 * few times (tap the circle to count). Then the app opens by itself, and it won't ask again until you've been
 * away from that app (or locked the phone) for half a minute. "Skip" in the top corner opens the app without
 * the zikr, for when it's needed right now; Back goes to the home screen instead.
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
            // Already watching: only its notification's list of apps may need refreshing. Starting it again would
            // bring the notification back each time the app is opened, even after it was swiped away.
            AppWatchService.refresh()
                // Allowed from the background too: the app is exempt from battery optimisation, or it's at boot.
                ?: runCatching { context.startForegroundService(intent) }
        } else {
            context.stopService(intent)
        }
    }

    /**
     * Android's page for the watching notification's category: one switch turns it off, and the pause keeps
     * working. Android shows a notification for anything that keeps watching, and only the user can hide it.
     */
    fun notificationSettings(context: Context): Intent =
        Intent(Settings.ACTION_CHANNEL_NOTIFICATION_SETTINGS)
            .putExtra(Settings.EXTRA_APP_PACKAGE, context.packageName)
            .putExtra(Settings.EXTRA_CHANNEL_ID, Notifier.CHANNEL_WATCH)

    /** False once the user has turned the watching notification off. */
    fun notificationShown(context: Context): Boolean {
        val manager = context.getSystemService(NotificationManager::class.java)
        return manager.areNotificationsEnabled() &&
            manager.getNotificationChannel(Notifier.CHANNEL_WATCH)?.importance != NotificationManager.IMPORTANCE_NONE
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

    /** The zikr is said (or skipped): let this app be until you leave it for a while. */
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
 * over the chosen apps. Runs as a quiet foreground service. Android requires its notification; it can be swiped
 * away, or turned off for good with its "Hide the notification" button (Android's switch for its category).
 */
class AppWatchService : Service() {
    companion object {
        private const val POLL_MS = 1_000L
        private const val NOTIFICATION_ID = 20

        /** The running service, if any. */
        @Volatile private var live: AppWatchService? = null

        /** Shows the current list of apps in the running service's notification. Null if it isn't running. */
        fun refresh(): Unit? = live?.refreshNotification()
    }

    /** The apps named in the notification now, to post it again only when they change. */
    private var shownApps: String? = null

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
        live = this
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
        live = null
        stopTicking()
        runCatching { unregisterReceiver(screen) }
        hideOverlay()
        super.onDestroy()
    }

    private fun appNames(store: Store) =
        store.pauseApps.map { AppPause.appName(this, it) }.sortedBy { it.lowercase() }.joinToString(", ")

    private fun refreshNotification() {
        if (appNames(Store(this)) != shownApps) goForeground()
    }

    private fun goForeground() {
        val store = Store(this)
        val s = store.s
        val apps = appNames(store)
        shownApps = apps
        val flags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        val open = PendingIntent.getActivity(
            this, 30, MainActivity.settings(this, SettingsSection.APP_PAUSE).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK), flags,
        )
        // "Hide the notification": straight to Android's switch for it.
        val hide = PendingIntent.getActivity(
            this, 31, AppPause.notificationSettings(this).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK), flags,
        )
        val notification = Notification.Builder(this, Notifier.CHANNEL_WATCH)
            .setSmallIcon(R.drawable.ic_notification)
            .setColor(Palette.green(this))
            .setContentTitle(s.sectionAppPause)
            .setContentText(s.appPauseWatching(apps))
            .setContentIntent(open)
            .addAction(Notification.Action.Builder(Icon.createWithResource(this, R.drawable.ic_notification), s.appPauseHideNotif, hide).build())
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
            onBack = {
                goHome()
                hideOverlay()
            },
            onOpen = {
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
 * [Store.pauseZikrTimes] times, the circle turns gold with a check and the app opens. Each time counts
 * towards today, like the tasbih. Until then there's a small "Skip" in the top corner that opens the app without the zikr.
 * A tap sooner after the last one than the zikr takes to say ([sayingTime]) isn't counted, so tapping fast without
 * saying it doesn't open the app.
 */
object PauseScreen {
    /** From the last tap to the app opening: long enough to see the circle turn gold and its check drawn. */
    private const val OPEN_AFTER_MS = 1_100L
    private const val OPEN_AFTER_STILL_MS = 500L

    /** The whole screen. [onOpen]: the zikr is said or skipped, so let the app through. [onBack]: Back was pressed. */
    fun build(context: Context, pkg: String, onBack: () -> Unit, onOpen: () -> Unit): View {
        val store = Store(context)
        val language = store.translationLanguage
        val s = language.s
        val app = AppPause.appName(context, pkg)
        val zikr = ZikrLibrary.random(store.activeZikrs, store.lastZikrId)
        val target = store.pauseZikrTimes.coerceAtLeast(1)

        val root = object : FrameLayout(context) {
            override fun dispatchKeyEvent(event: KeyEvent): Boolean {
                if (event.keyCode == KeyEvent.KEYCODE_BACK) {
                    if (event.action == KeyEvent.ACTION_UP) onBack()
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
            // The circle, and the note that pops up on its lower edge when a tap comes too quickly: right where the
            // eyes are, so the shake comes with its reason. It can be wider than the circle.
            val circleBox = FrameLayout(this)
            circleBox.addView(circle, FrameLayout.LayoutParams(dp(250), dp(250), Gravity.CENTER_HORIZONTAL))
            val note = tooQuickNote(s.pauseTooQuick)
            circleBox.addView(note, FrameLayout.LayoutParams(WRAP, WRAP, Gravity.BOTTOM or Gravity.CENTER_HORIZONTAL))
            content.addView(circleBox.lp(top = 20, height = dp(250)))

            if (zikr.arabic.isNotEmpty()) {
                content.addView(arabic(zikr.arabic, 30f).lp(top = 18))
            }
            content.addView(label(zikr.transliteration, 18f, bold = true).apply { gravity = Gravity.CENTER }.lp(top = 4))
            content.addView(label(zikr.meaning(language), 14f, Palette.secondary(this)).apply { gravity = Gravity.CENTER }.lp(top = 2, start = 16, end = 16))
            content.addView(label(s.pauseHint(target), 15f).apply { gravity = Gravity.CENTER }.lp(top = 18, start = 16, end = 16))

            // A small quiet "Skip" for when the app is needed right now: one tap opens it without the zikr.
            // It sits in the top corner, away from the circle and out of the thumb's easy reach, so it takes
            // meaning it.
            val skip = label(s.skip, 14f, Palette.secondary(this), bold = true).apply {
                gravity = Gravity.CENTER
                background = RippleDrawable(ColorStateList.valueOf(Color.argb(40, 255, 255, 255)), ghostFill(18), null)
                setPadding(dp(16), dp(8), dp(16), dp(8))
                setOnClickListener { onOpen() }
            }
            val skipPlace = FrameLayout.LayoutParams(WRAP, WRAP, Gravity.TOP or Gravity.END)
            root.addView(skip, skipPlace)
            // Below the status bar where the window reaches under it (it doesn't on phones with a camera cutout).
            root.setOnApplyWindowInsetsListener { _, insets ->
                @Suppress("DEPRECATION")
                skipPlace.setMargins(0, insets.systemWindowInsetTop + dp(6), insets.systemWindowInsetRight + dp(12), 0)
                skip.layoutParams = skipPlace
                insets
            }
            // Each tap has to come at least the time it takes to say the zikr after the last one (or after the
            // screen appeared). A quicker tap isn't counted and starts that time again, so tapping fast without
            // saying it never opens the app. The circle shakes, two quick ticks say "no", and the note says why.
            val saying = sayingTime(zikr)
            var nextAt = SystemClock.uptimeMillis() + saying
            val hideNote = Runnable { note.hideNote() }
            circle.setOnClickListener {
                if (circle.done) return@setOnClickListener
                val now = SystemClock.uptimeMillis()
                val tooQuick = now < nextAt
                nextAt = now + saying
                root.removeCallbacks(hideNote)
                if (tooQuick) {
                    circle.shake()
                    vibrateNo()
                    note.showNote()
                    root.postDelayed(hideNote, NOTE_MS)
                    return@setOnClickListener
                }
                note.hideNote()
                store.recordDone()
                if (!circle.tap()) {
                    vibrate(20)
                    return@setOnClickListener
                }
                skip.visibility = View.GONE
                // Done: the circle turns gold and draws its check, a few sparkles, and then the app opens.
                vibrate(250)
                Widgets.updateAll(this)
                Sparkles.burst(root, circle, gold = true)
                root.postDelayed({ onOpen() }, if (animationsOn) OPEN_AFTER_MS else OPEN_AFTER_STILL_MS)
            }
            circle.enter(delay = 80)
        }
        root.post { root.requestFocus() }
        return root
    }

    /**
     * About how long saying [zikr] once takes, briskly: its syllables (the vowel groups of its transliteration, or
     * half its Arabic letters) at [MS_PER_SYLLABLE] each. "SubhanAllah" ≈ 0.7 s, "La hawla wa la quwwata illa
     * billah" ≈ 1.7 s. Kept on the quick side so that saying it at a normal pace is never turned down.
     */
    fun sayingTime(zikr: Zikr): Long {
        var syllables = VOWELS.findAll(zikr.transliteration).count()
        if (syllables == 0) syllables = zikr.arabic.count { it in 'ء'..'ي' } / 2
        if (syllables == 0) syllables = 5
        return (syllables * MS_PER_SYLLABLE).coerceIn(MIN_SAYING_MS, MAX_SAYING_MS)
    }

    private const val MS_PER_SYLLABLE = 140L
    private const val MIN_SAYING_MS = 700L
    private const val MAX_SAYING_MS = 4_000L
    /** Latin (with Turkish and Azerbaijani letters) and Cyrillic vowels, for transliterations typed in either. */
    private val VOWELS = Regex("[aeiouâîûıöüəаеёиоуыэюя]+", RegexOption.IGNORE_CASE)

    /** How long the "too quick" note stays after the last tap that brought it. */
    private const val NOTE_MS = 3_000L

    /** A small "no" from side to side: that tap wasn't counted. */
    private fun View.shake() {
        if (!animationsOn) return
        val d = context.dpf(8f)
        ObjectAnimator.ofFloat(this, View.TRANSLATION_X, 0f, d, -d, d * 0.6f, -d * 0.6f, 0f).setDuration(340).start()
    }

    /** "Too quick, not counted": a solid pill with a gold edge, readable over the circle's glow. Hidden at first. */
    private fun Context.tooQuickNote(text: String) = label(text, 14f, Palette.text(this), bold = true).apply {
        gravity = Gravity.CENTER
        val gold = Palette.goldShape(context)
        background = GradientDrawable().apply {
            cornerRadius = dpf(22f)
            setColor(blend(Palette.page(context), gold, 0.16f))
            setStroke(dp(1), withAlpha(gold, 0.7f))
        }
        setPadding(dp(18), dp(10), dp(18), dp(10))
        elevation = dpf(6f)
        visibility = View.INVISIBLE
    }

    /** Pops up (again, if it's showing: each too-quick tap is answered). */
    private fun View.showNote() {
        animate().cancel()
        visibility = View.VISIBLE
        if (!animationsOn) { alpha = 1f; return }
        alpha = 0f
        scaleX = 0.88f; scaleY = 0.88f
        translationY = context.dpf(8f)
        animate().alpha(1f).scaleX(1f).scaleY(1f).translationY(0f).setDuration(220)
            .setInterpolator(DecelerateInterpolator(1.6f)).start()
    }

    private fun View.hideNote() {
        if (visibility != View.VISIBLE) return
        animate().cancel()
        if (!animationsOn) { visibility = View.INVISIBLE; return }
        animate().alpha(0f).setDuration(200).withEndAction { visibility = View.INVISIBLE }.start()
    }
}
