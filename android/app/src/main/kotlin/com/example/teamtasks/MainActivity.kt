package com.example.teamtasks

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // The other end is lib/data/services/app_icon_service.dart.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "teamtasks/app_icon")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "get" -> result.success(AppIcon.current(this).id)
                    "set" -> {
                        val icon = AppIcon.byId(call.arguments as? String)
                        if (icon == null) {
                            result.error("unknown_icon", "No icon named ${call.arguments}", null)
                        } else {
                            AppIcon.choose(this, icon)
                            result.success(null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
