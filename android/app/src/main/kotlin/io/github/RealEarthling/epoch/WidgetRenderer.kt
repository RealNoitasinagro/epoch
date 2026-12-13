@file:Suppress("PackageName")
package io.github.RealEarthling.epoch

import android.appwidget.AppWidgetManager
import android.content.Context
import android.graphics.Bitmap
import android.view.View
import android.widget.RemoteViews

/** Puts finished texts and images into widgets. Partial updates only. */
object WidgetRenderer {
    private const val FULL_LEVEL = 10000
    private const val SECONDS_PER_MINUTE = 60

    fun renderText(context: Context, widgetId: Int, lines: List<String>) {
        val views = RemoteViews(context.packageName, WidgetKind.TEXT.layoutId)
        val detail = lines.getOrElse(1) { "" }
        views.setTextViewText(R.id.widget_line1, lines.getOrElse(0) { "" })
        views.setTextViewText(R.id.widget_line2, detail)
        views.setViewVisibility(
            R.id.widget_line2, if (detail.isEmpty()) View.GONE else View.VISIBLE,
        )
        update(context, widgetId, views)
    }

    /** Clock face and, if wanted, the second hand: shown together, never apart. */
    fun renderDial(
        context: Context, widgetId: Int, dial: Bitmap, secondOfMinute: Int?,
    ) {
        val views = RemoteViews(context.packageName, WidgetKind.GRAPHIC.layoutId)
        views.setImageViewBitmap(R.id.widget_dial, dial)
        views.setViewVisibility(R.id.widget_loading, View.GONE)
        applyHand(views, secondOfMinute)
        update(context, widgetId, views)
    }

    fun renderHand(context: Context, widgetId: Int, secondOfMinute: Int) {
        val views = RemoteViews(context.packageName, WidgetKind.GRAPHIC.layoutId)
        applyHand(views, secondOfMinute)
        update(context, widgetId, views)
    }

    /** [secondOfMinute] null hides the hand. */
    private fun applyHand(views: RemoteViews, secondOfMinute: Int?) {
        if (secondOfMinute == null) {
            views.setViewVisibility(R.id.widget_hand, View.GONE)
            return
        }
        views.setViewVisibility(R.id.widget_hand, View.VISIBLE)
        views.setInt(
            R.id.widget_hand, "setImageLevel",
            secondOfMinute * FULL_LEVEL / SECONDS_PER_MINUTE,
        )
    }

    private fun update(context: Context, widgetId: Int, views: RemoteViews) {
        AppWidgetManager.getInstance(context).partiallyUpdateAppWidget(widgetId, views)
    }
}
