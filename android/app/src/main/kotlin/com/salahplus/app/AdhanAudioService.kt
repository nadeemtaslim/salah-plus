package com.salahplus.app

import android.app.PendingIntent
import android.app.Service
import android.content.Intent
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import androidx.core.app.NotificationCompat
import io.flutter.plugin.common.EventChannel

class AdhanAudioService : Service() {
    companion object {
        const val ACTION_PLAY = "com.salahplus.app.AUDIO_PLAY"
        const val ACTION_PAUSE = "com.salahplus.app.AUDIO_PAUSE"
        const val ACTION_RESUME = "com.salahplus.app.AUDIO_RESUME"
        const val ACTION_STOP = "com.salahplus.app.AUDIO_STOP"
        private const val NOTIF_ID = 4201
        var eventSink: EventChannel.EventSink? = null
    }

    private var player: MediaPlayer? = null
    private var currentTitle: String = "Salah Plus"
    private var currentSubtitle: String = "Audio Playback"
    private val mainHandler = Handler(Looper.getMainLooper())

    private fun emit(state: String, error: String? = null) {
        mainHandler.post {
            try {
                eventSink?.success(
                    mapOf(
                        "state" to state,
                        "title" to currentTitle,
                        "subtitle" to currentSubtitle,
                        "error" to (error ?: "")
                    )
                )
            } catch (_: Exception) {}
        }
    }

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
                emit("paused")
            }
            ACTION_RESUME -> {
                try {
                    player?.start()
                    startForeground(NOTIF_ID, buildNotification(isPlaying = true))
                    emit("playing")
                } catch (e: Exception) {
                    emit("error", e.message)
                }
            }
            ACTION_STOP -> {
                emit("stopped")
                stopAndClean()
                stopSelf()
            }
        }
        return START_NOT_STICKY
    }

    private fun resolveRawId(name: String): Int {
        return resources.getIdentifier(name, "raw", packageName)
    }

    private fun playSource(url: String, speed: Float) {
        releasePlayer()
        if (url.isBlank()) {
            emit("error", "Empty audio source")
            stopSelf()
            return
        }
        emit("loading")
        try {
            player = MediaPlayer().apply {
                setAudioAttributes(
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_MEDIA)
                        .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                        .build()
                )
                when {
                    url.startsWith("raw://") -> {
                        val rawName = url.removePrefix("raw://").substringBefore(".")
                        val resId = resolveRawId(rawName)
                        if (resId == 0) {
                            throw IllegalArgumentException("Offline Adhan file not found: $rawName")
                        }
                        val afd = resources.openRawResourceFd(resId)
                        setDataSource(afd.fileDescriptor, afd.startOffset, afd.length)
                        afd.close()
                    }
                    url.startsWith("content://") || url.startsWith("file://") -> {
                        setDataSource(this@AdhanAudioService, Uri.parse(url))
                    }
                    else -> {
                        setDataSource(url)
                    }
                }
                setOnPreparedListener { mp ->
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && speed > 0f && speed != 1.0f) {
                        try {
                            mp.playbackParams = mp.playbackParams.setSpeed(speed)
                        } catch (_: Exception) {}
                    }
                    mp.start()
                    emit("playing")
                }
                setOnCompletionListener {
                    emit("completed")
                    stopAndClean()
                    stopSelf()
                }
                setOnErrorListener { _, what, extra ->
                    emit("error", "Audio playback error ($what/$extra). Check internet for streaming or select offline audio.")
                    stopAndClean()
                    stopSelf()
                    true
                }
                prepareAsync()
            }
        } catch (e: Exception) {
            emit("error", e.message ?: "Unable to play audio")
            stopAndClean()
            stopSelf()
        }
    }

    private fun buildNotification(isPlaying: Boolean) = run {
        val openPi = PendingIntent.getActivity(
            this, 0, Intent(this, MainActivity::class.java),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val togglePi = PendingIntent.getService(
            this, 1,
            Intent(this, AdhanAudioService::class.java).apply { action = if (isPlaying) ACTION_PAUSE else ACTION_RESUME },
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val stopPi = PendingIntent.getService(
            this, 2,
            Intent(this, AdhanAudioService::class.java).apply { action = ACTION_STOP },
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
        try { player?.stop() } catch (_: Exception) {}
        try { player?.release() } catch (_: Exception) {}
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
