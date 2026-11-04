package com.zebraguardians.zebra_guardian.wear

import android.app.Activity
import android.os.Bundle
import android.widget.Button
import android.widget.LinearLayout
import android.widget.Toast
import com.google.android.gms.wearable.Wearable
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.tasks.await

/**
 * Wear Quick-Log: four wrist-sized buttons, and the Tile's one-tap
 * entry point.
 *
 * Buttons send a payload id to the phone on MessageClient path
 * /zg/quicklog: meal_gf, med_taken, open_log, open_voice. The phone
 * queues and applies them (see ZgWearListenerService and
 * zebra_wear_bridge.dart).
 *
 * When launched with a "payload" string extra (from the Tile), it
 * sends that payload immediately, confirms, and finishes: that is
 * what makes the Tile buttons true one-tap logs.
 *
 * Dependency: play-services-wearable, kotlinx-coroutines-android.
 * Manifest (wear module): a normal exported activity with the Wear
 * launcher category, plus <uses-feature android:name="android.hardware.type.watch" />
 * on the module.
 */
class WearQuickLogActivity : Activity() {

    private val scope = CoroutineScope(Dispatchers.IO)

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val fromTile = intent?.getStringExtra("payload")
        if (fromTile != null) {
            send(fromTile)
            Toast.makeText(this, "Logged", Toast.LENGTH_SHORT).show()
            finish()
            return
        }

        val column = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(24, 24, 24, 24)
        }
        for ((payload, label) in listOf(
            "meal_gf" to "GF meal",
            "med_taken" to "Med taken",
            "open_log" to "Symptom (phone)",
            "open_voice" to "Voice log (phone)"
        )) {
            column.addView(Button(this).apply {
                text = label
                setOnClickListener {
                    send(payload)
                    Toast.makeText(
                        this@WearQuickLogActivity, "Sent to phone",
                        Toast.LENGTH_SHORT
                    ).show()
                    finish()
                }
            })
        }
        setContentView(column)
    }

    private fun send(payload: String) {
        scope.launch {
            runCatching {
                val nodes = Wearable.getNodeClient(applicationContext)
                    .connectedNodes.await()
                val messages = Wearable.getMessageClient(applicationContext)
                for (node in nodes) {
                    messages.sendMessage(
                        node.id, "/zg/quicklog", payload.toByteArray()
                    ).await()
                }
            }
            // No connected phone: the tap is lost, by design for this
            // build. A durable on-watch queue is a listed follow-up in
            // the suite README, not silently promised here.
        }
    }
}
