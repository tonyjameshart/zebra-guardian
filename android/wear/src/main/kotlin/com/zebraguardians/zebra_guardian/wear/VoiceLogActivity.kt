package com.zebraguardians.zebra_guardian.wear

import android.Manifest
import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Color
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.speech.RecognitionListener
import android.speech.RecognizerIntent
import android.speech.SpeechRecognizer
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import android.widget.Toast
import com.google.android.gms.wearable.Wearable
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.tasks.await
import kotlinx.coroutines.withContext

/**
 * Wear Voice Log: the watch app's first screen (Tony's directive,
 * 2026-11-12): "The watch face should be voice log. You press once to
 * record. Press again to stop."
 *
 * One big record button. First press starts on-watch speech
 * recognition (the watch's system recognition service, via
 * SpeechRecognizer); second press stops it. The transcript is then
 * sent to the phone on the same MessageClient path as the quick logs
 * (/zg/quicklog), as a distinctly typed payload "voice_text:<text>",
 * followed by the existing "open_voice" payload so the phone shell
 * navigates to its Log page, the same completion pattern as the
 * "Voice log (phone)" quick-log entry.
 *
 * Phone-side status (verified 2026-11-12): ZgWearListenerService
 * receives and queues ANY /zg/quicklog payload, but
 * ZebraWearBridge.drain has no "voice_text" case yet, so the phone
 * does not yet file the transcript as a log entry. That is a
 * phone-side follow-up, deliberately not papered over here.
 *
 * Nothing is silently dropped on the watch: the transcript is saved
 * to SharedPreferences BEFORE the send is attempted and is only
 * cleared on a successful send. If the phone is unreachable, the
 * transcript stays on screen with Retry / Discard until it is sent
 * or Tony discards it.
 *
 * If on-watch recognition is unavailable, the record button is
 * disabled with a plain explanation and the working fallback is the
 * existing phone-dictation route ("Voice log (phone)" in Quick
 * logs, which sends open_voice). RECORD_AUDIO denial gets the same
 * plain treatment.
 */
class VoiceLogActivity : Activity() {

    private enum class State { IDLE, RECORDING, PROCESSING, SENDING }

    private val scope = CoroutineScope(Dispatchers.IO)
    private val uiHandler = Handler(Looper.getMainLooper())

    private var recognizer: SpeechRecognizer? = null
    private var state = State.IDLE
    private var recordStartedAt = 0L
    private var pulseOn = false

    private lateinit var statusView: TextView
    private lateinit var recordButton: Button
    private lateinit var transcriptView: TextView
    private lateinit var retryButton: Button
    private lateinit var discardButton: Button

    private val tick = object : Runnable {
        override fun run() {
            if (state != State.RECORDING) return
            val secs = (SystemClock.elapsedRealtime() - recordStartedAt) / 1000
            statusView.text = "Listening… ${secs}s — tap Stop"
            pulseOn = !pulseOn
            recordButton.setBackgroundColor(
                if (pulseOn) COLOR_PULSE_A else COLOR_PULSE_B
            )
            uiHandler.postDelayed(this, 600)
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val padSide = dp(22)
        val column = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
            // Round-display safe area (Tony catch, 2026-11-12): the
            // old raw-pixel padding (about 10dp at the bottom) let
            // the Retry send / Discard row ride into the bottom
            // chord of the round screen, where the bezel curve
            // clipped the Retry button's corner. dp-based padding
            // with a deep bottom inset keeps the whole action row
            // fully on the glass.
            setPadding(padSide, dp(14), padSide, dp(48))
        }

        column.addView(TextView(this).apply {
            text = "Voice log"
            textSize = 17f
            gravity = Gravity.CENTER
        })
        statusView = TextView(this).apply {
            text = "Tap Record and speak"
            textSize = 13f
            gravity = Gravity.CENTER
        }
        column.addView(statusView)

        recordButton = Button(this).apply {
            text = "Record"
            textSize = 20f
            minHeight = dp(76)
            setOnClickListener { onRecordButton() }
        }
        column.addView(recordButton)

        transcriptView = TextView(this).apply {
            textSize = 13f
            gravity = Gravity.CENTER
            maxLines = 4
        }
        column.addView(transcriptView)

        retryButton = Button(this).apply {
            text = "Retry send"
            visibility = View.GONE
            setOnClickListener {
                pendingTranscript()?.let { sendVoiceLog(it) }
            }
        }
        column.addView(retryButton)

        discardButton = Button(this).apply {
            text = "Discard"
            visibility = View.GONE
            setOnClickListener {
                clearPending()
                transcriptView.text = ""
                statusView.text = "Discarded. Tap Record and speak"
                refreshPendingButtons()
            }
        }
        column.addView(discardButton)

        column.addView(Button(this).apply {
            text = "Quick logs"
            setOnClickListener {
                cancelRecognition()
                startActivity(
                    Intent(
                        this@VoiceLogActivity,
                        WearQuickLogActivity::class.java
                    )
                )
            }
        })

        setContentView(column)

        if (!SpeechRecognizer.isRecognitionAvailable(this)) {
            recordButton.isEnabled = false
            statusView.text =
                "Voice recognition isn't available on this watch. " +
                    "Use \"Voice log (phone)\" in Quick logs instead."
        }

        // A transcript from an earlier session that never reached the
        // phone: surface it, retryable, never silently dropped.
        pendingTranscript()?.let { held ->
            transcriptView.text = "\"$held\""
            statusView.text = "Not sent yet — phone unreachable?"
            refreshPendingButtons()
        }

        // Tile entry point: the Zara-face tile launches us with
        // the auto_start extra (see maybeAutoStart).
        maybeAutoStart()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        maybeAutoStart()
    }

    /**
     * Tile-tap auto-start (Tony's two-touch voice log, 2026-11-12):
     * the face tap is the record press, so when the auto_start
     * extra is set and RECORD_AUDIO is already granted, start
     * listening the moment this screen opens; the next touch is
     * the big Stop button, which stops and sends. Without the
     * permission (or with a held transcript owning the screen)
     * stay on the normal button-first screen: the first manual
     * Record press runs the permission flow, as before.
     */
    private fun maybeAutoStart() {
        if (!intent.getBooleanExtra(EXTRA_AUTO_START, false)) return
        if (state != State.IDLE) return
        if (!recordButton.isEnabled) return // recognition unavailable
        if (pendingTranscript() != null) return // held words own the screen
        if (checkSelfPermission(Manifest.permission.RECORD_AUDIO) ==
            PackageManager.PERMISSION_GRANTED
        ) {
            startRecording()
        }
    }

    override fun onDestroy() {
        uiHandler.removeCallbacks(tick)
        recognizer?.destroy()
        recognizer = null
        super.onDestroy()
    }

    private fun dp(v: Int): Int = (v * resources.displayMetrics.density).toInt()

    // ---- recording -------------------------------------------------

    private fun onRecordButton() {
        when (state) {
            State.IDLE -> {
                if (checkSelfPermission(Manifest.permission.RECORD_AUDIO) !=
                    PackageManager.PERMISSION_GRANTED
                ) {
                    requestPermissions(
                        arrayOf(Manifest.permission.RECORD_AUDIO),
                        REQ_AUDIO
                    )
                } else {
                    startRecording()
                }
            }
            State.RECORDING -> stopRecording()
            State.PROCESSING, State.SENDING -> Unit // wait for the result
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != REQ_AUDIO) return
        if (grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED) {
            startRecording()
        } else {
            statusView.text =
                "Microphone permission is off, so voice log can't " +
                    "listen. Allow it in watch Settings, Permissions — " +
                    "or use \"Voice log (phone)\" in Quick logs."
        }
    }

    private fun startRecording() {
        val rec = recognizer ?: SpeechRecognizer.createSpeechRecognizer(this)
            .also { recognizer = it }
        rec.setRecognitionListener(listener)
        val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
            putExtra(
                RecognizerIntent.EXTRA_LANGUAGE_MODEL,
                RecognizerIntent.LANGUAGE_MODEL_FREE_FORM
            )
            putExtra(RecognizerIntent.EXTRA_PARTIAL_RESULTS, true)
            putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 3)
            putExtra(RecognizerIntent.EXTRA_CALLING_PACKAGE, packageName)
        }
        state = State.RECORDING
        recordStartedAt = SystemClock.elapsedRealtime()
        recordButton.text = "Stop"
        recordButton.setBackgroundColor(COLOR_PULSE_A)
        transcriptView.text = ""
        statusView.text = "Listening… 0s — tap Stop"
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        uiHandler.post(tick)
        rec.startListening(intent)
    }

    private fun stopRecording() {
        state = State.PROCESSING
        uiHandler.removeCallbacks(tick)
        recordButton.text = "…"
        statusView.text = "Finishing…"
        recognizer?.stopListening()
    }

    private fun cancelRecognition() {
        if (state == State.RECORDING || state == State.PROCESSING) {
            recognizer?.cancel()
        }
        resetToIdle()
    }

    private fun resetToIdle() {
        state = State.IDLE
        uiHandler.removeCallbacks(tick)
        window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        recordButton.text = "Record"
        recordButton.setBackgroundColor(Color.TRANSPARENT)
        if (statusView.text.startsWith("Listening") ||
            statusView.text.startsWith("Finishing")
        ) {
            statusView.text = "Tap Record and speak"
        }
    }

    private val listener = object : RecognitionListener {
        override fun onReadyForSpeech(params: Bundle?) = Unit
        override fun onBeginningOfSpeech() = Unit
        override fun onRmsChanged(rmsdB: Float) = Unit
        override fun onBufferReceived(buffer: ByteArray?) = Unit
        override fun onEndOfSpeech() {
            if (state == State.RECORDING) {
                // The recognizer stopped on its own (silence): the
                // result is on its way, show the same finishing state
                // as a manual stop.
                state = State.PROCESSING
                uiHandler.removeCallbacks(tick)
                recordButton.text = "…"
                statusView.text = "Finishing…"
            }
        }

        override fun onPartialResults(partialResults: Bundle?) {
            val partial = partialResults
                ?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)
                ?.firstOrNull()
            if (!partial.isNullOrBlank() && state == State.RECORDING) {
                transcriptView.text = partial
            }
        }

        override fun onEvent(eventType: Int, params: Bundle?) = Unit

        override fun onResults(results: Bundle?) {
            if (state != State.RECORDING && state != State.PROCESSING) return
            val text = results
                ?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)
                ?.firstOrNull()
                ?.trim()
                .orEmpty()
            window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
            if (text.isBlank()) {
                resetToIdle()
                statusView.text = "Didn't catch that. Tap Record and try again."
                return
            }
            transcriptView.text = "\"$text\""
            // Save BEFORE sending: a failed send or a dead activity
            // must never lose the words.
            savePending(text)
            sendVoiceLog(text)
        }

        override fun onError(error: Int) {
            if (state != State.RECORDING && state != State.PROCESSING) return
            resetToIdle()
            statusView.text = when (error) {
                SpeechRecognizer.ERROR_NO_MATCH,
                SpeechRecognizer.ERROR_SPEECH_TIMEOUT ->
                    "Didn't catch that. Tap Record and try again."
                SpeechRecognizer.ERROR_INSUFFICIENT_PERMISSIONS ->
                    "Microphone permission is off. Allow it in watch " +
                        "Settings, Permissions."
                SpeechRecognizer.ERROR_NETWORK,
                SpeechRecognizer.ERROR_NETWORK_TIMEOUT ->
                    "The speech service was unreachable. Try again in " +
                        "a moment."
                SpeechRecognizer.ERROR_RECOGNIZER_BUSY ->
                    "The recognizer is busy. Wait a moment and retry."
                else -> "Voice error ($error). Tap Record and try again."
            }
        }
    }

    // ---- sending ---------------------------------------------------

    private fun sendVoiceLog(transcript: String) {
        state = State.SENDING
        statusView.text = "Sending to phone…"
        retryButton.visibility = View.GONE
        discardButton.visibility = View.GONE
        scope.launch {
            val ok = runCatching {
                val nodes = Wearable.getNodeClient(applicationContext)
                    .connectedNodes.await()
                require(nodes.isNotEmpty()) { "no connected phone" }
                val messages = Wearable.getMessageClient(applicationContext)
                for (node in nodes) {
                    messages.sendMessage(
                        node.id, "/zg/quicklog",
                        "voice_text:$transcript".toByteArray()
                    ).await()
                    messages.sendMessage(
                        node.id, "/zg/quicklog",
                        "open_voice".toByteArray()
                    ).await()
                }
                true
            }.getOrDefault(false)
            withContext(Dispatchers.Main) {
                state = State.IDLE
                if (ok) {
                    clearPending()
                    statusView.text = "Logged ✓"
                    Toast.makeText(
                        this@VoiceLogActivity, "Logged",
                        Toast.LENGTH_SHORT
                    ).show()
                    uiHandler.postDelayed({
                        if (state == State.IDLE &&
                            statusView.text == "Logged ✓"
                        ) {
                            statusView.text = "Tap Record and speak"
                        }
                    }, 2500)
                } else {
                    // The transcript stays saved and on screen, with
                    // Retry — never silently dropped.
                    statusView.text =
                        "Couldn't reach the phone. Your words are " +
                            "kept here — tap Retry send."
                }
                refreshPendingButtons()
            }
        }
    }

    // ---- pending transcript store ----------------------------------

    private fun savePending(text: String) {
        getSharedPreferences(PENDING_PREFS, MODE_PRIVATE)
            .edit().putString(PENDING_KEY, text).apply()
    }

    private fun pendingTranscript(): String? =
        getSharedPreferences(PENDING_PREFS, MODE_PRIVATE)
            .getString(PENDING_KEY, null)?.takeIf { it.isNotBlank() }

    private fun clearPending() {
        getSharedPreferences(PENDING_PREFS, MODE_PRIVATE)
            .edit().remove(PENDING_KEY).apply()
    }

    private fun refreshPendingButtons() {
        val vis = if (pendingTranscript() != null && state == State.IDLE) {
            View.VISIBLE
        } else {
            View.GONE
        }
        retryButton.visibility = vis
        discardButton.visibility = vis
    }

    private companion object {
        const val REQ_AUDIO = 41
        const val EXTRA_AUTO_START = "auto_start"
        const val PENDING_PREFS = "ZG VoicePending"
        const val PENDING_KEY = "transcript"
        val COLOR_PULSE_A = Color.rgb(176, 42, 32)
        val COLOR_PULSE_B = Color.rgb(216, 78, 60)
    }
}
