package com.zebraguardians.zebra_guardian.wear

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
            ComplicationType.SHORT_TEXT -> shortText("12d")
            ComplicationType.LONG_TEXT -> longText("Gluten-free: 12 days")
            else -> null
        }

    override suspend fun onComplicationRequest(
        request: ComplicationRequest
    ): ComplicationData? = when (request.complicationType) {
        ComplicationType.SHORT_TEXT ->
            shortText(ZgWearState.streakShort(applicationContext))
        ComplicationType.LONG_TEXT ->
            longText(ZgWearState.streakLabel(applicationContext))
        else -> null
    }

    private fun shortText(value: String): ComplicationData =
        ShortTextComplicationData.Builder(
            text = PlainComplicationText.Builder(value).build(),
            contentDescription =
                PlainComplicationText.Builder("Gluten-free streak").build(),
        )
            .setTitle(PlainComplicationText.Builder("GF").build())
            .build()

    private fun longText(value: String): ComplicationData =
        LongTextComplicationData.Builder(
            text = PlainComplicationText.Builder(value).build(),
            contentDescription =
                PlainComplicationText.Builder("Gluten-free streak").build(),
        )
            .build()
}
