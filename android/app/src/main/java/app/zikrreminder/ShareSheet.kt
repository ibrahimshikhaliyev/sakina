package app.zikrreminder

import android.app.Activity
import android.app.Dialog
import android.graphics.Bitmap
import android.graphics.Color
import android.graphics.Outline
import android.graphics.drawable.ColorDrawable
import android.os.Build
import android.view.Gravity
import android.view.View
import android.view.ViewOutlineProvider
import android.view.Window
import android.view.WindowManager
import android.widget.FrameLayout
import android.widget.ImageView
import android.widget.Toast
import kotlin.concurrent.thread

/**
 * What tapping share opens: a frosted sheet from the bottom with the picture as it will be sent, and its choices —
 * a post (4:5) or a story (9:16), the language of the meaning, Arabic only — then Save (to the phone's photos) or
 * Share (Android's share sheet). The size and Arabic only are remembered; the language starts as the app's each time.
 */
object ShareSheet {
    fun show(activity: Activity, languages: List<TranslationLanguage>, content: (TranslationLanguage) -> ShareCard.Content) = with(activity) {
        val store = Store(this)
        val s = store.s
        val choices = languages.ifEmpty { listOf(store.translationLanguage) }
        var language = store.translationLanguage.takeIf { it in choices } ?: choices.first()
        var format = if (store.shareStory) ShareCard.Format.STORY else ShareCard.Format.POST
        var arabicOnly = store.shareArabicOnly
        val canBeArabicOnly = content(language).canBeArabicOnly
        var bitmap: Bitmap? = null
        var generation = 0

        val dialog = Dialog(this)
        dialog.requestWindowFeature(Window.FEATURE_NO_TITLE)
        val sheet = vertical().apply {
            background = glass(28)
            setPadding(dp(16), dp(16), dp(16), dp(16))
            isClickable = true // taps on the sheet don't close it
        }

        // The picture, as large as fits: the same height for both sizes, so the sheet doesn't jump.
        val metrics = resources.displayMetrics
        val previewHeight = minOf(
            (metrics.heightPixels * 0.46f).toInt(),
            ((metrics.widthPixels - dp(52)) * 1.25f).toInt(),
            metrics.heightPixels - dp(380),
        )
        val preview = ImageView(this).apply {
            adjustViewBounds = true
            scaleType = ImageView.ScaleType.FIT_CENTER
            outlineProvider = object : ViewOutlineProvider() {
                override fun getOutline(view: View, outline: Outline) = outline.setRoundRect(0, 0, view.width, view.height, dpf(14f))
            }
            clipToOutline = true
            elevation = dpf(6f)
            contentDescription = s.shareTitle
        }
        sheet.addView(FrameLayout(this).apply {
            addView(preview, FrameLayout.LayoutParams(WRAP, MATCH, Gravity.CENTER))
        }.lp(height = previewHeight))

        lateinit var save: View
        lateinit var send: View

        /** Draws the picture for the current choices, off the main thread; only the latest one is shown. */
        fun refresh() {
            val g = ++generation
            val texts = content(language).let { if (arabicOnly && it.canBeArabicOnly) it.arabicOnly() else it }
            val f = format
            save.isEnabled = false
            send.isEnabled = false
            thread {
                val b = runCatching { ShareCard.render(this, texts, f) }.getOrNull()
                runOnUiThread {
                    if (g != generation) return@runOnUiThread
                    if (b == null) {
                        Toast.makeText(this, s.shareFailed, Toast.LENGTH_SHORT).show()
                        dialog.dismiss()
                        return@runOnUiThread
                    }
                    bitmap = b
                    preview.setImageBitmap(b)
                    save.isEnabled = true
                    send.isEnabled = true
                }
            }
        }

        // Post or story.
        val formatRow = FrameLayout(this)
        fun showFormats() {
            formatRow.removeAllViews()
            val picked = if (format == ShareCard.Format.STORY) 1 else 0
            formatRow.addView(segmented(listOf(null to s.sharePost, null to s.shareStory), picked) { i ->
                format = if (i == 1) ShareCard.Format.STORY else ShareCard.Format.POST
                store.shareStory = i == 1
                showFormats()
                refresh()
            }, FrameLayout.LayoutParams(MATCH, WRAP))
        }
        showFormats()
        sheet.addView(formatRow.lp(top = 14))

        // The language of the meaning: only when the texts have more than one, and there's a meaning to show.
        val languageRow = FrameLayout(this)
        fun showLanguages() {
            languageRow.removeAllViews()
            val shown = choices.size > 1 && !(arabicOnly && canBeArabicOnly)
            languageRow.visibility = if (shown) View.VISIBLE else View.GONE
            if (!shown) return
            languageRow.addView(segmented(choices.map { null to it.code.uppercase() }, choices.indexOf(language)) { i ->
                language = choices[i]
                showLanguages()
                refresh()
            }, FrameLayout.LayoutParams(MATCH, WRAP))
        }
        showLanguages()
        sheet.addView(languageRow.lp(top = 8))

        if (canBeArabicOnly) {
            sheet.addView(switchRow(s.shareArabicOnly, arabicOnly) { on ->
                arabicOnly = on
                store.shareArabicOnly = on
                showLanguages()
                refresh()
            }.apply { setPadding(dp(6), dp(8), dp(2), dp(8)) }.lp(top = 4))
        }

        save = pillButton(s.save, primary = false) {
            val b = bitmap ?: return@pillButton
            thread {
                val saved = ShareCard.saveToPhotos(applicationContext, b)
                runOnUiThread { Toast.makeText(this, if (saved) s.shareSaved else s.shareSaveFailed, Toast.LENGTH_SHORT).show() }
            }
        }
        send = pillButton(s.share, primary = true) {
            val b = bitmap ?: return@pillButton
            dialog.dismiss()
            ShareCard.send(this, b)
        }
        sheet.addView(horizontal().apply {
            addView(save.lp(width = 0, weight = 1f))
            addView(send.lp(width = 0, weight = 1.4f, start = 10))
        }.lp(top = if (canBeArabicOnly) 8 else 16))

        // Floats a little above the bottom edge (and the navigation bar), like the tab bar.
        val root = FrameLayout(this).apply {
            addView(sheet, FrameLayout.LayoutParams(MATCH, WRAP, Gravity.BOTTOM).apply { setMargins(dp(10), 0, dp(10), dp(10)) })
            setOnApplyWindowInsetsListener { v, insets ->
                @Suppress("DEPRECATION") v.setPadding(0, 0, 0, insets.systemWindowInsetBottom)
                insets
            }
        }
        dialog.setContentView(root)
        dialog.setCanceledOnTouchOutside(true)
        dialog.setOnDismissListener { generation++ }
        dialog.window?.apply {
            setBackgroundDrawable(ColorDrawable(Color.TRANSPARENT))
            setLayout(MATCH, WRAP)
            setGravity(Gravity.BOTTOM)
            setDimAmount(0.5f)
            setWindowAnimations(if (animationsOn) android.R.style.Animation_InputMethod else 0) // slides up from the bottom
            // Frosted, like the reminder card: Android 12+ blurs the screen behind, and the glass lets it show through.
            if (Build.VERSION.SDK_INT >= 31 && windowManager.isCrossWindowBlurEnabled) {
                addFlags(WindowManager.LayoutParams.FLAG_BLUR_BEHIND)
                attributes = attributes.apply { blurBehindRadius = dp(24) }
                (sheet.background as? GlassDrawable)?.overBlurredWindow = true
            }
        }
        dialog.show()
        refresh()
    }
}
