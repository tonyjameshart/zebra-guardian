package com.zebraguardians.zebra_guardian

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.widget.RemoteViews

/**
 * Zebra Guardian 2x2 home-screen widget.
 *
 * Four tiles, each a deep link into the app:
 *   zebraguardian://scan, /symptom, /pantry, /today
 * The Quick Log tile goes straight to the symptom log page
 * (one-tap symptom logging, 2026-12-08), not the Log hub.
 * The Flutter side (home_widget package) writes two strings into
 * SharedPreferences "HomeWidgetPreferences": streak_label and
 * today_subtitle. This provider only reads and renders them.
 *
 * Privacy: time and counts only. No med names, no symptoms, no food
 * verdicts on a surface that is visible without unlocking.
 */
class ZebraWidget2x2Provider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        manager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        val prefs = context.getSharedPreferences(
            "HomeWidgetPreferences", Context.MODE_PRIVATE
        )
        val streak = prefs.getString("streak_label", "No slips logged")
        val today = prefs.getString("today_subtitle", "No meds left today")

        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.zebra_widget_2x2)
            views.setTextViewText(R.id.zg_streak, streak)
            views.setTextViewText(R.id.zg_today_subtitle, today)

            views.setOnClickPendingIntent(
                R.id.zg_tile_scan, deepLink(context, "scan")
            )
            views.setOnClickPendingIntent(
                R.id.zg_tile_log, deepLink(context, "symptom")
            )
            views.setOnClickPendingIntent(
                R.id.zg_tile_pantry, deepLink(context, "pantry")
            )
            views.setOnClickPendingIntent(
                R.id.zg_tile_today, deepLink(context, "today")
            )
            views.setOnClickPendingIntent(
                R.id.zg_header, deepLink(context, "today")
            )

            manager.updateAppWidget(id, views)
        }
    }

    // One deep-link builder for the whole suite (ZebraWidgets):
    // the home_widget plugin only routes its own launch action, so
    // a second hand-rolled copy here is how taps silently stopped
    // routing (caught on glass 2026-12-08).
    private fun deepLink(context: Context, tile: String): PendingIntent =
        ZebraWidgets.deepLink(context, tile)
}
