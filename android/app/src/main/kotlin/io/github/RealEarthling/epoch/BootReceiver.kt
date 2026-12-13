@file:Suppress("PackageName")
package io.github.RealEarthling.epoch

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.SystemClock
import android.util.Log

/** Restarts the tick service after a reboot, if there are widgets. */
class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        Log.i("EpochWidgetTick", "boot receiver at ${SystemClock.elapsedRealtime()}")
        if (intent.action != Intent.ACTION_BOOT_COMPLETED) return
        if (WidgetStore.widgets(context).isNotEmpty()) {
            WidgetTickService.start(context)
        }
    }
}
