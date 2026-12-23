package com.dd.penny

import android.content.ContentValues
import android.content.Context
import android.os.Build
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import kotlin.concurrent.thread

// Saves a picture to the phone's gallery, in Pictures/Penny, so a bank app can pick the QR code from there.
// Android 10 and later need no permission for the app's own pictures; older phones answer "denied".
object PennyPhotosChannel {
    private const val NAME = "penny/photos"
    private const val FOLDER = "Penny"

    private val main = Handler(Looper.getMainLooper())

    fun register(context: Context, messenger: BinaryMessenger) {
        MethodChannel(messenger, NAME).setMethodCallHandler { call, result ->
            val bytes = call.argument<ByteArray>("bytes")

            when {
                call.method != "save" || bytes == null -> result.notImplemented()
                Build.VERSION.SDK_INT < Build.VERSION_CODES.Q -> result.success("denied")
                else -> thread {
                    try {
                        save(context, bytes, call.argument<Number>("takenAt")?.toLong())
                        main.post { result.success("album") }
                    } catch (error: Exception) {
                        main.post { result.error("photos", error.message, null) }
                    }
                }
            }
        }
    }

    @androidx.annotation.RequiresApi(Build.VERSION_CODES.Q)
    private fun save(context: Context, bytes: ByteArray, takenAt: Long?) {
        val resolver = context.contentResolver
        val png = bytes.size > 1 && bytes[0] == 0x89.toByte() && bytes[1] == 0x50.toByte()
        val values = ContentValues().apply {
            put(MediaStore.Images.Media.DISPLAY_NAME, "penny_${System.currentTimeMillis()}")
            put(MediaStore.Images.Media.MIME_TYPE, if (png) "image/png" else "image/jpeg")
            put(MediaStore.Images.Media.RELATIVE_PATH, "${Environment.DIRECTORY_PICTURES}/$FOLDER")
            put(MediaStore.Images.Media.DATE_TAKEN, takenAt ?: System.currentTimeMillis())
            put(MediaStore.Images.Media.IS_PENDING, 1)
        }
        val uri = resolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values) ?: error("the gallery refused the picture")

        try {
            resolver.openOutputStream(uri)?.use { it.write(bytes) } ?: error("the gallery gave no file")
            resolver.update(uri, ContentValues().apply { put(MediaStore.Images.Media.IS_PENDING, 0) }, null, null)
        } catch (error: Exception) {
            resolver.delete(uri, null, null)
            throw error
        }
    }
}
