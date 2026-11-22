package com.zebraguardians.zebra_guardian.wear

import android.app.Activity
import android.os.Bundle
import android.view.View
import android.view.ViewGroup
import android.widget.Button
import android.widget.Toast
import androidx.recyclerview.widget.RecyclerView
import androidx.wear.widget.WearableLinearLayoutManager
import androidx.wear.widget.WearableRecyclerView
import com.google.android.gms.wearable.Wearable
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.tasks.await

/**
 * Wear Quick-Log: four wrist-sized buttons, and the Tile's one-tap
 * entry point. Voice Log (VoiceLogActivity) is the app's first
 * screen; this list is the next screen over.
 *
 * Buttons send a payload id to the phone on MessageClient path
 * /zg/quicklog: meal_gf, med_taken, open_log, open_voice. The phone
 * queues and applies them (see ZgWearListenerService and
 * zebra_wear_bridge.dart). The two "(phone)" entries ask the phone
 * to open its own log / voice-dictation flow; the native on-watch
 * voice log lives in VoiceLogActivity.
 *
 * When launched with a "payload" string extra (from the Tile), it
 * sends that payload immediately, confirms, and finishes: that is
 * what makes the Tile buttons true one-tap logs.
 *
 * Scroll (Tony's fix, 2026-11-12: "Needs scroll select also"): the
 * list is a WearableRecyclerView with a WearableLinearLayoutManager
 * — the round-aware scrolling list for this Views-based module.
 * Edge items center (first and last can scroll to the middle of the
 * round face instead of clipping at its edge), rows curve/scale
 * toward the edges, and the view takes rotary (crown/bezel) input.
 *
 * Dependency: play-services-wearable, kotlinx-coroutines-android,
 * androidx.wear:wear (WearableRecyclerView).
 * Manifest (wear module): a normal exported activity, plus
 * <uses-feature android:name="android.hardware.type.watch" />
 * on the module. The LAUNCHER category lives on VoiceLogActivity.
 */
class WearQuickLogActivity : Activity() {

    private val scope = CoroutineScope(Dispatchers.IO)

    private val entries = listOf(
        "meal_gf" to "GF meal",
        "med_taken" to "Med taken",
        "open_log" to "Symptom (phone)",
        "open_voice" to "Voice log (phone)"
    )

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val fromTile = intent?.getStringExtra("payload")
        if (fromTile != null) {
            send(fromTile)
            Toast.makeText(this, "Logged", Toast.LENGTH_SHORT).show()
            finish()
            return
        }

        val list = WearableRecyclerView(this).apply {
            layoutManager = WearableLinearLayoutManager(this@WearQuickLogActivity)
            // First and last rows can scroll to the center of the
            // round display instead of clipping at its edge.
            isEdgeItemsCenteringEnabled = true
            // Rotary crown/bezel scrolling acts on the focused view.
            isFocusable = true
            isFocusableInTouchMode = true
            adapter = EntryAdapter()
        }
        setContentView(list)
        list.requestFocus()
    }

    private inner class EntryAdapter :
        RecyclerView.Adapter<EntryAdapter.Holder>() {

        inner class Holder(val button: Button) :
            RecyclerView.ViewHolder(button)

        override fun onCreateViewHolder(
            parent: ViewGroup, viewType: Int
        ): Holder {
            val button = Button(this@WearQuickLogActivity).apply {
                layoutParams = RecyclerView.LayoutParams(
                    ViewGroup.LayoutParams.MATCH_PARENT,
                    ViewGroup.LayoutParams.WRAP_CONTENT
                ).apply { setMargins(16, 6, 16, 6) }
                minHeight =
                    (56 * resources.displayMetrics.density).toInt()
            }
            return Holder(button)
        }

        override fun onBindViewHolder(holder: Holder, position: Int) {
            val (payload, label) = entries[position]
            holder.button.text = label
            holder.button.setOnClickListener {
                send(payload)
                Toast.makeText(
                    this@WearQuickLogActivity, "Sent to phone",
                    Toast.LENGTH_SHORT
                ).show()
                finish()
            }
        }

        override fun getItemCount(): Int = entries.size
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
            // the suite README, not silently promised here. (Voice
            // transcripts are the exception: VoiceLogActivity holds
            // them on the watch until they send.)
        }
    }
}
