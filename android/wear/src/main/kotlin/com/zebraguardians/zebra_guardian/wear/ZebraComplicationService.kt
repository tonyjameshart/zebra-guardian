package com.zebraguardians.zebra_guardian.wear

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import androidx.wear.watchface.complications.data.ComplicationData
import androidx.wear.watchface.complications.data.ComplicationType
import androidx.wear.watchface.complications.data.LongTextComplicationData
import androidx.wear.watchface.complications.data.PlainComplicationText
import androidx.wear.watchface.complications.data.ShortTextComplicationData
import androidx.wear.watchface.complications.datasource.ComplicationRequest
import androidx.wear.watchface.complications.datasource.SuspendingComplicationDataSourceService

/**
 * Watch-face complication for Zebra Guardian: the gluten-free streak
 * on the watch face itself. SHORT_TEXT shows "12d" with title "GF";
 * LONG_TEXT shows the full streak label. Data comes only from the
 * snapshot the phone published (ZgWearState); no computation here.
 *
 * Tapping the complication opens VoiceLogActivity (added 2026-11-12,
 * Tony's "the watch face should be voice log" pass): the WFF watch
 * face itself cannot take taps, so this tap action is the
 * face-adjacent route to press-to-record.
 *
 * Manifest (wear module):
 *   <service android:name=".wear.ZebraComplicationService"
 *     android:exported="true" android:label="Gluten-free streak">
 *     <intent-filter>
 *       <action android:name="androidx.wear.watchface.complications.datasource.ComplicationDataSourceService" />
 *     </intent-filter>
 *     <meta-data android:name="androidx.wear.watchface.complications.SUPPORTED_TYPES"
 *       android:value="SHORT_TEXT,LONG_TEXT" />
 *     <meta-data android:name="androidx.wear.watchface.complications.UPDATE_PERIOD_SECONDS"
 *       android:value="3600" />
 *   </service>
 *
 * Dependency: androidx.wear.watchface:watchface-complications-data-source-ktx
 * (1.2.x API: typed ComplicationData builders).
 */
class ZebraComplicationService : SuspendingComplicationDataSourceService() {

    override fun getPreviewData(type: ComplicationType): ComplicationData? =
        when (type) {
            ComplicationType.SHORT_TEXT -> shortText(applicationContext, "12d")
            ComplicationType.LONG_TEXT ->
                longText(applicationContext, "Gluten-free: 12 days")
            else -> null
        }

    override suspend fun onComplicationRequest(
        request: ComplicationRequest
    ): ComplicationData? = when (request.complicationType) {
        ComplicationType.SHORT_TEXT ->
            shortText(applicationContext, ZgWearState.streakShort(applicationContext))
        ComplicationType.LONG_TEXT ->
            longText(applicationContext, ZgWearState.streakLabel(applicationContext))
        else -> null
    }

    private fun voiceLogTapAction(context: Context): PendingIntent {
        val intent = Intent(context, VoiceLogActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        return PendingIntent.getActivity(
            context, 0, intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    private fun shortText(context: Context, value: String): ComplicationData =
        ShortTextComplicationData.Builder(
            text = PlainComplicationText.Builder(value).build(),
            contentDescription =
                PlainComplicationText.Builder("Gluten-free streak").build(),
        )
            .setTitle(PlainComplicationText.Builder("GF").build())
            .setTapAction(voiceLogTapAction(context))
            .build()

    private fun longText(context: Context, value: String): ComplicationData =
        LongTextComplicationData.Builder(
            text = PlainComplicationText.Builder(value).build(),
            contentDescription =
                PlainComplicationText.Builder("Gluten-free streak").build(),
        )
            .setTapAction(voiceLogTapAction(context))
            .build()
}
