package dev.datawatch.network

import android.annotation.SuppressLint
import android.content.Context
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.net.TrafficStats
import android.net.wifi.WifiManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import dev.datawatch.monitoring.MonitoringService
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject
import android.telephony.TelephonyManager

/**
 * Bridge exposing Android connectivity, traffic counters, cumulative
 * usage and device information to Flutter (TECHNICAL_SPEC §2.3, §4.2, §4.4, §4.9).
 *
 * All methods return JSON strings; errors are reported via the
 * "code"/"message" fields with honest reasons (never fabricated values).
 */
class NetworkBridge(private val context: Context) {

    companion object {
        private const val METHOD_CHANNEL = "datawatch/network"
        private const val EVENT_CHANNEL = "datawatch/connectivity_events"
    }

    private var connectivityManager: ConnectivityManager? = null

    // ---------------------------------------------------------------
    // Connectivity
    // ---------------------------------------------------------------

    private fun connectionJson(): JSONObject {
        val cm = connectivityManager ?: context.getSystemService(Context.CONNECTIVITY_SERVICE)
                as ConnectivityManager
        connectivityManager = cm
        val json = JSONObject()
        val now = System.currentTimeMillis()
        val activeNetwork: Network? = cm.activeNetwork
        val caps: NetworkCapabilities? =
            activeNetwork?.let { cm.getNetworkCapabilities(it) }
        if (caps == null || !caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)) {
            json.put("type", "none")
            json.put("isValidated", false)
            json.put("timestamp", now)
            return json
        }
        val type = when {
            caps.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) -> "wifi"
            caps.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) -> "mobile"
            caps.hasTransport(NetworkCapabilities.TRANSPORT_VPN) -> "vpn"
            caps.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET) -> "ethernet"
            else -> "unknown"
        }
        json.put("type", type)
        json.put("isValidated", caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED))
        json.put("timestamp", now)
        json.put("linkDownBandwidthKbps", caps.linkDownstreamBandwidthKbps)
        json.put("linkUpBandwidthKbps", caps.linkUpstreamBandwidthKbps)

        if (type == "wifi") {
            @SuppressLint("MissingPermission") // SSID needs location permission; omit when unavailable.
            try {
                val wifi = context.applicationContext.getSystemService(Context.WIFI_SERVICE) as? WifiManager
                val info = wifi?.connectionInfo
                val ssid = info?.ssid
                if (ssid != null && ssid != "<unknown ssid>") {
                    json.put("ssid", ssid.removePrefix("\"").removeSuffix("\""))
                }
                val speed = info?.linkSpeed
                if (speed != null && speed > 0) {
                    // linkSpeed is Mbps; map to generation label approximately.
                    json.put("wifiGeneration", "${speed} Mbps link")
                }
            } catch (_: Exception) {
                // Location permission not granted: SSID stays null (honest absence).
            }
        }
        if (type == "mobile") {
            val tm = context.getSystemService(Context.TELEPHONY_SERVICE) as? TelephonyManager
            if (tm != null) {
                json.put("cellularGeneration", generationLabel(tm))
                json.put("cellularMetered", !caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_NOT_METERED))
            }
        }
        return json
    }

    private fun generationLabel(tm: TelephonyManager): String {
        return try {
            val networkType = tm.dataNetworkType
            when (networkType) {
                android.telephony.TelephonyManager.NETWORK_TYPE_GPRS,
                android.telephony.TelephonyManager.NETWORK_TYPE_EDGE,
                android.telephony.TelephonyManager.NETWORK_TYPE_CDMA,
                android.telephony.TelephonyManager.NETWORK_TYPE_1xRTT,
                android.telephony.TelephonyManager.NETWORK_TYPE_IDEN -> "2G"
                android.telephony.TelephonyManager.NETWORK_TYPE_UMTS,
                android.telephony.TelephonyManager.NETWORK_TYPE_EVDO_0,
                android.telephony.TelephonyManager.NETWORK_TYPE_EVDO_A,
                android.telephony.TelephonyManager.NETWORK_TYPE_EVDO_B,
                android.telephony.TelephonyManager.NETWORK_TYPE_HSDPA,
                android.telephony.TelephonyManager.NETWORK_TYPE_HSUPA,
                android.telephony.TelephonyManager.NETWORK_TYPE_HSPA -> "3G"
                android.telephony.TelephonyManager.NETWORK_TYPE_LTE -> "4G"
                android.telephony.TelephonyManager.NETWORK_TYPE_NR -> "5G"
                else -> "Cellular"
            }
        } catch (_: Exception) {
            "Cellular"
        }
    }

    // ---------------------------------------------------------------
    // Traffic counters
    // ---------------------------------------------------------------

    /**
     * Cumulative traffic counters since boot via TrafficStats (device-wide,
     * all interfaces). Returns counters plus metadata.
     */
    private fun trafficJson(): JSONObject {
        val json = JSONObject()
        val rx = TrafficStats.getTotalRxBytes()
        val tx = TrafficStats.getTotalTxBytes()
        if (rx < 0 || tx < 0) { // TrafficStats.UNAVAILABLE is -1
            json.put("available", false)
            return json
        }
        json.put("available", true)
        json.put("rxBytes", rx)
        json.put("txBytes", tx)
        json.put("mobileRx", TrafficStats.getMobileRxBytes())
        json.put("mobileTx", TrafficStats.getMobileTxBytes())
        json.put("timestamp", System.currentTimeMillis())
        return json
    }

    /**
     * Per-transport cumulative usage since boot:
     * wifi = total - mobile, mobile from TrafficStats counters.
     * Device counters reset on reboot; callers must handle it.
     */
    private fun usageJson(): JSONObject {
        val json = JSONObject()
        val traffic = trafficJson()
        if (!traffic.optBoolean("available")) {
            json.put("available", false)
            return json
        }
        val totalRx = traffic.getLong("rxBytes")
        val totalTx = traffic.getLong("txBytes")
        val mobileRx = traffic.getLong("mobileRx")
        val mobileTx = traffic.getLong("mobileTx")
        // Per-uid counters are unreliable system-wide; wifi = total - mobile.
        val wifiRx = (totalRx - mobileRx).coerceAtLeast(0)
        val wifiTx = (totalTx - mobileTx).coerceAtLeast(0)
        json.put("available", true)
        json.put("wifiRx", wifiRx)
        json.put("wifiTx", wifiTx)
        json.put("mobileRx", mobileRx)
        json.put("mobileTx", mobileTx)
        json.put("totalRx", totalRx)
        json.put("totalTx", totalTx)
        json.put("timestamp", System.currentTimeMillis())
        json.put("dataSource", "traffic_stats")
        val prefs = context.getSharedPreferences(
            MonitoringService.PREFS, Context.MODE_PRIVATE
        )
        val latest = try {
            JSONObject(prefs.getString(MonitoringService.KEY_LATEST, "{}") ?: "{}")
        } catch (_: Exception) {
            JSONObject()
        }
        val today = java.text.SimpleDateFormat("yyyy-MM-dd", java.util.Locale.US)
            .format(java.util.Date())
        if (latest.optString("monitoringDay") == today &&
            latest.has("dailyRx") && latest.has("dailyTx")
        ) {
            json.put("monitoringAvailable", true)
            json.put("monitoringRx", latest.optLong("dailyRx"))
            json.put("monitoringTx", latest.optLong("dailyTx"))
            json.put("monitoringWifi", latest.optLong("dailyWifi"))
            json.put("monitoringMobile", latest.optLong("dailyMobile"))
            json.put("monitoringSince", latest.optLong("monitoringSince"))
            json.put("monitoringRunning", MonitoringService.isRunning(context))
        } else {
            json.put("monitoringAvailable", false)
        }
        return json
    }

    // ---------------------------------------------------------------
    // Device info (TECHNICAL_SPEC §4.9 — no sensitive identifiers)
    // ---------------------------------------------------------------

    private fun deviceInfoJson(): JSONObject {
        val json = JSONObject()
        json.put("manufacturer", Build.MANUFACTURER)
        json.put("model", Build.MODEL)
        json.put("androidVersion", Build.VERSION.RELEASE)
        json.put("sdkInt", Build.VERSION.SDK_INT)
        // RAM: total/free via /proc/meminfo when readable.
        try {
            val memInfo = java.io.File("/proc/meminfo").readLines()
            val memTotal = memInfo.firstOrNull { it.startsWith("MemTotal:") }
                ?.split(Regex("\\s+"))?.getOrNull(1)?.toLongOrNull()
            val memAvailable = memInfo.firstOrNull { it.startsWith("MemAvailable:") }
                ?.split(Regex("\\s+"))?.getOrNull(1)?.toLongOrNull()
            if (memTotal != null && memAvailable != null) {
                json.put("ramTotalBytes", memTotal * 1024)
                json.put("ramAvailableBytes", memAvailable * 1024)
            }
        } catch (_: Exception) {
            // Not readable on this device: omitted honestly.
        }
        return json
    }

    // ---------------------------------------------------------------
    // Battery (simple, no extra permission required)
    // ---------------------------------------------------------------

    private fun batteryPercent(): Int {
        return try {
            val ifilter = android.content.IntentFilter(
                android.content.Intent.ACTION_BATTERY_CHANGED
            )
            val status = context.registerReceiver(null, ifilter)
                ?: return -1
            val level = status.getIntExtra("level", -1)
            val scale = status.getIntExtra("scale", -1)
            if (level >= 0 && scale > 0) (level * 100 / scale) else -1
        } catch (_: Exception) {
            -1
        }
    }

    // ---------------------------------------------------------------
    // Registration
    // ---------------------------------------------------------------

    fun register(engine: FlutterEngine) {
        val channel = MethodChannel(engine.dartExecutor.binaryMessenger, METHOD_CHANNEL)

        channel.setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "getConnectionInfo" -> result.success(connectionJson().toString())
                    "getTrafficCounters" -> result.success(trafficJson().toString())
                    "getUsage" -> result.success(usageJson().toString())
                    "getDeviceInfo" -> result.success(deviceInfoJson().toString())
                    "getBatteryPercent" -> result.success(batteryPercent())
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.error("network_bridge_error", e.message, null)
            }
        }

        // Event channel: connectivity change events.
        val events = EventChannel(engine.dartExecutor.binaryMessenger, EVENT_CHANNEL)
        var callback: ConnectivityManager.NetworkCallback? = null
        events.setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, sink: EventChannel.EventSink) {
                val cm = connectivityManager ?: context.getSystemService(Context.CONNECTIVITY_SERVICE)
                        as ConnectivityManager
                connectivityManager = cm
                val mainHandler = Handler(Looper.getMainLooper())
                fun emitConnectionUpdate() {
                    val payload = connectionJson().toString()
                    mainHandler.post { sink.success(payload) }
                }
                callback = object : ConnectivityManager.NetworkCallback() {
                    override fun onAvailable(network: Network) {
                        emitConnectionUpdate()
                    }

                    override fun onCapabilitiesChanged(
                        network: Network,
                        networkCapabilities: NetworkCapabilities
                    ) {
                        emitConnectionUpdate()
                    }

                    override fun onLost(network: Network) {
                        emitConnectionUpdate()
                    }
                }
                try {
                    cm.registerDefaultNetworkCallback(callback!!)
                } catch (e: Exception) {
                    sink.error("register_failed", e.message, null)
                }
            }

            override fun onCancel(arguments: Any?) {
                callback?.let {
                    try {
                        connectivityManager?.unregisterNetworkCallback(it)
                    } catch (_: Exception) {
                        // Already unregistered.
                    }
                }
                callback = null
            }
        })
    }
}
