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
import android.graphics.Path
import android.graphics.RadialGradient
import android.graphics.RectF
import android.graphics.Shader
import android.graphics.Typeface
import android.net.Uri
import android.os.ParcelFileDescriptor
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

/**
 * A picture of a zikr, an adhkar text or a dua to send to someone: the night sky of the app's theme with a gold
 * frame, the Arabic in Amiri over a faint eight-pointed star, its transliteration and meaning, its virtue and
 * source, and a small Sakina mark. 1080 × 1350 (4:5), which chat apps and stories show whole.
 */
object ShareCard {
    class Content(
        val arabic: String,
        val transliteration: String = "",
        val meaning: String = "",
        /** A virtue or hadith, shown in gold under the meaning. */
        val note: String? = null,
        val source: String? = null,
    )

    private const val W = 1080
    private const val H = 1350
    private const val DIR = "share"

    /** Draws the picture off the main thread, then opens Android's share sheet with it. */
    fun share(activity: Activity, content: Content) {
        val app = activity.applicationContext
        val s = Store(app).s
        thread {
            val uri = runCatching { save(app, render(activity, content)) }.getOrNull()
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
        bitmap.recycle()
        return ShareProvider.uri(file.name)
    }

    fun render(context: Context, content: Content): Bitmap {
        val store = Store(context)
        val colors = Themes.colors(store.appTheme, true) // always the theme's night look
        val gold = colors.gold
        val accent = colors.accent
        val bitmap = Bitmap.createBitmap(W, H, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        drawSky(canvas, colors)
        drawFrame(canvas, gold, colors.page)

        // The texts, shrunk together until they fit between the frame's top and the mark at the bottom.
        val top = 150f
        val bottom = H - 210f
        val width = W - 2 * 130
        val amiri = ArabicFont.face(context)
        val serif = Typeface.create(Typeface.SERIF, 500, false)
        val italic = Typeface.create(Typeface.DEFAULT, Typeface.ITALIC)
        val baseArabic = when {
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

        // A faint eight-pointed star behind the Arabic (or the first text).
        val total = height(list)
        var y = top + (bottom - top - total) * 0.45f
        val first = list.firstOrNull()
        if (first != null) drawStar(canvas, W / 2f, y + first.layout.height / 2f, minOf(330f, first.layout.height / 2f + 150f), gold)
        for (b in list) {
            y += b.gapBefore
            if (b.ornament) drawDivider(canvas, W / 2f, y - b.gapBefore / 2f, gold)
            canvas.save()
            canvas.translate(130f, y)
            b.layout.draw(canvas)
            canvas.restore()
            y += b.layout.height
        }

        drawMark(context, canvas, gold, accent)
        return bitmap
    }

    private fun drawSky(canvas: Canvas, colors: ThemeColors) {
        val paint = Paint(Paint.ANTI_ALIAS_FLAG)
        canvas.drawColor(colors.page)
        val sky = colors.sky ?: intArrayOf(withAlpha(colors.accent, 0.14f), withAlpha(colors.accent, 0.1f), withAlpha(colors.gold, 0.08f))
        fun glow(x: Float, y: Float, radius: Float, color: Int) {
            paint.shader = RadialGradient(x, y, radius, color, Color.TRANSPARENT, Shader.TileMode.CLAMP)
            canvas.drawRect(0f, 0f, W.toFloat(), H.toFloat(), paint)
        }
        glow(W / 2f, -140f, 1150f, sky[0])
        glow(-90f, H * 0.38f, 980f, sky[1])
        glow(W * 1.08f, H * 0.62f, 1000f, sky[2])
        glow(W * 1.02f, H * 1.04f, 860f, withAlpha(colors.gold, 0.14f))
        paint.shader = null
        // Stars, the same every time.
        var seed = 11L
        fun next(): Float { seed = (seed * 1103515245L + 12345L) and 0x7fffffffL; return seed / 2147483647f }
        val star = blend(Color.WHITE, colors.accent, 0.18f)
        repeat(110) {
            val x = next() * W
            val yy = next() * H
            val size = 1.2f + next() * 2.6f
            paint.color = withAlpha(star, (0.12f + next() * 0.5f) * (1f - yy / H * 0.5f))
            canvas.drawCircle(x, yy, size, paint)
        }
    }

    /** A double gold frame with a small eight-pointed star set into its top edge. */
    private fun drawFrame(canvas: Canvas, gold: Int, page: Int) {
        val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply { style = Paint.Style.STROKE }
        canvas.save()
        canvas.clipOutRect(W / 2f - 52f, 0f, W / 2f + 52f, 110f)
        canvas.clipOutRect(W / 2f - 52f, H - 110f, W / 2f + 52f, H.toFloat())
        paint.strokeWidth = 2.6f
        paint.color = withAlpha(gold, 0.5f)
        canvas.drawRoundRect(RectF(44f, 44f, W - 44f, H - 44f), 38f, 38f, paint)
        paint.strokeWidth = 1.3f
        paint.color = withAlpha(gold, 0.24f)
        canvas.drawRoundRect(RectF(60f, 60f, W - 60f, H - 60f), 28f, 28f, paint)
        canvas.restore()
        for (y in listOf(52f, H - 52f)) {
            val fill = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = withAlpha(gold, 0.85f) }
            canvas.drawPath(starPath(W / 2f, y, 17f), fill)
            fill.color = page
            canvas.drawCircle(W / 2f, y, 5f, fill)
        }
    }

    /** An eight-pointed star (two squares), as a filled path. */
    private fun starPath(cx: Float, cy: Float, r: Float): Path = Path().apply {
        val half = r / 1.4142f
        addRect(cx - half, cy - half, cx + half, cy + half, Path.Direction.CW)
        val m = android.graphics.Matrix().apply { setRotate(45f, cx, cy) }
        val second = Path().apply { addRect(cx - half, cy - half, cx + half, cy + half, Path.Direction.CW); transform(m) }
        op(second, Path.Op.UNION)
    }

    /** The app's star motif, faint: two squares and a circle, and an outer ring. */
    private fun drawStar(canvas: Canvas, cx: Float, cy: Float, r: Float, gold: Int) {
        val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeWidth = 2.4f
            color = withAlpha(gold, 0.11f)
        }
        val half = r / 1.4142f
        for (angle in listOf(0f, 45f)) {
            canvas.save()
            canvas.rotate(angle + 22.5f, cx, cy)
            canvas.drawRect(cx - half, cy - half, cx + half, cy + half, paint)
            canvas.restore()
        }
        canvas.drawCircle(cx, cy, r * 0.62f, paint)
        paint.color = withAlpha(gold, 0.06f)
        canvas.drawCircle(cx, cy, r * 1.02f, paint)
        val glow = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            shader = RadialGradient(cx, cy, r, withAlpha(gold, 0.1f), Color.TRANSPARENT, Shader.TileMode.CLAMP)
        }
        canvas.drawCircle(cx, cy, r, glow)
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

    /** The Sakina mark (the app icon's crescent over still water), and the name under it. */
    private fun drawMark(context: Context, canvas: Canvas, gold: Int, accent: Int) {
        val logo = context.getDrawable(R.drawable.ic_launcher_foreground)
        val cx = W / 2
        val cy = H - 168
        logo?.setBounds(cx - 66, cy - 66, cx + 66, cy + 66)
        logo?.draw(canvas)
        val name = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
            textSize = 25f
            typeface = Typeface.DEFAULT_BOLD
            letterSpacing = 0.34f
            color = withAlpha(blend(gold, accent, 0.3f), 0.85f)
            textAlign = Paint.Align.CENTER
        }
        canvas.drawText("SAKINA", cx.toFloat() + 4f, H - 92f, name)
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
