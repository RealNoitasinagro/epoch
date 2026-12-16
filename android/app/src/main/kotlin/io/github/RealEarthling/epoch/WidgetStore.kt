@file:Suppress("PackageName")
package io.github.RealEarthling.epoch

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context

data class WidgetInstance(val id: Int, val kind: WidgetKind, val value: String)

/**
 * The configuration of each widget: the prefs string of its value, by widget
 * id. Deliberately not in the Flutter preferences: widget ids belong to the
 * device, so they must neither be exported nor reset with the settings.
 */
object WidgetStore {
    private const val FILE_NAME = "widgets"
    private const val VALUE_KEY_PREFIX = "value_"

    private fun prefs(context: Context) =
        context.getSharedPreferences(FILE_NAME, Context.MODE_PRIVATE)

    fun save(context: Context, widgetId: Int, value: String) {
        prefs(context).edit().putString(VALUE_KEY_PREFIX + widgetId, value).apply()
    }

    fun remove(context: Context, widgetIds: IntArray) {
        val editor = prefs(context).edit()
        widgetIds.forEach { editor.remove(VALUE_KEY_PREFIX + it) }
        editor.apply()
    }

    /** All widgets that exist now, of every kind. */
    fun widgets(context: Context): List<WidgetInstance> {
        val manager = AppWidgetManager.getInstance(context)
        val prefs = prefs(context)
        return WidgetKind.values().flatMap { kind ->
            manager.getAppWidgetIds(ComponentName(context, kind.providerClass))
                .map { id ->
                    WidgetInstance(
                        id, kind,
                        prefs.getString(VALUE_KEY_PREFIX + id, null) ?: kind.defaultValue,
                    )
                }
        }
    }

    /** The kind of an existing widget; null if the id is not one of ours. */
    fun kindOf(context: Context, widgetId: Int): WidgetKind? {
        val className = AppWidgetManager.getInstance(context)
            .getAppWidgetInfo(widgetId)?.provider?.className
        return WidgetKind.values().firstOrNull { it.providerClass.name == className }
    }

    fun valueOf(context: Context, widgetId: Int, kind: WidgetKind): String =
        prefs(context).getString(VALUE_KEY_PREFIX + widgetId, null) ?: kind.defaultValue
}
