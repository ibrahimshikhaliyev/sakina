package app.zikrreminder

import android.app.Activity
import android.content.Context
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.RectF
import android.graphics.drawable.ColorDrawable
import android.hardware.GeomagneticField
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.Build
import android.os.Bundle
import android.view.Gravity
import android.view.HapticFeedbackConstants
import android.view.View
import android.view.WindowManager
import android.widget.FrameLayout
import android.widget.ScrollView
import android.widget.TextView
import kotlin.math.abs
import kotlin.math.asin
import kotlin.math.atan2
import kotlin.math.cos
import kotlin.math.min
import kotlin.math.roundToInt
import kotlin.math.sin
import kotlin.math.sqrt

/** The direction and distance to the Kaaba along the great circle (the shortest way over the Earth). */
object Qibla {
    private const val KAABA_LAT = 21.422487
    private const val KAABA_LON = 39.826206

    /** Degrees clockwise from true north. */
    fun bearing(lat: Double, lon: Double): Double {
        val p1 = Math.toRadians(lat)
        val p2 = Math.toRadians(KAABA_LAT)
        val dl = Math.toRadians(KAABA_LON - lon)
        val y = sin(dl) * cos(p2)
        val x = cos(p1) * sin(p2) - sin(p1) * cos(p2) * cos(dl)
        return (Math.toDegrees(atan2(y, x)) + 360) % 360
    }

    fun distanceKm(lat: Double, lon: Double): Double {
        val p1 = Math.toRadians(lat)
        val p2 = Math.toRadians(KAABA_LAT)
        val dp = p2 - p1
        val dl = Math.toRadians(KAABA_LON - lon)
        val a = sin(dp / 2) * sin(dp / 2) + cos(p1) * cos(p2) * sin(dl / 2) * sin(dl / 2)
        return 2 * 6371.0088 * asin(sqrt(a))
    }
}

/**
 * The Qibla screen: a compass whose dial turns with the phone, with the Kaaba on its rim in the Qibla's direction.
 * Turn until the Kaaba reaches the mark at the top: then it glows and the phone gives a short tap. Lying flat, the
 * top of the phone points the way; held upright, its back. The heading comes from the phone's rotation sensor,
 * corrected from magnetic to true north for the saved location. Without a compass, the dial shows north up.
 */
class QiblaActivity : Activity(), SensorEventListener {
    private lateinit var store: Store
    private var sensors: SensorManager? = null
    private var rotationSensor: Sensor? = null
    private var accelerometer: Sensor? = null
    private var magnetometer: Sensor? = null
    private var compass: QiblaCompass? = null
    private var status: TextView? = null
    private var hint: TextView? = null
    private var qibla = 0.0
    private var declination = 0f
    private val rotation = FloatArray(9)
    private val remapped = FloatArray(9)
    private val orientation = FloatArray(3)
    private var gravity: FloatArray? = null
    private var geomagnetic: FloatArray? = null
    private var calibrate = false
    private var aligned = false

    /** Gold text: a little lighter in the dark so it glows. */
    private val bright get() = if (Palette.isDark(this)) blend(Palette.accent(this), Color.WHITE, 0.22f) else Palette.accent(this)

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        store = Store(this)
        val s = store.s
        val column = vertical().apply { gravity = Gravity.CENTER_HORIZONTAL }
        val scroll = ScrollView(this).apply {
            isVerticalScrollBarEnabled = false
            addView(column)
        }
        val root = GlassRoot(this).apply { addView(scroll, FrameLayout.LayoutParams(MATCH, MATCH)) }
        setContentView(root)
        window.setBackgroundDrawable(ColorDrawable(Palette.page(this)))
        window.edgeToEdge(root)
        window.systemBarsFor(this)
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        scroll.setOnApplyWindowInsetsListener { _, insets ->
            @Suppress("DEPRECATION")
            column.setPadding(dp(20), insets.systemWindowInsetTop + dp(12), dp(20), insets.systemWindowInsetBottom + dp(24))
            insets
        }

        // ‹  Qibla
        //    Istanbul
        val bar = horizontal()
        bar.addView(circleButton(R.drawable.ic_ui_left, s.back, 44) { finish() })
        bar.addView(vertical().apply {
            addView(display(s.qibla, 30f))
            if (store.hasLocation && store.placeName.isNotEmpty()) addView(label(store.placeName, 13.5f, Palette.secondary(context)).lp(top = 2))
        }.lp(width = 0, weight = 1f, start = 14))
        column.addView(bar.lp(top = 8))

        if (!store.hasLocation) {
            column.addView(card().apply {
                setPadding(dp(20), dp(18), dp(20), dp(18))
                addView(label(s.qiblaNeedsLocation, 15f))
                addView(pillButton(s.qiblaSetLocation, primary = true) {
                    startActivity(MainActivity.intent(context, Tab.SETTINGS))
                    finish()
                }.lp(top = 14, width = WRAP))
            }.lp(top = 28))
            return
        }

        qibla = Qibla.bearing(store.prayerLat, store.prayerLon)
        declination = GeomagneticField(store.prayerLat.toFloat(), store.prayerLon.toFloat(), 0f, System.currentTimeMillis()).declination
        val manager = getSystemService(SensorManager::class.java)
        sensors = manager
        magnetometer = manager.getDefaultSensor(Sensor.TYPE_MAGNETIC_FIELD)
        if (magnetometer != null) {
            rotationSensor = manager.getDefaultSensor(Sensor.TYPE_ROTATION_VECTOR)
            accelerometer = manager.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)
        }
        val hasCompass = magnetometer != null && (rotationSensor != null || accelerometer != null)

        // The dial, on a round glass pane.
        val dial = FrameLayout(this).apply {
            background = glass(400) // as round as it gets
            elevation = dpf(8f)
        }
        val view = QiblaCompass(this, qibla, s.compassPoints)
        compass = view
        dial.addView(view, FrameLayout.LayoutParams(MATCH, MATCH))
        val size = min(resources.displayMetrics.widthPixels - dp(56), dp(330))
        column.addView(dial.lp(top = 26, width = size, height = size))

        status = display(if (hasCompass) "" else s.qiblaNoCompassTitle, 24f).apply { gravity = Gravity.CENTER }
        column.addView(status!!.lp(top = 26))
        hint = label(if (hasCompass) s.qiblaHoldFlat else s.qiblaNoCompass(qibla.roundToInt()), 13.5f, Palette.secondary(this)).apply {
            gravity = Gravity.CENTER
        }
        column.addView(hint!!.lp(top = 8, start = 8, end = 8))

        // 158° from north · 2,405 km to Makkah
        val row = horizontal()
        row.addView(infoTile("${qibla.roundToInt()}°", s.qiblaFromNorth).lp(width = 0, weight = 1f, end = 5))
        row.addView(infoTile(s.km(Qibla.distanceKm(store.prayerLat, store.prayerLon).roundToInt()), s.qiblaToMakkah).lp(width = 0, weight = 1f, start = 5))
        column.addView(row.lp(top = 22))
    }

    private fun infoTile(value: String, name: String): View = vertical().apply {
        background = glass(20)
        gravity = Gravity.CENTER_HORIZONTAL
        setPadding(dp(12), dp(14), dp(12), dp(14))
        val dark = Palette.isDark(context)
        addView(display(value, 26f, if (dark) blend(Palette.text(context), Palette.goldShape(context), 0.35f) else Palette.text(context)).apply {
            maxLines = 1
        })
        addView(label(name, 12f, Palette.secondary(context)).apply { gravity = Gravity.CENTER }.lp(top = 4, width = WRAP))
    }

    override fun onResume() {
        super.onResume()
        val manager = sensors ?: return
        val rotation = rotationSensor
        if (rotation != null) manager.registerListener(this, rotation, SensorManager.SENSOR_DELAY_GAME)
        else accelerometer?.let { manager.registerListener(this, it, SensorManager.SENSOR_DELAY_GAME) }
        // With the rotation sensor, the magnetometer is only listened to for its accuracy (calibration).
        magnetometer?.let { manager.registerListener(this, it, if (rotation != null) SensorManager.SENSOR_DELAY_UI else SensorManager.SENSOR_DELAY_GAME) }
    }

    override fun onPause() {
        sensors?.unregisterListener(this)
        super.onPause()
    }

    override fun onSensorChanged(event: SensorEvent) {
        when (event.sensor.type) {
            Sensor.TYPE_ROTATION_VECTOR -> SensorManager.getRotationMatrixFromVector(rotation, event.values)
            Sensor.TYPE_ACCELEROMETER -> {
                gravity = event.values.clone()
                val magnetic = geomagnetic ?: return
                if (!SensorManager.getRotationMatrix(rotation, null, event.values, magnetic)) return
            }
            Sensor.TYPE_MAGNETIC_FIELD -> {
                geomagnetic = event.values.clone()
                calibrate = event.accuracy == SensorManager.SENSOR_STATUS_UNRELIABLE || event.accuracy == SensorManager.SENSOR_STATUS_ACCURACY_LOW
                if (rotationSensor != null) { update(); return }
                val g = gravity ?: return
                if (!SensorManager.getRotationMatrix(rotation, null, g, event.values)) return
            }
            else -> return
        }
        SensorManager.getOrientation(rotation, orientation)
        if (abs(orientation[1]) > Math.PI / 4) {
            // Held upright: the way ahead is where the back of the phone faces.
            SensorManager.remapCoordinateSystem(rotation, SensorManager.AXIS_X, SensorManager.AXIS_Z, remapped)
            SensorManager.getOrientation(remapped, orientation)
        }
        compass?.setHeading(Math.toDegrees(orientation[0].toDouble()) + declination)
        update()
    }

    override fun onAccuracyChanged(sensor: Sensor, accuracy: Int) {}

    /** "Turn right 24°" or "You're facing the Qibla", with a tap when it's reached. */
    private fun update() {
        val c = compass ?: return
        if (!c.hasHeading) return
        val s = store.s
        val diff = ((qibla - c.heading + 540) % 360) - 180 // + means the Qibla is to the right
        val nowAligned = if (aligned) abs(diff) < 6 else abs(diff) < 3
        if (nowAligned && !aligned) {
            c.performHapticFeedback(if (Build.VERSION.SDK_INT >= 30) HapticFeedbackConstants.CONFIRM else HapticFeedbackConstants.CONTEXT_CLICK)
        }
        aligned = nowAligned
        c.aligned = nowAligned
        setText(status, if (aligned) s.qiblaFacing else s.qiblaTurn(right = diff > 0, degrees = abs(diff).roundToInt()))
        status?.setTextColor(if (aligned) bright else Palette.text(this))
        setText(hint, if (calibrate) s.qiblaCalibrate else s.qiblaHoldFlat)
    }

    private fun setText(view: TextView?, text: String) {
        if (view != null && view.text.toString() != text) view.text = text
    }
}

/**
 * The compass dial: ticks every 5°, the cardinal points, and the Kaaba on the rim in the Qibla's direction, with a
 * line to it from the centre. The dial turns so north points north; the mark at the top is where the phone points.
 */
class QiblaCompass(context: Context, private val qibla: Double, private val points: List<String>) : View(context) {
    /** Where the phone points, degrees clockwise from true north (smoothed). */
    var heading = 0.0
        private set
    var hasHeading = false
        private set
    /** The phone points at the Qibla: the Kaaba and its line glow. */
    var aligned = false
        set(value) { if (field != value) { field = value; invalidate() } }

    private var sinH = 0.0
    private var cosH = 1.0
    private val dark = Palette.isDark(context)
    private val accent = Palette.accent(context)
    private val gold = Palette.goldShape(context)
    private val bright = if (dark) blend(accent, Color.WHITE, 0.22f) else accent
    private val tick = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        strokeWidth = context.dpf(1.2f)
        strokeCap = Paint.Cap.ROUND
        color = if (dark) Color.argb(70, 255, 255, 255) else withAlpha(Palette.secondary(context), 0.45f)
    }
    private val tickStrong = Paint(tick).apply {
        strokeWidth = context.dpf(2f)
        color = if (dark) Color.argb(150, 255, 255, 255) else withAlpha(Palette.text(context), 0.7f)
    }
    private val letter = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        textAlign = Paint.Align.CENTER
        textSize = context.dpf(15f)
        isFakeBoldText = true
        color = Palette.secondary(context)
    }
    private val north = Paint(letter).apply { color = bright }
    private val ahead = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        strokeWidth = context.dpf(2.5f)
        strokeCap = Paint.Cap.ROUND
    }
    private val faint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        strokeWidth = context.dpf(1f)
        color = if (dark) Color.argb(30, 255, 255, 255) else withAlpha(Palette.divider(context), 1f)
    }
    private val needle = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        strokeWidth = context.dpf(2.5f)
        strokeCap = Paint.Cap.ROUND
    }
    private val kaaba = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.parseColor("#15120C") }
    private val band = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = gold }
    private val edge = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE
        strokeWidth = context.dpf(1.2f)
    }
    private val centre = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = bright }
    private val rect = RectF()

    /** A new reading from the compass; smoothed so the dial turns calmly. */
    fun setHeading(degrees: Double) {
        val r = Math.toRadians(degrees)
        if (!hasHeading) {
            sinH = sin(r); cosH = cos(r); hasHeading = true
        } else {
            sinH += (sin(r) - sinH) * 0.12
            cosH += (cos(r) - cosH) * 0.12
        }
        heading = (Math.toDegrees(atan2(sinH, cosH)) + 360) % 360
        invalidate()
    }

    override fun onDraw(canvas: Canvas) {
        val cx = width / 2f
        val cy = height / 2f
        val outer = min(width, height) / 2f
        val r = outer - context.dpf(30f) // the tick ring; the Kaaba rides in the band outside it
        fun x(angle: Double, radius: Float) = cx + sin(Math.toRadians(angle)).toFloat() * radius
        fun y(angle: Double, radius: Float) = cy - cos(Math.toRadians(angle)).toFloat() * radius

        // The way the phone points: a faint line from the centre to the mark at the top.
        canvas.drawLine(cx, cy, cx, cy - r, faint)
        canvas.drawCircle(cx, cy, r - context.dpf(46f), faint)

        // Ticks every 5°, stronger every 30°.
        for (d in 0 until 360 step 5) {
            val a = d - heading
            val len = context.dpf(if (d % 90 == 0) 12f else if (d % 30 == 0) 8f else 4f)
            canvas.drawLine(x(a, r), y(a, r), x(a, r - len), y(a, r - len), if (d % 30 == 0) tickStrong else tick)
        }
        // N E S W, upright.
        val lr = r - context.dpf(30f)
        for (i in 0..3) {
            val a = i * 90 - heading
            val p = if (i == 0) north else letter
            canvas.drawText(points[i], x(a, lr), y(a, lr) + p.textSize * 0.36f, p)
        }

        // The line to the Kaaba and the Kaaba on the rim.
        val qa = qibla - heading
        val glow = aligned
        val lineColor = if (glow) gold else withAlpha(bright, 0.85f)
        needle.color = lineColor
        if (glow) needle.setShadowLayer(context.dpf(6f), 0f, 0f, withAlpha(gold, 0.9f)) else needle.clearShadowLayer()
        canvas.drawLine(x(qa, context.dpf(10f)), y(qa, context.dpf(10f)), x(qa, r + context.dpf(2f)), y(qa, r + context.dpf(2f)), needle)
        drawKaaba(canvas, x(qa, outer - context.dpf(15f)), y(qa, outer - context.dpf(15f)), context.dpf(if (glow) 22f else 18f), glow)

        // The mark at the top: where the phone points. Gold when it points at the Qibla.
        ahead.color = if (glow) gold else withAlpha(Palette.text(context), 0.85f)
        canvas.drawLine(cx, cy - r + context.dpf(1f), cx, cy - r + context.dpf(18f), ahead)

        canvas.drawCircle(cx, cy, context.dpf(4.5f), centre)
    }

    /** A small Kaaba: a dark cube with the gold band of its cover, upright whatever the dial's angle. */
    private fun drawKaaba(canvas: Canvas, x: Float, y: Float, size: Float, glow: Boolean) {
        val h = size / 2
        rect.set(x - h, y - h, x + h, y + h)
        if (glow) kaaba.setShadowLayer(context.dpf(10f), 0f, 0f, withAlpha(gold, 0.95f)) else kaaba.clearShadowLayer()
        canvas.drawRoundRect(rect, size * 0.12f, size * 0.12f, kaaba)
        rect.set(x - h, y - h + size * 0.22f, x + h, y - h + size * 0.36f)
        canvas.drawRect(rect, band)
        edge.color = if (glow) gold else withAlpha(gold, 0.7f)
        rect.set(x - h, y - h, x + h, y + h)
        canvas.drawRoundRect(rect, size * 0.12f, size * 0.12f, edge)
    }
}
