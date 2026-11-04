package com.zebraguardians.zebra_guardian.wear

import android.content.Context
import androidx.wear.protolayout.ActionBuilders
import androidx.wear.protolayout.DimensionBuilders
import androidx.wear.protolayout.LayoutElementBuilders
import androidx.wear.protolayout.ModifiersBuilders
import androidx.wear.protolayout.ResourceBuilders
import androidx.wear.protolayout.TimelineBuilders
import androidx.wear.protolayout.material.Button
import androidx.wear.protolayout.material.ButtonColors
import androidx.wear.protolayout.material.Text
import androidx.wear.protolayout.material.Typography
import androidx.wear.protolayout.material.layouts.PrimaryLayout
import androidx.wear.tiles.RequestBuilders
import androidx.wear.tiles.TileBuilders
import androidx.wear.tiles.TileService
import com.google.common.util.concurrent.Futures
import com.google.common.util.concurrent.ListenableFuture

/**
 * Wear OS Tile for Zebra Guardian.
 *
 * Swipe-to glance: gluten-free streak, next med time, and two
 * one-tap logs that are unambiguous enough for a wrist: "GF meal"
 * and "Med taken". Both fire the same /zg/quicklog messages the
 * Quick-Log app sends (see WearQuickLogActivity); the phone applies
 * them through LogRepository.
 *
 * Manifest (wear module):
 *   <service android:name=".wear.ZebraTileService" android:exported="true"
 *     android:label="Zebra Guardian">
 *     <intent-filter>
 *       <action android:name="androidx.wear.tiles.action.BIND_TILE_PROVIDER" />
 *     </intent-filter>
 *     <meta-data android:name="androidx.wear.tiles.PREVIEW"
 *       android:resource="@drawable/zg_tile_preview" />
 *   </service>
 *
 * Dependencies: androidx.wear.tiles:tiles 1.2.0, androidx.wear
 * .protolayout + protolayout-material 1.0.0 (the API generation this
 * file is written against: Tile in androidx.wear.tiles, Timeline in
 * androidx.wear.protolayout.TimelineBuilders, Resources in
 * androidx.wear.protolayout.ResourceBuilders, AndroidStringExtra
 * passed directly to addKeyToExtraMapping, Button.setTextContent),
 * com.google.guava (ListenableFuture).
 */
class ZebraTileService : TileService() {

    override fun onTileRequest(
        requestParams: RequestBuilders.TileRequest
    ): ListenableFuture<TileBuilders.Tile> {
        val context: Context = this
        val layout = PrimaryLayout.Builder(requestParams.deviceConfiguration)
            .setContent(
                LayoutElementBuilders.Column.Builder()
                    .setWidth(DimensionBuilders.expand())
                    .addContent(
                        Text.Builder(context, ZgWearState.streakLabel(context))
                            .setTypography(Typography.TYPOGRAPHY_TITLE2)
                            .build()
                    )
                    .addContent(
                        Text.Builder(context, ZgWearState.nextMedLabel(context))
                            .setTypography(Typography.TYPOGRAPHY_BODY1)
                            .build()
                    )
                    .addContent(
                        LayoutElementBuilders.Row.Builder()
                            .addContent(quickLogButton(context, "meal_gf", "GF meal"))
                            .addContent(quickLogButton(context, "med_taken", "Med taken"))
                            .build()
                    )
                    .build()
            )
            .build()

        val tile = TileBuilders.Tile.Builder()
            .setResourcesVersion("1")
            .setFreshnessIntervalMillis(15 * 60 * 1000)
            .setTileTimeline(
                TimelineBuilders.Timeline.Builder()
                    .addTimelineEntry(
                        TimelineBuilders.TimelineEntry.Builder()
                            .setLayout(
                                LayoutElementBuilders.Layout.Builder()
                                    .setRoot(layout)
                                    .build()
                            )
                            .build()
                    )
                    .build()
            )
            .build()
        return Futures.immediateFuture(tile)
    }

    override fun onTileResourcesRequest(
        requestParams: RequestBuilders.ResourcesRequest
    ): ListenableFuture<ResourceBuilders.Resources> =
        Futures.immediateFuture(
            ResourceBuilders.Resources.Builder().setVersion("1").build()
        )

    private fun quickLogButton(
        context: Context, payload: String, label: String
    ): Button = Button.Builder(
        context,
        ModifiersBuilders.Clickable.Builder()
            .setId(payload)
            .setOnClick(
                // Tiles cannot send Data Layer messages directly, so
                // the button launches the Quick-Log activity with the
                // payload as an extra; the activity sends the message
                // and finishes immediately (see WearQuickLogActivity).
                ActionBuilders.LaunchAction.Builder()
                    .setAndroidActivity(
                        ActionBuilders.AndroidActivity.Builder()
                            .setPackageName(context.packageName)
                            .setClassName(
                                "com.zebraguardians.zebra_guardian.wear." +
                                    "WearQuickLogActivity"
                            )
                            .addKeyToExtraMapping(
                                "payload",
                                ActionBuilders.AndroidStringExtra
                                    .Builder().setValue(payload).build()
                            )
                            .build()
                    )
                    .build()
            )
            .build()
    )
        .setTextContent(label)
        .setButtonColors(
            // Terracotta background, white content (Cute and Soft).
            ButtonColors(0xFFD97757.toInt(), 0xFFFFFFFF.toInt())
        )
        .build()
}
