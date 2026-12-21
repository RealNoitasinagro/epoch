@file:Suppress("PackageName")
package io.github.RealEarthling.epoch

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.os.Bundle

/** Common part of all widget providers; the service does the real work. */
abstract class EpochWidgetProvider : AppWidgetProvider() {
    abstract val kind: WidgetKind

    override fun onUpdate(
        context: Context, manager: AppWidgetManager, appWidgetIds: IntArray,
    ) {
        // A full update shows the loading text and drops whatever the
        // launcher had; the service fills the widget again.
        appWidgetIds.forEach {
            val widget = WidgetInstance(it, kind, WidgetStore.valueOf(context, it, kind))
            manager.updateAppWidget(it, WidgetRenderer.initialViews(context, widget))
        }
        WidgetTickService.start(context)
    }

    override fun onAppWidgetOptionsChanged(
        context: Context, manager: AppWidgetManager, appWidgetId: Int, newOptions: Bundle,
    ) {
        WidgetTickService.start(context) // a new size needs a new clock face
    }

    override fun onDeleted(context: Context, appWidgetIds: IntArray) {
        WidgetStore.remove(context, appWidgetIds)
        if (WidgetStore.widgets(context).isNotEmpty()) WidgetTickService.start(context)
    }

    override fun onDisabled(context: Context) {
        if (WidgetStore.widgets(context).isEmpty()) WidgetTickService.stop(context)
    }
}
