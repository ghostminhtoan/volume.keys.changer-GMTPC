package com.gmtpc.volume_keys_changer

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.media.VolumeProvider
import android.media.session.MediaSession
import android.media.session.PlaybackState
import android.os.Build
import android.os.IBinder
import android.os.PowerManager

class ScreenOffVolumeService : Service() {
    private var mediaSession: MediaSession? = null
    private lateinit var configStore: ConfigStore
    private lateinit var powerManager: PowerManager
    private lateinit var executor: ActionExecutor

    override fun onCreate() {
        super.onCreate()
        configStore = ConfigStore(this)
        powerManager = getSystemService(Context.POWER_SERVICE) as PowerManager
        executor = ActionExecutor(
            context = this,
            configStore = configStore,
            serviceProvider = { VolumeKeyAccessibilityService.instance },
            onPause10s = {},
            onBypassWindow = {},
        )
        createNotificationChannel()
        startForeground(NOTIFICATION_ID, buildNotification())
        setupMediaSession()
        ServiceStateBus.isScreenOffServiceRunning = true
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (!configStore.isServiceEnabled() || !configStore.isScreenOffFallbackEnabled()) {
            stopSelf()
            return START_NOT_STICKY
        }
        return START_STICKY
    }

    private fun setupMediaSession() {
        val session = MediaSession(this, "VolumeKeysChangerScreenOff")
        val playbackState = PlaybackState.Builder()
            .setState(PlaybackState.STATE_PLAYING, 0L, 1.0f)
            .build()
        session.setPlaybackState(playbackState)

        val provider = object : VolumeProvider(VOLUME_CONTROL_RELATIVE, 100, 50) {
            override fun onAdjustVolume(direction: Int) {
                if (direction == 0) return
                val config = configStore.loadEngineConfig()
                if (!config.serviceEnabled || powerManager.isInteractive) return
                if (direction > 0) {
                    if (config.up.screenOff != ConfigStore.ACTION_NO_ACTION) {
                        executor.execute(config.up.screenOff, "upScreenOff")
                    }
                } else {
                    if (config.down.screenOff != ConfigStore.ACTION_NO_ACTION) {
                        executor.execute(config.down.screenOff, "downScreenOff")
                    }
                }
            }
        }
        session.setPlaybackToRemote(provider)
        session.isActive = true
        mediaSession = session
    }

    private fun createNotificationChannel() {
        val manager = getSystemService(NotificationManager::class.java) ?: return
        val channel = NotificationChannel(
            CHANNEL_ID,
            getString(R.string.fg_channel_name),
            NotificationManager.IMPORTANCE_LOW,
        )
        channel.setShowBadge(false)
        manager.createNotificationChannel(channel)
    }

    private fun buildNotification(): Notification {
        val intent = Intent(this, MainActivity::class.java)
        val pendingFlags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        val pendingIntent = PendingIntent.getActivity(this, 0, intent, pendingFlags)
        return Notification.Builder(this, CHANNEL_ID)
            .setContentTitle(getString(R.string.fg_notification_title))
            .setContentText(getString(R.string.fg_notification_text))
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentIntent(pendingIntent)
            .setOngoing(true)
            .build()
    }

    override fun onDestroy() {
        mediaSession?.isActive = false
        mediaSession?.release()
        mediaSession = null
        if (::executor.isInitialized) executor.release()
        ServiceStateBus.isScreenOffServiceRunning = false
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    companion object {
        private const val CHANNEL_ID = "volume_keys_screen_off"
        private const val NOTIFICATION_ID = 10042

        fun sync(context: Context, configStore: ConfigStore) {
            val shouldRun = configStore.isServiceEnabled() && configStore.isScreenOffFallbackEnabled()
            val intent = Intent(context, ScreenOffVolumeService::class.java)
            if (shouldRun) {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    context.startForegroundService(intent)
                } else {
                    context.startService(intent)
                }
            } else {
                context.stopService(intent)
            }
        }
    }
}
