package com.zebraguardians.zebra_guardian

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.widget.RemoteViews

/**
 * The phone widgets of the suite beyond the 2x2. The 2x2 provider
 * lives in ZebraWidget2x2Provider.kt. Each class must be registered
 * in AndroidManifest.xml exactly as the 2x2 one is, with its own
 * @xml info file.
 */

/** 1x1: one job. The grocery-aisle Scan button. */
class ZebraWidget1x1ScanProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context, manager: AppWidgetManager, appWidgetIds: IntArray
    ) {
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.zebra_widget_1x1)
            views.setOnClickPendingIntent(
                R.id.zg_widget_1x1, ZebraWidgets.deepLink(context, "scan")
            )
            manager.updateAppWidget(id, views)
        }
    }
}

/**
 * 1x1: one job. The one-tap symptom button (Novellia borrow,
 * 2026-12-08): straight to the symptom log page, no hub in between.
 */
class ZebraWidget1x1SymptomProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context, manager: AppWidgetManager, appWidgetIds: IntArray
    ) {
        for (id in appWidgetIds) {
            val views = RemoteViews(
                context.packageName, R.layout.zebra_widget_1x1_symptom
            )
            views.setOnClickPendingIntent(
                R.id.zg_widget_1x1_symptom,
                ZebraWidgets.deepLink(context, "symptom")
            )
            manager.updateAppWidget(id, views)
        }
    }
}

/** 2x1: streak on the left, next med on the right. Both open Today. */
class ZebraWidget2x1StripProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context, manager: AppWidgetManager, appWidgetIds: IntArray
    ) {
        val prefs = ZebraWidgets.prefs(context)
        val streak = ZebraWidgets.text(prefs, "streak_label", "No slips logged")
        val nextMed = ZebraWidgets.text(prefs, "next_med_label", "No meds left today")
        val due = ZebraWidgets.text(prefs, "due_label", "")
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.zebra_widget_2x1)
            views.setTextViewText(R.id.zg_strip_streak, streak)
            views.setTextViewText(R.id.zg_strip_med, nextMed)
            views.setTextViewText(R.id.zg_strip_due, due)
            views.setOnClickPendingIntent(
                R.id.zg_widget_2x1, ZebraWidgets.deepLink(context, "today")
            )
            manager.updateAppWidget(id, views)
        }
    }
}

/** 4x2: the morning dashboard, plus a shortcut row incl. Recipes. */
class ZebraWidget4x2DashboardProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context, manager: AppWidgetManager, appWidgetIds: IntArray
    ) {
        val prefs = ZebraWidgets.prefs(context)
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.zebra_widget_4x2)
            views.setTextViewText(
                R.id.zg_dash_streak,
                ZebraWidgets.text(prefs, "streak_label", "No slips logged")
            )
            views.setTextViewText(
                R.id.zg_dash_med,
                ZebraWidgets.text(prefs, "next_med_label", "No meds left today") +
                    " · " + ZebraWidgets.text(prefs, "due_label", "")
            )
            views.setTextViewText(
                R.id.zg_dash_logged,
                ZebraWidgets.text(prefs, "logged_label", "Nothing logged yet")
            )
            views.setTextViewText(
                R.id.zg_dash_pantry,
                ZebraWidgets.text(prefs, "pantry_label", "Pantry is empty")
            )
            views.setOnClickPendingIntent(
                R.id.zg_dash_scan, ZebraWidgets.deepLink(context, "scan")
            )
            views.setOnClickPendingIntent(
                R.id.zg_dash_log, ZebraWidgets.deepLink(context, "symptom")
            )
            views.setOnClickPendingIntent(
                R.id.zg_dash_pantry_btn, ZebraWidgets.deepLink(context, "pantry")
            )
            views.setOnClickPendingIntent(
                R.id.zg_dash_recipes, ZebraWidgets.deepLink(context, "recipes")
            )
            views.setOnClickPendingIntent(
                R.id.zg_widget_4x2, ZebraWidgets.deepLink(context, "today")
            )
            manager.updateAppWidget(id, views)
        }
    }
}
