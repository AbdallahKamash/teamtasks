package com.example.teamtasks

import android.content.ComponentName
import android.content.Context
import android.content.pm.PackageManager

/**
 * The launcher icon a person chose in Settings.
 *
 * Each icon is an `activity-alias` in the manifest, and the one that is
 * enabled is the one the launcher shows.
 */
enum class AppIcon(private val alias: String) {
    LIGHT("LightIcon"),
    DARK("DarkIcon");

    /** What the Dart side calls this icon. */
    val id: String get() = name.lowercase()

    private fun component(context: Context) =
        ComponentName(context, "${MainActivity::class.java.`package`!!.name}.$alias")

    companion object {
        /** The manifest enables this one. */
        private val initial = LIGHT

        fun byId(id: String?): AppIcon? = entries.firstOrNull { it.id == id }

        fun current(context: Context): AppIcon {
            val packages = context.packageManager
            return entries.firstOrNull {
                packages.getComponentEnabledSetting(it.component(context)) ==
                    PackageManager.COMPONENT_ENABLED_STATE_ENABLED
            } ?: initial
        }

        /** Enables [icon] before disabling the rest, so one is always there. */
        fun choose(context: Context, icon: AppIcon) {
            val packages = context.packageManager
            for (each in listOf(icon) + entries.filter { it != icon }) {
                packages.setComponentEnabledSetting(
                    each.component(context),
                    if (each == icon) {
                        PackageManager.COMPONENT_ENABLED_STATE_ENABLED
                    } else {
                        PackageManager.COMPONENT_ENABLED_STATE_DISABLED
                    },
                    PackageManager.DONT_KILL_APP,
                )
            }
        }
    }
}
