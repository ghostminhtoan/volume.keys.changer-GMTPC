package com.gmtpc.volume_keys_changer

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class KeyPressStateMachineTest {

    private class FakeScheduler : Scheduler {
        private var time = 0L
        private val tasks = mutableListOf<ScheduledTask>()

        data class ScheduledTask(val runAt: Long, val task: Runnable, var cancelled: Boolean = false)

        override fun schedule(delayMs: Long, task: Runnable): Cancellable {
            val item = ScheduledTask(time + delayMs, task)
            tasks.add(item)
            return object : Cancellable {
                override fun cancel() {
                    item.cancelled = true
                }
            }
        }

        override fun nowMs(): Long = time

        fun advanceBy(ms: Long) {
            time += ms
            val ready = tasks.filter { !it.cancelled && it.runAt <= time }.sortedBy { it.runAt }
            for (t in ready) {
                if (!t.cancelled) {
                    t.cancelled = true
                    t.task.run()
                }
            }
            tasks.removeAll { it.cancelled }
        }
    }

    private fun baseConfig(
        serviceEnabled: Boolean = true,
        bypass: Boolean = false,
        up: ButtonRules = ButtonRules("volume_up", "lock_screen", false, "power_menu", "no_action"),
        down: ButtonRules = ButtonRules("volume_down", "take_screenshot", false, "power_menu", "no_action"),
    ) = EngineConfig(serviceEnabled, bypass, up, down)

    @Test
    fun disabledServicePassesThrough() {
        val scheduler = FakeScheduler()
        val fired = mutableListOf<String>()
        val sm = KeyPressStateMachine(scheduler, { _, _, _, a -> fired.add(a) })
        val consumed = sm.onVolumeKeyEvent(KeyButton.UP, true, 0, true, baseConfig(serviceEnabled = false))
        assertFalse(consumed)
        assertTrue(fired.isEmpty())
    }

    @Test
    fun defaultSingleOnlyPassesThroughImmediately() {
        val scheduler = FakeScheduler()
        val fired = mutableListOf<String>()
        val sm = KeyPressStateMachine(scheduler, { _, _, _, a -> fired.add(a) })
        val cfg = baseConfig(
            up = ButtonRules("volume_up", "no_action", false, "power_menu", "no_action"),
        )
        assertFalse(sm.onVolumeKeyEvent(KeyButton.UP, true, 0, true, cfg))
        assertTrue(fired.isEmpty())
    }

    @Test
    fun singlePressFiresOnReleaseWithoutDoublePress() {
        val scheduler = FakeScheduler()
        val fired = mutableListOf<Pair<TriggerType, String>>()
        val sm = KeyPressStateMachine(scheduler, { _, t, _, a -> fired.add(t to a) })
        val cfg = baseConfig()

        assertTrue(sm.onVolumeKeyEvent(KeyButton.UP, true, 0, true, cfg))
        scheduler.advanceBy(120)
        assertTrue(sm.onVolumeKeyEvent(KeyButton.UP, false, 0, true, cfg))

        assertEquals(listOf(TriggerType.SINGLE to "volume_up"), fired)
    }

    @Test
    fun longPressFiresAndSuppressesSingle() {
        val scheduler = FakeScheduler()
        val fired = mutableListOf<Pair<TriggerType, String>>()
        val sm = KeyPressStateMachine(scheduler, { _, t, _, a -> fired.add(t to a) })
        val cfg = baseConfig()

        assertTrue(sm.onVolumeKeyEvent(KeyButton.UP, true, 0, true, cfg))
        scheduler.advanceBy(500)
        assertTrue(sm.onVolumeKeyEvent(KeyButton.UP, false, 0, true, cfg))

        assertEquals(listOf(TriggerType.LONG to "lock_screen"), fired)
    }

    @Test
    fun doublePressCancelsPendingSingle() {
        val scheduler = FakeScheduler()
        val fired = mutableListOf<Pair<TriggerType, String>>()
        val sm = KeyPressStateMachine(scheduler, { _, t, _, a -> fired.add(t to a) })
        val cfg = baseConfig(
            up = ButtonRules("volume_up", "lock_screen", true, "power_menu", "no_action"),
        )

        sm.onVolumeKeyEvent(KeyButton.UP, true, 0, true, cfg)
        scheduler.advanceBy(80)
        sm.onVolumeKeyEvent(KeyButton.UP, false, 0, true, cfg)
        scheduler.advanceBy(100)
        sm.onVolumeKeyEvent(KeyButton.UP, true, 0, true, cfg)
        scheduler.advanceBy(60)
        sm.onVolumeKeyEvent(KeyButton.UP, false, 0, true, cfg)
        scheduler.advanceBy(500)

        assertEquals(listOf(TriggerType.DOUBLE to "power_menu"), fired)
    }

    @Test
    fun doublePressEnabledStillFiresSingleAfterTimeout() {
        val scheduler = FakeScheduler()
        val fired = mutableListOf<Pair<TriggerType, String>>()
        val sm = KeyPressStateMachine(scheduler, { _, t, _, a -> fired.add(t to a) })
        val cfg = baseConfig(
            down = ButtonRules("volume_down", "take_screenshot", true, "power_menu", "no_action"),
        )

        sm.onVolumeKeyEvent(KeyButton.DOWN, true, 0, true, cfg)
        scheduler.advanceBy(50)
        sm.onVolumeKeyEvent(KeyButton.DOWN, false, 0, true, cfg)
        assertTrue(fired.isEmpty())
        scheduler.advanceBy(300)

        assertEquals(listOf(TriggerType.SINGLE to "volume_down"), fired)
    }

    @Test
    fun bypassVolumeDialogAndPause10sPassThrough() {
        val scheduler = FakeScheduler()
        val fired = mutableListOf<String>()
        val sm = KeyPressStateMachine(scheduler, { _, _, _, a -> fired.add(a) })
        val cfg = baseConfig(bypass = true)

        sm.isVolumeDialogShowing = true
        assertFalse(sm.onVolumeKeyEvent(KeyButton.UP, true, 0, true, cfg))
        sm.isVolumeDialogShowing = false

        sm.pauseFor(10_000L)
        assertFalse(sm.onVolumeKeyEvent(KeyButton.UP, true, 0, true, cfg))
        scheduler.advanceBy(10_001L)
        assertTrue(sm.onVolumeKeyEvent(KeyButton.UP, true, 0, true, cfg))
    }

    @Test
    fun screenOffUsesScreenOffSlot() {
        val scheduler = FakeScheduler()
        val fired = mutableListOf<Pair<TriggerType, String>>()
        val sm = KeyPressStateMachine(scheduler, { _, t, _, a -> fired.add(t to a) })
        val cfg = baseConfig(
            up = ButtonRules("volume_up", "lock_screen", false, "power_menu", "toggle_flashlight"),
        )

        assertTrue(sm.onVolumeKeyEvent(KeyButton.UP, true, 0, false, cfg))
        assertTrue(sm.onVolumeKeyEvent(KeyButton.UP, false, 0, false, cfg))
        assertEquals(listOf(TriggerType.SCREEN_OFF to "toggle_flashlight"), fired)
    }
}
