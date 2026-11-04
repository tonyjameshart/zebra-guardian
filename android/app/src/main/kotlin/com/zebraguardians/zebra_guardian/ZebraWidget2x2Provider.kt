package com.zebraguardians.zebra_guardian

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.widget.RemoteViews

/**
 * Zebra Guardian 2x2 home-screen widget.
 *
 * Four tiles, each a deep link into the app:
 *   zebraguardian://scan, /log, /pantry, /today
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
                R.id.zg_tile_log, deepLink(context, "log")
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

    private fun deepLink(context: Context, tile: String): PendingIntent {
        val intent = Intent(context, MainActivity::class.java).apply {
            action = Intent.ACTION_VIEW
            data = Uri.parse("zebraguardian://$tile")
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        return PendingIntent.getActivity(
            context,
            tile.hashCode(),
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }
}
