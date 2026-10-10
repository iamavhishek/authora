package np.com.abhishekd.tokn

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
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.plugin.common.MethodChannel
import javax.crypto.SecretKeyFactory
import javax.crypto.spec.PBEKeySpec

class MainActivity : FlutterFragmentActivity() {
    private var fileChannel: MethodChannel? = null
    private var fileReady = false
    private var pendingFile: Map<String, Any>? = null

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
                contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use {
                    if (it.moveToFirst()) name = it.getString(0) ?: name
                }
                if (!name.lowercase().endsWith(".tokn")) {
                    if (contentResolver.getType(uri) != "application/vnd.tokn.backup") return@Thread
                    name = "backup.tokn"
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
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        MethodChannel(messenger, "tokn/password_kdf", io.flutter.plugin.common.StandardMethodCodec.INSTANCE,
            messenger.makeBackgroundTaskQueue()).setMethodCallHandler { call, result ->
            if (call.method != "derive") {
                result.notImplemented()
            } else {
                val password = call.argument<String>("password")
                val salt = call.argument<ByteArray>("salt")
                val iterations = call.argument<Int>("iterations")
                if (password == null || salt == null || iterations == null ||
                    iterations !in 1..600000 || salt.size != 16) {
                    result.error("INVALID_ARGUMENT", "Invalid derivation parameters", null)
                } else {
                    val spec = PBEKeySpec(password.toCharArray(), salt, iterations, 256)
                    try {
                        result.success(SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256")
                            .generateSecret(spec).encoded)
                    } catch (_: Exception) {
                        result.error("DERIVATION_FAILED", "Password derivation failed", null)
                    } finally {
                        spec.clearPassword()
                    }
                }
            }
        }
        fileChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "authly/file_open").also {
            it.setMethodCallHandler { call, result ->
                if (call.method == "getPending") {
                    fileReady = true
                    result.success(pendingFile)
                    pendingFile = null
                } else result.notImplemented()
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "authly/security")
            .setMethodCallHandler { call, result ->
                if (call.method == "setScreenPrivacy") {
                    val enabled = call.argument<Boolean>("enabled") ?: true
                    if (enabled) {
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
                    val codeDigest = MessageDigest.getInstance("SHA-256").digest(code.toByteArray())
                    Handler(Looper.getMainLooper()).postDelayed({
                        val current = clipboard.primaryClip?.getItemAt(0)?.text?.toString()
                        if (current != null && MessageDigest.isEqual(
                            MessageDigest.getInstance("SHA-256").digest(current.toByteArray()), codeDigest
                        )) {
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                                clipboard.clearPrimaryClip()
                            } else {
                                clipboard.setPrimaryClip(ClipData.newPlainText("", ""))
                            }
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
                } else {
                    result.notImplemented()
                }
            }
    }
}
