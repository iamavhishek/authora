package np.com.abhishekd.authora

import android.content.Intent
import android.os.Bundle
import android.provider.OpenableColumns
import java.io.ByteArrayOutputStream
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PersistableBundle
import android.view.WindowManager
import java.security.MessageDigest
import java.util.concurrent.Executors
import javax.crypto.SecretKeyFactory
import javax.crypto.spec.PBEKeySpec
import androidx.biometric.BiometricManager
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    private var fileChannel: MethodChannel? = null
    private var fileReady = false
    private var pendingFile: Map<String, Any>? = null
    // Digest of a copied code whose 31 s clear could not be confirmed because
    // Android 10+ blocks clipboard reads in the background. Retried when the
    // app is focused again. Never stores the code itself.
    private var pendingClipboardClear: ByteArray? = null
    // Key derivation takes seconds. It must never run on this (UI/platform)
    // thread, which also delivers touch events and would freeze the app, or
    // trip Android's 5 s "not responding" limit on slow phones.
    private val cryptoExecutor = Executors.newSingleThreadExecutor { runnable ->
        Thread(runnable, "authora-crypto").apply { isDaemon = true }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        openFile(intent)
    }
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        openFile(intent)
    }
    private fun openFile(intent: Intent?) {
        if (intent?.action != Intent.ACTION_VIEW) return
        val uri = intent.data ?: return
        Thread {
            var name = uri.lastPathSegment ?: ""
            var bytes: ByteArray? = null
            try {
                if (uri.scheme == "content") {
                    contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use {
                        if (it.moveToFirst()) name = it.getString(0) ?: name
                    }
                }
                if (!name.lowercase().endsWith(".authora") && !name.lowercase().endsWith(".tokn")) {
                    if ((intent.type ?: contentResolver.getType(uri)) !in setOf("application/vnd.authora.backup", "application/vnd.tokn.backup")) return@Thread
                    name = "backup.authora"
                }
                contentResolver.openInputStream(uri)?.use { input ->
                    val output = ByteArrayOutputStream()
                    val buffer = ByteArray(8192)
                    while (output.size() <= 5 * 1024 * 1024) {
                        val count = input.read(buffer, 0, minOf(buffer.size, 5 * 1024 * 1024 + 1 - output.size()))
                        if (count < 0) break
                        output.write(buffer, 0, count)
                    }
                    bytes = output.toByteArray()
                }
            } catch (_: Exception) { }
            val payload = mutableMapOf<String, Any>("name" to name)
            bytes?.let { payload["bytes"] = it }
            runOnUiThread {
                if (fileReady) fileChannel?.invokeMethod("openFile", payload)
                else pendingFile = payload
            }
        }.start()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        fileChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "authly/file_open").also {
            it.setMethodCallHandler { call, result ->
                if (call.method == "getPending") {
                    fileReady = true
                    result.success(pendingFile)
                    pendingFile = null
                } else result.notImplemented()
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "authly/crypto")
            .setMethodCallHandler { call, result ->
                if (call.method != "pbkdf2") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val password = call.argument<String>("password")
                val salt = call.argument<ByteArray>("salt")
                val iterations = call.argument<Int>("iterations")
                if (password == null || salt == null || iterations == null) {
                    result.error("invalid_arguments", "password, salt and iterations are required", null)
                    return@setMethodCallHandler
                }
                cryptoExecutor.execute {
                    val outcome: Result<ByteArray> = runCatching {
                        val spec = PBEKeySpec(password.toCharArray(), salt, iterations, 256)
                        try {
                            SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256")
                                .generateSecret(spec).encoded
                        } finally {
                            spec.clearPassword()
                        }
                    }
                    // Channel replies must be sent from the platform thread.
                    runOnUiThread {
                        outcome.fold(
                            { result.success(it) },
                            { result.error("pbkdf2_failed", it.message, null) },
                        )
                    }
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "authly/security")
            .setMethodCallHandler { call, result ->
                if (call.method == "setScreenPrivacy") {
                    val enabled = call.argument<Boolean>("enabled") ?: true
                    // The device-test package (never shipped) skips the flag so
                    // screenshots can be captured while reviewing the UI.
                    if (enabled && !packageName.endsWith(".integrationtest")) {
                        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    } else {
                        window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    }
                    result.success(null)
                } else if (call.method == "copySensitiveCode") {
                    val code = call.argument<String>("code")
                    if (code == null) {
                        result.error("invalid_code", "A code is required", null)
                        return@setMethodCallHandler
                    }
                    val clipboard = getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
                    val clip = ClipData.newPlainText("Verification code", code)
                    clip.description.extras = PersistableBundle().apply {
                        putBoolean("android.content.extra.IS_SENSITIVE", true)
                    }
                    clipboard.setPrimaryClip(clip)
                    val codeDigest = clipboardDigest(code)
                    // A newer code supersedes any pending background clear.
                    pendingClipboardClear = null
                    Handler(Looper.getMainLooper()).postDelayed({
                        // Android 10+ answers a background read with null instead
                        // of an error, so only a focused window can trust a read.
                        val (readable, current) =
                            if (hasWindowFocus()) readClipboardText(clipboard)
                            else Pair(false, null)
                        if (readable && current != null) {
                            if (MessageDigest.isEqual(
                                clipboardDigest(current), codeDigest
                            )) {
                                clearClipboard(clipboard)
                            }
                        } else if (!readable) {
                            // Reading was blocked (Android 10+ background
                            // restriction); retry when the app is focused.
                            pendingClipboardClear = codeDigest
                        }
                    }, 31_000)
                    result.success(null)
                } else if (call.method == "getDeviceAccent") {
                    val resourceId = resources.getIdentifier(
                        "system_accent1_500",
                        "color",
                        "android"
                    )
                    if (resourceId != 0) {
                        result.success(resources.getColor(resourceId, theme).toLong())
                    } else {
                        val value = android.util.TypedValue()
                        if (theme.resolveAttribute(android.R.attr.colorAccent, value, true)) {
                            result.success(value.data.toLong())
                        } else {
                            result.success(null)
                        }
                    }
                } else if (call.method == "canUseProtectedCredential") {
                    result.success(canUseProtectedCredential())
                } else {
                    result.notImplemented()
                }
            }
    }

    /**
     * Reads the clip. Returns [readable] false only when Android blocked the
     * read so the caller can retry later; a missing clip is readable/null.
     */
    private fun readClipboardText(clipboard: ClipboardManager): Pair<Boolean, String?> {
        return try {
            Pair(true, clipboard.primaryClip?.getItemAt(0)?.text?.toString())
        } catch (_: Exception) {
            Pair(false, null)
        }
    }

    private fun flushPendingClipboardClear() {
        val digest = pendingClipboardClear ?: return
        // onResume can run before the window has focus, and an unfocused read
        // returns null; onWindowFocusChanged(true) calls this again.
        if (!hasWindowFocus()) return
        val clipboard = getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
        val (readable, current) = readClipboardText(clipboard)
        // Still blocked; keep the pending digest for the next focus/resume.
        if (!readable) return
        // The window is focused now, so a failed match means the clip changed
        // (or was already emptied): drop the pending clear either way.
        pendingClipboardClear = null
        if (current != null &&
            MessageDigest.isEqual(clipboardDigest(current), digest)
        ) {
            clearClipboard(clipboard)
        }
    }

    private fun clearClipboard(clipboard: ClipboardManager) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            clipboard.clearPrimaryClip()
        } else {
            clipboard.setPrimaryClip(ClipData.newPlainText("", ""))
        }
    }

    private fun clipboardDigest(value: String): ByteArray =
        MessageDigest.getInstance("SHA-256").digest(value.toByteArray())

    override fun onResume() {
        super.onResume()
        flushPendingClipboardClear()
    }

    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (hasFocus) flushPendingClipboardClear()
    }

    /**
     * Whether the vault convenience credential can be bound to a Keystore key
     * that accepts the screen lock.
     *
     * API 30+ supports BIOMETRIC_STRONG | DEVICE_CREDENTIAL. API 28-29 can only
     * bind strong biometrics (fingerprint), so a screen-lock-only phone there
     * must fall back to the vault password. Below API 28 the plugin cannot
     * create these authentication-bound keys at all.
     */
    private fun canUseProtectedCredential(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.P) return false
        return try {
            val manager = BiometricManager.from(this)
            val authenticators =
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                    BiometricManager.Authenticators.BIOMETRIC_STRONG or
                        BiometricManager.Authenticators.DEVICE_CREDENTIAL
                } else {
                    BiometricManager.Authenticators.BIOMETRIC_STRONG
                }
            manager.canAuthenticate(authenticators) == BiometricManager.BIOMETRIC_SUCCESS
        } catch (_: Exception) {
            false
        }
    }
}
