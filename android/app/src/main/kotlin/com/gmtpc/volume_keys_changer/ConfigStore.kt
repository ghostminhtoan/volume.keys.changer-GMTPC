package com.gmtpc.volume_keys_changer

import android.content.Context
import android.content.SharedPreferences

class ConfigStore(context: Context) {
    private val prefs: SharedPreferences =
        context.applicationContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    fun loadEngineConfig(): EngineConfig {
        return EngineConfig(
            serviceEnabled = prefs.getBoolean(KEY_SERVICE_ENABLED, false),
            bypassVolumeDialog = prefs.getBoolean(KEY_BYPASS_VOLUME_DIALOG, false),
            up = ButtonRules(
                single = prefs.getString(KEY_UP_SINGLE, DEFAULT_UP_SINGLE) ?: DEFAULT_UP_SINGLE,
                longPress = prefs.getString(KEY_UP_LONG, DEFAULT_UP_LONG) ?: DEFAULT_UP_LONG,
                doubleEnabled = prefs.getBoolean(KEY_UP_DOUBLE_ENABLED, false),
                doublePress = prefs.getString(KEY_UP_DOUBLE, DEFAULT_UP_DOUBLE) ?: DEFAULT_UP_DOUBLE,
                screenOff = prefs.getString(KEY_UP_SCREEN_OFF, ACTION_NO_ACTION) ?: ACTION_NO_ACTION,
            ),
            down = ButtonRules(
                single = prefs.getString(KEY_DOWN_SINGLE, DEFAULT_DOWN_SINGLE) ?: DEFAULT_DOWN_SINGLE,
                longPress = prefs.getString(KEY_DOWN_LONG, DEFAULT_DOWN_LONG) ?: DEFAULT_DOWN_LONG,
                doubleEnabled = prefs.getBoolean(KEY_DOWN_DOUBLE_ENABLED, false),
                doublePress = prefs.getString(KEY_DOWN_DOUBLE, DEFAULT_DOWN_DOUBLE) ?: DEFAULT_DOWN_DOUBLE,
                screenOff = prefs.getString(KEY_DOWN_SCREEN_OFF, ACTION_NO_ACTION) ?: ACTION_NO_ACTION,
            ),
        )
    }

    fun isServiceEnabled(): Boolean = prefs.getBoolean(KEY_SERVICE_ENABLED, false)
    fun isBypassVolumeDialog(): Boolean = prefs.getBoolean(KEY_BYPASS_VOLUME_DIALOG, false)
    fun isVibrateOnPress(): Boolean = prefs.getBoolean(KEY_VIBRATE_ON_PRESS, true)
    fun getVibrationIntensity(): Int = prefs.getInt(KEY_VIBRATION_INTENSITY, 100).coerceIn(0, 100)
    fun isScreenOffFallbackEnabled(): Boolean = prefs.getBoolean(KEY_SCREEN_OFF_FALLBACK, false)
    fun getLocale(): String = prefs.getString(KEY_LOCALE, "en") ?: "en"

    fun getSlotExtra(slotKey: String): String? =
        prefs.getString("extra_$slotKey", null)?.takeIf { it.isNotBlank() }

    fun getSlotExtraLabel(slotKey: String): String? =
        prefs.getString("extra_label_$slotKey", null)?.takeIf { it.isNotBlank() }

    fun toMap(): Map<String, Any?> {
        val extras = mutableMapOf<String, String>()
        val extraLabels = mutableMapOf<String, String>()
        for (slot in ALL_SLOTS) {
            getSlotExtra(slot)?.let { extras[slot] = it }
            getSlotExtraLabel(slot)?.let { extraLabels[slot] = it }
        }
        return mapOf(
            "serviceEnabled" to isServiceEnabled(),
            "bypassVolumeDialog" to isBypassVolumeDialog(),
            "screenOffFallbackEnabled" to isScreenOffFallbackEnabled(),
            "locale" to getLocale(),
            "vibrateOnPress" to isVibrateOnPress(),
            "vibrationIntensity" to getVibrationIntensity(),
            "upSingle" to (prefs.getString(KEY_UP_SINGLE, DEFAULT_UP_SINGLE) ?: DEFAULT_UP_SINGLE),
            "upLong" to (prefs.getString(KEY_UP_LONG, DEFAULT_UP_LONG) ?: DEFAULT_UP_LONG),
            "upDoubleEnabled" to prefs.getBoolean(KEY_UP_DOUBLE_ENABLED, false),
            "upDouble" to (prefs.getString(KEY_UP_DOUBLE, DEFAULT_UP_DOUBLE) ?: DEFAULT_UP_DOUBLE),
            "upScreenOff" to (prefs.getString(KEY_UP_SCREEN_OFF, ACTION_NO_ACTION) ?: ACTION_NO_ACTION),
            "downSingle" to (prefs.getString(KEY_DOWN_SINGLE, DEFAULT_DOWN_SINGLE) ?: DEFAULT_DOWN_SINGLE),
            "downLong" to (prefs.getString(KEY_DOWN_LONG, DEFAULT_DOWN_LONG) ?: DEFAULT_DOWN_LONG),
            "downDoubleEnabled" to prefs.getBoolean(KEY_DOWN_DOUBLE_ENABLED, false),
            "downDouble" to (prefs.getString(KEY_DOWN_DOUBLE, DEFAULT_DOWN_DOUBLE) ?: DEFAULT_DOWN_DOUBLE),
            "downScreenOff" to (prefs.getString(KEY_DOWN_SCREEN_OFF, ACTION_NO_ACTION) ?: ACTION_NO_ACTION),
            "extras" to extras,
            "extraLabels" to extraLabels,
        )
    }

    fun updateFromMap(map: Map<*, *>) {
        val editor = prefs.edit()
        (map["serviceEnabled"] as? Boolean)?.let { editor.putBoolean(KEY_SERVICE_ENABLED, it) }
        (map["bypassVolumeDialog"] as? Boolean)?.let { editor.putBoolean(KEY_BYPASS_VOLUME_DIALOG, it) }
        (map["screenOffFallbackEnabled"] as? Boolean)?.let { editor.putBoolean(KEY_SCREEN_OFF_FALLBACK, it) }
        (map["locale"] as? String)?.takeIf { it == "en" || it == "vi" }?.let { editor.putString(KEY_LOCALE, it) }
        (map["vibrateOnPress"] as? Boolean)?.let { editor.putBoolean(KEY_VIBRATE_ON_PRESS, it) }
        (map["vibrationIntensity"] as? Number)?.let { editor.putInt(KEY_VIBRATION_INTENSITY, it.toInt().coerceIn(0, 100)) }

        (map["upSingle"] as? String)?.let { editor.putString(KEY_UP_SINGLE, it) }
        (map["upLong"] as? String)?.let { editor.putString(KEY_UP_LONG, it) }
        (map["upDoubleEnabled"] as? Boolean)?.let { editor.putBoolean(KEY_UP_DOUBLE_ENABLED, it) }
        (map["upDouble"] as? String)?.let { editor.putString(KEY_UP_DOUBLE, it) }
        (map["upScreenOff"] as? String)?.let { editor.putString(KEY_UP_SCREEN_OFF, it) }

        (map["downSingle"] as? String)?.let { editor.putString(KEY_DOWN_SINGLE, it) }
        (map["downLong"] as? String)?.let { editor.putString(KEY_DOWN_LONG, it) }
        (map["downDoubleEnabled"] as? Boolean)?.let { editor.putBoolean(KEY_DOWN_DOUBLE_ENABLED, it) }
        (map["downDouble"] as? String)?.let { editor.putString(KEY_DOWN_DOUBLE, it) }
        (map["downScreenOff"] as? String)?.let { editor.putString(KEY_DOWN_SCREEN_OFF, it) }

        val extras = map["extras"] as? Map<*, *>
        val extraLabels = map["extraLabels"] as? Map<*, *>
        if (extras != null) {
            for (slot in ALL_SLOTS) {
                val value = extras[slot] as? String
                if (value.isNullOrBlank()) {
                    editor.remove("extra_$slot")
                } else {
                    editor.putString("extra_$slot", value)
                }
            }
        }
        if (extraLabels != null) {
            for (slot in ALL_SLOTS) {
                val value = extraLabels[slot] as? String
                if (value.isNullOrBlank()) {
                    editor.remove("extra_label_$slot")
                } else {
                    editor.putString("extra_label_$slot", value)
                }
            }
        }
        editor.apply()
    }

    fun resetToDefault() {
        val currentLocale = getLocale()
        val currentEnabled = isServiceEnabled()
        val editor = prefs.edit().clear()
        editor.putString(KEY_LOCALE, currentLocale)
        editor.putBoolean(KEY_SERVICE_ENABLED, currentEnabled)
        editor.putBoolean(KEY_BYPASS_VOLUME_DIALOG, false)
        editor.putBoolean(KEY_SCREEN_OFF_FALLBACK, false)
        editor.putBoolean(KEY_VIBRATE_ON_PRESS, true)
        editor.putInt(KEY_VIBRATION_INTENSITY, 100)
        editor.putString(KEY_UP_SINGLE, DEFAULT_UP_SINGLE)
        editor.putString(KEY_UP_LONG, DEFAULT_UP_LONG)
        editor.putBoolean(KEY_UP_DOUBLE_ENABLED, false)
        editor.putString(KEY_UP_DOUBLE, DEFAULT_UP_DOUBLE)
        editor.putString(KEY_UP_SCREEN_OFF, ACTION_NO_ACTION)
        editor.putString(KEY_DOWN_SINGLE, DEFAULT_DOWN_SINGLE)
        editor.putString(KEY_DOWN_LONG, DEFAULT_DOWN_LONG)
        editor.putBoolean(KEY_DOWN_DOUBLE_ENABLED, false)
        editor.putString(KEY_DOWN_DOUBLE, DEFAULT_DOWN_DOUBLE)
        editor.putString(KEY_DOWN_SCREEN_OFF, ACTION_NO_ACTION)
        editor.apply()
    }

    companion object {
        const val PREFS_NAME = "volume_keys_changer_prefs"
        const val ACTION_NO_ACTION = "no_action"
        const val DEFAULT_UP_SINGLE = "volume_up"
        const val DEFAULT_UP_LONG = "lock_screen"
        const val DEFAULT_UP_DOUBLE = "power_menu"
        const val DEFAULT_DOWN_SINGLE = "volume_down"
        const val DEFAULT_DOWN_LONG = "take_screenshot"
        const val DEFAULT_DOWN_DOUBLE = "power_menu"

        private const val KEY_SERVICE_ENABLED = "service_enabled"
        private const val KEY_BYPASS_VOLUME_DIALOG = "bypass_volume_dialog"
        private const val KEY_SCREEN_OFF_FALLBACK = "screen_off_fallback_enabled"
        private const val KEY_LOCALE = "locale"
        private const val KEY_VIBRATE_ON_PRESS = "vibrate_on_press"
        private const val KEY_VIBRATION_INTENSITY = "vibration_intensity"

        private const val KEY_UP_SINGLE = "up_single"
        private const val KEY_UP_LONG = "up_long"
        private const val KEY_UP_DOUBLE_ENABLED = "up_double_enabled"
        private const val KEY_UP_DOUBLE = "up_double"
        private const val KEY_UP_SCREEN_OFF = "up_screen_off"

        private const val KEY_DOWN_SINGLE = "down_single"
        private const val KEY_DOWN_LONG = "down_long"
        private const val KEY_DOWN_DOUBLE_ENABLED = "down_double_enabled"
        private const val KEY_DOWN_DOUBLE = "down_double"
        private const val KEY_DOWN_SCREEN_OFF = "down_screen_off"

        val ALL_SLOTS = listOf(
            "upSingle",
            "upLong",
            "upDouble",
            "upScreenOff",
            "downSingle",
            "downLong",
            "downDouble",
            "downScreenOff",
        )
    }
}
