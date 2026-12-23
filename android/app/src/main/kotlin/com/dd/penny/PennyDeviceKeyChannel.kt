package com.dd.penny

import android.os.Handler
import android.os.Looper
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyPermanentlyInvalidatedException
import android.security.keystore.KeyProperties
import androidx.biometric.BiometricManager
import androidx.biometric.BiometricManager.Authenticators.BIOMETRIC_STRONG
import androidx.biometric.BiometricPrompt
import androidx.core.content.ContextCompat
import androidx.fragment.app.FragmentActivity
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.math.BigInteger
import java.security.KeyPairGenerator
import java.security.KeyStore
import java.security.PrivateKey
import java.security.Signature
import java.security.interfaces.ECPublicKey
import java.security.spec.ECGenParameterSpec
import kotlin.concurrent.thread

// The device key of the sync (PLAN.md §2.1), as SecureEnclaveChannel makes it on iOS: P-256 in the Android Keystore,
// used only after a fingerprint or strong face check, and lost when a new one is enrolled. Same channel, same answers.
class PennyDeviceKeyChannel(private val activity: FragmentActivity) {
    private val main = Handler(Looper.getMainLooper())

    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, "penny/secure_enclave").setMethodCallHandler { call, result ->
            when (call.method) {
                "isAvailable" -> result.success(true)
                "createKey" -> createKey(result)
                "deleteKey" -> answer(result) { store().deleteEntry(ALIAS) }
                "sign" -> {
                    val nonce = call.argument<ByteArray>("nonce")
                    val reason = call.argument<String>("reason")

                    if (nonce == null || reason == null) result.error("bad_args", "nonce, reason", null) else sign(nonce, reason, result)
                }
                "verifyLocal" -> {
                    val nonce = call.argument<ByteArray>("nonce")
                    val signature = call.argument<ByteArray>("signature")

                    if (nonce == null || signature == null) result.error("bad_args", "nonce, signature", null) else answer(result) { verify(nonce, signature) }
                }
                else -> result.notImplemented()
            }
        }
    }

    // Replaces any old key. The Keystore can take a while, so it runs off the main thread.
    private fun createKey(result: MethodChannel.Result) {
        if (BiometricManager.from(activity).canAuthenticate(BIOMETRIC_STRONG) != BiometricManager.BIOMETRIC_SUCCESS) {
            return result.error("notEnrolled", "no fingerprint or strong face on this phone", null)
        }
        thread {
            val made = runCatching {
                val spec = KeyGenParameterSpec.Builder(ALIAS, KeyProperties.PURPOSE_SIGN)
                    .setAlgorithmParameterSpec(ECGenParameterSpec("secp256r1"))
                    .setDigests(KeyProperties.DIGEST_SHA256)
                    .setUserAuthenticationRequired(true)
                    .setInvalidatedByBiometricEnrollment(true)
                    .build()
                val generator = KeyPairGenerator.getInstance(KeyProperties.KEY_ALGORITHM_EC, KEYSTORE).apply { initialize(spec) }

                x963(generator.generateKeyPair().public as ECPublicKey)
            }

            main.post { made.fold(result::success) { result.error("failed", "create: $it", null) } }
        }
    }

    // "missing" means the key is gone (reinstall, or a new fingerprint): the app signs in again and registers a new one.
    private fun sign(nonce: ByteArray, reason: String, result: MethodChannel.Result) {
        val signature = try {
            val key = store().getKey(ALIAS, null) as? PrivateKey ?: return result.error("missing", "no device key", null)

            Signature.getInstance(ALGORITHM).apply { initSign(key) }
        } catch (error: KeyPermanentlyInvalidatedException) {
            return result.error("missing", "the enrolled fingerprints changed", null)
        } catch (error: Exception) {
            return result.error("failed", "sign: $error", null)
        }
        val prompt = BiometricPrompt(activity, ContextCompat.getMainExecutor(activity), object : BiometricPrompt.AuthenticationCallback() {
            override fun onAuthenticationSucceeded(done: BiometricPrompt.AuthenticationResult) = answer(result) {
                val unlocked = checkNotNull(done.cryptoObject?.signature) { "no signature after the check" }

                unlocked.update(nonce)
                unlocked.sign()
            }

            override fun onAuthenticationError(code: Int, message: CharSequence) =
                result.error(if (code in CANCELLED) "cancelled" else "failed", "sign: $message", code)
        })
        val info = BiometricPrompt.PromptInfo.Builder()
            .setTitle(reason)
            .setAllowedAuthenticators(BIOMETRIC_STRONG)
            .setNegativeButtonText(activity.getString(android.R.string.cancel))
            .build()

        prompt.authenticate(info, BiometricPrompt.CryptoObject(signature))
    }

    // The signature checked with this phone's own public key, for the offline unlock.
    private fun verify(nonce: ByteArray, signature: ByteArray): Boolean {
        val certificate = store().getCertificate(ALIAS) ?: return false

        return Signature.getInstance(ALGORITHM).run {
            initVerify(certificate.publicKey)
            update(nonce)
            verify(signature)
        }
    }

    private fun answer(result: MethodChannel.Result, work: () -> Any?) =
        runCatching(work).fold({ result.success(if (it is Unit) null else it) }) { result.error("failed", it.toString(), null) }

    private fun store(): KeyStore = KeyStore.getInstance(KEYSTORE).apply { load(null) }

    // 0x04, then x and y in 32 bytes each: what the unlock functions read.
    private fun x963(key: ECPublicKey) = byteArrayOf(4) + fixed(key.w.affineX) + fixed(key.w.affineY)

    private fun fixed(number: BigInteger): ByteArray {
        val bytes = number.toByteArray()

        return if (bytes.size >= COORDINATE) bytes.copyOfRange(bytes.size - COORDINATE, bytes.size) else ByteArray(COORDINATE - bytes.size) + bytes
    }

    private companion object {
        const val KEYSTORE = "AndroidKeyStore"
        const val ALIAS = "com.dd.penny.device"
        const val ALGORITHM = "SHA256withECDSA"
        const val COORDINATE = 32
        val CANCELLED = setOf(BiometricPrompt.ERROR_USER_CANCELED, BiometricPrompt.ERROR_NEGATIVE_BUTTON, BiometricPrompt.ERROR_CANCELED)
    }
}
