package com.gmtpc.volume_keys_changer

import android.app.Activity
import android.app.NotificationManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import android.text.TextUtils
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val ioExecutor = Executors.newSingleThreadExecutor()
    private lateinit var configStore: ConfigStore
    private lateinit var previewExecutor: ActionExecutor
    private var pendingShortcutResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        configStore = ConfigStore(this)
        previewExecutor = ActionExecutor(
            context = this,
            configStore = configStore,
            serviceProvider = { VolumeKeyAccessibilityService.instance },
            onPause10s = {},
            onBypassWindow = {},
        )

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    ServiceStateBus.setSink(events)
                    events?.success(
                        mapOf(
                            "type" to "accessibility",
                            "connected" to isAccessibilityEnabledInSettings(),
                        ),
                    )
                }

                override fun onCancel(arguments: Any?) {
                    ServiceStateBus.setSink(null)
                }
            })

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getConfig" -> result.success(configStore.toMap())
                    "saveConfig" -> {
                        val args = call.arguments as? Map<*, *>
                        if (args == null) {
                            result.error("INVALID_ARGS", "Expected config map", null)
                            return@setMethodCallHandler
                        }
                        configStore.updateFromMap(args)
                        ScreenOffVolumeService.sync(this, configStore)
                        result.success(configStore.toMap())
                    }
                    "resetConfig" -> {
                        configStore.resetToDefault()
                        ScreenOffVolumeService.sync(this, configStore)
                        result.success(configStore.toMap())
                    }
                    "getPermissions" -> result.success(getPermissionStatus())
                    "openPermission" -> {
                        val type = call.argument<String>("type").orEmpty()
                        openPermissionSettings(type)
                        result.success(true)
                    }
                    "testVibration" -> {
                        val intensity = call.argument<Int>("intensity") ?: configStore.getVibrationIntensity()
                        previewExecutor.vibrateIfEnabled(overrideIntensity = intensity, force = true)
                        result.success(true)
                    }
                    "getInstalledApps" -> {
                        ioExecutor.execute {
                            try {
                                val apps = AppShortcutHelper.getInstalledApps(this)
                                runOnUiThread { result.success(apps) }
                            } catch (e: Exception) {
                                runOnUiThread { result.error("APP_LIST_ERROR", e.message, null) }
                            }
                        }
                    }
                    "pickShortcut" -> {
                        if (pendingShortcutResult != null) {
                            pendingShortcutResult?.success(null)
                            pendingShortcutResult = null
                        }
                        pendingShortcutResult = result
                        try {
                            val picker = Intent(Intent.ACTION_CREATE_SHORTCUT)
                            @Suppress("DEPRECATION")
                            startActivityForResult(
                                Intent.createChooser(picker, getString(R.string.app_name)),
                                REQUEST_PICK_SHORTCUT,
                            )
                        } catch (e: Exception) {
                            pendingShortcutResult = null
                            result.error("SHORTCUT_PICKER_ERROR", e.message, null)
                        }
                    }
                    "getCacheDir" -> result.success(cacheDir.absolutePath)
                    "installApk" -> {
                        val path = call.argument<String>("path")
                        if (path.isNullOrBlank()) {
                            result.success("Invalid APK path")
                            return@setMethodCallHandler
                        }
                        result.success(installApk(path))
                    }
                    else -> result.notImplemented()
                }
            }
    }

    @Suppress("DEPRECATION")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == REQUEST_PICK_SHORTCUT) {
            val callback = pendingShortcutResult
            pendingShortcutResult = null
            if (resultCode == Activity.RESULT_OK && data != null) {
                val shortcutIntent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    data.getParcelableExtra(Intent.EXTRA_SHORTCUT_INTENT, Intent::class.java)
                } else {
                    data.getParcelableExtra(Intent.EXTRA_SHORTCUT_INTENT)
                }
                val label = data.getStringExtra(Intent.EXTRA_SHORTCUT_NAME) ?: "Shortcut"
                val uri = shortcutIntent?.toUri(Intent.URI_INTENT_SCHEME)
                if (!uri.isNullOrBlank()) {
                    callback?.success(mapOf("uri" to uri, "label" to label))
                    return
                }
            }
            callback?.success(null)
        }
    }

    private fun getPermissionStatus(): Map<String, Boolean> {
        val nm = getSystemService(Context.NOTIFICATION_SERVICE)
        val notificationManager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val pm = getSystemService(Context.POWER_SERVICE) as PowerManager
        val hasNotifications = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            checkSelfPermission(android.Manifest.permission.POST_NOTIFICATIONS) ==
                android.content.pm.PackageManager.PERMISSION_GRANTED
        } else {
            nm != null
        }
        return mapOf(
            "accessibility" to isAccessibilityEnabledInSettings(),
            "accessibilityConnected" to (ServiceStateBus.isAccessibilityConnected || VolumeKeyAccessibilityService.instance != null),
            "writeSettings" to Settings.System.canWrite(this),
            "dnd" to notificationManager.isNotificationPolicyAccessGranted,
            "battery" to pm.isIgnoringBatteryOptimizations(packageName),
            "notifications" to hasNotifications,
        )
    }

    private fun isAccessibilityEnabledInSettings(): Boolean {
        val expected = ComponentName(this, VolumeKeyAccessibilityService::class.java).flattenToString()
        val enabledServices = Settings.Secure.getString(
            contentResolver,
            Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES,
        ) ?: return false
        val splitter = TextUtils.SimpleStringSplitter(':')
        splitter.setString(enabledServices)
        while (splitter.hasNext()) {
            if (splitter.next().equals(expected, ignoreCase = true)) {
                return true
            }
        }
        return false
    }

    private fun openPermissionSettings(type: String) {
        try {
            val intent = when (type) {
                "accessibility" -> Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)
                "writeSettings" -> Intent(
                    Settings.ACTION_MANAGE_WRITE_SETTINGS,
                    Uri.parse("package:$packageName"),
                )
                "dnd" -> Intent(Settings.ACTION_NOTIFICATION_POLICY_ACCESS_SETTINGS)
                "battery" -> Intent(
                    Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS,
                    Uri.parse("package:$packageName"),
                )
                "notifications" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                        requestPermissions(arrayOf(android.Manifest.permission.POST_NOTIFICATIONS), REQUEST_NOTIFICATIONS)
                        return
                    }
                    Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
                        putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                    }
                }
                else -> Intent(Settings.ACTION_SETTINGS)
            }
            startActivity(intent)
        } catch (_: Exception) {
            try {
                startActivity(Intent(Settings.ACTION_SETTINGS))
            } catch (_: Exception) {
            }
        }
    }

    private fun installApk(path: String): String {
        return try {
            val file = File(path)
            if (!file.exists()) return "APK file not found"
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && !packageManager.canRequestPackageInstalls()) {
                val settingsIntent = Intent(
                    Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                    Uri.parse("package:$packageName"),
                )
                settingsIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                startActivity(settingsIntent)
                return "NEEDS_PERMISSION"
            }
            val uri = FileProvider.getUriForFile(this, "$packageName.fileprovider", file)
            val intent = Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(uri, "application/vnd.android.package-archive")
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(intent)
            "OK"
        } catch (e: Exception) {
            e.message ?: "Failed to launch installer"
        }
    }

    override fun onDestroy() {
        ioExecutor.shutdown()
        if (::previewExecutor.isInitialized) previewExecutor.release()
        super.onDestroy()
    }

    companion object {
        private const val METHOD_CHANNEL = "com.gmtpc.volume_keys_changer/methods"
        private const val EVENT_CHANNEL = "com.gmtpc.volume_keys_changer/events"
        private const val REQUEST_PICK_SHORTCUT = 2041
        private const val REQUEST_NOTIFICATIONS = 2042
    }
}
