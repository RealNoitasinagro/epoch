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
        if (intent.action != Intent.ACTION_BOOT_COMPLETED &&
            intent.action != Intent.ACTION_MY_PACKAGE_REPLACED
        ) return
        if (WidgetStore.widgets(context).isNotEmpty()) {
            WidgetTickService.start(context)
        }
    }
}
