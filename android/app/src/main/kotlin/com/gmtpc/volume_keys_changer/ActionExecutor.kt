package com.gmtpc.volume_keys_changer

import android.accessibilityservice.AccessibilityService
import android.app.NotificationManager
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothManager
import android.content.Context
import android.content.Intent
import android.hardware.camera2.CameraCharacteristics
import android.hardware.camera2.CameraManager
import android.media.AudioManager
import android.net.Uri
import android.net.wifi.WifiManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import android.provider.MediaStore
import android.provider.Settings
import android.view.KeyEvent
import android.view.Surface
import android.view.accessibility.AccessibilityNodeInfo

class ActionExecutor(
    private val context: Context,
    private val configStore: ConfigStore,
    private val serviceProvider: () -> AccessibilityService?,
    private val onPause10s: () -> Unit,
    private val onBypassWindow: (Long) -> Unit,
) {
    private val mainHandler = Handler(Looper.getMainLooper())
    private val audioManager = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
    private val cameraManager = context.getSystemService(Context.CAMERA_SERVICE) as CameraManager
    private val notificationManager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

    @Volatile
    private var torchEnabled: Boolean = false
    private var torchCameraId: String? = null
    private var torchCallbackRegistered = false

    private val torchCallback = object : CameraManager.TorchCallback() {
        override fun onTorchModeChanged(cameraId: String, enabled: Boolean) {
            if (cameraId == torchCameraId) {
                torchEnabled = enabled
            }
        }
    }

    init {
        registerTorchCallback()
    }

    private fun registerTorchCallback() {
        if (torchCallbackRegistered) return
        try {
            torchCameraId = cameraManager.cameraIdList.firstOrNull { id ->
                val chars = cameraManager.getCameraCharacteristics(id)
                chars.get(CameraCharacteristics.FLASH_INFO_AVAILABLE) == true &&
                    chars.get(CameraCharacteristics.LENS_FACING) == CameraCharacteristics.LENS_FACING_BACK
            } ?: cameraManager.cameraIdList.firstOrNull { id ->
                cameraManager.getCameraCharacteristics(id)
                    .get(CameraCharacteristics.FLASH_INFO_AVAILABLE) == true
            }
            cameraManager.registerTorchCallback(torchCallback, mainHandler)
            torchCallbackRegistered = true
        } catch (_: Exception) {
            // Device may lack camera/flash.
        }
    }

    fun release() {
        if (torchCallbackRegistered) {
            try {
                cameraManager.unregisterTorchCallback(torchCallback)
            } catch (_: Exception) {
            }
            torchCallbackRegistered = false
        }
    }

    fun vibrateIfEnabled(overrideIntensity: Int? = null, force: Boolean = false) {
        if (!force && !configStore.isVibrateOnPress()) return
        val intensity = (overrideIntensity ?: configStore.getVibrationIntensity()).coerceIn(0, 100)
        if (intensity <= 0) return

        val vibrator = getVibrator() ?: return
        if (!vibrator.hasVibrator()) return

        val amplitude = ((intensity / 100.0) * 255).toInt().coerceIn(1, 255)
        val durationMs = if (vibrator.hasAmplitudeControl()) {
            28L
        } else {
            (10L + (intensity * 0.45f).toLong()).coerceIn(10L, 60L)
        }
        try {
            val effect = if (vibrator.hasAmplitudeControl()) {
                VibrationEffect.createOneShot(durationMs, amplitude)
            } else {
                VibrationEffect.createOneShot(durationMs, VibrationEffect.DEFAULT_AMPLITUDE)
            }
            vibrator.vibrate(effect)
        } catch (_: Exception) {
        }
    }

    private fun getVibrator(): Vibrator? {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val manager = context.getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as? VibratorManager
            manager?.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            context.getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
        }
    }

    fun execute(actionId: String, slotKey: String) {
        if (actionId == ConfigStore.ACTION_NO_ACTION) return
        vibrateIfEnabled()

        val service = serviceProvider()
        val isVi = configStore.getLocale() == "vi"

        when (actionId) {
            // Actions (14)
            "back" -> performGlobal(service, AccessibilityService.GLOBAL_ACTION_BACK)
            "home" -> performGlobal(service, AccessibilityService.GLOBAL_ACTION_HOME)
            "recents" -> performGlobal(service, AccessibilityService.GLOBAL_ACTION_RECENTS)
            "launch_camera" -> launchIntent(Intent(MediaStore.INTENT_ACTION_STILL_IMAGE_CAMERA))
            "lock_screen" -> {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                    performGlobal(service, AccessibilityService.GLOBAL_ACTION_LOCK_SCREEN)
                } else {
                    emitMessage(isVi, "Khóa màn hình yêu cầu Android 9+.", "Lock screen requires Android 9+.")
                }
            }
            "take_screenshot" -> {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                    performGlobal(service, AccessibilityService.GLOBAL_ACTION_TAKE_SCREENSHOT)
                } else {
                    emitMessage(isVi, "Chụp màn hình yêu cầu Android 9+.", "Take screenshot requires Android 9+.")
                }
            }
            "launch_settings" -> launchIntent(Intent(Settings.ACTION_SETTINGS))
            "split_screen" -> performGlobal(service, AccessibilityService.GLOBAL_ACTION_TOGGLE_SPLIT_SCREEN)
            "voice_command" -> launchIntent(Intent(Intent.ACTION_VOICE_COMMAND))
            "power_menu" -> performGlobal(service, AccessibilityService.GLOBAL_ACTION_POWER_DIALOG)
            "web_search" -> launchIntent(Intent(Intent.ACTION_WEB_SEARCH))
            "launch_dialer" -> launchIntent(Intent(Intent.ACTION_DIAL))
            "launch_web_browser" -> launchIntent(Intent(Intent.ACTION_VIEW, Uri.parse("https://www.google.com")))

            // System (19)
            "toggle_wifi" -> toggleWifi(isVi)
            "toggle_bluetooth" -> toggleBluetooth(isVi)
            "toggle_dnd" -> toggleDnd(isVi)
            "toggle_flashlight" -> toggleFlashlight(isVi)
            "toggle_auto_rotate" -> toggleAutoRotate(isVi)
            "toggle_portrait_landscape_right" -> toggleOrientation(Surface.ROTATION_90, isVi)
            "toggle_portrait_landscape_left" -> toggleOrientation(Surface.ROTATION_270, isVi)
            "toggle_auto_brightness" -> toggleAutoBrightness(isVi)
            "brightness_inc" -> adjustBrightness(25, isVi)
            "brightness_inc_2x" -> adjustBrightness(50, isVi)
            "brightness_dec" -> adjustBrightness(-25, isVi)
            "brightness_dec_2x" -> adjustBrightness(-50, isVi)
            "brightness_0" -> setBrightnessPercent(0, isVi)
            "brightness_25" -> setBrightnessPercent(25, isVi)
            "brightness_50" -> setBrightnessPercent(50, isVi)
            "brightness_75" -> setBrightnessPercent(75, isVi)
            "brightness_100" -> setBrightnessPercent(100, isVi)
            "toggle_notification_panel" -> performGlobal(service, AccessibilityService.GLOBAL_ACTION_NOTIFICATIONS)
            "toggle_quick_settings_panel" -> performGlobal(service, AccessibilityService.GLOBAL_ACTION_QUICK_SETTINGS)

            // Media (6)
            "open_volume_control" -> {
                onBypassWindow(3500L)
                audioManager.adjustSuggestedStreamVolume(
                    AudioManager.ADJUST_SAME,
                    AudioManager.USE_DEFAULT_STREAM_TYPE,
                    AudioManager.FLAG_SHOW_UI,
                )
            }
            "volume_up" -> {
                onBypassWindow(3000L)
                audioManager.adjustSuggestedStreamVolume(
                    AudioManager.ADJUST_RAISE,
                    AudioManager.USE_DEFAULT_STREAM_TYPE,
                    AudioManager.FLAG_SHOW_UI,
                )
            }
            "volume_down" -> {
                onBypassWindow(3000L)
                audioManager.adjustSuggestedStreamVolume(
                    AudioManager.ADJUST_LOWER,
                    AudioManager.USE_DEFAULT_STREAM_TYPE,
                    AudioManager.FLAG_SHOW_UI,
                )
            }
            "next_track" -> dispatchMediaKey(KeyEvent.KEYCODE_MEDIA_NEXT)
            "previous_track" -> dispatchMediaKey(KeyEvent.KEYCODE_MEDIA_PREVIOUS)
            "toggle_play_pause" -> dispatchMediaKey(KeyEvent.KEYCODE_MEDIA_PLAY_PAUSE)

            // Application (4)
            "launch_this_app" -> {
                val launch = context.packageManager.getLaunchIntentForPackage(context.packageName)
                if (launch != null) launchIntent(launch)
            }
            "launch_other_app" -> {
                val pkg = configStore.getSlotExtra(slotKey)
                val launch = pkg?.let { context.packageManager.getLaunchIntentForPackage(it) }
                if (launch != null) {
                    launchIntent(launch)
                } else {
                    emitMessage(isVi, "Chưa chọn ứng dụng cho nút này.", "No app selected for this trigger.")
                }
            }
            "shortcut" -> {
                val uri = configStore.getSlotExtra(slotKey)
                if (!uri.isNullOrBlank()) {
                    try {
                        val intent = Intent.parseUri(uri, Intent.URI_INTENT_SCHEME)
                        launchIntent(intent)
                    } catch (_: Exception) {
                        emitMessage(isVi, "Không thể mở lối tắt đã chọn.", "Unable to launch the selected shortcut.")
                    }
                } else {
                    emitMessage(isVi, "Chưa chọn lối tắt cho nút này.", "No shortcut selected for this trigger.")
                }
            }
            "pause_10s" -> onPause10s()

            // Navigation (5) — Best-effort Accessibility fallback (No-Root Option A)
            "dpad_up" -> performDpadFallback(service, AccessibilityNodeInfo.ACTION_SCROLL_BACKWARD, isVi)
            "dpad_down" -> performDpadFallback(service, AccessibilityNodeInfo.ACTION_SCROLL_FORWARD, isVi)
            "dpad_left" -> performDpadFallback(service, AccessibilityNodeInfo.ACTION_PREVIOUS_HTML_ELEMENT, isVi)
            "dpad_right" -> performDpadFallback(service, AccessibilityNodeInfo.ACTION_NEXT_HTML_ELEMENT, isVi)
            "dpad_center" -> performDpadCenter(service, isVi)
        }
    }

    private fun performGlobal(service: AccessibilityService?, action: Int) {
        service?.performGlobalAction(action)
    }

    private fun launchIntent(intent: Intent) {
        try {
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            context.startActivity(intent)
        } catch (_: Exception) {
            val isVi = configStore.getLocale() == "vi"
            emitMessage(isVi, "Không tìm thấy ứng dụng phù hợp.", "No matching app found for this action.")
        }
    }

    private fun toggleWifi(isVi: Boolean) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            launchIntent(Intent(Settings.Panel.ACTION_INTERNET_CONNECTIVITY))
            emitMessage(isVi, "Android 10+ mở bảng điều khiển Internet nhanh.", "Android 10+ opens the Internet quick panel.")
            return
        }
        try {
            @Suppress("DEPRECATION")
            val wifiManager = context.applicationContext.getSystemService(Context.WIFI_SERVICE) as WifiManager
            @Suppress("DEPRECATION")
            wifiManager.isWifiEnabled = !wifiManager.isWifiEnabled
        } catch (_: Exception) {
            launchIntent(Intent(Settings.ACTION_WIFI_SETTINGS))
        }
    }

    private fun toggleBluetooth(isVi: Boolean) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            launchIntent(Intent(Settings.ACTION_BLUETOOTH_SETTINGS))
            emitMessage(isVi, "Android 12+ mở cài đặt Bluetooth.", "Android 12+ opens Bluetooth settings.")
            return
        }
        try {
            val manager = context.getSystemService(Context.BLUETOOTH_SERVICE) as? BluetoothManager
            val adapter: BluetoothAdapter? = manager?.adapter
            if (adapter == null) {
                emitMessage(isVi, "Thiết bị không hỗ trợ Bluetooth.", "Bluetooth is unavailable on this device.")
                return
            }
            @Suppress("DEPRECATION")
            if (adapter.isEnabled) adapter.disable() else adapter.enable()
        } catch (_: Exception) {
            launchIntent(Intent(Settings.ACTION_BLUETOOTH_SETTINGS))
        }
    }

    private fun toggleDnd(isVi: Boolean) {
        if (!notificationManager.isNotificationPolicyAccessGranted) {
            val intent = Intent(Settings.ACTION_NOTIFICATION_POLICY_ACCESS_SETTINGS)
            launchIntent(intent)
            emitMessage(isVi, "Vui lòng cấp quyền Không làm phiền (DND).", "Please grant Do Not Disturb access.")
            return
        }
        val current = notificationManager.currentInterruptionFilter
        val next = if (current == NotificationManager.INTERRUPTION_FILTER_ALL) {
            NotificationManager.INTERRUPTION_FILTER_PRIORITY
        } else {
            NotificationManager.INTERRUPTION_FILTER_ALL
        }
        notificationManager.setInterruptionFilter(next)
    }

    private fun toggleFlashlight(isVi: Boolean) {
        val camId = torchCameraId
        if (camId == null) {
            emitMessage(isVi, "Thiết bị không có đèn flash.", "No flashlight available on this device.")
            return
        }
        try {
            cameraManager.setTorchMode(camId, !torchEnabled)
            torchEnabled = !torchEnabled
        } catch (_: Exception) {
            emitMessage(isVi, "Không thể bật/tắt đèn pin.", "Unable to toggle flashlight.")
        }
    }

    private fun ensureWriteSettings(isVi: Boolean): Boolean {
        if (Settings.System.canWrite(context)) return true
        val intent = Intent(
            Settings.ACTION_MANAGE_WRITE_SETTINGS,
            Uri.parse("package:${context.packageName}"),
        )
        launchIntent(intent)
        emitMessage(isVi, "Vui lòng cấp quyền Sửa đổi cài đặt hệ thống.", "Please grant Modify system settings permission.")
        return false
    }

    private fun toggleAutoRotate(isVi: Boolean) {
        if (!ensureWriteSettings(isVi)) return
        val current = Settings.System.getInt(context.contentResolver, Settings.System.ACCELEROMETER_ROTATION, 0)
        Settings.System.putInt(
            context.contentResolver,
            Settings.System.ACCELEROMETER_ROTATION,
            if (current == 1) 0 else 1,
        )
    }

    private fun toggleOrientation(landscapeRotation: Int, isVi: Boolean) {
        if (!ensureWriteSettings(isVi)) return
        Settings.System.putInt(context.contentResolver, Settings.System.ACCELEROMETER_ROTATION, 0)
        val current = Settings.System.getInt(context.contentResolver, Settings.System.USER_ROTATION, Surface.ROTATION_0)
        val next = if (current == landscapeRotation) Surface.ROTATION_0 else landscapeRotation
        Settings.System.putInt(context.contentResolver, Settings.System.USER_ROTATION, next)
    }

    private fun toggleAutoBrightness(isVi: Boolean) {
        if (!ensureWriteSettings(isVi)) return
        val current = Settings.System.getInt(
            context.contentResolver,
            Settings.System.SCREEN_BRIGHTNESS_MODE,
            Settings.System.SCREEN_BRIGHTNESS_MODE_MANUAL,
        )
        val next = if (current == Settings.System.SCREEN_BRIGHTNESS_MODE_AUTOMATIC) {
            Settings.System.SCREEN_BRIGHTNESS_MODE_MANUAL
        } else {
            Settings.System.SCREEN_BRIGHTNESS_MODE_AUTOMATIC
        }
        Settings.System.putInt(context.contentResolver, Settings.System.SCREEN_BRIGHTNESS_MODE, next)
    }

    private fun adjustBrightness(delta: Int, isVi: Boolean) {
        if (!ensureWriteSettings(isVi)) return
        Settings.System.putInt(
            context.contentResolver,
            Settings.System.SCREEN_BRIGHTNESS_MODE,
            Settings.System.SCREEN_BRIGHTNESS_MODE_MANUAL,
        )
        val current = Settings.System.getInt(context.contentResolver, Settings.System.SCREEN_BRIGHTNESS, 128)
        val target = (current + delta).coerceIn(0, 255)
        Settings.System.putInt(context.contentResolver, Settings.System.SCREEN_BRIGHTNESS, target)
    }

    private fun setBrightnessPercent(percent: Int, isVi: Boolean) {
        if (!ensureWriteSettings(isVi)) return
        Settings.System.putInt(
            context.contentResolver,
            Settings.System.SCREEN_BRIGHTNESS_MODE,
            Settings.System.SCREEN_BRIGHTNESS_MODE_MANUAL,
        )
        val target = ((percent / 100.0) * 255).toInt().coerceIn(0, 255)
        Settings.System.putInt(context.contentResolver, Settings.System.SCREEN_BRIGHTNESS, target)
    }

    private fun dispatchMediaKey(keyCode: Int) {
        audioManager.dispatchMediaKeyEvent(KeyEvent(KeyEvent.ACTION_DOWN, keyCode))
        audioManager.dispatchMediaKeyEvent(KeyEvent(KeyEvent.ACTION_UP, keyCode))
    }

    private fun performDpadFallback(service: AccessibilityService?, nodeAction: Int, isVi: Boolean) {
        val root = service?.rootInActiveWindow
        if (root == null) {
            emitMessage(isVi, "D-Pad chỉ hỗ trợ giới hạn khi không Root.", "D-Pad has limited support without Root.")
            return
        }
        val target = root.findFocus(AccessibilityNodeInfo.FOCUS_INPUT)
            ?: root.findFocus(AccessibilityNodeInfo.FOCUS_ACCESSIBILITY)
            ?: findScrollableNode(root)
        val performed = target?.performAction(nodeAction) == true
        if (!performed) {
            emitMessage(isVi, "Màn hình hiện tại không hỗ trợ điều hướng D-Pad.", "Current screen does not support D-Pad fallback.")
        }
    }

    private fun performDpadCenter(service: AccessibilityService?, isVi: Boolean) {
        val root = service?.rootInActiveWindow
        if (root == null) {
            emitMessage(isVi, "D-Pad OK chỉ hỗ trợ giới hạn khi không Root.", "D-Pad OK has limited support without Root.")
            return
        }
        val target = root.findFocus(AccessibilityNodeInfo.FOCUS_INPUT)
            ?: root.findFocus(AccessibilityNodeInfo.FOCUS_ACCESSIBILITY)
        val performed = target?.performAction(AccessibilityNodeInfo.ACTION_CLICK) == true
        if (!performed) {
            emitMessage(isVi, "Không có phần tử nào đang được chọn.", "No focused element available to click.")
        }
    }

    private fun findScrollableNode(root: AccessibilityNodeInfo): AccessibilityNodeInfo? {
        if (root.isScrollable) return root
        for (i in 0 until root.childCount) {
            val child = root.getChild(i) ?: continue
            val found = findScrollableNode(child)
            if (found != null) return found
        }
        return null
    }

    private fun emitMessage(isVi: Boolean, viText: String, enText: String) {
        ServiceStateBus.emitInfo("action_notice", if (isVi) viText else enText)
    }
}
