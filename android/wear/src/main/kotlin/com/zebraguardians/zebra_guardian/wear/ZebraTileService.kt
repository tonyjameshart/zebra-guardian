package com.zebraguardians.zebra_guardian.wear

import android.content.Context
import androidx.wear.protolayout.ActionBuilders
import androidx.wear.protolayout.DimensionBuilders
import androidx.wear.protolayout.LayoutElementBuilders
import androidx.wear.protolayout.ModifiersBuilders
import androidx.wear.protolayout.ResourceBuilders
import androidx.wear.protolayout.TimelineBuilders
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
 * Tony's redesign (2026-11-12): the tile is Zara's face, and her
 * face is the voice-log button. "You touch to record and touch to
 * stop and send."
 *
 * A Tile cannot record audio in place: tile clickables only
 * launch activities. So the honest build of the spec: tapping
 * her face launches VoiceLogActivity with an "auto_start" extra,
 * and when RECORD_AUDIO is already granted that activity starts
 * listening the moment it opens. Touch Zara (recording starts),
 * touch Stop (recording stops and the transcript sends to the
 * phone on /zg/quicklog). Two touches, as specced.
 *
 * Under the face: one compact state line (gluten-free streak and
 * next med, both read through ZgWearState, the same snapshot the
 * old tile showed) and a short hint line.
 *
 * The old one-tap buttons ("GF meal" / "Med taken" / "Voice
 * log") are GONE from the tile: their labels truncated inside
 * the round material buttons ("GF ..." / "Me..." / "Voi..." in
 * Tony's photo, 2026-11-12), which killed the design anyway.
 * The meal and med one-taps live on, unchanged, in the in-app
 * Quick-Log list.
 *
 * The face image travels through tile resources: the layout
 * references it by id and onTileResourcesRequest maps that id
 * to R.drawable.zara_face, a face-forward crop of the canon
 * mascot-standard artwork (pink muzzle and inner ears, black
 * stripes and mane, cream face). Resources version is "2" (it
 * was "1" when the tile carried no image) so the watch fetches
 * the new resource set instead of reusing the cached empty one.
 *
 * Manifest (wear module): service .wear.ZebraTileService with
 * the BIND_TILE_PROVIDER intent filter (see AndroidManifest.xml).
 *
 * Dependencies: androidx.wear.tiles:tiles 1.2.0, androidx.wear
 * .protolayout + protolayout-material 1.0.0,
 * com.google.guava (ListenableFuture).
 */
class ZebraTileService : TileService() {

    override fun onTileRequest(
        requestParams: RequestBuilders.TileRequest
    ): ListenableFuture<TileBuilders.Tile> {
        val context: Context = this

        val face = LayoutElementBuilders.Image.Builder()
            .setResourceId(IMAGE_ZARA_FACE)
            .setWidth(DimensionBuilders.dp(118f))
            .setHeight(DimensionBuilders.dp(118f))
            .setModifiers(
                ModifiersBuilders.Modifiers.Builder()
                    .setClickable(
                        ModifiersBuilders.Clickable.Builder()
                            .setId("zara_face_voice_log")
                            .setOnClick(voiceLogLaunch(context))
                            .build()
                    )
                    .build()
            )
            .build()

        val stateLine = ZgWearState.streakLabel(context) +
            " \u00b7 " + ZgWearState.nextMedLabel(context)

        val content = LayoutElementBuilders.Column.Builder()
            .setWidth(DimensionBuilders.expand())
            .setHorizontalAlignment(
                LayoutElementBuilders.HORIZONTAL_ALIGN_CENTER
            )
            .addContent(face)
            .addContent(
                LayoutElementBuilders.Spacer.Builder()
                    .setHeight(DimensionBuilders.dp(8f))
                    .build()
            )
            .addContent(
                Text.Builder(context, stateLine)
                    .setTypography(Typography.TYPOGRAPHY_CAPTION1)
                    .setMaxLines(2)
                    .build()
            )
            .addContent(
                Text.Builder(context, "Tap Zara to voice log")
                    .setTypography(Typography.TYPOGRAPHY_CAPTION2)
                    .setMaxLines(1)
                    .build()
            )
            .build()

        val layout = PrimaryLayout.Builder(requestParams.deviceConfiguration)
            .setContent(content)
            .build()

        val tile = TileBuilders.Tile.Builder()
            .setResourcesVersion(RESOURCES_VERSION)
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
    ): ListenableFuture<ResourceBuilders.Resources> {
        val faceImage = ResourceBuilders.ImageResource.Builder()
            .setAndroidResourceByResId(
                ResourceBuilders.AndroidImageResourceByResId.Builder()
                    .setResourceId(R.drawable.zara_face)
                    .build()
            )
            .build()
        return Futures.immediateFuture(
            ResourceBuilders.Resources.Builder()
                .setVersion(RESOURCES_VERSION)
                .addIdToImageMapping(IMAGE_ZARA_FACE, faceImage)
                .build()
        )
    }

    private fun voiceLogLaunch(
        context: Context
    ): ActionBuilders.LaunchAction =
        ActionBuilders.LaunchAction.Builder()
            .setAndroidActivity(
                ActionBuilders.AndroidActivity.Builder()
                    .setPackageName(context.packageName)
                    .setClassName(
                        "com.zebraguardians.zebra_guardian.wear." +
                            "VoiceLogActivity"
                    )
                    .addKeyToExtraMapping(
                        "auto_start",
                        ActionBuilders.AndroidBooleanExtra.Builder()
                            .setValue(true)
                            .build()
                    )
                    .build()
            )
            .build()

    private companion object {
        const val IMAGE_ZARA_FACE = "zara_face"
        const val RESOURCES_VERSION = "2"
    }
}
