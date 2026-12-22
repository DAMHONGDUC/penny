package com.dd.penny

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.location.Address
import android.location.Geocoder
import android.location.Location
import android.location.LocationManager
import android.os.CancellationSignal
import android.os.Handler
import android.os.Looper
import androidx.activity.ComponentActivity
import androidx.activity.result.contract.ActivityResultContracts
import androidx.core.content.ContextCompat
import androidx.core.location.LocationManagerCompat
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.util.Locale
import kotlin.concurrent.thread

// The phone's position, once per call, with the name of the place there; the coordinates come back alone when it has none.
// Asks for the permission itself: there is no penny/permissions channel on Android.
class PennyLocationChannel(private val activity: ComponentActivity) {
    private val main = Handler(Looper.getMainLooper())
    private var onPermission: ((Boolean) -> Unit)? = null
    private val permission = activity.registerForActivityResult(ActivityResultContracts.RequestMultiplePermissions()) { granted ->
        onPermission?.invoke(granted.values.any { it })
        onPermission = null
    }

    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, "penny/location").setMethodCallHandler { call, result ->
            when {
                call.method != "current" -> result.notImplemented()
                onPermission != null -> result.error("location", "already asking", null)
                else -> current(Locale.forLanguageTag(call.arguments as? String ?: "vi"), result)
            }
        }
    }

    private fun current(locale: Locale, result: MethodChannel.Result) {
        if (PERMISSIONS.any(::granted)) return locate(locale, result)
        onPermission = { allowed -> if (allowed) locate(locale, result) else result.error("denied", "location refused", null) }
        permission.launch(PERMISSIONS)
    }

    private fun granted(name: String) = ContextCompat.checkSelfPermission(activity, name) == PackageManager.PERMISSION_GRANTED

    private fun locate(locale: Locale, result: MethodChannel.Result) {
        val manager = activity.getSystemService(Context.LOCATION_SERVICE) as LocationManager
        // Network first: it answers indoors, where most spending happens. GPS needs the fine permission.
        val provider = listOf(LocationManager.NETWORK_PROVIDER, LocationManager.GPS_PROVIDER).firstOrNull {
            manager.allProviders.contains(it) && manager.isProviderEnabled(it) &&
                (it != LocationManager.GPS_PROVIDER || granted(Manifest.permission.ACCESS_FINE_LOCATION))
        } ?: return result.error("location", "location is off", null)

        try {
            LocationManagerCompat.getCurrentLocation(manager, provider, null as CancellationSignal?, ContextCompat.getMainExecutor(activity)) { found: Location? ->
                if (found == null) result.error("location", "no position", null) else name(found, locale, result)
            }
        } catch (error: SecurityException) {
            result.error("denied", error.message, null)
        }
    }

    // The geocoder blocks on the network, so it runs off the main thread.
    private fun name(found: Location, locale: Locale, result: MethodChannel.Result) {
        thread {
            @Suppress("DEPRECATION")
            val address = runCatching { Geocoder(activity, locale).getFromLocation(found.latitude, found.longitude, 1)?.firstOrNull() }.getOrNull()
            val values = mapOf("latitude" to found.latitude, "longitude" to found.longitude, "name" to address?.let(::label))

            main.post { result.success(values) }
        }
    }

    // "12 Lê Lợi, Bến Nghé": the street address, then the area it is in.
    private fun label(address: Address): String? {
        val street = listOfNotNull(address.subThoroughfare, address.thoroughfare).joinToString(" ").ifEmpty { address.featureName }

        return listOfNotNull(street, address.subLocality ?: address.locality ?: address.subAdminArea).distinct().joinToString(", ").ifEmpty { null }
    }

    private companion object {
        val PERMISSIONS = arrayOf(Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION)
    }
}
