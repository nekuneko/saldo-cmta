package com.nekuneko.saldo_andalucia

import android.content.Intent
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.nekuneko.saldo_andalucia/settings"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName).setMethodCallHandler { call, result ->
            if (call.method == "openNfcSettings") {
                try {
                    startActivity(Intent(Settings.ACTION_NFC_SETTINGS))
                } catch (e: Exception) {
                    // Respaldo si el fabricante restringe el acceso directo a NFC
                    startActivity(Intent(Settings.ACTION_SETTINGS))
                }
                result.success(null)
            } else {
                result.notImplemented()
            }
        }
    }
}
