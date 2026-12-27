package dev.datawatch.monitoring

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.net.TrafficStats
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import androidx.core.app.NotificationCompat
import dev.datawatch.datawatch.MainActivity

/**
 * Foreground service that samples traffic counters and keeps the
 * persistent monitoring notification up to date (TECHNICAL_SPEC §4.8).
 *
 * Started/stopped only by explicit user action (from Dart via
 * NotificationBridge); never starts silently on boot.
 */
class MonitoringService : Service() {

    companion object {
        const val CHANNEL_ID = "datawatch_monitoring"
        const val NOTIFICATION_ID = 1001
        const val ACTION_START = "dev.datawatch.monitoring.START"
        const val ACTION_STOP = "dev.datawatch.monitoring.STOP"

        @Volatile private var appContext: Context? = null

        /** Called from MainActivity so static helpers can start the service. */
        fun attach(context: Context) {
            appContext = context.applicationContext
        }

        fun detach() {
            // Keep appContext; service stop happens via ACTION_STOP.
        }

        fun isRunning(context: Context): Boolean {
            val manager = context.getSystemService(Context.ACTIVITY_SERVICE)
                    as android.app.ActivityManager
            @Suppress("DEPRECATION")
            return manager.getRunningServices(Int.MAX_VALUE)
                .any { it.service.className == MonitoringService::class.java.name }
        }
    }

    private val handler = Handler(Looper.getMainLooper())
    private var runnable: Runnable? = null
    private var lastRx = -1L
    private var lastTx = -1L
    private var lastSampleTime = -1L
    private var intervalMs = 5000L

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        createChannel()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            stopMonitoring()
            return START_NOT_STICKY
        }
        intervalMs = intent?.getLongExtra("interval_ms", 5000L) ?: 5000L
        startMonitoring()
        return START_STICKY
    }

    private fun startMonitoring() {
        val notification = buildNotification("Monitoring started", "Measuring network activity…")
        if (Build.VERSION.SDK_INT >= 29) {
            startForeground(
                NOTIFICATION_ID, notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC
            )
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }
        scheduleNext()
    }

    private fun stopMonitoring() {
        runnable?.let { handler.removeCallbacks(it) }
        runnable = null
        stopForeground(STOP_FOREGROUND_REMOVE)
        stopSelf()
        // Also refresh widgets one last time (paused state).
        dev.datawatch.widgets.WidgetBridge.requestUpdate(applicationContext)
    }

    private fun scheduleNext() {
        val task = object : Runnable {
            override fun run() {
                sample()
                handler.postDelayed(this, intervalMs)
            }
        }
        runnable?.let { handler.removeCallbacks(it) }
        runnable = task
        task.run()
    }

    /** Take one traffic sample; update notification and widgets. */
    private fun sample() {
        val rx = TrafficStats.getTotalRxBytes()
        val tx = TrafficStats.getTotalTxBytes()
        val now = System.currentTimeMillis()
        var downBps = 0.0
        var upBps = 0.0
        if (lastRx >= 0 && lastSampleTime > 0 && rx >= lastRx && tx >= lastTx) {
            val elapsed = (now - lastSampleTime) / 1000.0
            if (elapsed > 0) {
                downBps = (rx - lastRx) * 8 / elapsed
                upBps = (tx - lastTx) * 8 / elapsed
            }
        }
        lastRx = rx
        lastTx = tx
        lastSampleTime = now

        val notification = buildNotification(
            formatSpeed(downBps) + " ↓  ·  " + formatSpeed(upBps) + " ↑",
            "Live network monitor · updates every ${intervalMs / 1000}s"
        )
        try {
            val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            nm.notify(NOTIFICATION_ID, notification)
        } catch (_: Exception) {
            // Notification update failure must not crash the service.
        }

        // Push the sample to widgets too.
        val data = org.json.JSONObject()
            .put("downBps", downBps.toDouble())
            .put("upBps", upBps.toDouble())
            .put("timestamp", now)
        dev.datawatch.widgets.WidgetBridge.publishSample(applicationContext, data)
    }

    private fun formatSpeed(bps: Double): String {
        return if (bps >= 1_000_000.0) String.format(java.util.Locale.US, "%.1f Mbps", bps / 1_000_000.0)
        else String.format(java.util.Locale.US, "%.0f kbps", bps / 1000.0)
    }

    private fun buildNotification(title: String, text: String): Notification {
        val intent = Intent(this, MainActivity::class.java)
        val pending = PendingIntent.getActivity(
            this, 0, intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val stopIntent = Intent(this, MonitoringService::class.java).setAction(ACTION_STOP)
        val stopPending = PendingIntent.getService(
            this, 1, stopIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(dev.datawatch.datawatch.R.drawable.ic_stat_monitor)
            .setContentTitle(title)
            .setContentText(text)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setSilent(true)
            .setContentIntent(pending)
            .addAction(0, "Stop", stopPending)
            .build()
    }

    private fun createChannel() {
        if (Build.VERSION.SDK_INT >= 26) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "Network monitoring",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Shows live download/upload speed while monitoring is enabled."
                setShowBadge(false)
            }
            val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            manager.createNotificationChannel(channel)
        }
    }

    override fun onDestroy() {
        runnable?.let { handler.removeCallbacks(it) }
        runnable = null
        dev.datawatch.widgets.WidgetBridge.requestUpdate(applicationContext)
        super.onDestroy()
    }
}
