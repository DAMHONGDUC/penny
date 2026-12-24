package com.dd.penny

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Bundle
import android.speech.RecognitionListener
import android.speech.RecognizerIntent
import android.speech.SpeechRecognizer
import androidx.activity.ComponentActivity
import androidx.core.content.ContextCompat
import androidx.lifecycle.DefaultLifecycleObserver
import androidx.lifecycle.LifecycleOwner
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

// Speech to text inside Penny, through the phone's own recogniser, as VoiceChannel does it on iOS: "listen" answers with the
// whole text, "partial" and "level" (0 to 1) go out on the way. The sound is never kept.
class PennyVoiceChannel(private val activity: ComponentActivity) : DefaultLifecycleObserver {
    private var channel: MethodChannel? = null
    private var recognizer: SpeechRecognizer? = null
    private var pending: MethodChannel.Result? = null
    private var text = ""

    init {
        activity.lifecycle.addObserver(this)
    }

    fun register(messenger: BinaryMessenger) {
        channel = MethodChannel(messenger, "penny/voice").apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "listen" -> {
                        finish()
                        listen(call.arguments as? String ?: "vi-VN", result)
                    }
                    "stop" -> {
                        recognizer?.stopListening()
                        result.success(null)
                    }
                    "cancel" -> {
                        finish()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    // Another app in front: the microphone closes, the words so far stay.
    override fun onStop(owner: LifecycleOwner) = finish()

    private fun listen(locale: String, result: MethodChannel.Result) {
        if (ContextCompat.checkSelfPermission(activity, Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED) {
            return result.error("voice", "no microphone permission", null)
        }
        if (!SpeechRecognizer.isRecognitionAvailable(activity)) return result.error("voice", "no speech app", null)
        val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH)
            .putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
            .putExtra(RecognizerIntent.EXTRA_LANGUAGE, locale)
            .putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 1)
            .putExtra(RecognizerIntent.EXTRA_PARTIAL_RESULTS, true)
            .putExtra(RecognizerIntent.EXTRA_SPEECH_INPUT_COMPLETE_SILENCE_LENGTH_MILLIS, PAUSE_MILLIS)

        text = ""
        pending = result
        recognizer = SpeechRecognizer.createSpeechRecognizer(activity).also {
            it.setRecognitionListener(Listener(it))
            it.startListening(intent)
        }
    }

    // Answers once, with what was heard; a problem counts only when nothing was.
    private fun finish(problem: String? = null) {
        val result = pending

        pending = null
        recognizer?.destroy()
        recognizer = null
        if (text.isEmpty() && problem != null) result?.error("voice", problem, null) else result?.success(text)
    }

    private inner class Listener(private val source: SpeechRecognizer) : RecognitionListener {
        private val current get() = recognizer === source

        override fun onPartialResults(partial: Bundle?) {
            if (current && heard(partial)) channel?.invokeMethod("partial", text)
        }

        override fun onResults(results: Bundle?) {
            if (!current) return
            heard(results)
            finish()
        }

        override fun onError(error: Int) {
            if (!current) return
            val silent = error == SpeechRecognizer.ERROR_NO_MATCH || error == SpeechRecognizer.ERROR_SPEECH_TIMEOUT

            finish(if (silent) null else "recogniser error $error")
        }

        override fun onRmsChanged(decibels: Float) {
            if (current) channel?.invokeMethod("level", (decibels / LOUD_DECIBELS).coerceIn(0f, 1f).toDouble())
        }

        private fun heard(results: Bundle?): Boolean {
            val words = results?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)?.firstOrNull().orEmpty()

            if (words.isEmpty() || words == text) return false
            text = words
            return true
        }

        override fun onReadyForSpeech(params: Bundle?) = Unit
        override fun onBeginningOfSpeech() = Unit
        override fun onBufferReceived(buffer: ByteArray?) = Unit
        override fun onEndOfSpeech() = Unit
        override fun onEvent(eventType: Int, params: Bundle?) = Unit
    }

    private companion object {
        // The pause that ends a sentence, as on iOS.
        const val PAUSE_MILLIS = 2000L

        // What the recogniser reports for a voice close to the phone.
        const val LOUD_DECIBELS = 10f
    }
}
