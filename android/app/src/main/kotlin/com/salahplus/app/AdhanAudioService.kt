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

/**
 * Foreground audio service supporting:
 * - Offline raw:// Adhans & letter pronunciations
 * - User-picked content:// and file:// MP3 files
 * - Streaming HTTPS Quran recitation with GAPLESS queue pre-buffering
 *   via MediaPlayer.setNextMediaPlayer() so there is zero pause between verses!
 */
class AdhanAudioService : Service() {
    companion object {
        const val ACTION_PLAY = "com.salahplus.app.AUDIO_PLAY"
        const val ACTION_PLAY_QUEUE = "com.salahplus.app.AUDIO_PLAY_QUEUE"
        const val ACTION_PAUSE = "com.salahplus.app.AUDIO_PAUSE"
        const val ACTION_RESUME = "com.salahplus.app.AUDIO_RESUME"
        const val ACTION_STOP = "com.salahplus.app.AUDIO_STOP"
        private const val NOTIF_ID = 4201
        var eventSink: EventChannel.EventSink? = null
    }

    private var player: MediaPlayer? = null
    private var nextPlayer: MediaPlayer? = null
    private var queueUrls: List<String> = emptyList()
    private var queueTitles: List<String> = emptyList()
    private var queueIndex: Int = -1
    private var currentSpeed: Float = 1.0f
    private var currentUrl: String = ""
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
                        "url" to currentUrl,
                        "queueIndex" to queueIndex,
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
                queueUrls = emptyList()
                queueTitles = emptyList()
                queueIndex = -1
                val url = intent.getStringExtra("url") ?: ""
                currentTitle = intent.getStringExtra("title") ?: "Salah Plus"
                currentSubtitle = intent.getStringExtra("subtitle") ?: "Playing audio"
                currentSpeed = intent.getFloatExtra("speed", 1.0f)
                startForeground(NOTIF_ID, buildNotification(isPlaying = true))
                playSource(url, currentSpeed)
            }
            ACTION_PLAY_QUEUE -> {
                val urls = intent.getStringArrayListExtra("urls") ?: arrayListOf()
                val titles = intent.getStringArrayListExtra("titles") ?: arrayListOf()
                val startIdx = intent.getIntExtra("startIndex", 0)
                currentSubtitle = intent.getStringExtra("subtitle") ?: "Quran Recitation"
                currentSpeed = intent.getFloatExtra("speed", 1.0f)
                if (urls.isNotEmpty()) {
                    queueUrls = urls
                    queueTitles = titles
                    queueIndex = startIdx.coerceIn(0, urls.size - 1)
                    currentTitle = queueTitles.getOrElse(queueIndex) { "Salah Plus" }
                    startForeground(NOTIF_ID, buildNotification(isPlaying = true))
                    playQueueAt(queueIndex)
                }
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
                queueUrls = emptyList()
                queueTitles = emptyList()
                queueIndex = -1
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

    private fun configureDataSource(mp: MediaPlayer, url: String) {
        mp.setAudioAttributes(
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
                    throw IllegalArgumentException("Offline audio file not found: $rawName")
                }
                val afd = resources.openRawResourceFd(resId)
                mp.setDataSource(afd.fileDescriptor, afd.startOffset, afd.length)
                afd.close()
            }
            url.startsWith("content://") || url.startsWith("file://") -> {
                mp.setDataSource(this@AdhanAudioService, Uri.parse(url))
            }
            else -> {
                mp.setDataSource(url)
            }
        }
    }

    private fun applySpeed(mp: MediaPlayer, speed: Float) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && speed > 0f && speed != 1.0f) {
            try {
                mp.playbackParams = mp.playbackParams.setSpeed(speed)
            } catch (_: Exception) {}
        }
    }

    private fun playSource(url: String, speed: Float) {
        releasePlayers()
        if (url.isBlank()) {
            emit("error", "Empty audio source")
            stopSelf()
            return
        }
        currentUrl = url
        emit("loading")
        try {
            player = MediaPlayer().apply {
                configureDataSource(this, url)
                setOnPreparedListener { mp ->
                    applySpeed(mp, speed)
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

    private fun playQueueAt(idx: Int) {
        releasePlayers()
        if (idx !in queueUrls.indices) {
            emit("completed")
            stopAndClean()
            stopSelf()
            return
        }
        queueIndex = idx
        currentUrl = queueUrls[idx]
        currentTitle = queueTitles.getOrElse(idx) { "Ayah ${idx + 1}" }
        emit("loading")
        try {
            val mp = MediaPlayer()
            configureDataSource(mp, currentUrl)
            mp.setOnPreparedListener { prepared ->
                applySpeed(prepared, currentSpeed)
                prepared.start()
                startForeground(NOTIF_ID, buildNotification(isPlaying = true))
                emit("playing")
                preloadNext(idx + 1, prepared)
            }
            attachQueueCompletion(mp)
            mp.setOnErrorListener { _, what, extra ->
                emit("error", "Streaming error ($what/$extra). Check your internet connection.")
                stopAndClean()
                stopSelf()
                true
            }
            player = mp
            mp.prepareAsync()
        } catch (e: Exception) {
            emit("error", e.message ?: "Unable to stream ayah")
            stopAndClean()
            stopSelf()
        }
    }

    private fun preloadNext(nextIdx: Int, active: MediaPlayer) {
        releaseNextPlayer()
        if (nextIdx !in queueUrls.indices) return
        try {
            val np = MediaPlayer()
            configureDataSource(np, queueUrls[nextIdx])
            np.setOnPreparedListener { readyNext ->
                if (player === active) {
                    try {
                        active.setNextMediaPlayer(readyNext)
                        nextPlayer = readyNext
                    } catch (_: Exception) {
                        try { readyNext.release() } catch (_: Exception) {}
                    }
                } else {
                    try { readyNext.release() } catch (_: Exception) {}
                }
            }
            np.setOnErrorListener { _, _, _ ->
                try { np.release() } catch (_: Exception) {}
                if (nextPlayer === np) nextPlayer = null
                true
            }
            nextPlayer = np
            np.prepareAsync()
        } catch (_: Exception) {}
    }

    private fun attachQueueCompletion(mp: MediaPlayer) {
        mp.setOnCompletionListener {
            val nxt = nextPlayer
            val nextIdx = queueIndex + 1
            if (nxt != null && nextIdx in queueUrls.indices) {
                // Gapless handoff already started by Android MediaPlayer!
                try { mp.release() } catch (_: Exception) {}
                player = nxt
                nextPlayer = null
                queueIndex = nextIdx
                currentUrl = queueUrls[nextIdx]
                currentTitle = queueTitles.getOrElse(nextIdx) { "Ayah ${nextIdx + 1}" }
                applySpeed(nxt, currentSpeed)
                attachQueueCompletion(nxt)
                nxt.setOnErrorListener { _, what, extra ->
                    emit("error", "Streaming error ($what/$extra).")
                    stopAndClean()
                    stopSelf()
                    true
                }
                startForeground(NOTIF_ID, buildNotification(isPlaying = true))
                emit("playing")
                preloadNext(nextIdx + 1, nxt)
            } else if (nextIdx in queueUrls.indices) {
                playQueueAt(nextIdx)
            } else {
                emit("completed")
                stopAndClean()
                stopSelf()
            }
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

    private fun releaseNextPlayer() {
        try { player?.setNextMediaPlayer(null) } catch (_: Exception) {}
        try { nextPlayer?.release() } catch (_: Exception) {}
        nextPlayer = null
    }

    private fun releasePlayers() {
        releaseNextPlayer()
        try { player?.stop() } catch (_: Exception) {}
        try { player?.release() } catch (_: Exception) {}
        player = null
    }

    private fun stopAndClean() {
        releasePlayers()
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
