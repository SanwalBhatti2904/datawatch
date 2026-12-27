package dev.datawatch.widgets

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import dev.datawatch.widgets.DataWatchWidgetProvider

/**
 * Bridge between Dart and the home-screen widget provider: receives
 * live traffic samples and refresh triggers, writes them to
 * SharedPreferences and nudges the widget update.
 */
object WidgetBridge {

    private const val CHANNEL = "datawatch/widgets"

    @Volatile private var engine: FlutterEngine? = null

    fun register(engine: FlutterEngine, context: Context) {
        this.engine = engine
        val appContext = context.applicationContext
        MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "publishSample" -> {
                        val args = call.arguments as? Map<*, *> ?: emptyMap<Any, Any>()
                        publishSample(appContext, args)
                        requestUpdate(appContext)
                        result.success(true)
                    }
                    "requestUpdate" -> {
                        requestUpdate(appContext)
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    /** Store the latest sample JSON in SharedPreferences. */
    @JvmOverloads
    fun publishSample(context: Context, data: org.json.JSONObject) {
        context.getSharedPreferences(
            DataWatchWidgetProvider.PREFS, Context.MODE_PRIVATE
        ).edit()
            .putString(DataWatchWidgetProvider.KEY_LAST, data.toString())
            .apply()
    }

    fun publishSample(context: Context, args: Map<*, *>) {
        val json = org.json.JSONObject()
        (args["downBps"] as? Number)?.let { json.put("downBps", it.toDouble()) }
        (args["upBps"] as? Number)?.let { json.put("upBps", it.toDouble()) }
        (args["timestamp"] as? Number)?.let { json.put("timestamp", it.toLong()) }
        (args["paused"] as? Boolean)?.let { json.put("paused", it) }
        (args["connectionLabel"] as? String)?.let {
            json.put("connection_label", it)
            context.getSharedPreferences(
                DataWatchWidgetProvider.PREFS, Context.MODE_PRIVATE
            ).edit().putString("connection_label", it).apply()
        }
        publishSample(context, json)
    }

    /** Trigger a widget redraw for all placed widgets. */
    fun requestUpdate(context: Context) {
        val manager = AppWidgetManager.getInstance(context) ?: return
        val ids = manager.getAppWidgetIds(
            ComponentName(context, DataWatchWidgetProvider::class.java)
        )
        if (ids.isNotEmpty()) {
            val intent = android.content.Intent(context, DataWatchWidgetProvider::class.java)
                .setAction(AppWidgetManager.ACTION_APPWIDGET_UPDATE)
                .putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
            context.sendBroadcast(intent)
        }
    }
}
