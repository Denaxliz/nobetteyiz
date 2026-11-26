package com.example.nobetteyiz

import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    private val channelName = "com.example.nobetteyiz/widget"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                if (call.method == "widgetGuncelle") {
                    NobetteyizWidgetProvider.tumWidgetlariGuncelle(applicationContext)
                    result.success(true)
                } else {
                    result.notImplemented()
                }
            }
    }
}