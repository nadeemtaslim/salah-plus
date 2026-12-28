package com.salahplus.app

import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.app.NotificationCompat
import org.json.JSONArray

class AdhanAlarmReceiver : BroadcastReceiver() {
    companion object {
        const val ACTION_PRAYER_ALARM = "com.salahplus.app.ACTION_PRAYER_ALARM"
        const val ACTION_STOP_ADHAN = "com.salahplus.app.ACTION_STOP_ADHAN"
        const val ACTION_SNOOZE_ADHAN = "com.salahplus.app.ACTION_SNOOZE_ADHAN"
        const val ACTION_MUTE_ADHAN = "com.salahplus.app.ACTION_MUTE_ADHAN"

        fun ensureChannels(context: Context) {
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
            val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            val channels = listOf(
                NotificationChannel("adhan_channel", "Adhan & Prayer Calls", NotificationManager.IMPORTANCE_HIGH).apply {
                    description = "Exact local masjid Adhan and Jamaat alerts"
                    enableVibration(true)
                },
                NotificationChannel("waqt_channel", "Waqt & Reminders", NotificationManager.IMPORTANCE_DEFAULT).apply {
                    description = "Prayer start time, Leave-for-Masjid, and Jummah reminders"
                },
                NotificationChannel("ramadan_channel", "Sehri & Iftar", NotificationManager.IMPORTANCE_HIGH).apply {
                    description = "Ramadan Sehri, Iftar, and Tahajjud reminders"
                },
                NotificationChannel("audio_channel", "Quran & Adhan Playback", NotificationManager.IMPORTANCE_LOW).apply {
                    description = "Active audio playback controls"
                }
            )
            channels.forEach { nm.createNotificationChannel(it) }
        }

        fun showPrayerNotification(
            context: Context,
            id: Int,
            title: String,
            body: String,
            channel: String,
            audioUrl: String?,
            vibrate: Boolean,
            showVisual: Boolean = true
        ) {
            ensureChannels(context)
            val isAdhanCall = showVisual && !audioUrl.isNullOrBlank() && channel == "adhan_channel"
            val adhanId = if (!audioUrl.isNullOrBlank() && audioUrl.startsWith("raw://")) {
                audioUrl.removePrefix("raw://")
            } else "adhan_makkah"
            val openIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP
                if (isAdhanCall) {
                    putExtra("launch_route", "/adhan-player")
                    putExtra("adhan_id", adhanId)
                    putExtra("adhan_title", title)
                }
            }
            val openPi = PendingIntent.getActivity(
                context, id, openIntent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            val stopIntent = Intent(context, AdhanAlarmReceiver::class.java).apply {
                action = ACTION_STOP_ADHAN
                putExtra("notif_id", id)
            }
            val stopPi = PendingIntent.getBroadcast(
                context, 9999, stopIntent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            val muteIntent = Intent(context, AdhanAlarmReceiver::class.java).apply { action = ACTION_MUTE_ADHAN }
            val mutePi = PendingIntent.getBroadcast(
                context, 9998, muteIntent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            val snoozeIntent = Intent(context, AdhanAlarmReceiver::class.java).apply {
                action = ACTION_SNOOZE_ADHAN
                putExtra("id", id)
                putExtra("title", title)
                putExtra("body", body)
                putExtra("channel", channel)
            }
            val snoozePi = PendingIntent.getBroadcast(
                context, 9997, snoozeIntent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            val builder = NotificationCompat.Builder(context, channel)
                .setSmallIcon(R.drawable.ic_stat_salah_plus)
                .setContentTitle(title)
                .setContentText(body)
                .setStyle(NotificationCompat.BigTextStyle().bigText(body))
                .setPriority(NotificationCompat.PRIORITY_MAX)
                .setCategory(if (isAdhanCall) NotificationCompat.CATEGORY_ALARM else NotificationCompat.CATEGORY_REMINDER)
                .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
                .setAutoCancel(true)
                .setColor(0xFF064E3B.toInt())
                .setContentIntent(openPi)

            if (isAdhanCall) {
                builder.setFullScreenIntent(openPi, true)
            }
            if (vibrate) builder.setVibrate(longArrayOf(0, 350, 200, 350))
            if (!audioUrl.isNullOrBlank()) {
                builder.addAction(0, "Stop Adhan", stopPi)
                builder.addAction(0, "Mute", mutePi)
                builder.addAction(0, "Remind +10m", snoozePi)
                val svc = Intent(context, AdhanAudioService::class.java).apply {
                    action = AdhanAudioService.ACTION_PLAY
                    putExtra("url", audioUrl)
                    putExtra("title", title)
                    putExtra("subtitle", body)
                }
                try {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) context.startForegroundService(svc)
                    else context.startService(svc)
                } catch (_: Exception) {
                    // Android 12+ background restrictions fallback: notification still delivered
                }
            }
            val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            nm.notify(id, builder.build())
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            ACTION_STOP_ADHAN -> {
                context.startService(Intent(context, AdhanAudioService::class.java).apply {
                    action = AdhanAudioService.ACTION_STOP
                })
                val nid = intent.getIntExtra("notif_id", -1)
                if (nid > 0) {
                    val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
                    nm.cancel(nid)
                }
            }
            ACTION_MUTE_ADHAN -> {
                context.startService(Intent(context, AdhanAudioService::class.java).apply {
                    action = AdhanAudioService.ACTION_PAUSE
                })
            }
            ACTION_SNOOZE_ADHAN -> {
                context.startService(Intent(context, AdhanAudioService::class.java).apply {
                    action = AdhanAudioService.ACTION_STOP
                })
                val reqCode = 9500 + (intent.getIntExtra("id", 1001) % 400)
                val title = intent.getStringExtra("title") ?: "Prayer Reminder"
                val body = intent.getStringExtra("body") ?: "Reminder: time for prayer."
                val i2 = Intent(context, AdhanAlarmReceiver::class.java).apply {
                    action = ACTION_PRAYER_ALARM
                    putExtra("id", reqCode)
                    putExtra("title", "$title (Reminder)")
                    putExtra("body", body)
                    putExtra("channel", "waqt_channel")
                    putExtra("audioUrl", "")
                    putExtra("vibrate", true)
                    putExtra("showVisual", false)
                }
                val pi = PendingIntent.getBroadcast(
                    context, reqCode, i2, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
                val triggerAt = System.currentTimeMillis() + 10 * 60 * 1000L
                try {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAt, pi)
                    } else {
                        am.setExact(AlarmManager.RTC_WAKEUP, triggerAt, pi)
                    }
                } catch (_: SecurityException) {
                    am.set(AlarmManager.RTC_WAKEUP, triggerAt, pi)
                }
            }
            ACTION_PRAYER_ALARM -> {
                val id = intent.getIntExtra("id", 1001)
                val title = intent.getStringExtra("title") ?: "Salah Plus"
                val body = intent.getStringExtra("body") ?: "It is time for prayer."
                val channel = intent.getStringExtra("channel") ?: "adhan_channel"
                val audioUrl = intent.getStringExtra("audioUrl")
                val vibrate = intent.getBooleanExtra("vibrate", true)
                val showVisual = intent.getBooleanExtra("showVisual", true)
                showPrayerNotification(context, id, title, body, channel, audioUrl, vibrate, showVisual)
            }
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED,
            Intent.ACTION_MY_PACKAGE_REPLACED -> {
                rescheduleStoredAlarms(context)
            }
        }
    }

    private fun rescheduleStoredAlarms(context: Context) {
        val raw = context.getSharedPreferences("salah_plus_alarms", Context.MODE_PRIVATE)
            .getString("alarms_json", null) ?: return
        val arr = JSONArray(raw)
        val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val now = System.currentTimeMillis()
        for (i in 0 until arr.length()) {
            val obj = arr.getJSONObject(i)
            val triggerAt = obj.getLong("triggerAtMs")
            if (triggerAt <= now) continue
            val reqCode = obj.getInt("id")
            val i2 = Intent(context, AdhanAlarmReceiver::class.java).apply {
                action = ACTION_PRAYER_ALARM
                putExtra("id", reqCode)
                putExtra("title", obj.optString("title", "Prayer Reminder"))
                putExtra("body", obj.optString("body", ""))
                putExtra("channel", obj.optString("channel", "adhan_channel"))
                putExtra("audioUrl", obj.optString("audioUrl", ""))
                putExtra("vibrate", obj.optBoolean("vibrate", true))
                putExtra("showVisual", obj.optBoolean("showVisual", true))
            }
            val pi = PendingIntent.getBroadcast(
                context, reqCode, i2, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAt, pi)
                } else {
                    am.setExact(AlarmManager.RTC_WAKEUP, triggerAt, pi)
                }
            } catch (_: SecurityException) {
                am.set(AlarmManager.RTC_WAKEUP, triggerAt, pi)
            }
        }
    }
}
