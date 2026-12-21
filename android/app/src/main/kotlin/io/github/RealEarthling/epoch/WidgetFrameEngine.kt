@file:Suppress("PackageName")
package io.github.RealEarthling.epoch

import android.content.Context
import android.util.Log
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugins.GeneratedPluginRegistrant

/** Frames of one request: `[line1, line2]` per second, by value prefs string. */
typealias Frames = Map<String, List<List<String>>>

/**
 * A headless Flutter engine that stays resident while widgets exist and
 * computes their content in Dart. Main thread only.
 */
class WidgetFrameEngine(
    context: Context,
    private val onReady: () -> Unit,
    private val onBroken: () -> Unit,
) {
    private val appContext = context.applicationContext
    private var engine: FlutterEngine? = null
    private var channel: MethodChannel? = null
    private var consecutiveFailures = 0

    fun start() {
        // Needed because after a reboot no activity has initialized Flutter.
        val loader = FlutterInjector.instance().flutterLoader()
        loader.startInitialization(appContext)
        loader.ensureInitializationComplete(appContext, null)

        val newEngine = FlutterEngine(appContext)
        try {
            GeneratedPluginRegistrant.registerWith(newEngine)
        } catch (e: Exception) {
            Log.e(TAG, "plugin registration failed", e)
        }
        val newChannel = MethodChannel(
            newEngine.dartExecutor.binaryMessenger, CHANNEL_NAME,
        )
        newChannel.setMethodCallHandler { call, result -> onDartCall(call, result) }
        newEngine.dartExecutor.executeDartEntrypoint(
            DartExecutor.DartEntrypoint(loader.findAppBundlePath(), ENTRYPOINT),
        )
        engine = newEngine
        channel = newChannel
    }

    /** The texts of [values], one per second from [startSecond] on. */
    fun requestFrames(
        values: List<String>,
        startSecond: Long,
        count: Int,
        onFrames: (Frames) -> Unit,
        onFailure: () -> Unit,
    ) {
        val arguments = mapOf(
            "values" to values, "startSecond" to startSecond, "count" to count,
        )
        invoke("computeFrames", arguments, onFailure) { result ->
            parseFrames(result)?.let(onFrames) ?: onFailure()
        }
    }

    /**
     * The clock face of [value]; [onResult] gets null if the value has no
     * image, otherwise the PNG and whether a second hand is to be shown.
     */
    fun requestGraphic(
        value: String,
        epochMillis: Long,
        widthPx: Int,
        heightPx: Int,
        colorArgb: Int,
        onResult: (png: ByteArray?, secondHand: Boolean, label: String) -> Unit,
        onFailure: () -> Unit,
    ) {
        val arguments = mapOf(
            "value" to value,
            "epochMillis" to epochMillis,
            "widthPx" to widthPx,
            "heightPx" to heightPx,
            "colorArgb" to (colorArgb.toLong() and 0xFFFFFFFFL),
        )
        invoke("renderGraphic", arguments, onFailure) { result ->
            val map = result as? Map<*, *>
            onResult(
                map?.get("png") as? ByteArray,
                map?.get("secondHand") == true,
                map?.get("label") as? String ?: "",
            )
        }
    }

    fun destroy() {
        channel?.setMethodCallHandler(null)
        engine?.destroy()
        channel = null
        engine = null
    }

    private fun invoke(
        method: String,
        arguments: Map<String, Any>,
        onFailure: () -> Unit,
        onSuccess: (Any?) -> Unit,
    ) {
        channel?.invokeMethod(method, arguments, object : MethodChannel.Result {
            override fun success(result: Any?) {
                consecutiveFailures = 0
                onSuccess(result)
            }

            override fun error(code: String, message: String?, details: Any?) {
                Log.w(TAG, "$method failed: $code $message")
                consecutiveFailures++
                if (consecutiveFailures >= MAX_CONSECUTIVE_FAILURES ||
                    code == "unregistered-instance"
                ) {
                    consecutiveFailures = 0
                    onBroken()
                }
                onFailure()
            }

            override fun notImplemented() = onFailure()
        }) ?: onFailure()
    }

    private fun parseFrames(result: Any?): Frames? {
        val map = result as? Map<*, *> ?: return null
        val frames = HashMap<String, List<List<String>>>()
        for ((key, value) in map) {
            if (key !is String || value !is List<*>) continue
            frames[key] = value.map { frame ->
                (frame as? List<*>)?.map { it as? String ?: "" } ?: emptyList()
            }
        }
        return frames
    }

    private fun onDartCall(call: MethodCall, result: MethodChannel.Result) {
        Log.i(TAG, "dart call: ${call.method}")
        if (call.method == "ready") {
            result.success(null)
            onReady()
        } else {
            result.notImplemented()
        }
    }

    companion object {
        private const val TAG = "EpochWidgetTick"
        private const val CHANNEL_NAME = "io.github.RealEarthling.epoch/widget"
        private const val ENTRYPOINT = "widgetMain"
        private const val MAX_CONSECUTIVE_FAILURES = 3
    }
}
