package dev.datawatch.widgets

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import dev.datawatch.datawatch.R

/**
 * Home-screen widgets in three sizes (TECHNICAL_SPEC §4.7).
 *
 * Data is stored in SharedPreferences by WidgetBridge; the provider
 * renders the latest sample with an honest last-update timestamp
 * and a "paused" state when monitoring is off.
 */
open class DataWatchWidgetProvider : AppWidgetProvider() {

    /** Layout used by this provider; subclasses override for their size. */
    open val layoutRes: Int = R.layout.widget_small

    companion object {
        const val PREFS = "datawatch_widget"
        const val KEY_LAST = "last_json"
        const val ACTION_REFRESH = "dev.datawatch.widgets.REFRESH"
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (id in appWidgetIds) {
            updateOne(context, appWidgetManager, id)
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (intent.action == ACTION_REFRESH) {
            WidgetBridge.requestUpdate(context)
        }
    }

    private fun updateOne(
        context: Context,
        manager: AppWidgetManager,
        appWidgetId: Int
    ) {
        val views = RemoteViews(context.packageName, layoutRes)
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val lastJson = prefs.getString(KEY_LAST, null)
        val data = try {
            if (lastJson != null) org.json.JSONObject(lastJson) else null
        } catch (_: Exception) {
            null
        }
        val downBps = data?.optDouble("downBps", 0.0) ?: 0.0
        val upBps = data?.optDouble("upBps", 0.0) ?: 0.0
        val timestamp = data?.optLong("timestamp", 0L) ?: 0L
        val paused = data == null || data.optBoolean("paused", false)

        val downText = if (paused) "Paused" else formatSpeed(downBps)
        val upText = if (paused) "Paused" else formatSpeed(upBps)
        val timeText = if (paused || timestamp == 0L) {
            "—"
        } else {
            android.text.format.DateFormat.getTimeFormat(context).format(
                java.util.Date(timestamp)
            )
        }

        views.setTextViewText(R.id.widget_download, downText)
        views.setTextViewText(R.id.widget_upload, upText)
        views.setTextViewText(R.id.widget_last_update, "Updated $timeText")
        views.setTextViewText(R.id.widget_connection, connectionLabel(context))

        // Tap opens the dashboard (android.app namespace import fixed below).
        val open = Intent(context, dev.datawatch.datawatch.MainActivity::class.java)
        val pending = PendingIntent.getActivity(
            context, appWidgetId, open,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        views.setOnClickPendingIntent(R.id.widget_root, pending)

        manager.updateAppWidget(appWidgetId, views)
    }

    private fun connectionLabel(context: Context): String {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        return prefs.getString("connection_label", "—") ?: "—"
    }

    private fun formatSpeed(bps: Double): String {
        return if (bps >= 1_000_000.0) String.format(java.util.Locale.US, "%.1f Mbps", bps / 1e6)
        else String.format(java.util.Locale.US, "%.0f kbps", bps / 1000.0)
    }
}
