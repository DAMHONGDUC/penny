package com.dd.penny

import android.app.Activity
import android.content.ContentResolver
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.util.Log
import android.widget.Toast
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.UUID
import kotlin.concurrent.thread

// Receipts shared from a bank app, in the app's cache until Flutter takes them. As PennyShare and InboxChannel do on iOS.
object PennyInbox {
    private const val TAG = "PennyInbox"
    private const val MAX_FILES = 10
    private const val MAX_BYTES = 20 * 1024 * 1024

    private fun waiting(context: Context) = File(context.cacheDir, "inbox").apply { mkdirs() }

    // Moved out before they are handed over, so each is read once.
    private fun taken(context: Context) = File(context.cacheDir, "inbox_taken").apply { mkdirs() }

    fun register(context: Context, messenger: BinaryMessenger) {
        MethodChannel(messenger, "penny/inbox").setMethodCallHandler { call, result ->
            if (call.method != "take") return@setMethodCallHandler result.notImplemented()
            val files = waiting(context).listFiles { file -> file.extension != "part" }.orEmpty().sortedBy { it.name }

            result.success(files.map { file -> File(taken(context), file.name) to file }.filter { (to, from) -> from.renameTo(to) }.map { (to, _) -> to.path })
        }
    }

    // How many receipts were kept.
    fun save(context: Context, intent: Intent): Int {
        val pictures = pictures(intent)

        if (pictures.isNotEmpty()) return pictures.take(MAX_FILES).count { uri -> copy(context, uri) }
        val text = intent.getCharSequenceExtra(Intent.EXTRA_TEXT)?.toString()?.trim().orEmpty()

        return if (text.isEmpty()) 0 else if (write(context, "txt") { file -> file.writeText(text.take(MAX_BYTES / 4)) }) 1 else 0
    }

    @Suppress("DEPRECATION")
    private fun pictures(intent: Intent): List<Uri> {
        val many = if (intent.action == Intent.ACTION_SEND_MULTIPLE) intent.getParcelableArrayListExtra<Uri>(Intent.EXTRA_STREAM) else null

        // Only what another app hands over: a file path could name Penny's own files.
        return (many ?: listOfNotNull(intent.getParcelableExtra<Uri>(Intent.EXTRA_STREAM))).filter { it.scheme == ContentResolver.SCHEME_CONTENT }
    }

    private fun copy(context: Context, uri: Uri) = write(context, "jpg") { file ->
        val from = context.contentResolver.openInputStream(uri) ?: error("the other app gave no picture")

        from.use { input ->
            file.outputStream().use { output ->
                val buffer = ByteArray(64 * 1024)
                var total = 0

                while (true) {
                    val read = input.read(buffer)

                    if (read < 0) break
                    total += read
                    check(total <= MAX_BYTES) { "the picture is too large" }
                    output.write(buffer, 0, read)
                }
            }
        }
    }

    // Under another name until it is whole: Flutter may look at any moment.
    private fun write(context: Context, extension: String, fill: (File) -> Unit): Boolean {
        val name = "${System.currentTimeMillis()}-${UUID.randomUUID()}.$extension"
        val part = File(waiting(context), "$name.part")

        return try {
            fill(part)
            part.renameTo(File(waiting(context), name))
        } catch (error: Exception) {
            Log.e(TAG, "could not keep a shared receipt", error)
            part.delete()
            false
        }
    }
}

// Penny in the share sheet: keeps the receipt, then opens the app that is already there, never a second one.
class PennyShareActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (savedInstanceState != null) return finish()
        thread {
            val saved = PennyInbox.save(applicationContext, intent)

            runOnUiThread {
                if (saved == 0) {
                    Toast.makeText(applicationContext, R.string.penny_share_failed, Toast.LENGTH_LONG).show()
                } else {
                    packageManager.getLaunchIntentForPackage(packageName)?.let(::startActivity)
                }
                finish()
            }
        }
    }
}
