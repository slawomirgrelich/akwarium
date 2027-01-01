package com.slawek.grelich.akwarium

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.util.Log
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONException
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/**
 * Fertilizer schedule on the home screen. Renders the JSON published by
 * FertilizerWidgetService (lib/services/fertilizer_widget_snapshot.dart).
 */
class FertilizerWidgetProvider : HomeWidgetProvider() {

    override fun onReceive(context: Context, intent: Intent) {
        // The day shown depends on the device clock.
        if (intent.action == Intent.ACTION_TIMEZONE_CHANGED ||
            intent.action == Intent.ACTION_TIME_CHANGED
        ) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, javaClass))
            onUpdate(context, manager, ids, HomeWidgetPlugin.getData(context))
            return
        }
        super.onReceive(context, intent)
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        if (appWidgetIds.isEmpty()) return
        val views = buildViews(context, widgetData.getString(DATA_KEY, null))
        appWidgetIds.forEach { appWidgetManager.updateAppWidget(it, views) }
    }

    private fun buildViews(context: Context, json: String?): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.fertilizer_widget)
        val data = try {
            json?.let(::JSONObject)
        } catch (error: JSONException) {
            Log.w(TAG, "Invalid widget data", error)
            null
        }
        val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
        val days = data?.optJSONArray("days")
        val day = days?.let { list ->
            (0 until list.length())
                .map(list::getJSONObject)
                .firstOrNull { it.optString("date") == today }
        }

        views.setTextViewText(
            R.id.fertilizer_widget_title,
            data?.text("tankName")
                ?: data?.text("title")
                ?: context.getString(R.string.fertilizer_widget_label),
        )
        val status = day?.text("statusText")
            ?: data?.text("message")
            ?: data?.text("staleMessage")
            ?: context.getString(R.string.fertilizer_widget_empty)
        views.setTextViewText(R.id.fertilizer_widget_status, status)
        val state = day?.optString("status")
        views.setTextColor(
            R.id.fertilizer_widget_status,
            context.getColor(
                when (state) {
                    "due" -> R.color.fertilizer_widget_due
                    "done" -> R.color.fertilizer_widget_done
                    else -> R.color.fertilizer_widget_text
                },
            ),
        )

        views.setOptionalText(R.id.fertilizer_widget_heading, day?.text("heading"))
        val lines = day?.optJSONArray("lines")?.let { list ->
            (0 until list.length()).joinToString("\n", transform = list::getString)
        }
        views.setOptionalText(R.id.fertilizer_widget_lines, lines)

        views.setTextViewText(
            R.id.fertilizer_widget_button,
            data?.text(if (state == "due") "confirmLabel" else "openLabel")
                ?: context.getString(R.string.fertilizer_widget_open),
        )

        val launch = HomeWidgetLaunchIntent.getActivity(
            context,
            MainActivity::class.java,
            data?.text("launchUri")?.let(Uri::parse),
        )
        views.setOnClickPendingIntent(R.id.fertilizer_widget_root, launch)
        views.setOnClickPendingIntent(R.id.fertilizer_widget_button, launch)
        return views
    }

    private fun JSONObject.text(key: String): String? =
        if (isNull(key)) null else optString(key).ifEmpty { null }

    private fun RemoteViews.setOptionalText(id: Int, value: String?) {
        setViewVisibility(id, if (value.isNullOrEmpty()) View.GONE else View.VISIBLE)
        setTextViewText(id, value.orEmpty())
    }

    private companion object {
        const val DATA_KEY = "fertilizer_widget"
        const val TAG = "FertilizerWidget"
    }
}
