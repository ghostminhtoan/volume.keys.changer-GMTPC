package com.gmtpc.volume_keys_changer

import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.EventChannel

object ServiceStateBus {
    private val mainHandler = Handler(Looper.getMainLooper())
    private var sink: EventChannel.EventSink? = null

    @Volatile
    var isAccessibilityConnected: Boolean = false
        set(value) {
            field = value
            emit(mapOf("type" to "accessibility", "connected" to value))
        }

    @Volatile
    var isScreenOffServiceRunning: Boolean = false
        set(value) {
            field = value
            emit(mapOf("type" to "screenOffService", "running" to value))
        }

    fun setSink(eventSink: EventChannel.EventSink?) {
        sink = eventSink
    }

    fun emitPaused(remainingSeconds: Int) {
        emit(mapOf("type" to "paused", "remainingSeconds" to remainingSeconds))
    }

    fun emitInfo(code: String, message: String) {
        emit(mapOf("type" to "info", "code" to code, "message" to message))
    }

    private fun emit(event: Map<String, Any?>) {
        val currentSink = sink ?: return
        if (Looper.myLooper() == Looper.getMainLooper()) {
            currentSink.success(event)
        } else {
            mainHandler.post { sink?.success(event) }
        }
    }
}
