@file:Suppress("PackageName")
package io.github.RealEarthling.epoch

import android.content.Intent
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.graphics.Bitmap
import android.view.View
import android.widget.RemoteViews



/** Puts finished texts and images into widgets. Partial updates only. */
object WidgetRenderer {
    private const val FULL_LEVEL = 10000
    private const val SECONDS_PER_MINUTE = 60
    const val EXTRA_FOCUS_VALUE = "focus_value"

    private fun noBreak(text: String) = text.replace(' ', '\u00A0')

    fun renderText(context: Context, widget: WidgetInstance, lines: List<String>) {
        val views = RemoteViews(context.packageName, WidgetKind.TEXT.layoutId)
        val line1 = lines.getOrElse(0) { "" }
        val line2 = lines.getOrElse(1) { "" }
        val label = lines.getOrElse(3) { "" }
        // Both lines are the value (fuzzy time): one view, one text size.
        val equalLines = lines.getOrElse(2) { "" } == "1" && line2.isNotEmpty()
        val detail = if (equalLines) "" else line2

        views.setTextViewText(R.id.widget_line1, noBreak(line1))
        views.setTextViewText(R.id.widget_lines_equal, noBreak("$line1\n$line2"))
        views.setTextViewText(R.id.widget_line2, noBreak(detail))
        views.setTextViewText(R.id.widget_label, label)
        views.setViewVisibility(R.id.widget_line1, visibleIf(!equalLines))
        views.setViewVisibility(R.id.widget_lines_equal, visibleIf(equalLines))
        views.setViewVisibility(R.id.widget_line2, visibleIf(detail.isNotEmpty()))
        views.setViewVisibility(R.id.widget_label, visibleIf(label.isNotEmpty()))
        views.setViewVisibility(R.id.widget_loading, View.GONE)
        applyClick(context, widget, views)
        update(context, widget.id, views)
    }

    private fun visibleIf(visible: Boolean) = if (visible) View.VISIBLE else View.GONE

    /** Clock face and, if wanted, the second hand: shown together, never apart. */
    fun renderDial(
        context: Context, widget: WidgetInstance, dial: Bitmap, secondOfMinute: Int?, label: String,
    ) {
        val views = RemoteViews(context.packageName, WidgetKind.GRAPHIC.layoutId)
        views.setImageViewBitmap(R.id.widget_dial, dial)
        views.setViewVisibility(R.id.widget_loading, View.GONE)
        views.setTextViewText(R.id.widget_label, label)
        views.setViewVisibility(R.id.widget_label, visibleIf(label.isNotEmpty()))
        applyHand(views, secondOfMinute)
        applyClick(context, widget, views)
        update(context, widget.id, views)
    }

    private fun applyClick(context: Context, widget: WidgetInstance, views: RemoteViews) {
        val intent = Intent(context, MainActivity::class.java)
            .setAction(Intent.ACTION_MAIN)
            .putExtra(EXTRA_FOCUS_VALUE, widget.value)
            .addCategory(Intent.CATEGORY_LAUNCHER)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                    or Intent.FLAG_ACTIVITY_RESET_TASK_IF_NEEDED)
        // One request code per widget, or the intents would replace each other.
        val pendingIntent = PendingIntent.getActivity(
            context, widget.id, intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        views.setOnClickPendingIntent(R.id.widget_root, pendingIntent)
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

    /** The loading state with the click action; sent as a full update. */
    fun initialViews(context: Context, widget: WidgetInstance): RemoteViews {
        val views = RemoteViews(context.packageName, widget.kind.layoutId)
        applyClick(context, widget, views)
        return views
    }
}
