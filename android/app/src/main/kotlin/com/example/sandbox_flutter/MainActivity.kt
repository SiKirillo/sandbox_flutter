package com.example.sandbox_flutter

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    private val healthConnectChannel = "health_connect_link"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, healthConnectChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "open" -> result.success(openHealthConnect())
                    else -> result.notImplemented()
                }
            }
    }

    private fun openHealthConnect(): Boolean {
        val settings = Intent("androidx.health.ACTION_HEALTH_CONNECT_SETTINGS")
        if (tryStart(settings)) {
            return true
        }
        val market = Intent(
            Intent.ACTION_VIEW,
            Uri.parse("market://details?id=com.google.android.apps.healthdata&url=healthconnect%3A%2F%2Fonboarding"),
        ).apply {
            setPackage("com.android.vending")
        }
        if (tryStart(market)) {
            return true
        }
        return tryStart(
            Intent(
                Intent.ACTION_VIEW,
                Uri.parse("https://play.google.com/store/apps/details?id=com.google.android.apps.healthdata"),
            ),
        )
    }

    private fun tryStart(intent: Intent): Boolean {
        return try {
            startActivity(intent)
            true
        } catch (_: ActivityNotFoundException) {
            false
        }
    }
}
