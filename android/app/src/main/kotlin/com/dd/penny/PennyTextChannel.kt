package com.dd.penny

import android.content.Context
import android.graphics.Rect
import android.net.Uri
import android.os.Handler
import android.os.Looper
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.Text
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.TextRecognizer
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File
import kotlin.concurrent.thread
import kotlin.math.abs
import kotlin.math.min

// Reads the text of a picture on the phone with ML Kit (the model is in the app): the picture goes nowhere.
// Same answers as TextChannel in ios/Runner/AppDelegate.swift.
object PennyTextChannel {
    private const val NAME = "penny/text"

    private val main = Handler(Looper.getMainLooper())
    private val recognizer: TextRecognizer by lazy { TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS) }

    fun register(context: Context, messenger: BinaryMessenger) {
        MethodChannel(messenger, NAME).setMethodCallHandler { call, result ->
            val path = call.arguments as? String

            if (path == null || call.method !in listOf("read", "readRows")) {
                result.notImplemented()
                return@setMethodCallHandler
            }
            thread {
                try {
                    // Reads the file's own rotation too, which a camera photo needs.
                    val image = InputImage.fromFilePath(context, Uri.fromFile(File(path)))

                    recognizer.process(image)
                        .addOnSuccessListener { found ->
                            val rows = rows(found)

                            result.success(if (call.method == "readRows") rows.map { row -> row.joinToString("  ") } else rows.flatten())
                        }
                        .addOnFailureListener { error -> result.error("text", error.message, null) }
                } catch (error: Exception) {
                    main.post { result.error("text", error.message, null) }
                }
            }
        }
    }

    // One list per printed row, left to right: ML Kit returns a bill's price column apart from its names.
    private fun rows(found: Text): List<List<String>> {
        val lines = found.textBlocks.flatMap { it.lines }.mapNotNull { line -> line.boundingBox?.let { box -> box to line.text } }
        val rows = mutableListOf<MutableList<Pair<Rect, String>>>()

        for (line in lines.sortedBy { (box, _) -> box.exactCenterY() }) {
            val first = rows.lastOrNull()?.first()?.first

            if (first != null && abs(first.exactCenterY() - line.first.exactCenterY()) < min(first.height(), line.first.height()) / 2f) {
                rows.last().add(line)
            } else {
                rows.add(mutableListOf(line))
            }
        }

        return rows.map { row -> row.sortedBy { (box, _) -> box.left }.map { (_, text) -> text } }
    }
}
