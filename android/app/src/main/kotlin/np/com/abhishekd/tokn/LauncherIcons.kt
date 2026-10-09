package np.com.abhishekd.tokn

import android.content.ComponentName
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build

object LauncherIcons {
    private val names = listOf(
        "default", "emerald", "mint", "cyan", "ocean", "indigo", "violet",
        "purple", "magenta", "sunset", "amber", "rose", "crimson", "forest",
        "olive", "lime", "turquoise", "sky", "navy", "lavender", "coral",
        "copper", "slate"
    )

    fun setIcon(context: Context, name: String): Boolean {
        require(name in names) { "Unknown launcher icon" }
        val manager = context.packageManager
        val components = names.associateWith {
            ComponentName(context.packageName,
                "${context.packageName}.Launcher${it.replaceFirstChar { char -> char.uppercase() }}")
        }
        val desired = components.getValue(name)
        fun enabled(component: ComponentName): Boolean =
            when (manager.getComponentEnabledSetting(component)) {
                PackageManager.COMPONENT_ENABLED_STATE_ENABLED -> true
                PackageManager.COMPONENT_ENABLED_STATE_DISABLED -> false
                else -> component == components.getValue("default")
            }
        val changes = components.values.filter { enabled(it) != (it == desired) }
        if (changes.isEmpty()) return false
        if (Build.VERSION.SDK_INT >= 33) {
            manager.setComponentEnabledSettings(changes.map {
                PackageManager.ComponentEnabledSetting(it,
                    if (it == desired) PackageManager.COMPONENT_ENABLED_STATE_ENABLED
                    else PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
                    PackageManager.DONT_KILL_APP)
            })
        } else {
            // Enable the new entry first so the app always remains launchable.
            manager.setComponentEnabledSetting(desired,
                PackageManager.COMPONENT_ENABLED_STATE_ENABLED, PackageManager.DONT_KILL_APP)
            components.values.filter { it != desired && enabled(it) }.forEach {
                manager.setComponentEnabledSetting(it,
                    PackageManager.COMPONENT_ENABLED_STATE_DISABLED, PackageManager.DONT_KILL_APP)
            }
        }
        return true
    }
}
