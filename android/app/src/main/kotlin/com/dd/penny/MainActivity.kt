package com.dd.penny

import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine

// local_auth shows the biometric prompt as a fragment, so the activity must host fragments.
class MainActivity : FlutterFragmentActivity() {
    // Made with the activity: a permission launcher must be registered before the activity starts.
    private val location = PennyLocationChannel(this)
    private val permissions = PennyPermissionsChannel(this)
    private val voice = PennyVoiceChannel(this)

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        PennyWidgetChannel.register(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        PennyPhotosChannel.register(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        PennyInbox.register(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        PennyTextChannel.register(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        PennySoundChannel.register(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        PennyDeviceKeyChannel(this).register(flutterEngine.dartExecutor.binaryMessenger)
        permissions.register(flutterEngine.dartExecutor.binaryMessenger)
        voice.register(flutterEngine.dartExecutor.binaryMessenger)
        location.register(flutterEngine.dartExecutor.binaryMessenger)
    }
}
