package com.dd.penny

import android.Manifest
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.SystemClock
import android.provider.Settings
import androidx.activity.ComponentActivity
import androidx.activity.result.contract.ActivityResultContracts
import androidx.core.app.ActivityCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

// Where a permission stands ("granted", "undetermined", "denied"), its dialog, and Penny's page in Settings.
// Photos need no permission here: the gallery takes the app's own pictures.
class PennyPermissionsChannel(private val activity: ComponentActivity) {
    private val refused by lazy { activity.getSharedPreferences("penny_permissions", Context.MODE_PRIVATE) }
    private var onAnswer: (() -> Unit)? = null
    private val dialog = activity.registerForActivityResult(ActivityResultContracts.RequestMultiplePermissions()) {
        onAnswer?.invoke()
        onAnswer = null
    }

    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, "penny/permissions").setMethodCallHandler { call, result ->
            val kind = call.arguments as? String ?: ""

            when (call.method) {
                "status" -> result.success(status(kind))
                "request" -> request(kind, result)
                "openSettings" -> {
                    activity.startActivity(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", activity.packageName, null)))
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    // Android never says "refused for good". It stops explaining after the last refusal, so a refusal seen earlier is remembered.
    private fun status(kind: String): String {
        val names = names(kind)

        return when {
            allowed(kind, names) -> {
                refused.edit().remove(kind).apply()
                "granted"
            }
            // Older phones have no dialog for notifications: they were turned off in Settings.
            names.isEmpty() || names.any(::granted) -> "denied"
            explains(names) -> {
                refused.edit().putBoolean(kind, true).apply()
                "undetermined"
            }
            refused.getBoolean(kind, false) -> "denied"
            else -> "undetermined"
        }
    }

    private fun request(kind: String, result: MethodChannel.Result) {
        val names = names(kind)

        if (allowed(kind, names)) return result.success(true)
        if (names.isEmpty()) return result.success(false)
        if (onAnswer != null) return result.error("permissions", "already asking", null)
        val asked = SystemClock.elapsedRealtime()

        onAnswer = {
            val allowed = allowed(kind, names)
            val unseen = SystemClock.elapsedRealtime() - asked < DIALOG_MILLIS

            // Refused with no dialog shown: only Settings can turn it on now.
            if (!allowed && (unseen || explains(names))) refused.edit().putBoolean(kind, true).apply()
            result.success(allowed)
        }
        dialog.launch(names)
    }

    private fun allowed(kind: String, names: Array<String>) = when (kind) {
        "notifications" -> NotificationManagerCompat.from(activity).areNotificationsEnabled()
        else -> names.isEmpty() || names.any(::granted)
    }

    private fun granted(name: String) = ContextCompat.checkSelfPermission(activity, name) == PackageManager.PERMISSION_GRANTED

    private fun explains(names: Array<String>) = names.any { ActivityCompat.shouldShowRequestPermissionRationale(activity, it) }

    private fun names(kind: String): Array<String> = when (kind) {
        "camera" -> arrayOf(Manifest.permission.CAMERA)
        "location" -> arrayOf(Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION)
        "notifications" -> if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) arrayOf(Manifest.permission.POST_NOTIFICATIONS) else emptyArray()
        "voice" -> arrayOf(Manifest.permission.RECORD_AUDIO)
        else -> emptyArray()
    }

    private companion object {
        // Nobody reads and answers a dialog faster than this.
        const val DIALOG_MILLIS = 300L
    }
}
