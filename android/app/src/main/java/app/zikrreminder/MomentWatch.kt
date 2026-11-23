package app.zikrreminder

import android.Manifest
import android.app.PendingIntent
import android.app.job.JobInfo
import android.app.job.JobParameters
import android.app.job.JobScheduler
import android.app.job.JobService
import android.bluetooth.BluetoothDevice
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.net.NetworkRequest
import android.net.wifi.WifiManager
import android.os.Build
import java.util.Calendar

/**
 * Sunnah moments: notices leaving and coming home (the home Wi-Fi), getting into the car (its Bluetooth)
 * and going to bed (the phone put on charge in the evening), and shows the dua for that moment.
 * They come even in quiet hours, because they follow something you just did.
 *
 * - Coming home: Android wakes the app when a Wi-Fi network connects; if it's the home one, that's arriving.
 * - Leaving: Android can't wake an app when Wi-Fi disconnects, so while at home a job waits for the phone to
 *   switch to mobile data. A minute later, if it still isn't back on the home Wi-Fi, you've left.
 *   (So leaving needs mobile data on, and comes a minute or two after you leave.)
 * - Reading the Wi-Fi name needs location access "all the time"; the location itself is never used.
 */
object MomentWatch {
    private const val JOB_LEAVE = 41
    private const val JOB_BEDTIME = 42
    private const val REQUEST_WIFI = 40
    private const val REQUEST_LEAVE_CHECK = 43

    /** A Wi-Fi drop shorter than this isn't "leaving"; coming back within this isn't "coming home" either. */
    private const val LEAVE_CONFIRM_MS = 60_000L
    private const val COME_BACK_GAP_MS = 15 * 60_000L
    private const val MIN_TIME_HOME_MS = 10 * 60_000L

    /** The bedtime window ends at 04:00. */
    private const val NIGHT_END_MINUTE = 4 * 60

    /** At app start, after a restart or a settings change: (re)starts whatever is turned on. */
    fun setUp(context: Context) {
        val store = Store(context)
        runCatching { watchWifi(context, store) }
        runCatching { scheduleBedtime(context, store) }
    }

    // MARK: Home

    fun hasHomePermission(context: Context): Boolean {
        val fine = context.checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED
        val background = Build.VERSION.SDK_INT < 29 ||
            context.checkSelfPermission(Manifest.permission.ACCESS_BACKGROUND_LOCATION) == PackageManager.PERMISSION_GRANTED
        return fine && background
    }

    /** The name of the Wi-Fi the phone is on, or null (not on Wi-Fi, no permission, or location turned off). */
    fun currentWifi(context: Context): String? {
        val wifi = context.getSystemService(WifiManager::class.java) ?: return null
        @Suppress("DEPRECATION")
        val info = wifi.connectionInfo ?: return null
        @Suppress("DEPRECATION")
        val ssid = info.ssid?.removeSurrounding("\"") ?: return null
        return ssid.takeIf { it.isNotBlank() && it != WifiManager.UNKNOWN_SSID.removeSurrounding("\"") && it != "<unknown ssid>" }
    }

    private fun wifiIntent(context: Context, create: Boolean): PendingIntent? = PendingIntent.getBroadcast(
        context, REQUEST_WIFI,
        Intent(context, ReminderReceiver::class.java).setAction(ReminderReceiver.ACTION_WIFI),
        (if (create) PendingIntent.FLAG_UPDATE_CURRENT else PendingIntent.FLAG_NO_CREATE) or PendingIntent.FLAG_MUTABLE,
    )

    private fun watchWifi(context: Context, store: Store) {
        val connectivity = context.getSystemService(ConnectivityManager::class.java)
        val jobs = context.getSystemService(JobScheduler::class.java)
        if (!store.momentHome || store.homeWifi.isEmpty() || !hasHomePermission(context)) {
            wifiIntent(context, create = false)?.let {
                runCatching { connectivity.unregisterNetworkCallback(it) }
                it.cancel()
            }
            jobs.cancel(JOB_LEAVE)
            return
        }
        // On the home Wi-Fi now but not marked home (just set up, or a missed broadcast): mark it quietly.
        // Never quietly mark "away": this also runs when the clock syncs as the Wi-Fi drops, which is exactly
        // when the leave check below must still see "home" and say the dua for leaving.
        if (currentWifi(context) == store.homeWifi && !store.atHome) {
            store.atHome = true
            store.homeJoinedAt = System.currentTimeMillis()
        }
        val request = NetworkRequest.Builder().addTransportType(NetworkCapabilities.TRANSPORT_WIFI).build()
        connectivity.registerNetworkCallback(request, wifiIntent(context, create = true)!!) // replaces an earlier one
        if (store.atHome) scheduleLeaveJob(context, delayMs = 0) else jobs.cancel(JOB_LEAVE)
    }

    /** A Wi-Fi network connected. */
    fun onWifi(context: Context) {
        val store = Store(context)
        if (!store.momentHome || store.homeWifi.isEmpty()) return
        if (currentWifi(context) != store.homeWifi) return
        val now = System.currentTimeMillis()
        if (!store.atHome) {
            store.atHome = true
            store.homeJoinedAt = now
            if (now - store.homeLeftAt > COME_BACK_GAP_MS) {
                Notifier.showMoment(context, store, Moments.comingHome, store.s.momentComingTitle)
            }
        }
        scheduleLeaveJob(context, delayMs = 0)
    }

    /** Runs once the phone's main connection is mobile data (it isn't while the home Wi-Fi works). */
    private fun scheduleLeaveJob(context: Context, delayMs: Long) {
        val job = JobInfo.Builder(JOB_LEAVE, ComponentName(context, MomentJobService::class.java))
            .setRequiredNetwork(NetworkRequest.Builder().addTransportType(NetworkCapabilities.TRANSPORT_CELLULAR).build())
            .setMinimumLatency(delayMs)
            .setPersisted(true)
            .build()
        context.getSystemService(JobScheduler::class.java).schedule(job)
    }

    private fun onLeaveJob(context: Context) {
        Scheduler.exact(
            context, System.currentTimeMillis() + LEAVE_CONFIRM_MS,
            Scheduler.broadcast(context, REQUEST_LEAVE_CHECK, ReminderReceiver.ACTION_LEAVE_CHECK),
        )
    }

    /** A minute after the phone switched to mobile data: still not on the home Wi-Fi means you've left. */
    fun confirmLeft(context: Context) {
        val store = Store(context)
        if (!store.momentHome || !store.atHome) return
        if (currentWifi(context) == store.homeWifi) {
            // Still home (a short drop, or the Wi-Fi has no internet): look again later, not in a tight loop.
            scheduleLeaveJob(context, delayMs = 15 * 60_000L)
            return
        }
        val now = System.currentTimeMillis()
        store.atHome = false
        store.homeLeftAt = now
        if (now - store.homeJoinedAt > MIN_TIME_HOME_MS) {
            Notifier.showMoment(context, store, Moments.leavingHome, store.s.momentLeavingTitle)
        }
    }

    // MARK: Bedtime

    private fun minuteOfDay(time: Long): Int {
        val c = Calendar.getInstance().apply { timeInMillis = time }
        return c.get(Calendar.HOUR_OF_DAY) * 60 + c.get(Calendar.MINUTE)
    }

    /** Which evening a time belongs to (after midnight still counts as the night before). */
    private fun nightKey(time: Long): String {
        val c = Calendar.getInstance().apply { timeInMillis = time }
        if (minuteOfDay(time) < NIGHT_END_MINUTE) c.add(Calendar.DAY_OF_YEAR, -1)
        return "${c.get(Calendar.YEAR)}-${c.get(Calendar.MONTH) + 1}-${c.get(Calendar.DAY_OF_MONTH)}"
    }

    /** Tonight's window: from the bedtime minute until 04:00. */
    private fun tonight(store: Store, now: Long): Pair<Long, Long> {
        val start = QuietPeriod.at(now, if (minuteOfDay(now) < NIGHT_END_MINUTE) -1 else 0, store.bedtimeMinute)
        return start to QuietPeriod.at(start, 1, NIGHT_END_MINUTE)
    }

    /** A job that runs when the phone is charging, from the start of the next bedtime window. */
    fun scheduleBedtime(context: Context, store: Store) {
        val jobs = context.getSystemService(JobScheduler::class.java)
        if (!store.momentBedtime) {
            jobs.cancel(JOB_BEDTIME)
            return
        }
        val now = System.currentTimeMillis()
        val (start, end) = tonight(store, now)
        val from = if (store.lastBedtimeNight != nightKey(start) && now < end) maxOf(now, start) else QuietPeriod.at(start, 1, store.bedtimeMinute)
        val job = JobInfo.Builder(JOB_BEDTIME, ComponentName(context, MomentJobService::class.java))
            .setRequiresCharging(true)
            .setMinimumLatency((from - now).coerceAtLeast(0))
            .setPersisted(true)
            .build()
        jobs.schedule(job)
    }

    private fun onBedtimeJob(context: Context) {
        val store = Store(context)
        val now = System.currentTimeMillis()
        val (start, end) = tonight(store, now)
        if (store.momentBedtime && now in start until end && store.lastBedtimeNight != nightKey(now)) {
            store.lastBedtimeNight = nightKey(now)
            Notifier.showBedtime(context, store)
        }
        scheduleBedtime(context, store)
    }

    fun onJob(context: Context, jobId: Int) {
        when (jobId) {
            JOB_LEAVE -> onLeaveJob(context)
            JOB_BEDTIME -> onBedtimeJob(context)
        }
    }

    // MARK: Car

    /** Paired Bluetooth devices (name, address), for choosing the car. Needs "Nearby devices" on Android 12+. */
    fun pairedDevices(context: Context): List<Pair<String, String>> {
        val adapter = context.getSystemService(android.bluetooth.BluetoothManager::class.java)?.adapter ?: return emptyList()
        return runCatching {
            @Suppress("MissingPermission")
            adapter.bondedDevices.map { (it.name ?: it.address) to it.address }.sortedBy { it.first.lowercase() }
        }.getOrDefault(emptyList())
    }

    fun hasCarPermission(context: Context) = Build.VERSION.SDK_INT < 31 ||
        context.checkSelfPermission(Manifest.permission.BLUETOOTH_CONNECT) == PackageManager.PERMISSION_GRANTED
}

/** Runs the jobs above (leaving home, bedtime). */
class MomentJobService : JobService() {
    override fun onStartJob(params: JobParameters): Boolean {
        MomentWatch.onJob(this, params.jobId)
        return false
    }

    override fun onStopJob(params: JobParameters) = false
}

/** The phone connected to a Bluetooth device: if it's the car, the dua for riding. */
class CarReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != BluetoothDevice.ACTION_ACL_CONNECTED) return
        val store = Store(context)
        if (!store.momentCar || store.carAddress.isEmpty()) return
        val device = if (Build.VERSION.SDK_INT >= 33) {
            intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE, BluetoothDevice::class.java)
        } else {
            @Suppress("DEPRECATION") intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE)
        }
        if (device?.address != store.carAddress) return
        val now = System.currentTimeMillis()
        if (now - store.lastCarAt < 10 * 60_000L) return // the same trip (it reconnected)
        store.lastCarAt = now
        Notifier.showMoment(context, store, Moments.riding, store.s.momentRidingTitle)
    }
}
