package com.zebraguardians.zebra_guardian

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import com.google.android.gms.wearable.PutDataMapRequest
import com.google.android.gms.wearable.Wearable
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Phone end of the "zebraguardian/wear" MethodChannel used by
        // the widget suite publisher (publishState) and the Wear
        // quick-log bridge (takePendingQuickLogs). See
        // lib/features/widget/zebra_home_widget_suite.dart and
        // zebra_wear_bridge.dart.
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger, "zebraguardian/wear"
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "publishState" -> {
                    val state = call.argument<String>("state") ?: "{}"
                    val request = PutDataMapRequest.create("/zg/state").apply {
                        dataMap.putString("state", state)
                        // A changing value forces sync even when the
                        // JSON happens to be identical to the last
                        // publish.
                        dataMap.putLong(
                            "publishedAt", System.currentTimeMillis()
                        )
                    }.asPutDataRequest().setUrgent()
                    Wearable.getDataClient(this).putDataItem(request)
                    result.success(null)
                }
                "takePendingQuickLogs" -> {
                    val prefs = getSharedPreferences(
                        ZgWearListenerService.QUEUE_PREFS,
                        Context.MODE_PRIVATE
                    )
                    val queued = prefs.getStringSet(
                        ZgWearListenerService.QUEUE_KEY, emptySet()
                    )!!.sorted()
                    prefs.edit()
                        .remove(ZgWearListenerService.QUEUE_KEY).apply()
                    result.success(queued)
                }
                else -> result.notImplemented()
            }
        }
        // Medication reminders (v37): permission is requested only
        // when a medication is saved with reminders on.
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "zebraguardian/notifications"
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "requestPermission" -> {
                    if (Build.VERSION.SDK_INT >= 33 &&
                        ContextCompat.checkSelfPermission(
                            this, Manifest.permission.POST_NOTIFICATIONS
                        ) != PackageManager.PERMISSION_GRANTED
                    ) {
                        ActivityCompat.requestPermissions(
                            this,
                            arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                            3701
                        )
                        result.success(false)
                    } else {
                        result.success(true)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }
}
