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
        const val PREFS = "datawatch_monitoring"
        const val KEY_LATEST = "latest_sample"
        const val KEY_MONITORING_DAY = "monitoring_day"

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
    private var intervalMs = 10000L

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
        intervalMs = (intent?.getLongExtra("interval_ms", 10000L) ?: 10000L)
            .coerceIn(5000L, 60000L)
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
        val prefs = getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val latest = try {
            org.json.JSONObject(prefs.getString(KEY_LATEST, "{}") ?: "{}")
        } catch (_: Exception) {
            org.json.JSONObject()
        }
        latest.put("paused", true)
        prefs.edit().putString(KEY_LATEST, latest.toString()).apply()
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

    /** Take one traffic sample and update the notification. */
    private fun sample() {
        val rx = TrafficStats.getTotalRxBytes()
        val tx = TrafficStats.getTotalTxBytes()
        val mobileRx = TrafficStats.getMobileRxBytes()
        val mobileTx = TrafficStats.getMobileTxBytes()
        if (rx < 0 || tx < 0 || mobileRx < 0 || mobileTx < 0) return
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

        val prefs = getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val today = java.text.SimpleDateFormat("yyyy-MM-dd", java.util.Locale.US)
            .format(java.util.Date(now))
        var baselineRx = prefs.getLong("monitoring_baseline_rx", -1L)
        var baselineTx = prefs.getLong("monitoring_baseline_tx", -1L)
        var baselineMobileRx = prefs.getLong("monitoring_baseline_mobile_rx", -1L)
        var baselineMobileTx = prefs.getLong("monitoring_baseline_mobile_tx", -1L)
        var monitoringSince = prefs.getLong("monitoring_since", 0L)
        if (prefs.getString(KEY_MONITORING_DAY, null) != today ||
            baselineRx < 0 || baselineTx < 0
        ) {
            baselineRx = rx
            baselineTx = tx
            baselineMobileRx = mobileRx
            baselineMobileTx = mobileTx
            monitoringSince = now
            prefs.edit()
                .putString(KEY_MONITORING_DAY, today)
                .putLong("monitoring_baseline_rx", baselineRx)
                .putLong("monitoring_baseline_tx", baselineTx)
                .putLong("monitoring_baseline_mobile_rx", baselineMobileRx)
                .putLong("monitoring_baseline_mobile_tx", baselineMobileTx)
                .putLong("monitoring_since", monitoringSince)
                .apply()
        } else if (rx < baselineRx || tx < baselineTx ||
            mobileRx < baselineMobileRx || mobileTx < baselineMobileTx
        ) {
            baselineRx = rx
            baselineTx = tx
            baselineMobileRx = mobileRx
            baselineMobileTx = mobileTx
            monitoringSince = now
            prefs.edit()
                .putLong("monitoring_baseline_rx", baselineRx)
                .putLong("monitoring_baseline_tx", baselineTx)
                .putLong("monitoring_baseline_mobile_rx", baselineMobileRx)
                .putLong("monitoring_baseline_mobile_tx", baselineMobileTx)
                .putLong("monitoring_since", monitoringSince)
                .apply()
        }
        val dayRx = (rx - baselineRx).coerceAtLeast(0)
        val dayTx = (tx - baselineTx).coerceAtLeast(0)
        val dayMobileRx = (mobileRx - baselineMobileRx).coerceAtLeast(0)
        val dayMobileTx = (mobileTx - baselineMobileTx).coerceAtLeast(0)
        val dayWifi = (dayRx - dayMobileRx + dayTx - dayMobileTx).coerceAtLeast(0)
        val dayMobile = (dayMobileRx + dayMobileTx).coerceAtLeast(0)

        val notification = buildNotification(
            formatSpeed(downBps) + " ↓  ·  " + formatSpeed(upBps) + " ↑",
            "Since ${android.text.format.DateFormat.getTimeFormat(this).format(
                java.util.Date(monitoringSince)
            )}: ${formatBytes(dayRx + dayTx)} used · updates every ${intervalMs / 1000}s"
        )
        try {
            val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            nm.notify(NOTIFICATION_ID, notification)
        } catch (_: Exception) {
            // Notification update failure must not crash the service.
        }

        val data = org.json.JSONObject()
            .put("downBps", downBps.toDouble())
            .put("upBps", upBps.toDouble())
            .put("timestamp", now)
            .put("dailyRx", dayRx)
            .put("dailyTx", dayTx)
            .put("dailyWifi", dayWifi)
            .put("dailyMobile", dayMobile)
            .put("monitoringSince", monitoringSince)
            .put("monitoringDay", today)
            .put("paused", false)
        prefs.edit().putString(KEY_LATEST, data.toString()).apply()
    }

    private fun formatBytes(bytes: Long): String {
        return when {
            bytes >= 1_000_000_000L -> String.format(
                java.util.Locale.US, "%.1f GB", bytes / 1_000_000_000.0
            )
            bytes >= 1_000_000L -> String.format(
                java.util.Locale.US, "%.1f MB", bytes / 1_000_000.0
            )
            bytes >= 1_000L -> String.format(
                java.util.Locale.US, "%.0f KB", bytes / 1_000.0
            )
            else -> "$bytes B"
        }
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
        super.onDestroy()
    }
}
