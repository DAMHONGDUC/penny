package com.dd.penny

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.speech.RecognizerIntent
import androidx.activity.ComponentActivity
import androidx.activity.result.contract.ActivityResultContracts
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

// Speech to text through the phone's own voice dialog, which holds the microphone permission, so Penny needs none.
class PennyVoiceChannel(activity: ComponentActivity) {
    private var pending: MethodChannel.Result? = null
    private val dialog = activity.registerForActivityResult(ActivityResultContracts.StartActivityForResult()) { answer ->
        val heard = if (answer.resultCode == Activity.RESULT_OK) answer.data?.getStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS) else null

        pending?.success(heard?.firstOrNull() ?: "")
        pending = null
    }

    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, "penny/voice").setMethodCallHandler { call, result ->
            when {
                // The dialog has its own stop button.
                call.method == "stop" || call.method == "cancel" -> result.success(null)
                call.method != "listen" -> result.notImplemented()
                pending != null -> result.error("voice", "already listening", null)
                else -> listen(call.arguments as? String ?: "vi-VN", result)
            }
        }
    }

    private fun listen(locale: String, result: MethodChannel.Result) {
        val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH)
            .putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
            .putExtra(RecognizerIntent.EXTRA_LANGUAGE, locale)
            .putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 1)

        pending = result
        try {
            dialog.launch(intent)
        } catch (error: ActivityNotFoundException) {
            pending = null
            result.error("voice", "no speech app", null)
        }
    }
}
