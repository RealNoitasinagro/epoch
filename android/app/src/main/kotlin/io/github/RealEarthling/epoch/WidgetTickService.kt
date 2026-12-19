@file:Suppress("PackageName")
package io.github.RealEarthling.epoch

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.appwidget.AppWidgetManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.ServiceInfo
import android.graphics.BitmapFactory
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import android.os.SystemClock
import android.util.Log

/**
 * Keeps the widgets ticking while the screen is on: texts come in batches
 * from Dart, clock faces once per minute, the second hand is turned here.
 */
class WidgetTickService : Service() {
    private class GraphicState {
        var minuteKey = -1L
        var pending = false
        var hasSecondHand = false
    }

    private val handler = Handler(Looper.getMainLooper())
    private var frameEngine: WidgetFrameEngine? = null
    private var engineReady = false

    private var widgets: List<WidgetInstance> = emptyList()

    private var frames: Frames = emptyMap()
    private var framesStartSecond = 0L
    private var framesPending = false
    private val unsupportedValues = HashSet<String>()

    private val graphicStates = HashMap<Int, GraphicState>()
    private val lastLines = HashMap<Int, List<String>>()

    private val restartTimes = mutableListOf<Long>()
    private var rebuildScheduled = false
    private var framesPendingSince = 0L

    private val tick = object : Runnable {
        override fun run() {
            showCurrentSecond()
            handler.postDelayed(this, delayUntilNextSecondMillis())
        }
    }

    private val screenReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            Log.i(TAG, "screen event: ${intent.action}")
            when (intent.action) {
                Intent.ACTION_SCREEN_ON, Intent.ACTION_USER_PRESENT -> startTicking()
                Intent.ACTION_SCREEN_OFF -> stopTicking()
            }
        }
    }

    override fun onCreate() {
        super.onCreate()
        createNotificationChannel()
        registerReceiver(
            screenReceiver,
            IntentFilter().apply {
                addAction(Intent.ACTION_SCREEN_ON)
                addAction(Intent.ACTION_SCREEN_OFF)
                addAction(Intent.ACTION_USER_PRESENT)
            },
        )
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        // Must come first: startForegroundService() demands it within 5 seconds.
        startForegroundCompat()
        widgets = WidgetStore.widgets(this)
        Log.i(TAG, "start: ${widgets.size} widget(s): " +
                widgets.joinToString { "${it.id}/${it.kind}/${it.value}" })
        if (widgets.isEmpty()) {
            stopSelf()
            return START_NOT_STICKY
        }
        graphicStates.clear() // widgets or sizes may have changed
        lastLines.clear()
        if (frameEngine == null) {
            frameEngine = createEngine()
        } else if (isScreenOn()) {
            startTicking()
        }
        return START_STICKY
    }

    override fun onDestroy() {
        stopTicking()
        unregisterReceiver(screenReceiver)
        frameEngine?.destroy()
        frameEngine = null
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    private fun isScreenOn(): Boolean =
        (getSystemService(Context.POWER_SERVICE) as PowerManager).isInteractive

    private fun startTicking() {
        Log.i(TAG, "startTicking, engineReady=$engineReady")
        if (!engineReady) return // the engine's "ready" starts the loop
        handler.removeCallbacks(tick)
        handler.post(tick)
    }

    private fun stopTicking() = handler.removeCallbacks(tick)

    private fun showCurrentSecond() {
        val nowSecond = System.currentTimeMillis() / MILLIS_PER_SECOND
        showTexts(widgets.filter { it.kind == WidgetKind.TEXT }, nowSecond)
        showGraphics(widgets.filter { it.kind == WidgetKind.GRAPHIC }, nowSecond)
    }

    private fun createEngine() = WidgetFrameEngine(
        this,
        onReady = {
            engineReady = true
            if (isScreenOn()) startTicking()
        },
        onBroken = { scheduleEngineRebuild() },
    ).also { it.start() }

    /** Many failures may report the same broken engine: rebuild only once. */
    private fun scheduleEngineRebuild() {
        if (rebuildScheduled) return
        rebuildScheduled = true
        handler.post { rebuildEngine() }
    }

    private fun rebuildEngine() {
        rebuildScheduled = false
        val now = SystemClock.elapsedRealtime()
        restartTimes.removeAll { now - it > RESTART_WINDOW_MILLIS }
        if (restartTimes.size >= MAX_ENGINE_RESTARTS) {
            Log.e(TAG, "engine broken again and again, giving up")
            return
        }
        restartTimes.add(now)
        Log.w(TAG, "rebuilding the engine")
        stopTicking()
        engineReady = false
        // Requests to the old engine are never answered.
        framesPending = false
        graphicStates.clear()
        frameEngine?.destroy()
        frameEngine = createEngine()
    }

    // ── Texts ─────────────────────────────────────────────────────────────

    /** Frames are indexed by wall-clock second, so a late handler cannot drift. */
    private fun showTexts(textWidgets: List<WidgetInstance>, nowSecond: Long) {
        if (textWidgets.isEmpty()) return
        if (framesPending &&
            SystemClock.elapsedRealtime() - framesPendingSince > STALE_WARNING_MILLIS
        ) {
            Log.w(TAG, "frames pending for more than 5 s")
        }
        val index = (nowSecond - framesStartSecond).toInt()
        var needsFrames = index !in 0 until BATCH_SIZE ||
                index >= BATCH_SIZE - REFILL_THRESHOLD
        for (widget in textWidgets) {
            if (widget.value in unsupportedValues) continue
            val lines = frames[widget.value]?.getOrNull(index)
            if (lines == null) {
                needsFrames = true
            } else if (lastLines[widget.id] != lines ||
                nowSecond % FORCED_REFRESH_SECONDS == 0L
            ) {
                lastLines[widget.id] = lines
                WidgetRenderer.renderText(this, widget, lines)
            }
        }
        if (needsFrames) requestFrames(textWidgets, nowSecond)
    }

    private fun requestFrames(textWidgets: List<WidgetInstance>, startSecond: Long) {
        if (framesPending) return
        framesPending = true
        framesPendingSince = SystemClock.elapsedRealtime()
        val values = textWidgets.map { it.value }.distinct()
            .filter { it !in unsupportedValues }
        frameEngine?.requestFrames(
            values, startSecond, BATCH_SIZE,
            onFrames = { received ->
                framesPending = false
                frames = received
                framesStartSecond = startSecond
                // Asked for, but not answered: not a text value, never ask again.
                unsupportedValues.addAll(values.filter { it !in received })
                showCurrentSecond()
            },
            onFailure = { framesPending = false },
        ) ?: run { framesPending = false }
    }

    // ── Clock faces ───────────────────────────────────────────────────────

    private fun showGraphics(graphicWidgets: List<WidgetInstance>, nowSecond: Long) {
        val minuteKey = nowSecond / SECONDS_PER_MINUTE
        val secondOfMinute = (nowSecond % SECONDS_PER_MINUTE).toInt()
        for (widget in graphicWidgets) {
            val state = graphicStates.getOrPut(widget.id) { GraphicState() }
            if (state.hasSecondHand) WidgetRenderer.renderHand(this, widget.id, secondOfMinute)
            if (state.minuteKey != minuteKey && !state.pending) {
                requestGraphic(widget, state, minuteKey)
            }
        }
    }

    private fun requestGraphic(widget: WidgetInstance, state: GraphicState, minuteKey: Long) {
        state.pending = true
        val (widthPx, heightPx) = dialSizePx(widget.id)
        frameEngine?.requestGraphic(
            widget.value, System.currentTimeMillis(), widthPx, heightPx, DIAL_COLOR_ARGB,
            onResult = { png, secondHand, label ->
                state.pending = false
                state.minuteKey = minuteKey // also if there is no image: try next minute
                val bitmap = png?.let { BitmapFactory.decodeByteArray(it, 0, it.size) }
                if (bitmap != null) {
                    state.hasSecondHand = secondHand
                    val second = (System.currentTimeMillis() / MILLIS_PER_SECOND %
                            SECONDS_PER_MINUTE).toInt()
                    WidgetRenderer.renderDial(
                        this, widget, bitmap, if (secondHand) second else null, label
                    )
                }
            },
            onFailure = { state.pending = false },
        ) ?: run { state.pending = false }
    }

    /** Width and height of the image, from the size the user gave the widget. */
    private fun dialSizePx(widgetId: Int): Pair<Int, Int> {
        val options = AppWidgetManager.getInstance(this).getAppWidgetOptions(widgetId)
        val density = resources.displayMetrics.density
        val widthDp = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH)
        val heightDp = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT)
        val widthPx = (if (widthDp > 0) widthDp else DEFAULT_DIAL_DP) * density
        val heightPx = (if (heightDp > 0) heightDp else DEFAULT_DIAL_DP) * density
        // Both sides shrink by the same factor, or the image would be distorted.
        val shrink = minOf(1f, MAX_DIAL_PX / maxOf(widthPx, heightPx))
        return Pair(
            (widthPx * shrink).toInt().coerceAtLeast(MIN_DIAL_PX),
            (heightPx * shrink).toInt().coerceAtLeast(MIN_DIAL_PX),
        )
    }

    // ── Foreground service ────────────────────────────────────────────────

    private fun startForegroundCompat() {
        val notification = buildNotification()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startForeground(
                NOTIFICATION_ID, notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE,
            )
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val channel = NotificationChannel(
            CHANNEL_ID, getString(R.string.widget_notification_channel),
            NotificationManager.IMPORTANCE_MIN,
        ).apply { setShowBadge(false) }
        getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
    }

    private fun buildNotification(): Notification {
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this).setPriority(Notification.PRIORITY_MIN)
        }
        return builder
            .setSmallIcon(applicationInfo.icon)
            .setContentTitle(getString(R.string.widget_notification_title))
            .setOngoing(true)
            .build()
    }

    companion object {
        private const val TAG = "EpochWidgetTick"
        private const val CHANNEL_ID = "widget_updates"
        private const val NOTIFICATION_ID = 1
        private const val MILLIS_PER_SECOND = 1000L
        private const val SECONDS_PER_MINUTE = 60L
        /** Same idea as SecondsTicker in Dart: a timer never fires early. */
        private const val SECOND_MARGIN_MILLIS = 15L
        private const val BATCH_SIZE = 60
        private const val REFILL_THRESHOLD = 15
        private const val DEFAULT_DIAL_DP = 110
        private const val MIN_DIAL_PX = 50
        private const val MAX_DIAL_PX = 600
        /** White until the widgets follow the theme. */
        private const val DIAL_COLOR_ARGB = 0xFFFFFFFF.toInt()
        private const val MAX_ENGINE_RESTARTS = 3
        private const val RESTART_WINDOW_MILLIS = 60_000L
        private const val STALE_WARNING_MILLIS = 5_000L
        private const val FORCED_REFRESH_SECONDS = 10L

        private fun delayUntilNextSecondMillis(): Long =
            MILLIS_PER_SECOND - System.currentTimeMillis() % MILLIS_PER_SECOND +
                    SECOND_MARGIN_MILLIS

        fun start(context: Context) {
            val intent = Intent(context, WidgetTickService::class.java)
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    context.startForegroundService(intent)
                } else {
                    context.startService(intent)
                }
            } catch (e: IllegalStateException) {
                // Android 12+: start from the background may be refused.
                Log.w(TAG, "Service start refused: $e")
            }
        }

        fun stop(context: Context) {
            context.stopService(Intent(context, WidgetTickService::class.java))
        }
    }
}
