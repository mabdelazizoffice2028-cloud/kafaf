package com.kafaf.kafaf

import android.content.Context
import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val prefs = getSharedPreferences("kafaf", Context.MODE_PRIVATE)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "kafaf/platform")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "load" -> result.success(prefs.getString("state", null))
                    "save" -> {
                        prefs.edit().putString("state", call.arguments as String).apply()
                        result.success(null)
                    }
                    "openUrl" -> {
                        try {
                            startActivity(Intent(Intent.ACTION_VIEW,
                                Uri.parse(call.arguments as String)))
                            result.success(null)
                        } catch (e: Exception) { result.error("open", e.message, null) }
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
