package dev.datawatch.datawatch

import android.content.Context
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import dev.datawatch.network.NetworkBridge
import dev.datawatch.monitoring.MonitoringService
import dev.datawatch.notifications.NotificationBridge

/**
 * Main Flutter activity hosting all DataWatch platform channels.
 * Bridges are registered in a fixed order; each owns one channel.
 */
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val context: Context = applicationContext
        val networkBridge = NetworkBridge(context)
        networkBridge.register(flutterEngine)
        NotificationBridge.register(flutterEngine, context, this)
        dev.datawatch.widgets.WidgetBridge.register(flutterEngine, context)
        MonitoringService.attach(context)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        NotificationBridge.onRequestPermissionsResult(this, requestCode, grantResults)
    }

    override fun onDestroy() {
        NotificationBridge.cancelPendingPermissionRequest()
        MonitoringService.detach()
        super.onDestroy()
    }
}
