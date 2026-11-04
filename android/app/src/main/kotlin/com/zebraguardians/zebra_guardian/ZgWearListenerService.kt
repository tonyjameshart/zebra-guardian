package com.zebraguardians.zebra_guardian

import android.content.Context
import android.content.Intent
import com.google.android.gms.wearable.DataEvent
import com.google.android.gms.wearable.DataEventBuffer
import com.google.android.gms.wearable.DataMapItem
import com.google.android.gms.wearable.MessageEvent
import com.google.android.gms.wearable.WearableListenerService

/**
 * PHONE-side Wear listener (this file belongs in the phone app, not
 * the wear module).
 *
 * Two jobs:
 * 1. /zg/state DataItem changes are the phone publishing its own
 *    snapshot for the watch; nothing to do here (the watch writes its
 *    copy in its own listener, ZgWearStateSync, wear module).
 * 2. /zg/quicklog messages from the watch are queued in
 *    SharedPreferences "ZG WearQueue" (a string set, order is not
 *    guaranteed beyond a single tap at a time) and MainActivity is
 *    nudged with an intent. The Dart bridge drains the queue through
 *    the zebraguardian/wear channel (takePendingQuickLogs) and
 *    applies each payload through LogRepository.
 *
 * Manifest (phone app):
 *   <service android:name=".ZgWearListenerService" android:exported="true">
 *     <intent-filter>
 *       <action android:name="com.google.android.gms.wearable.MESSAGE_RECEIVED" />
 *       <data android:scheme="wear" android:host="*" android:pathPrefix="/zg/quicklog" />
 *     </intent-filter>
 *   </service>
 */
class ZgWearListenerService : WearableListenerService() {

    override fun onMessageReceived(event: MessageEvent) {
        if (event.path != "/zg/quicklog") return
        val payload = String(event.data)
        val prefs = getSharedPreferences(QUEUE_PREFS, Context.MODE_PRIVATE)
        val queue = prefs.getStringSet(QUEUE_KEY, emptySet())!!.toMutableSet()
        // Timestamp prefix keeps identical repeat taps distinct in
        // the set; the Dart side strips it before switching.
        queue.add("${System.currentTimeMillis()}:$payload")
        prefs.edit().putStringSet(QUEUE_KEY, queue).apply()

        startActivity(
            Intent(this, MainActivity::class.java).apply {
                action = Intent.ACTION_VIEW
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP)
                putExtra("zg_wear_quicklog", payload)
            }
        )
    }

    override fun onDataChanged(events: DataEventBuffer) {
        // Present so state publishes never look like dropped events;
        // the authoritative copy for the phone is its own database.
        for (event in events) {
            if (event.type == DataEvent.TYPE_CHANGED &&
                event.dataItem.uri.path == "/zg/state"
            ) {
                DataMapItem.fromDataItem(event.dataItem).dataMap
                    .getString("state")
            }
        }
    }

    companion object {
        const val QUEUE_PREFS = "ZG WearQueue"
        const val QUEUE_KEY = "pending"
    }
}
