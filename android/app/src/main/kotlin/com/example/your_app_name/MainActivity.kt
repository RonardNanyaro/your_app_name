package com.example.your_app_name

import io.flutter.embedding.android.FlutterFragmentActivity  // ✅ CORRECT
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugins.GeneratedPluginRegistrant

class MainActivity : FlutterFragmentActivity() {  // ✅ CORRECT
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        GeneratedPluginRegistrant.registerWith(flutterEngine)
    }
}