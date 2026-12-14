package com.dd.penny

import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine

// local_auth shows the biometric prompt as a fragment, so the activity must host fragments.
class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        PennyWidgetChannel.register(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
    }
}
