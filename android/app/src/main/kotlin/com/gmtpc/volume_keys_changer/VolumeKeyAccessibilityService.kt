package com.gmtpc.volume_keys_changer

import android.accessibilityservice.AccessibilityService
import android.content.Context
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.os.SystemClock
import android.view.KeyEvent
import android.view.accessibility.AccessibilityEvent

class VolumeKeyAccessibilityService : AccessibilityService() {
    private val mainHandler = Handler(Looper.getMainLooper())
    private lateinit var configStore: ConfigStore
    private lateinit var powerManager: PowerManager
    private lateinit var executor: ActionExecutor
    private lateinit var stateMachine: KeyPressStateMachine

    private var pauseCountdownRunnable: Runnable? = null

    private val handlerScheduler = object : Scheduler {
        override fun schedule(delayMs: Long, task: Runnable): Cancellable {
            mainHandler.postDelayed(task, delayMs)
            return object : Cancellable {
                override fun cancel() {
                    mainHandler.removeCallbacks(task)
                }
            }
        }

        override fun nowMs(): Long = SystemClock.elapsedRealtime()
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        configStore = ConfigStore(this)
        powerManager = getSystemService(Context.POWER_SERVICE) as PowerManager
        stateMachine = KeyPressStateMachine(
            scheduler = handlerScheduler,
            onTrigger = { _, _, slotKey, actionId ->
                executor.execute(actionId, slotKey)
            },
        )
        executor = ActionExecutor(
            context = this,
            configStore = configStore,
            serviceProvider = { this },
            onPause10s = { startPauseCountdown(10) },
            onBypassWindow = { durationMs -> stateMachine.triggerTemporaryBypass(durationMs) },
        )
        instance = this
        ServiceStateBus.isAccessibilityConnected = true
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null) return
        if (!configStore.isBypassVolumeDialog()) {
            stateMachine.isVolumeDialogShowing = false
            return
        }
        val pkg = event.packageName?.toString().orEmpty()
        if (pkg.contains("systemui", ignoreCase = true)) {
            val cls = event.className?.toString().orEmpty()
            val text = event.text?.joinToString(" ").orEmpty()
            if (cls.contains("volume", ignoreCase = true) || text.contains("volume", ignoreCase = true)) {
                stateMachine.isVolumeDialogShowing = true
                stateMachine.triggerTemporaryBypass(3500L)
            }
        } else if (event.eventType == AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) {
            stateMachine.isVolumeDialogShowing = false
        }
    }

    override fun onKeyEvent(event: KeyEvent?): Boolean {
        if (event == null) return false
        val button = when (event.keyCode) {
            KeyEvent.KEYCODE_VOLUME_UP -> KeyButton.UP
            KeyEvent.KEYCODE_VOLUME_DOWN -> KeyButton.DOWN
            else -> return false
        }
        val isActionDown = event.action == KeyEvent.ACTION_DOWN
        val isActionUp = event.action == KeyEvent.ACTION_UP
        if (!isActionDown && !isActionUp) return false

        val config = configStore.loadEngineConfig()
        val isScreenOn = powerManager.isInteractive
        return stateMachine.onVolumeKeyEvent(
            button = button,
            isActionDown = isActionDown,
            repeatCount = event.repeatCount,
            isScreenOn = isScreenOn,
            config = config,
        )
    }

    private fun startPauseCountdown(seconds: Int) {
        pauseCountdownRunnable?.let { mainHandler.removeCallbacks(it) }
        stateMachine.pauseFor(seconds * 1000L)
        var remaining = seconds
        val runnable = object : Runnable {
            override fun run() {
                ServiceStateBus.emitPaused(remaining)
                if (remaining > 0) {
                    remaining -= 1
                    mainHandler.postDelayed(this, 1000L)
                }
            }
        }
        pauseCountdownRunnable = runnable
        mainHandler.post(runnable)
        val isVi = configStore.getLocale() == "vi"
        ServiceStateBus.emitInfo(
            "pause_10s",
            if (isVi) "Đã tạm tắt ứng dụng trong 10 giây." else "Paused app for 10 seconds.",
        )
    }

    override fun onInterrupt() {
        if (::stateMachine.isInitialized) {
            stateMachine.reset()
        }
    }

    override fun onUnbind(intent: android.content.Intent?): Boolean {
        cleanup()
        return super.onUnbind(intent)
    }

    override fun onDestroy() {
        cleanup()
        super.onDestroy()
    }

    private fun cleanup() {
        pauseCountdownRunnable?.let { mainHandler.removeCallbacks(it) }
        pauseCountdownRunnable = null
        if (::stateMachine.isInitialized) stateMachine.reset()
        if (::executor.isInitialized) executor.release()
        instance = null
        ServiceStateBus.isAccessibilityConnected = false
    }

    companion object {
        @Volatile
        var instance: VolumeKeyAccessibilityService? = null
            private set
    }
}
