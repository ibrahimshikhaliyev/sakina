package app.zikrreminder

import android.app.Activity
import android.content.ClipData
import android.content.ContentProvider
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.database.Cursor
import android.database.MatrixCursor
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.LinearGradient
import android.graphics.Paint
import android.graphics.RadialGradient
import android.graphics.RectF
import android.graphics.Shader
import android.graphics.Typeface
import android.net.Uri
import android.os.Environment
import android.os.ParcelFileDescriptor
import android.provider.MediaStore
import android.provider.OpenableColumns
import android.text.Layout
import android.text.StaticLayout
import android.text.TextDirectionHeuristics
import android.text.TextPaint
import android.text.TextUtils
import android.widget.Toast
import java.io.File
import java.io.FileNotFoundException
import kotlin.concurrent.thread
import kotlin.math.abs

/**
 * A picture of a zikr, an adhkar text or a dua to send to someone: the night sky of the app's theme with a gold
 * frame, the Arabic in Amiri with a soft glow, its transliteration and meaning, its virtue and source, and at the
 * bottom the Sakina mark as a scene: tonight's moon over still water, its reflection breaking into the icon's three
 * lines, and the name. A post (4:5), which chat apps and feeds show whole, or a story (9:16), which fills the screen.
 */
object ShareCard {
    class Content(
        val arabic: String,
        val transliteration: String = "",
        val meaning: String = "",
        /** A virtue or hadith, shown in gold under the meaning. */
        val note: String? = null,
        val source: String? = null,
    ) {
        /** Only the Arabic, nothing else (when there's something else to leave out). */
        val canBeArabicOnly: Boolean
            get() = arabic.isNotBlank() && (transliteration.isNotBlank() || meaning.isNotBlank() || !note.isNullOrBlank() || !source.isNullOrBlank())

        fun arabicOnly() = Content(arabic)
    }

    /**
     * The picture's size. [top]: where the texts start (in a story, below the app's name bar); [horizon]: where the
     * sky meets the water. A story keeps its texts and mark clear of the reply bar at the bottom.
     */
    enum class Format(val height: Int, val top: Float, val horizon: Float) {
        POST(1350, 140f, 1350 - 185f),
        STORY(1920, 270f, 1920 - 300f),
    }

    private const val W = 1080
    private const val DIR = "share"

    /**
     * Opens the share sheet (ShareSheet): the picture, its size, Arabic only and the language of the meaning.
     * [content] makes the texts in a language; [languages] are those the texts have (one hides the choice).
     */
    fun share(activity: Activity, languages: List<TranslationLanguage> = TranslationLanguage.entries, content: (TranslationLanguage) -> Content) =
        ShareSheet.show(activity, languages, content)

    /** Opens Android's share sheet with [bitmap] (saved to the app's cache first, off the main thread). */
    fun send(activity: Activity, bitmap: Bitmap) {
        val app = activity.applicationContext
        val s = Store(app).s
        thread {
            val uri = runCatching { save(app, bitmap) }.getOrNull()
            activity.runOnUiThread {
                if (uri == null) {
                    Toast.makeText(activity, s.shareFailed, Toast.LENGTH_SHORT).show()
                    return@runOnUiThread
                }
                val send = Intent(Intent.ACTION_SEND).apply {
                    type = "image/png"
                    putExtra(Intent.EXTRA_STREAM, uri)
                    clipData = ClipData.newUri(activity.contentResolver, "Sakina", uri) // the preview in the share sheet
                    addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                }
                runCatching { activity.startActivity(Intent.createChooser(send, s.shareTitle)) }
            }
        }
    }

    /** Keeps only the newest picture: an older one may still be open in the app it was sent to, but not for long. */
    private fun save(context: Context, bitmap: Bitmap): Uri {
        val dir = File(context.cacheDir, DIR).apply { mkdirs() }
        dir.listFiles()?.forEach { it.delete() }
        val file = File(dir, "sakina-${System.currentTimeMillis()}.png")
        file.outputStream().use { bitmap.compress(Bitmap.CompressFormat.PNG, 100, it) }
        return ShareProvider.uri(file.name)
    }

    /** Saves [bitmap] to the phone's photos, in Pictures/Sakina (no permission needed on Android 10+). */
    fun saveToPhotos(context: Context, bitmap: Bitmap): Boolean = runCatching {
        val resolver = context.contentResolver
        val values = ContentValues().apply {
            put(MediaStore.Images.Media.DISPLAY_NAME, "Sakina-${System.currentTimeMillis()}.png")
            put(MediaStore.Images.Media.MIME_TYPE, "image/png")
            put(MediaStore.Images.Media.RELATIVE_PATH, "${Environment.DIRECTORY_PICTURES}/Sakina")
            put(MediaStore.Images.Media.IS_PENDING, 1)
        }
        val uri = resolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values) ?: return false
        val written = resolver.openOutputStream(uri)?.use { bitmap.compress(Bitmap.CompressFormat.PNG, 100, it) } ?: false
        if (!written) {
            resolver.delete(uri, null, null)
            return false
        }
        resolver.update(uri, ContentValues().apply { put(MediaStore.Images.Media.IS_PENDING, 0) }, null, null)
        true
    }.getOrDefault(false)

    fun render(context: Context, content: Content, format: Format = Format.POST): Bitmap {
        val store = Store(context)
        val colors = Themes.colors(store.appTheme, true) // always the theme's night look
        val gold = colors.gold
        val accent = colors.accent
        val h = format.height
        val horizon = format.horizon
        val bitmap = Bitmap.createBitmap(W, h, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        drawSky(canvas, colors, h, horizon)
        drawFrame(canvas, gold, h)

        // The texts, shrunk together until they fit between the frame's top and the moon.
        val top = format.top
        val bottom = horizon - 115f
        val width = W - 2 * 130
        val amiri = ArabicFont.face(context)
        val serif = Typeface.create(Typeface.SERIF, 500, false)
        val italic = Typeface.create(Typeface.DEFAULT, Typeface.ITALIC)
        // Alone, the Arabic is the whole picture: larger.
        val alone = content.transliteration.isBlank() && content.meaning.isBlank() && content.note.isNullOrBlank() && content.source.isNullOrBlank()
        val baseArabic = (if (alone) 1.3f else 1f) * when {
            content.arabic.length > 400 -> 44f
            content.arabic.length > 160 -> 54f
            content.arabic.length > 60 -> 70f
            else -> 96f
        }

        class Block(val layout: StaticLayout, val gapBefore: Float, val ornament: Boolean = false)

        fun layout(text: String, size: Float, color: Int, face: Typeface, spacing: Float, rtl: Boolean = false, caps: Boolean = false, maxLines: Int = Int.MAX_VALUE): StaticLayout {
            val paint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
                textSize = size
                this.color = color
                typeface = face
                if (caps) letterSpacing = 0.12f
            }
            val shown = if (caps) context.upper(text) else text
            return StaticLayout.Builder.obtain(shown, 0, shown.length, paint, width)
                .setAlignment(Layout.Alignment.ALIGN_CENTER)
                .setLineSpacing(0f, spacing)
                .setIncludePad(true)
                .setTextDirection(if (rtl) TextDirectionHeuristics.RTL else TextDirectionHeuristics.FIRSTSTRONG_LTR)
                .setMaxLines(maxLines)
                .setEllipsize(TextUtils.TruncateAt.END)
                .build()
        }

        fun blocks(scale: Float, withNote: Boolean, maxLines: Int): List<Block> {
            val list = mutableListOf<Block>()
            if (content.arabic.isNotBlank()) {
                list += Block(layout(content.arabic, baseArabic * scale, blend(colors.text, gold, 0.3f), amiri, 1.22f, rtl = true, maxLines = maxLines), 0f)
            }
            val latin = list.isEmpty()
            if (content.transliteration.isNotBlank()) {
                list += Block(layout(content.transliteration, 36f * scale, colors.secondary, italic, 1.12f, maxLines = maxLines), if (latin) 0f else 64f * scale, ornament = !latin)
            }
            if (content.meaning.isNotBlank()) {
                val first = list.isEmpty()
                val size = if (first) 50f else 40f
                list += Block(
                    layout(content.meaning, size * scale, if (first) colors.text else blend(colors.text, colors.secondary, 0.2f), if (first) serif else Typeface.DEFAULT, 1.16f, maxLines = maxLines),
                    when { first -> 0f; content.transliteration.isNotBlank() -> 18f * scale; else -> 64f * scale },
                    ornament = !first && content.transliteration.isBlank(),
                )
            }
            if (withNote && !content.note.isNullOrBlank()) {
                list += Block(layout(content.note, 31f * scale, withAlpha(blend(gold, Color.WHITE, 0.15f), 0.95f), Typeface.DEFAULT, 1.16f, maxLines = maxLines), 46f * scale)
            }
            if (!content.source.isNullOrBlank()) {
                list += Block(layout(content.source, 23f * scale, colors.secondary, Typeface.DEFAULT_BOLD, 1.1f, caps = true, maxLines = 2), 20f * scale)
            }
            return list
        }

        fun height(list: List<Block>) = list.sumOf { (it.gapBefore + it.layout.height).toDouble() }.toFloat()

        var chosen: List<Block>? = null
        attempts@ for (withNote in listOf(true, false)) {
            var scale = 1f
            while (scale >= 0.55f) {
                val list = blocks(scale, withNote, Int.MAX_VALUE)
                if (height(list) <= bottom - top) { chosen = list; break@attempts }
                scale -= 0.05f
            }
        }
        val list = chosen ?: blocks(0.55f, false, 9)

        // A soft gold glow behind the Arabic (or the first text), as if the moon lit it.
        val total = height(list)
        var y = top + (bottom - top - total) * 0.45f
        val first = list.firstOrNull()
        if (first != null) drawGlow(canvas, W / 2f, y + first.layout.height / 2f, minOf(330f, first.layout.height / 2f + 150f), gold)
        for (b in list) {
            y += b.gapBefore
            if (b.ornament) drawDivider(canvas, W / 2f, y - b.gapBefore / 2f, gold)
            canvas.save()
            canvas.translate(130f, y)
            b.layout.draw(canvas)
            canvas.restore()
            y += b.layout.height
        }

        drawStillWater(canvas, gold, Hijri.today(store).day, horizon)
        drawName(context, canvas, gold, accent, baseline = horizon + 87f)
        return bitmap
    }

    private fun drawSky(canvas: Canvas, colors: ThemeColors, h: Int, horizon: Float) {
        val paint = Paint(Paint.ANTI_ALIAS_FLAG)
        canvas.drawColor(colors.page)
        val sky = colors.sky ?: intArrayOf(withAlpha(colors.accent, 0.14f), withAlpha(colors.accent, 0.1f), withAlpha(colors.gold, 0.08f))
        fun glow(x: Float, y: Float, radius: Float, color: Int) {
            paint.shader = RadialGradient(x, y, radius, color, Color.TRANSPARENT, Shader.TileMode.CLAMP)
            canvas.drawRect(0f, 0f, W.toFloat(), h.toFloat(), paint)
        }
        glow(W / 2f, -140f, 1150f, sky[0])
        glow(-90f, h * 0.38f, 980f, sky[1])
        glow(W * 1.08f, h * 0.62f, 1000f, sky[2])
        glow(W * 1.02f, h * 1.04f, 860f, withAlpha(colors.gold, 0.14f))
        paint.shader = null
        // Stars, the same every time, only above the horizon.
        var seed = 11L
        fun next(): Float { seed = (seed * 1103515245L + 12345L) and 0x7fffffffL; return seed / 2147483647f }
        val star = blend(Color.WHITE, colors.accent, 0.18f)
        repeat(110 * h / 1350) {
            val x = next() * W
            val yy = next() * (horizon - 30f)
            val size = 1.2f + next() * 2.6f
            paint.color = withAlpha(star, (0.12f + next() * 0.5f) * (1f - yy / horizon * 0.5f))
            canvas.drawCircle(x, yy, size, paint)
        }
        // The water: a little darker than the sky, with faint ripples that brighten toward the moon's path.
        paint.shader = LinearGradient(0f, horizon, 0f, h.toFloat(), Color.TRANSPARENT, withAlpha(Color.BLACK, 0.3f), Shader.TileMode.CLAMP)
        canvas.drawRect(0f, horizon, W.toFloat(), h.toFloat(), paint)
        paint.shader = null
        repeat(36) {
            val x = next() * W
            val yy = horizon + 12f + next() * (h - 90f - horizon)
            val length = 16f + next() * 64f
            val near = 1f - (abs(x - W / 2f) / (W / 2f)).coerceIn(0f, 1f)
            paint.color = withAlpha(star, 0.04f + near * near * 0.16f)
            canvas.drawRoundRect(x - length / 2, yy, x + length / 2, yy + 2f, 1f, 1f, paint)
        }
    }

    /** A double gold frame. */
    private fun drawFrame(canvas: Canvas, gold: Int, h: Int) {
        val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply { style = Paint.Style.STROKE }
        paint.strokeWidth = 2.6f
        paint.color = withAlpha(gold, 0.5f)
        canvas.drawRoundRect(RectF(44f, 44f, W - 44f, h - 44f), 38f, 38f, paint)
        paint.strokeWidth = 1.3f
        paint.color = withAlpha(gold, 0.24f)
        canvas.drawRoundRect(RectF(60f, 60f, W - 60f, h - 60f), 28f, 28f, paint)
    }

    /** A soft gold glow. */
    private fun drawGlow(canvas: Canvas, cx: Float, cy: Float, r: Float, gold: Int) {
        val glow = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            shader = RadialGradient(cx, cy, r, withAlpha(gold, 0.1f), Color.TRANSPARENT, Shader.TileMode.CLAMP)
        }
        canvas.drawCircle(cx, cy, r, glow)
    }

    /**
     * The Sakina mark as a scene: tonight's moon low over the horizon, and its reflection on the still water
     * breaking into three lines with the icon's proportions.
     */
    private fun drawStillWater(canvas: Canvas, gold: Int, hijriDay: Int, horizon: Float) {
        val cx = W / 2f
        val light = blend(gold, Color.WHITE, 0.35f)
        val paint = Paint(Paint.ANTI_ALIAS_FLAG)
        // The horizon: a hairline that fades out toward the frame.
        paint.strokeWidth = 1.6f
        paint.shader = LinearGradient(110f, 0f, W - 110f, 0f, intArrayOf(Color.TRANSPARENT, withAlpha(gold, 0.34f), Color.TRANSPARENT), null, Shader.TileMode.CLAMP)
        canvas.drawLine(110f, horizon, W - 110f, horizon, paint)
        // The moon's path on the water: a long, narrow glow.
        canvas.save()
        canvas.scale(0.4f, 1f, cx, horizon)
        paint.shader = RadialGradient(cx, horizon + 20f, 150f, withAlpha(gold, 0.18f), Color.TRANSPARENT, Shader.TileMode.CLAMP)
        canvas.drawCircle(cx, horizon + 20f, 150f, paint)
        canvas.restore()
        // The moon as it is tonight (never thinner than a visible crescent), its glow, and its unlit part, faintly.
        val r = 32f
        val my = horizon - 54f
        paint.shader = RadialGradient(cx, my, r * 2.8f, withAlpha(gold, 0.3f), Color.TRANSPARENT, Shader.TileMode.CLAMP)
        canvas.drawCircle(cx, my, r * 2.8f, paint)
        paint.shader = null
        paint.color = withAlpha(gold, 0.09f)
        canvas.drawCircle(cx, my, r, paint)
        paint.color = Color.WHITE // opaque again: a paint's alpha also dims its gradient
        paint.shader = LinearGradient(0f, my - r, 0f, my + r, light, gold, Shader.TileMode.CLAMP)
        canvas.drawPath(moonLitPath(cx, my, r, hijriDay.coerceIn(3, 27)), paint)
        // The reflection: three lines with round ends, shorter as they go down.
        paint.strokeCap = Paint.Cap.ROUND
        paint.strokeWidth = 7f
        paint.shader = LinearGradient(0f, horizon, 0f, horizon + 30f, light, gold, Shader.TileMode.CLAMP)
        for ((dy, half) in listOf(0f to 56f, 15f to 29f, 29f to 14.5f)) {
            canvas.drawLine(cx - half, horizon + dy, cx + half, horizon + dy, paint)
        }
    }

    /** A gold diamond between two fading lines. */
    private fun drawDivider(canvas: Canvas, cx: Float, cy: Float, gold: Int) {
        val line = Paint(Paint.ANTI_ALIAS_FLAG).apply { strokeWidth = 2f }
        for (dir in listOf(-1f, 1f)) {
            line.shader = LinearGradient(cx + dir * 18f, cy, cx + dir * 120f, cy, withAlpha(gold, 0.6f), Color.TRANSPARENT, Shader.TileMode.CLAMP)
            canvas.drawLine(cx + dir * 18f, cy, cx + dir * 120f, cy, line)
        }
        val fill = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = withAlpha(gold, 0.85f) }
        canvas.save()
        canvas.rotate(45f, cx, cy)
        canvas.drawRect(cx - 6f, cy - 6f, cx + 6f, cy + 6f, fill)
        canvas.restore()
    }

    /** The name under the water, in Latin letters and in Arabic: SAKINA ◆ سكينة. */
    private fun drawName(context: Context, canvas: Canvas, gold: Int, accent: Int, baseline: Float) {
        val color = withAlpha(blend(gold, accent, 0.3f), 0.85f)
        val latin = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
            textSize = 24f
            typeface = Typeface.DEFAULT_BOLD
            letterSpacing = 0.34f
            this.color = color
        }
        val arabic = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
            textSize = 34f
            typeface = ArabicFont.face(context)
            this.color = color
        }
        val name = "SAKINA"
        val word = "سكينة"
        val gap = 24f
        val diamond = 5f
        val nameWidth = latin.measureText(name)
        val total = nameWidth + gap + 2 * diamond + gap + arabic.measureText(word)
        val x = (W - total) / 2f
        canvas.drawText(name, x, baseline, latin)
        val dx = x + nameWidth + gap + diamond
        val dy = baseline - 9f
        canvas.save()
        canvas.rotate(45f, dx, dy)
        canvas.drawRect(dx - diamond / 1.4f, dy - diamond / 1.4f, dx + diamond / 1.4f, dy + diamond / 1.4f, Paint(Paint.ANTI_ALIAS_FLAG).apply { this.color = color })
        canvas.restore()
        canvas.drawText(word, dx + diamond + gap, baseline, arabic)
    }
}

/**
 * Hands the share pictures (in the app's cache) to the app they're shared with, for as long as that app was given
 * access by the share. Only reads, only those files. (No AndroidX, so no FileProvider.)
 */
class ShareProvider : ContentProvider() {
    companion object {
        private const val AUTHORITY = "app.zikrreminder.share"
        private val NAME = Regex("sakina-\\d+\\.png")

        fun uri(name: String): Uri = Uri.Builder().scheme("content").authority(AUTHORITY).appendPath(name).build()
    }

    private fun file(uri: Uri): File? {
        val name = uri.lastPathSegment ?: return null
        if (!NAME.matches(name)) return null
        return File(File(context!!.cacheDir, "share"), name).takeIf { it.isFile }
    }

    override fun onCreate() = true

    override fun getType(uri: Uri): String = "image/png"

    override fun openFile(uri: Uri, mode: String): ParcelFileDescriptor {
        if (mode != "r") throw SecurityException("read only")
        val file = file(uri) ?: throw FileNotFoundException(uri.toString())
        return ParcelFileDescriptor.open(file, ParcelFileDescriptor.MODE_READ_ONLY)
    }

    override fun query(uri: Uri, projection: Array<out String>?, selection: String?, selectionArgs: Array<out String>?, sortOrder: String?): Cursor {
        val file = file(uri)
        val columns = projection ?: arrayOf(OpenableColumns.DISPLAY_NAME, OpenableColumns.SIZE)
        val cursor = MatrixCursor(columns)
        if (file != null) {
            cursor.addRow(columns.map {
                when (it) {
                    OpenableColumns.DISPLAY_NAME -> "Sakina.png"
                    OpenableColumns.SIZE -> file.length()
                    else -> null
                }
            })
        }
        return cursor
    }

    override fun insert(uri: Uri, values: ContentValues?): Uri? = null
    override fun update(uri: Uri, values: ContentValues?, selection: String?, selectionArgs: Array<out String>?) = 0
    override fun delete(uri: Uri, selection: String?, selectionArgs: Array<out String>?) = 0
}
