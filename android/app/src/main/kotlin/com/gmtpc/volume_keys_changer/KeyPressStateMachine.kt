package com.gmtpc.volume_keys_changer

enum class KeyButton {
    UP,
    DOWN,
}

enum class TriggerType {
    SINGLE,
    LONG,
    DOUBLE,
    SCREEN_OFF,
}

data class ButtonRules(
    val single: String,
    val longPress: String,
    val doubleEnabled: Boolean,
    val doublePress: String,
    val screenOff: String,
)

data class EngineConfig(
    val serviceEnabled: Boolean,
    val bypassVolumeDialog: Boolean,
    val up: ButtonRules,
    val down: ButtonRules,
)

interface Cancellable {
    fun cancel()
}

interface Scheduler {
    fun schedule(delayMs: Long, task: Runnable): Cancellable
    fun nowMs(): Long
}

class KeyPressStateMachine(
    private val scheduler: Scheduler,
    private val onTrigger: (button: KeyButton, trigger: TriggerType, slotKey: String, actionId: String) -> Unit,
    private val longPressTimeoutMs: Long = 450L,
    private val doublePressTimeoutMs: Long = 280L,
) {
    private val longPressTasks = mutableMapOf<KeyButton, Cancellable>()
    private val pendingSingleTasks = mutableMapOf<KeyButton, Cancellable>()
    private val longPressFired = mutableMapOf<KeyButton, Boolean>()
    private val awaitingSecondTap = mutableMapOf<KeyButton, Boolean>()

    @Volatile
    var isVolumeDialogShowing: Boolean = false

    @Volatile
    var bypassUntilMs: Long = 0L

    @Volatile
    var pausedUntilMs: Long = 0L

    fun isPaused(): Boolean = scheduler.nowMs() < pausedUntilMs

    fun pauseFor(durationMs: Long) {
        pausedUntilMs = scheduler.nowMs() + durationMs
        reset()
    }

    fun triggerTemporaryBypass(durationMs: Long) {
        bypassUntilMs = scheduler.nowMs() + durationMs
    }

    fun reset() {
        longPressTasks.values.forEach { it.cancel() }
        longPressTasks.clear()
        pendingSingleTasks.values.forEach { it.cancel() }
        pendingSingleTasks.clear()
        longPressFired.clear()
        awaitingSecondTap.clear()
    }

    /**
     * Returns true if the KeyEvent should be consumed by the service, false to pass through.
     */
    fun onVolumeKeyEvent(
        button: KeyButton,
        isActionDown: Boolean,
        repeatCount: Int,
        isScreenOn: Boolean,
        config: EngineConfig,
    ): Boolean {
        if (!config.serviceEnabled) return false
        if (isPaused()) return false
        if (config.bypassVolumeDialog && (isVolumeDialogShowing || scheduler.nowMs() < bypassUntilMs)) {
            return false
        }

        val rules = if (button == KeyButton.UP) config.up else config.down

        if (!isScreenOn) {
            if (rules.screenOff == ConfigStore.ACTION_NO_ACTION) return false
            if (isActionDown && repeatCount == 0) {
                emit(button, TriggerType.SCREEN_OFF, rules.screenOff)
            }
            return true
        }

        // Zero-latency pass-through when key behaves strictly as default volume key.
        if (!rules.doubleEnabled &&
            rules.longPress == ConfigStore.ACTION_NO_ACTION &&
            isDefaultVolumeAction(button, rules.single)
        ) {
            return false
        }

        if (isActionDown) {
            if (repeatCount > 0) return true
            longPressFired[button] = false
            longPressTasks.remove(button)?.cancel()
            if (rules.longPress != ConfigStore.ACTION_NO_ACTION) {
                longPressTasks[button] = scheduler.schedule(longPressTimeoutMs) {
                    longPressTasks.remove(button)
                    longPressFired[button] = true
                    awaitingSecondTap[button] = false
                    pendingSingleTasks.remove(button)?.cancel()
                    emit(button, TriggerType.LONG, rules.longPress)
                }
            }
            return true
        }

        // ACTION_UP
        longPressTasks.remove(button)?.cancel()
        if (longPressFired[button] == true) {
            longPressFired[button] = false
            return true
        }

        if (!rules.doubleEnabled) {
            if (rules.single != ConfigStore.ACTION_NO_ACTION) {
                emit(button, TriggerType.SINGLE, rules.single)
            }
            return true
        }

        if (awaitingSecondTap[button] == true) {
            awaitingSecondTap[button] = false
            pendingSingleTasks.remove(button)?.cancel()
            if (rules.doublePress != ConfigStore.ACTION_NO_ACTION) {
                emit(button, TriggerType.DOUBLE, rules.doublePress)
            }
        } else {
            awaitingSecondTap[button] = true
            pendingSingleTasks.remove(button)?.cancel()
            pendingSingleTasks[button] = scheduler.schedule(doublePressTimeoutMs) {
                pendingSingleTasks.remove(button)
                awaitingSecondTap[button] = false
                if (rules.single != ConfigStore.ACTION_NO_ACTION) {
                    emit(button, TriggerType.SINGLE, rules.single)
                }
            }
        }
        return true
    }

    private fun emit(button: KeyButton, trigger: TriggerType, actionId: String) {
        val slotKey = slotKeyFor(button, trigger)
        onTrigger(button, trigger, slotKey, actionId)
    }

    companion object {
        fun slotKeyFor(button: KeyButton, trigger: TriggerType): String {
            val prefix = if (button == KeyButton.UP) "up" else "down"
            return when (trigger) {
                TriggerType.SINGLE -> "${prefix}Single"
                TriggerType.LONG -> "${prefix}Long"
                TriggerType.DOUBLE -> "${prefix}Double"
                TriggerType.SCREEN_OFF -> "${prefix}ScreenOff"
            }
        }

        private fun isDefaultVolumeAction(button: KeyButton, actionId: String): Boolean {
            return (button == KeyButton.UP && actionId == "volume_up") ||
                (button == KeyButton.DOWN && actionId == "volume_down")
        }
    }
}
