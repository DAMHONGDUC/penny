package com.dd.penny

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.SoundPool
import io.flutter.FlutterInjector
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/// A short sound from the app's assets; quiet when the phone is on silent or vibrate.
object PennySoundChannel {
    private const val NAME = "penny/sound"

    private val sounds = mutableMapOf<String, Int>()
    private val ready = mutableSetOf<Int>()

    private val pool: SoundPool by lazy {
        val attributes = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()

        SoundPool.Builder().setMaxStreams(1).setAudioAttributes(attributes).build().apply {
            // The first play of a sound waits for its file.
            setOnLoadCompleteListener { pool, id, status ->
                if (status == 0) {
                    ready.add(id)
                    pool.play(id, 1f, 1f, 1, 0, 1f)
                }
            }
        }
    }

    fun register(context: Context, messenger: BinaryMessenger) {
        MethodChannel(messenger, NAME).setMethodCallHandler { call, result ->
            val asset = call.arguments as? String

            if (call.method != "play" || asset == null) {
                result.notImplemented()
                return@setMethodCallHandler
            }
            try {
                play(context, asset)
                result.success(null)
            } catch (error: Exception) {
                result.error("sound", error.message, null)
            }
        }
    }

    private fun play(context: Context, asset: String) {
        val audio = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager

        if (audio.ringerMode != AudioManager.RINGER_MODE_NORMAL) return
        val known = sounds[asset]

        if (known == null) {
            val key = FlutterInjector.instance().flutterLoader().getLookupKeyForAsset(asset)

            sounds[asset] = context.assets.openFd(key).use { pool.load(it, 1) }
        } else if (known in ready) {
            pool.play(known, 1f, 1f, 1, 0, 1f)
        }
    }
}
