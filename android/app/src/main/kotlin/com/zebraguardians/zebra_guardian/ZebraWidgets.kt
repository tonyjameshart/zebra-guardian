package com.zebraguardians.zebra_guardian

import android.app.PendingIntent
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import es.antonborri.home_widget.HomeWidgetLaunchIntent

/**
 * Shared plumbing for the Zebra Guardian phone widgets.
 *
 * Every provider reads the snapshot the Flutter side published via
 * the home_widget package (SharedPreferences "HomeWidgetPreferences",
 * keys in zebra_widget_snapshot.dart) and turns taps into deep links:
 * zebraguardian://scan, /symptom, /pantry, /today, /recipes.
 * (/log still resolves on the Flutter side for the Wear bridge.)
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

    /**
     * The tap intent for a tile. It MUST go through the home_widget
     * plugin's launch intent: the plugin only surfaces taps whose
     * action is its own LAUNCH action to the Flutter side
     * (initiallyLaunchedFromHomeWidget / widgetClicked). A plain
     * ACTION_VIEW intent opens the app but routes nowhere — every
     * tile landed on Today until this was caught on glass
     * (2026-12-08).
     */
    fun deepLink(context: Context, tile: String): PendingIntent =
        HomeWidgetLaunchIntent.getActivity(
            context,
            MainActivity::class.java,
            Uri.parse("zebraguardian://$tile")
        )
}
