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

/**
 * Penny on the home screen: the month and today; plus Scan, Add and the week; plus what is due and the latest rows.
 * One row high it is a strip with what is left.
 */
open class PennyWidget : AppWidgetProvider() {
    companion object {
        const val HOME = "penny://app/"
        private const val SCAN = "penny://app/scan"
        private const val ADD = "penny://app/add"

        // The least size each layout needs, in dp; below SMALL_HEIGHT or MEDIUM_HEIGHT the widget is a strip.
        private const val WIDE = 250
        private const val SMALL_HEIGHT = 150
        private const val MEDIUM_HEIGHT = 130
        private const val LARGE_HEIGHT = 280

        fun refreshAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            listOf(PennyWidget::class.java, PennySmallWidget::class.java).forEach { widget ->
                manager.getAppWidgetIds(ComponentName(context, widget)).forEach { update(context, manager, it) }
            }
        }

        private fun update(context: Context, manager: AppWidgetManager, id: Int) {
            val snapshot = PennyWidgetChannel.read(context)
            val views = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                RemoteViews(
                    mapOf(
                        SizeF(110f, 40f) to strip(context, snapshot, actions = false),
                        SizeF(WIDE.toFloat(), 40f) to strip(context, snapshot, actions = true),
                        SizeF(110f, SMALL_HEIGHT.toFloat()) to small(context, snapshot),
                        SizeF(WIDE.toFloat(), MEDIUM_HEIGHT.toFloat()) to medium(context, snapshot),
                        SizeF(WIDE.toFloat(), LARGE_HEIGHT.toFloat()) to large(context, snapshot),
                    ),
                )
            } else {
                val options: Bundle = manager.getAppWidgetOptions(id)
                val width = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH)
                val height = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT)
                when {
                    width >= WIDE && height >= LARGE_HEIGHT -> large(context, snapshot)
                    width >= WIDE && height >= MEDIUM_HEIGHT -> medium(context, snapshot)
                    width < WIDE && height >= SMALL_HEIGHT -> small(context, snapshot)
                    else -> strip(context, snapshot, actions = width >= WIDE)
                }
            }
            manager.updateAppWidget(id, views)
        }

        // Sizes

        private fun strip(context: Context, s: PennySnapshot, actions: Boolean) = RemoteViews(context.packageName, R.layout.penny_widget_strip).apply {
            left(context, s)
            setViewVisibility(R.id.actions, if (actions) View.VISIBLE else View.GONE)
            actions(context, s)
            setOnClickPendingIntent(R.id.root, link(context, HOME, 0))
        }

        private fun small(context: Context, s: PennySnapshot) = RemoteViews(context.packageName, R.layout.penny_widget_small).apply {
            month(context, s)
            setImageViewBitmap(R.id.ring, PennyDraw.ring(context, s.number("monthUsed") ?: 0.0, s.flag("leftOver")))
            setTextViewText(R.id.days_left, s.text("daysLeft"))
            today(context, s)
            setOnClickPendingIntent(R.id.root, link(context, HOME, 0))
        }

        private fun medium(context: Context, s: PennySnapshot) = RemoteViews(context.packageName, R.layout.penny_widget_medium).apply {
            month(context, s)
            caption(s)
            val hasToday = s.text("today").isNotEmpty()
            today(context, s)
            setViewVisibility(R.id.totals, if (hasToday) View.GONE else View.VISIBLE)
            totals(s)
            actions(context, s)
            week(context, s, widthDp = 120, heightDp = 40)
            setOnClickPendingIntent(R.id.root, link(context, HOME, 0))
        }

        private fun large(context: Context, s: PennySnapshot) = RemoteViews(context.packageName, R.layout.penny_widget_large).apply {
            month(context, s)
            caption(s)
            totals(s)
            today(context, s)
            actions(context, s)
            week(context, s, widthDp = 320, heightDp = 36)
            rows(context, s.text("dueTitle"), s.text("dueEmpty"), s.due.take(2), dueRows = true, R.id.due_title, R.id.due_empty, DUE_ROWS, 10)
            rows(context, s.text("recentTitle"), s.text("recentEmpty"), s.recent.take(3), dueRows = false, R.id.recent_title, R.id.recent_empty, RECENT_ROWS, 20)
            setOnClickPendingIntent(R.id.root, link(context, HOME, 0))
        }

        // Blocks

        private fun RemoteViews.left(context: Context, s: PennySnapshot) {
            setTextViewText(R.id.left_title, s.text("leftTitle"))
            setTextViewText(R.id.left, s.text("left", "—"))
            setTextColor(R.id.left, context.getColor(if (s.flag("leftOver")) R.color.penny_danger else R.color.penny_ink))
        }

        private fun RemoteViews.month(context: Context, s: PennySnapshot) {
            left(context, s)
            setTextViewText(R.id.per_day, s.text("perDay"))
            setViewVisibility(R.id.per_day, if (s.text("perDay").isEmpty()) View.GONE else View.VISIBLE)
        }

        /** Days left and the per-day share on one line. */
        private fun RemoteViews.caption(s: PennySnapshot) {
            setTextViewText(R.id.per_day, listOf(s.text("daysLeft"), s.text("perDay")).filter { it.isNotEmpty() }.joinToString(" · "))
            setViewVisibility(R.id.per_day, View.VISIBLE)
        }

        private fun RemoteViews.totals(s: PennySnapshot) {
            setTextViewText(R.id.spent_title, s.text("spentTitle"))
            setTextViewText(R.id.spent, s.text("spent"))
            setTextViewText(R.id.income_title, s.text("incomeTitle"))
            setTextViewText(R.id.income, s.text("income"))
        }

        private fun RemoteViews.today(context: Context, s: PennySnapshot) {
            val today = s.text("today")
            val over = s.flag("todayOver")
            setViewVisibility(R.id.today_block, if (today.isEmpty()) View.GONE else View.VISIBLE)
            setTextViewText(R.id.today_title, s.text("todayTitle"))
            setTextViewText(R.id.today, today)
            setTextColor(R.id.today, context.getColor(if (over) R.color.penny_danger else R.color.penny_muted))
            val progress = s.number("todayProgress")
            setViewVisibility(R.id.today_bar, if (progress == null) View.GONE else View.VISIBLE)
            if (progress != null) setImageViewBitmap(R.id.today_bar, PennyDraw.bar(context, progress, over))
        }

        private fun RemoteViews.actions(context: Context, s: PennySnapshot) {
            setOnClickPendingIntent(R.id.scan, link(context, SCAN, 1))
            setOnClickPendingIntent(R.id.add, link(context, ADD, 2))
            setContentDescription(R.id.scan, s.text("scan"))
            setContentDescription(R.id.add, s.text("add"))
        }

        private fun RemoteViews.week(context: Context, s: PennySnapshot, widthDp: Int, heightDp: Int) {
            val week = s.week
            setViewVisibility(R.id.week_block, if (week.isEmpty()) View.GONE else View.VISIBLE)
            if (week.isNotEmpty()) setImageViewBitmap(R.id.week, PennyDraw.week(context, week, widthDp, heightDp))
            setTextViewText(R.id.week_title, s.text("weekTitle"))
            setTextViewText(R.id.week_total, s.text("weekTotal"))
        }

        private class RowIds(val row: Int, val dot: Int, val title: Int, val detail: Int, val amount: Int)

        private val DUE_ROWS = listOf(
            RowIds(R.id.due0, R.id.due0_dot, R.id.due0_title, R.id.due0_detail, R.id.due0_amount),
            RowIds(R.id.due1, R.id.due1_dot, R.id.due1_title, R.id.due1_detail, R.id.due1_amount),
        )

        private val RECENT_ROWS = listOf(
            RowIds(R.id.recent0, R.id.recent0_dot, R.id.recent0_title, R.id.recent0_detail, R.id.recent0_amount),
            RowIds(R.id.recent1, R.id.recent1_dot, R.id.recent1_title, R.id.recent1_detail, R.id.recent1_amount),
            RowIds(R.id.recent2, R.id.recent2_dot, R.id.recent2_title, R.id.recent2_detail, R.id.recent2_amount),
        )

        /** A section's rows: a dot in the amount's colour, title, due date, amount; fixed items yellow, overdue red. */
        private fun RemoteViews.rows(
            context: Context,
            title: String,
            empty: String,
            rows: List<PennySnapshot.Row>,
            dueRows: Boolean,
            titleId: Int,
            emptyId: Int,
            ids: List<RowIds>,
            requestBase: Int,
        ) {
            setTextViewText(titleId, title)
            setTextViewText(emptyId, empty)
            setViewVisibility(emptyId, if (rows.isEmpty()) View.VISIBLE else View.GONE)
            ids.forEachIndexed { index, id ->
                val row = rows.getOrNull(index)
                setViewVisibility(id.row, if (row == null) View.GONE else View.VISIBLE)
                if (row == null) return@forEachIndexed
                val amountColor = context.getColor(
                    when {
                        row.income -> R.color.penny_income
                        dueRows || row.fixed -> R.color.penny_fixed
                        else -> R.color.penny_expense
                    },
                )
                val dotColor = if (dueRows && row.overdue) context.getColor(R.color.penny_danger) else amountColor
                setInt(id.dot, "setColorFilter", dotColor)
                setTextViewText(id.title, row.title)
                setTextViewText(id.detail, row.detail)
                setViewVisibility(id.detail, if (row.detail.isEmpty()) View.GONE else View.VISIBLE)
                setTextColor(id.detail, context.getColor(if (row.overdue) R.color.penny_danger else R.color.penny_muted))
                setTextViewText(id.amount, row.amount)
                setTextColor(id.amount, amountColor)
                setOnClickPendingIntent(id.row, link(context, row.url, requestBase + index))
            }
        }

        /** Opens Penny on [url]; the router takes the path. */
        private fun link(context: Context, url: String, request: Int): PendingIntent {
            val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url), context, MainActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
            return PendingIntent.getActivity(context, request, intent, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
        }
    }

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        ids.forEach { update(context, manager, it) }
    }

    override fun onAppWidgetOptionsChanged(context: Context, manager: AppWidgetManager, id: Int, options: Bundle) {
        update(context, manager, id)
    }
}

/** The same widget, offered at 2x2 in the picker: some launchers cannot resize one. */
class PennySmallWidget : PennyWidget()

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
