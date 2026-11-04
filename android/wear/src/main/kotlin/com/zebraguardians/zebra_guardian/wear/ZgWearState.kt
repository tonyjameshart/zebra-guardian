package com.zebraguardians.zebra_guardian.wear

import android.content.Context
import org.json.JSONObject

/**
 * Reads the widget snapshot the phone published to the watch.
 *
 * The phone Flutter side sends the snapshot map as JSON on the Wear
 * Data Layer path /zg/state; ZgWearStateSync (wear module) stores it
 * verbatim in SharedPreferences "ZG WearState" under key "state".
 * Tile, complication, and quick-log all read through here, so there
 * is exactly one parsing place. Values are the label strings from
 * zebra_widget_snapshot.dart: times and counts only, no med names.
 */
object ZgWearState {

    private const val PREFS = "ZG WearState"
    private const val KEY = "state"

    fun save(context: Context, json: String) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit().putString(KEY, json).apply()
    }

    private fun json(context: Context): JSONObject {
        val raw = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(KEY, null) ?: return JSONObject()
        return runCatching { JSONObject(raw) }.getOrDefault(JSONObject())
    }

    fun streakLabel(context: Context): String =
        json(context).optString("streak_label", "No slips logged")

    fun streakShort(context: Context): String =
        json(context).optString("streak_short", "GF")

    fun nextMedLabel(context: Context): String =
        json(context).optString("next_med_label", "No meds left today")
}
