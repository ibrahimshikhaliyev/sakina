package app.zikrreminder

import android.app.Activity
import android.os.Bundle

/*
 * The old screens are tabs of MainActivity now. These stay so that anything still pointing at them
 * (a shortcut pinned before the update, an old notification) opens the right tab.
 */

/** Opens the Settings tab. */
class SettingsActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        startActivity(MainActivity.intent(this, Tab.SETTINGS))
        finish()
    }
}

/** Opens the Tasbih tab. */
class TasbihActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        startActivity(MainActivity.intent(this, Tab.TASBIH))
        finish()
    }
}

/** Opens the Adhkar tab, passing on which list (and dhikr) to show. */
class AdhkarActivity : Activity() {
    companion object {
        const val EXTRA_EVENING = "evening"
        const val EXTRA_SET = "set"
        const val EXTRA_DHIKR = "dhikr"
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        startActivity(MainActivity.intent(this, Tab.ADHKAR).apply { intent.extras?.let { putExtras(it) } })
        finish()
    }
}
