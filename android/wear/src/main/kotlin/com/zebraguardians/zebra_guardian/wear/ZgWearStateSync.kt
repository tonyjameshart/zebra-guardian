package com.zebraguardians.zebra_guardian.wear

import androidx.wear.tiles.TileService
import com.google.android.gms.wearable.DataEvent
import com.google.android.gms.wearable.DataEventBuffer
import com.google.android.gms.wearable.DataMapItem
import com.google.android.gms.wearable.WearableListenerService

/**
 * WEAR-side state sync: stores each /zg/state publish from the phone
 * into ZgWearState so the Tile and the complication can read it, and
 * asks the Tile to refresh. Split out of the phone-side
 * ZgWearListenerService.kt at integration time, per the suite plan.
 */
class ZgWearStateSync : WearableListenerService() {

    override fun onDataChanged(events: DataEventBuffer) {
        for (event in events) {
            if (event.type == DataEvent.TYPE_CHANGED &&
                event.dataItem.uri.path == "/zg/state"
            ) {
                val json = DataMapItem.fromDataItem(event.dataItem)
                    .dataMap.getString("state") ?: continue
                ZgWearState.save(applicationContext, json)
                TileService.getUpdater(applicationContext)
                    .requestUpdate(ZebraTileService::class.java)
            }
        }
    }
}
