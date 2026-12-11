package dev.sagron.zerotrustfamily

import android.app.Activity
import android.content.Intent
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.util.Log
import android.util.TypedValue
import android.view.Gravity
import android.view.View
import android.view.ViewGroup.LayoutParams.MATCH_PARENT
import android.view.ViewGroup.LayoutParams.WRAP_CONTENT
import android.view.WindowManager
import android.widget.LinearLayout
import android.widget.TextView
import io.flutter.plugin.common.MethodChannel

/**
 * The SOS screen behind the quick settings tile ([SosTileService]) and the
 * home screen widget ([SosWidget]). It shows over the lock screen, counts
 * down [COUNTDOWN] seconds with a big Cancel button (a tile or a widget is
 * one tap, so a pocket could press it), then asks Dart (`sosAll` on
 * [ShareBridge]) to send an SOS to every circle this phone shares its
 * location with, and says how it went.
 *
 * Plain Android views, no Flutter screen: it must open at once, also while
 * the app's vault is locked. Dart runs in the app's one engine, started
 * here if the app wasn't running.
 */
class SosActivity : Activity() {
    companion object {
        private const val TAG = "ZtFamilySos"
        private const val COUNTDOWN = 5
        private const val RETRY_MS = 500L

        /** Dart gets this long to start and answer. */
        private const val MAX_RETRIES = 60
        private const val RED = 0xFFB3261E.toInt()
    }

    private val main = Handler(Looper.getMainLooper())
    private lateinit var number: TextView
    private lateinit var message: TextView
    private lateinit var primary: TextView
    private lateinit var secondary: TextView
    private var left = COUNTDOWN
    private var sending = false
    private var closed = false

    private val tick = object : Runnable {
        override fun run() {
            if (closed || sending) return
            left -= 1
            if (left <= 0) {
                send()
            } else {
                number.text = left.toString()
                main.postDelayed(this, 1000L)
            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        setContentView(build())
        // Dart starts now, so it is ready when the countdown ends.
        FamilyApp.engine(this)
        number.text = left.toString()
        message.text = getString(R.string.sos_counting)
        button(primary, R.string.sos_cancel) { finish() }
        button(secondary, R.string.sos_send_now) { send() }
        main.postDelayed(tick, 1000L)
    }

    override fun onDestroy() {
        closed = true
        main.removeCallbacks(tick)
        super.onDestroy()
    }

    /**
     * Leaving the screen during the countdown (Home, another app) cancels
     * it. The screen going dark does not: the countdown runs on.
     */
    override fun onStop() {
        super.onStop()
        val power = getSystemService(POWER_SERVICE) as PowerManager
        if (!sending && power.isInteractive) finish()
    }

    private fun send() {
        if (sending) return
        sending = true
        main.removeCallbacks(tick)
        number.text = getString(R.string.sos_label)
        message.text = getString(R.string.sos_sending)
        primary.visibility = View.INVISIBLE
        secondary.visibility = View.GONE
        // Now, while this screen is open: Android lets an app start its
        // location service only from the foreground. If this phone doesn't
        // share with anyone, Dart stops it again.
        ShareService.start(applicationContext)
        ask(0)
    }

    private fun ask(attempt: Int) {
        // Goes on after the screen closes: the SOS is on its way.
        val channel = ShareBridge.channel
        if (channel == null || attempt >= MAX_RETRIES) {
            if (attempt >= MAX_RETRIES) failed() else retry(attempt)
            return
        }
        channel.invokeMethod("sosAll", null, object : MethodChannel.Result {
            override fun success(result: Any?) {
                val sos = (result as? Map<*, *>)?.get("sos")
                // Sent, or kept to be sent: a position now, then live.
                if (sos == "sent" || sos == "waiting") ShareService.poke(applicationContext)
                when (sos) {
                    "sent" -> sent(R.string.sos_sent)
                    "waiting" -> sent(R.string.sos_waiting)
                    "off" -> off()
                    else -> failed()
                }
            }

            override fun error(code: String, message: String?, details: Any?) {
                Log.w(TAG, "sosAll failed: $code $message")
                failed()
            }

            override fun notImplemented() {
                // Dart hasn't started listening yet (the app is starting).
                retry(attempt)
            }
        })
    }

    private fun retry(attempt: Int) {
        main.postDelayed({ ask(attempt + 1) }, RETRY_MS)
    }

    private fun sent(text: Int) {
        if (closed) return
        message.text = getString(text)
        button(primary, R.string.sos_done) { finish() }
    }

    private fun off() {
        if (closed) return
        number.visibility = View.GONE
        message.text = getString(R.string.sos_off)
        openApp()
    }

    private fun failed() {
        if (closed) return
        number.visibility = View.GONE
        message.text = getString(R.string.sos_failed)
        openApp()
    }

    private fun openApp() {
        button(primary, R.string.sos_open_app) {
            packageManager.getLaunchIntentForPackage(packageName)?.let {
                startActivity(it.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
            }
            finish()
        }
        button(secondary, R.string.sos_close) { finish() }
    }

    private fun button(view: TextView, text: Int, onTap: () -> Unit) {
        view.text = getString(text)
        view.visibility = View.VISIBLE
        view.setOnClickListener { onTap() }
    }

    // --- Views ----------------------------------------------------------

    private fun dp(value: Int): Int =
        TypedValue.applyDimension(
            TypedValue.COMPLEX_UNIT_DIP,
            value.toFloat(),
            resources.displayMetrics,
        ).toInt()

    private fun build(): View {
        val column = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setBackgroundColor(RED)
            setPadding(dp(24), dp(48), dp(24), dp(32))
            // Under the status bar and the navigation bar, not behind them.
            fitsSystemWindows = true
        }
        number = TextView(this).apply {
            setTextColor(Color.WHITE)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 96f)
            typeface = Typeface.DEFAULT_BOLD
            gravity = Gravity.CENTER
        }
        message = TextView(this).apply {
            setTextColor(Color.WHITE)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 20f)
            gravity = Gravity.CENTER
        }
        primary = pill(Color.WHITE, RED)
        secondary = pill(Color.TRANSPARENT, Color.WHITE)
        column.addView(number, LinearLayout.LayoutParams(MATCH_PARENT, WRAP_CONTENT))
        column.addView(
            message,
            LinearLayout.LayoutParams(MATCH_PARENT, 0, 1f).apply { topMargin = dp(16) },
        )
        column.addView(primary, LinearLayout.LayoutParams(MATCH_PARENT, dp(64)))
        column.addView(
            secondary,
            LinearLayout.LayoutParams(MATCH_PARENT, dp(56)).apply { topMargin = dp(12) },
        )
        return column
    }

    private fun pill(fill: Int, ink: Int): TextView = TextView(this).apply {
        setTextColor(ink)
        setTextSize(TypedValue.COMPLEX_UNIT_SP, 20f)
        typeface = Typeface.DEFAULT_BOLD
        gravity = Gravity.CENTER
        isClickable = true
        isFocusable = true
        background = GradientDrawable().apply {
            cornerRadius = dp(32).toFloat()
            setColor(fill)
            if (fill == Color.TRANSPARENT) setStroke(dp(2), Color.WHITE)
        }
    }
}
