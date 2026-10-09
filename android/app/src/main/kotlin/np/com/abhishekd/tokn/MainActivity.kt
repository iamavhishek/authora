package np.com.abhishekd.tokn

import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PersistableBundle
import android.view.WindowManager
import java.security.MessageDigest
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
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
                } else if (call.method == "setLauncherIcon") {
                    val name = call.argument<String>("name") ?: "default"
                    try {
                        val changed = LauncherIcons.setIcon(this, name)
                        result.success(changed)
                    } catch (error: Exception) {
                        result.error("launcher_icon_failed", error.message, null)
                    }
                } else if (call.method == "reopenAfterIconChange") {
                    result.success(null)
                    // Flutter requests this only after saving the selected color.
                    // The bridge prevents singleTop from reusing the old task.
                    Handler(Looper.getMainLooper()).post {
                        startActivity(
                            Intent(this, IconRelaunchActivity::class.java)
                                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or
                                    Intent.FLAG_ACTIVITY_MULTIPLE_TASK)
                        )
                        finishAndRemoveTask()
                    }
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
