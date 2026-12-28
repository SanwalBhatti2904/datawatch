package dev.datawatch.notifications

import android.Manifest
import android.app.Activity
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.app.ActivityCompat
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
    private const val NOTIFICATION_PERMISSION_REQUEST_CODE = 4071
    private const val SETUP_PREFS = "datawatch_monitoring_setup"
    private const val SETUP_COMPLETE = "startup_setup_complete"

    private var pendingPermissionResult: MethodChannel.Result? = null

    fun register(engine: FlutterEngine, context: Context, activity: Activity) {
        val appContext = context.applicationContext
        val channel = MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL)

        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "areNotificationsEnabled" -> result.success(areEnabled(appContext))
                "isStartupSetupPending" -> result.success(
                    !appContext.getSharedPreferences(SETUP_PREFS, Context.MODE_PRIVATE)
                        .getBoolean(SETUP_COMPLETE, false)
                )
                "completeStartupSetup" -> {
                    appContext.getSharedPreferences(SETUP_PREFS, Context.MODE_PRIVATE)
                        .edit().putBoolean(SETUP_COMPLETE, true).apply()
                    result.success(true)
                }
                "requestPermission" -> {
                    requestPermission(activity, result)
                }
                "openNotificationSettings" -> {
                    openSettings(appContext)
                    result.success(true)
                }
                "startMonitoring" -> {
                    val intervalMs = ((call.arguments as? Map<*, *>)?.get("intervalMs") as? Number)
                        ?.toLong() ?: 5000L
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

    fun onRequestPermissionsResult(
        activity: Activity,
        requestCode: Int,
        grantResults: IntArray
    ): Boolean {
        if (requestCode != NOTIFICATION_PERMISSION_REQUEST_CODE) return false

        val result = pendingPermissionResult
        pendingPermissionResult = null
        val granted = grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED
        result?.success(
            when {
                granted -> "granted"
                ActivityCompat.shouldShowRequestPermissionRationale(
                    activity,
                    Manifest.permission.POST_NOTIFICATIONS
                ) -> "denied"
                else -> "settings_required"
            }
        )
        return true
    }

    fun cancelPendingPermissionRequest() {
        val result = pendingPermissionResult
        pendingPermissionResult = null
        result?.error(
            "activity_destroyed",
            "The app closed before notification permission was decided.",
            null
        )
    }

    private fun requestPermission(activity: Activity, result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < 33 || areEnabled(activity)) {
            result.success("granted")
            return
        }
        if (pendingPermissionResult != null) {
            result.error("permission_request_in_progress", "A permission request is already active.", null)
            return
        }
        pendingPermissionResult = result
        ActivityCompat.requestPermissions(
            activity,
            arrayOf(Manifest.permission.POST_NOTIFICATIONS),
            NOTIFICATION_PERMISSION_REQUEST_CODE
        )
    }

    fun areEnabled(context: Context): Boolean {
        val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val permissionGranted = Build.VERSION.SDK_INT < 33 ||
            ContextCompat.checkSelfPermission(
                context, Manifest.permission.POST_NOTIFICATIONS
            ) == PackageManager.PERMISSION_GRANTED
        return permissionGranted && nm.areNotificationsEnabled()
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
