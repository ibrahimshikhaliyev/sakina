package app.zikrreminder

import android.animation.Animator
import android.animation.AnimatorListenerAdapter
import android.animation.ArgbEvaluator
import android.animation.ValueAnimator
import android.app.Activity
import android.graphics.Color
import android.graphics.drawable.ClipDrawable
import android.graphics.drawable.LayerDrawable
import android.os.Build
import android.os.Bundle
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.view.animation.OvershootInterpolator
import android.widget.TextView

/**
 * A reminder card over whatever is on screen, with big Готово / Skip buttons.
 * Normally Android shows the sticky pop-up instead; this appears if Android opens the
 * notification's full-screen intent (for example if the screen turned off at that moment),
 * and for the "Remind me now" shortcut.
 */
class ReminderActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val store = Store(this)
        val zikr = store.findZikr(store.lastZikrId)
        if (!store.reminderPending || zikr == null) {
            finish()
            return
        }
        val language = store.translationLanguage
        val s = language.s

        val virtue = if (store.showVirtues) Virtues.byKey(store.lastVirtueKey) else null
        lateinit var buttons: LinearLayout
        lateinit var cardView: LinearLayout
        val card = card().apply {
            setPadding(dp(22), dp(18), dp(22), dp(20))
            isClickable = true // taps on the card don't close it
            addView(horizontal().apply {
                addView(label("Sakina · ${s.todayOfGoal(store.todayCount, store.dailyGoal)}", 13f, Palette.secondary(context)).lp(width = 0, weight = 1f))
                // Share the zikr as a picture; the reminder stays open.
                addView(circleButton(R.drawable.ic_ui_share, s.share, 34) {
                    ShareCard.share(this@ReminderActivity, zikr.languages) { l ->
                        ShareCard.Content(
                            zikr.arabic, zikr.transliteration, zikr.meaning(l),
                            virtue?.text(l), virtue?.source?.text(l),
                        )
                    }
                }.lp(width = dp(34), height = dp(34)))
            })
            if (zikr.arabic.isNotEmpty()) {
                // The Arabic over a faint eight-pointed star that turns very slowly.
                val stage = FrameLayout(context)
                stage.addView(StarView(context), FrameLayout.LayoutParams(dp(132), dp(132), Gravity.CENTER))
                val arabic = arabic(zikr.arabic, 30f)
                stage.addView(arabic, FrameLayout.LayoutParams(MATCH, WRAP, Gravity.CENTER))
                stage.minimumHeight = dp(132)
                addView(stage.lp(top = 4))
                arabic.enter(delay = 160, distanceDp = 6, duration = 600)
            }
            if (zikr.transliteration.isNotEmpty()) {
                addView(label(zikr.transliteration, 17f, bold = true).apply { gravity = Gravity.CENTER }.lp(top = 2))
            }
            val meaning = zikr.meaning(language)
            if (meaning.isNotEmpty()) {
                addView(label(meaning, 14f, Palette.secondary(context)).apply { gravity = Gravity.CENTER }.lp(top = 2))
            }
            if (virtue != null) {
                addView(vertical().apply {
                    background = glass(16) // a see-through tile inside the card
                    setPadding(dp(14), dp(10), dp(14), dp(10))
                    addView(label(virtue.text(language), 13f))
                    addView(label(virtue.source.text(language), 11f, Palette.secondary(context)).lp(top = 4))
                }.lp(top = 12))
            }
            buttons = horizontal().lp(top = 18)
            buttons.addView(pillButton(s.skip, primary = false) {
                ReminderActions.skip(context); leave()
            }.lp(width = 0, weight = 1f, end = 5))
            val done = pillButton(s.done, primary = true) {
                ReminderActions.done(context)
                celebrate(buttons)
            }
            if (store.mindfulDone) holdForAMoment(done)
            buttons.addView(done.lp(width = 0, weight = 1f, start = 5))
            addView(buttons)
        }
        cardView = card
        this.card = cardView

        val root = FrameLayout(this).apply {
            setOnClickListener { leave() } // tap outside: close the card, the notification stays
            addView(card, FrameLayout.LayoutParams(MATCH, WRAP, Gravity.TOP).apply {
                setMargins(dp(14), dp(56), dp(14), 0)
            })
        }
        setContentView(root)

        // Frosted: Android 12+ blurs the app behind, and the glass card lets that blur show through.
        if (Build.VERSION.SDK_INT >= 31 && windowManager.isCrossWindowBlurEnabled) {
            window.addFlags(WindowManager.LayoutParams.FLAG_BLUR_BEHIND)
            window.attributes = window.attributes.apply { blurBehindRadius = dp(28) }
            window.setDimAmount(0.45f)
            (card.background as? GlassDrawable)?.overBlurredWindow = true
        }

        // Comes down softly from the top.
        if (animationsOn) {
            card.alpha = 0f
            card.translationY = -dp(36).toFloat()
            card.animate().alpha(1f).translationY(0f).setDuration(460).setInterpolator(OvershootInterpolator(0.9f)).start()
        }
    }

    private var card: View? = null

    /** Готово: the buttons give way to a checkmark that draws itself (gold, with sparkles, at the daily goal). */
    private fun celebrate(buttons: LinearLayout) {
        val store = Store(this)
        val reachedGoal = store.todayCount >= store.dailyGoal && store.celebratedDay != Store.dayKey()
        if (reachedGoal) store.celebratedDay = Store.dayKey()
        if (!animationsOn) { finish(); return }
        val check = CheckView(this).apply { gold = reachedGoal }
        val holder = FrameLayout(this)
        holder.addView(check, FrameLayout.LayoutParams(dp(52), dp(52), Gravity.CENTER))
        val parent = buttons.parent as LinearLayout
        val at = parent.indexOfChild(buttons)
        val height = buttons.height
        parent.removeView(buttons)
        parent.addView(holder, at, LinearLayout.LayoutParams(MATCH, maxOf(height, dp(52))).apply { topMargin = dp(18) })
        check.play {
            Sparkles.burst(this, check, gold = reachedGoal)
            check.postDelayed({ leave() }, if (reachedGoal) 700 else 350)
        }
    }

    /** Fades up and away, then closes. */
    private fun leave() {
        val c = card
        if (c == null || !animationsOn) { finish(); return }
        c.animate().alpha(0f).translationY(-dp(24).toFloat()).setDuration(220).withEndAction { finish() }.start()
    }

    override fun finish() {
        super.finish()
        @Suppress("DEPRECATION") overridePendingTransition(0, android.R.anim.fade_out)
    }

    /**
     * Mindful Done: the button fills with gold (the theme's colour) over 2 seconds (time to say the zikr) and only then works,
     * so answering can't become an automatic tap.
     */
    private fun holdForAMoment(button: TextView) {
        val finalBackground = button.background
        val fill = ClipDrawable(buttonFill(), Gravity.START, ClipDrawable.HORIZONTAL)
        button.background = LayerDrawable(arrayOf(ghostFill(), fill))
        button.isEnabled = false
        val from = Palette.accent(this)
        val to = Palette.onButton(this)
        ValueAnimator.ofInt(0, 10_000).apply {
            duration = 2_000
            addUpdateListener {
                val level = it.animatedValue as Int
                fill.level = level
                button.setTextColor(ArgbEvaluator().evaluate(level / 10_000f, from, to) as Int)
            }
            addListener(object : AnimatorListenerAdapter() {
                override fun onAnimationEnd(animation: Animator) {
                    button.background = finalBackground
                    button.setTextColor(to)
                    button.isEnabled = true
                }
            })
            start()
        }
    }
}
