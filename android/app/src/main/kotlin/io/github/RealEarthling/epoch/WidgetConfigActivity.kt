@file:Suppress("PackageName")
package io.github.RealEarthling.epoch

import android.appwidget.AppWidgetManager
import android.content.Intent
import android.os.Bundle
import android.widget.RemoteViews
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** Configures a widget when it is added; the dialogs are Flutter's. */
class WidgetConfigActivity : FlutterActivity() {
    private var widgetId = AppWidgetManager.INVALID_APPWIDGET_ID
    private var kind: WidgetKind? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        widgetId = intent.getIntExtra(
            AppWidgetManager.EXTRA_APPWIDGET_ID, AppWidgetManager.INVALID_APPWIDGET_ID,
        )
        kind = WidgetStore.kindOf(this, widgetId)
        // Cancelled unless the configuration is finished: Android then
        // discards the widget.
        setResult(RESULT_CANCELED, resultIntent())
        super.onCreate(savedInstanceState)
        if (kind == null) finish()
    }

    override fun getDartEntrypointFunctionName(): String = ENTRYPOINT

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL_NAME)
            .setMethodCallHandler { call, result -> onDartCall(call, result) }
    }

    private fun onDartCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "getRequest" -> result.success(
                mapOf("widgetId" to widgetId, "kind" to kind?.name),
            )
            "finish" -> {
                finishConfiguration(call.argument<String>("value"))
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun finishConfiguration(value: String?) {
        val widgetKind = kind
        if (value != null && widgetKind != null) {
            WidgetStore.save(this, widgetId, value)
            // The first update is the activity's job: the system sends none.
            AppWidgetManager.getInstance(this)
                .updateAppWidget(widgetId, RemoteViews(packageName, widgetKind.layoutId))
            setResult(RESULT_OK, resultIntent())
            WidgetTickService.start(this)
        }
        finish()
    }

    private fun resultIntent() =
        Intent().putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId)

    companion object {
        private const val CHANNEL_NAME = "io.github.RealEarthling.epoch/widget_config"
        private const val ENTRYPOINT = "widgetConfigMain"
    }
}
