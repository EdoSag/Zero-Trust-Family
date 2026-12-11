package dev.sagron.zerotrustfamily

import android.app.StatusBarManager
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.graphics.drawable.Icon
import android.os.Build
import android.util.Log

/**
 * Asks Android to add the SOS quick settings tile or the SOS home screen
 * widget, from the app's "SOS without opening the app" dialog. Answers
 * `added`, `asked` (Android shows its own sheet) or `byHand` (this phone
 * can't be asked; the app then says how to add it by hand).
 */
object SosShortcuts {
    private const val TAG = "ZtFamilySos"

    fun addTile(context: Context, done: (String) -> Unit) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            done("byHand")
            return
        }
        try {
            val bar = context.getSystemService(StatusBarManager::class.java)
            bar.requestAddTileService(
                ComponentName(context, SosTileService::class.java),
                context.getString(R.string.sos_tile),
                Icon.createWithResource(context, R.drawable.ic_sos),
                context.mainExecutor,
            ) { result ->
                done(
                    when (result) {
                        StatusBarManager.TILE_ADD_REQUEST_RESULT_TILE_ADDED,
                        StatusBarManager.TILE_ADD_REQUEST_RESULT_TILE_ALREADY_ADDED -> "added"
                        // The person said no: nothing more to say.
                        StatusBarManager.TILE_ADD_REQUEST_RESULT_TILE_NOT_ADDED -> "asked"
                        else -> "byHand"
                    },
                )
            }
        } catch (e: Exception) {
            Log.w(TAG, "tile request refused", e)
            done("byHand")
        }
    }

    fun addWidget(context: Context): String = try {
        val manager = AppWidgetManager.getInstance(context)
        if (manager.isRequestPinAppWidgetSupported &&
            manager.requestPinAppWidget(ComponentName(context, SosWidget::class.java), null, null)
        ) {
            "asked"
        } else {
            "byHand"
        }
    } catch (e: Exception) {
        Log.w(TAG, "widget request refused", e)
        "byHand"
    }
}
