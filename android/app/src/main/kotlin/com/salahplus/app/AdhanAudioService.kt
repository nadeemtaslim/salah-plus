package com.salahplus.app

import android.app.PendingIntent
import android.app.Service
import android.content.Intent
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationCompat

class AdhanAudioService : Service() {
    companion object {
        const val ACTION_PLAY = "com.salahplus.app.AUDIO_PLAY"
        const val ACTION_PAUSE = "com.salahplus.app.AUDIO_PAUSE"
        const val ACTION_RESUME = "com.salahplus.app.AUDIO_RESUME"
        const val ACTION_STOP = "com.salahplus.app.AUDIO_STOP"
        private const val NOTIF_ID = 4201
    }

    private var player: MediaPlayer? = null
    private var currentTitle: String = "Salah Plus"
    private var currentSubtitle: String = "Audio Playback"

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        AdhanAlarmReceiver.ensureChannels(this)
        when (intent?.action) {
            ACTION_PLAY -> {
                val url = intent.getStringExtra("url") ?: ""
                currentTitle = intent.getStringExtra("title") ?: "Salah Plus"
                currentSubtitle = intent.getStringExtra("subtitle") ?: "Playing audio"
                val speed = intent.getFloatExtra("speed", 1.0f)
                startForeground(NOTIF_ID, buildNotification(isPlaying = true))
                playSource(url, speed)
            }
            ACTION_PAUSE -> {
                player?.takeIf { it.isPlaying }?.pause()
                startForeground(NOTIF_ID, buildNotification(isPlaying = false))
            }
            ACTION_RESUME -> {
                player?.start()
                startForeground(NOTIF_ID, buildNotification(isPlaying = true))
            }
            ACTION_STOP -> {
                stopAndClean()
                stopSelf()
            }
        }
        return START_NOT_STICKY
    }

    private fun playSource(url: String, speed: Float) {
        releasePlayer()
        if (url.isBlank()) {
            stopSelf()
            return
        }
        try {
            player = MediaPlayer().apply {
                setAudioAttributes(
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_MEDIA)
                        .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                        .build()
                )
                setDataSource(url)
                setOnPreparedListener { mp ->
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && speed > 0f && speed != 1.0f) {
                        mp.playbackParams = mp.playbackParams.setSpeed(speed)
                    }
                    mp.start()
                }
                setOnCompletionListener {
                    stopAndClean()
                    stopSelf()
                }
                setOnErrorListener { _, _, _ ->
                    stopAndClean()
                    stopSelf()
                    true
                }
                prepareAsync()
            }
        } catch (_: Exception) {
            stopAndClean()
            stopSelf()
        }
    }

    private fun buildNotification(isPlaying: Boolean) = run {
        val openPi = PendingIntent.getActivity(
            this, 0, Intent(this, MainActivity::class.java),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val toggleIntent = Intent(this, AdhanAudioService::class.java).apply {
            action = if (isPlaying) ACTION_PAUSE else ACTION_RESUME
        }
        val togglePi = PendingIntent.getService(
            this, 1, toggleIntent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val stopPi = PendingIntent.getService(
            this, 2, Intent(this, AdhanAudioService::class.java).apply { action = ACTION_STOP },
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        NotificationCompat.Builder(this, "audio_channel")
            .setSmallIcon(R.drawable.ic_stat_salah_plus)
            .setContentTitle(currentTitle)
            .setContentText(currentSubtitle)
            .setColor(0xFF064E3B.toInt())
            .setOngoing(isPlaying)
            .setContentIntent(openPi)
            .addAction(0, if (isPlaying) "Pause" else "Resume", togglePi)
            .addAction(0, "Stop", stopPi)
            .build()
    }

    private fun releasePlayer() {
        try {
            player?.stop()
        } catch (_: Exception) {}
        try {
            player?.release()
        } catch (_: Exception) {}
        player = null
    }

    private fun stopAndClean() {
        releasePlayer()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } else {
            @Suppress("DEPRECATION")
            stopForeground(true)
        }
    }

    override fun onDestroy() {
        stopAndClean()
        super.onDestroy()
    }
}
