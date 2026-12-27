package dev.datawatch.notifications

import android.Manifest
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.content.ContextCompat
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import dev.datawatch.monitoring.MonitoringService

/**
 * Bridge controlling the persistent monitoring notification:
 * start/stop the foreground service and report notification permission
 * state (TECHNICAL_SPEC §4.8, DESIGN_SPEC §11).
 */
object NotificationBridge {

    private const val CHANNEL = "datawatch/notifications"

    fun register(engine: FlutterEngine, context: Context) {
        val appContext = context.applicationContext
        val channel = MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL)

        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "areNotificationsEnabled" -> result.success(areEnabled(appContext))
                "requestPermission" -> {
                    // POST_NOTIFICATIONS is a runtime permission on 33+; only
                    // grantable via UI, not from a background channel call.
                    // We report the current state; the Dart side asks the user
                    // and, if not granted, opens system settings.
                    result.success(if (areEnabled(appContext)) "granted" else "denied")
                }
                "openNotificationSettings" -> {
                    openSettings(appContext)
                    result.success(true)
                }
                "startMonitoring" -> {
                    val intervalMs = (call.arguments as? Map<*, *>?)?.get("intervalMs") as? Long ?: 5000L
                    startService(appContext, intervalMs)
                    result.success(true)
                }
                "stopMonitoring" -> {
                    val intent = Intent(appContext, MonitoringService::class.java)
                        .setAction(MonitoringService.ACTION_STOP)
                    ContextCompat.startForegroundService(appContext, intent)
                    result.success(true)
                }
                "isMonitoringRunning" -> result.success(MonitoringService.isRunning(appContext))
                else -> result.notImplemented()
            }
        }
    }

    fun areEnabled(context: Context): Boolean {
        if (Build.VERSION.SDK_INT < 33) return true
        val granted = ContextCompat.checkSelfPermission(
            context, Manifest.permission.POST_NOTIFICATIONS
        ) == PackageManager.PERMISSION_GRANTED
        if (granted) return true
        // Double-check via the notification manager (handles "allowed but
        // silenced" states honestly).
        val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        return nm.areNotificationsEnabled()
    }

    private fun openSettings(context: Context) {
        try {
            val intent = Intent(android.provider.Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                .putExtra(android.provider.Settings.EXTRA_APP_PACKAGE, context.packageName)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            context.startActivity(intent)
        } catch (_: Exception) {
            // Settings may be restricted on some OEMs.
        }
    }

    private fun startService(context: Context, intervalMs: Long) {
        val intent = Intent(context, MonitoringService::class.java)
            .setAction(MonitoringService.ACTION_START)
            .putExtra("interval_ms", intervalMs)
        ContextCompat.startForegroundService(context, intent)
    }
}
