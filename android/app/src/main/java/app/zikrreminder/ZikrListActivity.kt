package app.zikrreminder

import android.app.Activity
import android.app.AlertDialog
import android.content.Intent
import android.content.SharedPreferences
import android.os.Bundle
import android.text.InputType
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.CheckBox
import android.widget.EditText
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.Toast

/** Tick which zikr appear in reminders; add, edit or delete your own; export or import them. */
class ZikrListActivity : Activity() {
    private lateinit var store: Store
    private lateinit var content: LinearLayout
    private val onChange = SharedPreferences.OnSharedPreferenceChangeListener { _, _ -> render() }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        store = Store(this)
        content = setUpPage()
        content.setPadding(content.paddingLeft, content.paddingTop, content.paddingRight, dp(104)) // room for Add
        addButton()
        // Settings' "Add zikr": the form straight away, over the list the new zikr will join.
        if (savedInstanceState == null && intent.getBooleanExtra(EXTRA_ADD, false)) content.post { edit(null) }
    }

    /** "Add zikr" stays at the bottom of the screen while the list scrolls under it. */
    private fun addButton() {
        val root = content.parent.parent as FrameLayout
        val button = pillButton(store.s.addZikr, primary = true) { edit(null) }.apply { elevation = dp(8).toFloat() }
        val params = FrameLayout.LayoutParams(FrameLayout.LayoutParams.MATCH_PARENT, FrameLayout.LayoutParams.WRAP_CONTENT, Gravity.BOTTOM)
        params.setMargins(dp(18), 0, dp(18), dp(14))
        root.addView(button, params)
        button.setOnApplyWindowInsetsListener { view, insets ->
            @Suppress("DEPRECATION")
            (view.layoutParams as FrameLayout.LayoutParams).bottomMargin = insets.systemWindowInsetBottom + dp(14)
            view.requestLayout()
            insets
        }
    }

    override fun onResume() {
        super.onResume()
        store.addListener(onChange)
        render()
    }

    override fun onPause() {
        store.removeListener(onChange)
        super.onPause()
    }

    private fun render() {
        val s = store.s
        val scrollY = (content.parent as? ScrollView)?.scrollY ?: 0
        content.removeAllViews()

        content.addView(label(s.back, 16f, Palette.accent(this), bold = true).apply {
            setPadding(dp(8), dp(12), dp(8), dp(4))
            setOnClickListener { finish() }
        }.lp(top = 8, width = WRAP))
        content.addView(pageTitle(s.zikrList).lp(top = 4, start = 8))
        content.addView(label(s.zikrListHint, 15f, Palette.secondary(this)).lp(start = 8, end = 8))
        val files = horizontal().lp(top = 16)
        files.addView(pillButton(s.export, primary = false) { exportList() }.lp(width = 0, weight = 1f, end = 5))
        files.addView(pillButton(s.import, primary = false) { importList() }.lp(width = 0, weight = 1f, start = 5))
        content.addView(files)

        content.addView(sectionTitle(s.myZikr))
        val mine = card()
        val custom = store.customZikrs
        if (custom.isEmpty()) {
            mine.addView(label(s.noZikrYet, 15f, Palette.secondary(this)).apply { setPadding(dp(20), dp(16), dp(20), dp(16)) })
        }
        custom.forEachIndexed { i, zikr ->
            if (i > 0) mine.addView(divider())
            mine.addView(row(zikr))
        }
        content.addView(mine)

        content.addView(sectionTitle(s.builtIn))
        val builtIn = card()
        ZikrLibrary.builtIn.forEachIndexed { i, zikr ->
            if (i > 0) builtIn.addView(divider())
            builtIn.addView(row(zikr))
        }
        content.addView(builtIn)

        content.addView(label(s.zikrInReminders(store.enabledCount, store.allZikrs.size), 14f, Palette.secondary(this))
            .lp(top = 16, start = 20))
        content.post { (content.parent as? ScrollView)?.scrollTo(0, scrollY) }
    }

    private fun row(zikr: Zikr): View {
        val enabled = store.isEnabled(zikr)
        val box = CheckBox(this).apply {
            isChecked = enabled
            isEnabled = !(enabled && store.enabledCount == 1) // the last ticked one stays ticked
            setOnCheckedChangeListener { _, checked -> store.setEnabled(zikr, checked) }
        }
        val texts = vertical().apply {
            if (zikr.transliteration.isNotEmpty()) addView(label(zikr.transliteration, 16f, bold = true))
            val meaning = zikr.meaning(store.translationLanguage)
            if (meaning.isNotEmpty()) addView(label(meaning, 14f, Palette.secondary(context)))
        }
        return horizontal().apply {
            setPadding(dp(10), dp(12), dp(18), dp(12))
            background = ripple()
            alpha = if (enabled) 1f else 0.5f
            addView(box)
            addView(texts.lp(width = 0, weight = 1f, start = 4))
            if (zikr.arabic.isNotEmpty()) {
                addView(arabic(zikr.arabic, 20f, center = false).apply {
                    gravity = Gravity.END
                    maxWidth = dp(170)
                }.lp(width = WRAP, start = 10))
            }
            // Tap a built-in row to tick/untick it; tap your own to edit it.
            setOnClickListener { if (zikr.isBuiltIn) { if (box.isEnabled) box.toggle() } else edit(zikr) }
        }
    }

    // MARK: Export / import (same JSON as the Mac app)

    private fun exportList() {
        if (store.customZikrs.isEmpty()) {
            Toast.makeText(this, store.s.nothingToExport, Toast.LENGTH_LONG).show()
            return
        }
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("application/json")
            .putExtra(Intent.EXTRA_TITLE, "zikr-list.json")
        startActivityForResult(intent, REQUEST_EXPORT)
    }

    private fun importList() {
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("*/*")
            .putExtra(Intent.EXTRA_MIME_TYPES, arrayOf("application/json", "text/plain", "application/octet-stream"))
        startActivityForResult(intent, REQUEST_IMPORT)
    }

    @Deprecated("Activity result API needs AndroidX; this app uses the platform API.")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        val uri = data?.data ?: return
        if (resultCode != RESULT_OK) return
        val s = store.s
        when (requestCode) {
            REQUEST_EXPORT -> {
                val ok = runCatching {
                    contentResolver.openOutputStream(uri, "wt")!!.use { it.write(store.exportJson().toByteArray()) }
                }.isSuccess
                Toast.makeText(this, if (ok) s.exported else s.importFailed, Toast.LENGTH_LONG).show()
            }
            REQUEST_IMPORT -> {
                val text = runCatching { contentResolver.openInputStream(uri)!!.bufferedReader().use { it.readText() } }.getOrNull()
                val added = text?.let { store.importJson(it) }
                Toast.makeText(this, if (added == null) s.importFailed else s.imported(added), Toast.LENGTH_LONG).show()
            }
        }
    }

    // MARK: Add / edit form

    /** [existing] is null when adding a new zikr. */
    private fun edit(existing: Zikr?) {
        val s = store.s
        val isNew = existing == null
        val form = vertical().apply { setPadding(dp(24), dp(4), dp(24), dp(8)) }

        fun field(title: String, value: String, hint: String, arabic: Boolean = false): EditText {
            form.addView(label(title, 13f, Palette.secondary(this)).lp(top = 12))
            val input = EditText(this).apply {
                setText(value)
                this.hint = hint
                setHintTextColor(Palette.secondary(context) and 0x00FFFFFF or (0x80 shl 24)) // faint, so it doesn't look filled in
                isSingleLine = true
                inputType = InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_FLAG_CAP_SENTENCES
                if (arabic) {
                    textSize = 22f * ArabicFont.SCALE
                    typeface = arabicFace
                    textDirection = View.TEXT_DIRECTION_RTL
                    textAlignment = View.TEXT_ALIGNMENT_GRAVITY
                    gravity = Gravity.RIGHT or Gravity.CENTER_VERTICAL // Arabic reads from the right
                }
            }
            form.addView(input)
            return input
        }

        val arabic = field(s.arabic, existing?.arabic ?: "", "سُبْحَانَ اللَّهِ", arabic = true)
        val transliteration = field(s.transliteration, existing?.transliteration ?: "", "e.g. SubhanAllah")
        // A meaning field for the app's language and for English, plus any language this zikr already has a meaning in.
        val language = store.translationLanguage
        val shown = TranslationLanguage.entries.filter {
            it == language || it == TranslationLanguage.ENGLISH || existing?.meaningOnly(it).orEmpty().isNotEmpty()
        }.sortedBy { if (it == language) 0 else 1 }
        val meanings = shown.associateWith {
            val example = it.pick("e.g. Glory be to Allah", "напр. Пречист Аллах", "məs. Allah pakdır", "örn. Allah münezzehtir")
            field(s.meaningIn(it), existing?.meaningOnly(it).orEmpty(), example)
        }
        form.addView(label(s.formHint, 13f, Palette.secondary(this)).lp(top = 14))

        val dialog = AlertDialog.Builder(this)
            .setTitle(if (isNew) s.addZikr.removePrefix("+").trim() else s.editZikr)
            .setView(ScrollView(this).apply { addView(form) })
            .setPositiveButton(if (isNew) s.add else s.save, null) // set below, so a bad form doesn't close
            .setNegativeButton(s.cancel, null)
            .apply { if (!isNew) setNeutralButton(s.delete, null) }
            .create()

        /** The typed meaning, or the saved one for a language without a field. */
        fun meaning(of: TranslationLanguage) = meanings[of]?.text?.toString()?.trim() ?: existing?.meaningOnly(of).orEmpty()

        dialog.setOnShowListener {
            dialog.getButton(AlertDialog.BUTTON_POSITIVE).setOnClickListener {
                val zikr = Zikr(
                    id = existing?.id ?: java.util.UUID.randomUUID().toString(),
                    arabic = arabic.text.toString().trim(),
                    transliteration = transliteration.text.toString().trim(),
                    english = meaning(TranslationLanguage.ENGLISH),
                    russian = meaning(TranslationLanguage.RUSSIAN),
                    azerbaijani = meaning(TranslationLanguage.AZERBAIJANI),
                    turkish = meaning(TranslationLanguage.TURKISH),
                )
                if (zikr.arabic.isEmpty() && zikr.transliteration.isEmpty()) {
                    arabic.error = s.formError
                    return@setOnClickListener
                }
                store.saveZikr(zikr)
                dialog.dismiss()
            }
            if (existing != null) {
                dialog.getButton(AlertDialog.BUTTON_NEUTRAL).setOnClickListener {
                    confirmDelete(existing) { dialog.dismiss() }
                }
            }
        }
        dialog.window?.setSoftInputMode(WindowManager.LayoutParams.SOFT_INPUT_STATE_VISIBLE)
        dialog.show()
    }

    private fun confirmDelete(zikr: Zikr, onDeleted: () -> Unit) {
        val s = store.s
        AlertDialog.Builder(this)
            .setTitle(s.deleteTitle)
            .setMessage(s.deleteMessage(zikr.transliteration.ifEmpty { zikr.arabic }))
            .setPositiveButton(s.delete) { _, _ ->
                store.deleteZikr(zikr)
                onDeleted()
            }
            .setNegativeButton(s.cancel, null)
            .show()
    }

    companion object {
        /** Boolean: open the Add form straight away. */
        const val EXTRA_ADD = "add"
        private const val REQUEST_EXPORT = 10
        private const val REQUEST_IMPORT = 11
    }
}
