package dev.sagron.zerotrustfamily

import android.app.PendingIntent
import android.content.Intent
import android.os.Build
import android.service.quicksettings.Tile
import android.service.quicksettings.TileService

/**
 * The "SOS" quick settings tile. A tap opens [SosActivity], which counts
 * down before anything is sent, also over the lock screen.
 */
class SosTileService : TileService() {
    override fun onStartListening() {
        super.onStartListening()
        qsTile?.apply {
            // Never "on": it is a button, not a switch.
            state = Tile.STATE_INACTIVE
            label = getString(R.string.sos_tile)
            updateTile()
        }
    }

    override fun onClick() {
        super.onClick()
        val intent = Intent(this, SosActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startActivityAndCollapse(
                PendingIntent.getActivity(this, 0, intent, PendingIntent.FLAG_IMMUTABLE),
            )
        } else {
            @Suppress("DEPRECATION", "StartActivityAndCollapseDeprecated")
            startActivityAndCollapse(intent)
        }
    }
}
