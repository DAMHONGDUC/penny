package com.dd.penny

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.RectF
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.util.SizeF
import android.view.View
import android.widget.RemoteViews
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray
import org.json.JSONObject

/** The home screen widget's numbers: Flutter sends them formatted, they are kept as JSON, every Penny widget redraws. */
object PennyWidgetChannel {
    private const val PREFS = "penny_widget"
    private const val KEY = "widget"

    fun register(context: Context, messenger: BinaryMessenger) {
        MethodChannel(messenger, "penny/widget").setMethodCallHandler { call, result ->
            val values = call.arguments as? Map<*, *>
            if (call.method != "update" || values == null) {
                result.notImplemented()
                return@setMethodCallHandler
            }
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putString(KEY, JSONObject(values).toString()).apply()
            PennyWidget.refreshAll(context)
            result.success(null)
        }
    }

    fun read(context: Context): PennySnapshot {
        val raw = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString(KEY, null) ?: return PennySnapshot(JSONObject())
        return PennySnapshot(runCatching { JSONObject(raw) }.getOrDefault(JSONObject()))
    }
}

/** What the app last wrote, read with safe defaults; mirrors `PennySnapshot` in ios/PennyWidget. */
class PennySnapshot(private val json: JSONObject) {
    class Row(val title: String, val detail: String, val amount: String, val income: Boolean, val fixed: Boolean, val overdue: Boolean, val url: String)

    fun text(key: String, fallback: String = "") = json.optString(key, fallback)
    fun flag(key: String) = json.optBoolean(key, false)
    fun number(key: String): Double? = if (json.has(key)) json.optDouble(key) else null

    val week: List<Double> get() = json.optJSONArray("week").doubles()
    val due: List<Row> get() = json.optJSONArray("due").rows()
    val recent: List<Row> get() = json.optJSONArray("recent").rows()

    private fun JSONArray?.doubles(): List<Double> = if (this == null) emptyList() else (0 until length()).map { optDouble(it, 0.0) }

    private fun JSONArray?.rows(): List<Row> = if (this == null) emptyList() else (0 until length()).mapNotNull { index ->
        val item = optJSONObject(index) ?: return@mapNotNull null
        Row(
            title = item.optString("title"),
            detail = item.optString("date"),
            amount = item.optString("amount"),
            income = item.optBoolean("income"),
            fixed = item.optBoolean("fixed"),
            overdue = item.optBoolean("overdue"),
            url = item.optString("url", PennyWidget.HOME),
        )
    }
}


/** The ring, the today bar and the week bars, drawn as bitmaps: RemoteViews cannot size or tint views freely. */
private object PennyDraw {
    private fun px(context: Context, dp: Float) = dp * context.resources.displayMetrics.density

    private fun paint(color: Int) = Paint(Paint.ANTI_ALIAS_FLAG).apply { this.color = color }

    fun ring(context: Context, progress: Double, over: Boolean): Bitmap {
        val size = px(context, 30f).toInt()
        val stroke = px(context, 5f)
        val bitmap = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val box = RectF(stroke / 2, stroke / 2, size - stroke / 2, size - stroke / 2)
        val track = paint(context.getColor(R.color.penny_soft)).apply { style = Paint.Style.STROKE; strokeWidth = stroke }
        val arc = paint(context.getColor(if (over) R.color.penny_danger else R.color.penny_primary)).apply {
            style = Paint.Style.STROKE; strokeWidth = stroke; strokeCap = Paint.Cap.ROUND
        }
        canvas.drawOval(box, track)
        canvas.drawArc(box, -90f, 360f * (if (over) 1.0 else progress.coerceIn(0.0, 1.0)).toFloat(), false, arc)
        return bitmap
    }

    fun bar(context: Context, progress: Double, over: Boolean): Bitmap {
        val width = px(context, 240f).toInt()
        val height = px(context, 6f).toInt()
        val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val radius = height / 2f
        canvas.drawRoundRect(RectF(0f, 0f, width.toFloat(), height.toFloat()), radius, radius, paint(context.getColor(R.color.penny_soft)))
        val fill = (width * progress.coerceIn(0.0, 1.0)).toFloat()
        if (fill > 0) {
            val color = context.getColor(if (over) R.color.penny_danger else R.color.penny_primary)
            canvas.drawRoundRect(RectF(0f, 0f, fill.coerceAtLeast(height.toFloat()), height.toFloat()), radius, radius, paint(color))
        }
        return bitmap
    }

    /** One bar a day, today last and in full colour. */
    fun week(context: Context, values: List<Double>, widthDp: Int, heightDp: Int): Bitmap {
        val width = px(context, widthDp.toFloat()).toInt()
        val height = px(context, heightDp.toFloat()).toInt()
        val gap = px(context, 4f)
        val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val barWidth = (width - gap * (values.size - 1)) / values.size
        val primary = context.getColor(R.color.penny_primary)
        val faded = paint(primary).apply { alpha = 77 }
        val minimum = px(context, 3f)
        values.forEachIndexed { index, value ->
            val left = index * (barWidth + gap)
            val barHeight = (height * value.coerceIn(0.0, 1.0)).toFloat().coerceAtLeast(minimum)
            val radius = px(context, 2f).coerceAtMost(barHeight / 2)
            canvas.drawRoundRect(RectF(left, height - barHeight, left + barWidth, height.toFloat()), radius, radius, if (index == values.lastIndex) paint(primary) else faded)
        }
        return bitmap
    }
}
