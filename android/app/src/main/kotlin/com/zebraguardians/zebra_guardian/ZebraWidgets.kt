package com.zebraguardians.zebra_guardian

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri

/**
 * Shared plumbing for the Zebra Guardian phone widgets.
 *
 * Every provider reads the snapshot the Flutter side published via
 * the home_widget package (SharedPreferences "HomeWidgetPreferences",
 * keys in zebra_widget_snapshot.dart) and turns taps into deep links:
 * zebraguardian://scan, /log, /pantry, /today, /recipes.
 *
 * Privacy: the values in the snapshot are times and counts only, so
 * nothing a provider renders can leak a med name, a symptom, or a
 * food verdict onto the home screen.
 */
object ZebraWidgets {

    fun prefs(context: Context): SharedPreferences =
        context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)

    fun text(prefs: SharedPreferences, key: String, fallback: String): String =
        prefs.getString(key, fallback) ?: fallback

    fun deepLink(context: Context, tile: String): PendingIntent {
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
