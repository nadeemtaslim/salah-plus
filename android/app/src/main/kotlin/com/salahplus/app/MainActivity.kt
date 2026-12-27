package com.salahplus.app

import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.location.LocationManager
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import androidx.core.app.NotificationManagerCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray
import kotlin.math.sqrt

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.salahplus.app/native"
    private val COMPASS_CHANNEL = "com.salahplus.app/compass"
    private var previousInterruptionFilter: Int? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        AdhanAlarmReceiver.ensureChannels(this)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "scheduleAlarms" -> {
                        val json = call.argument<String>("alarmsJson") ?: "[]"
                        scheduleAlarms(json)
                        result.success(true)
                    }
                    "cancelAllAlarms" -> {
                        cancelAllAlarms()
                        result.success(true)
                    }
                    "testAdhan" -> {
                        val title = call.argument<String>("title") ?: "Salah Plus — Test Reminder"
                        val body = call.argument<String>("body") ?: "Your prayer notification channel is working."
                        val audioUrl = call.argument<String>("audioUrl")
                        AdhanAlarmReceiver.showPrayerNotification(this, 9901, title, body, "adhan_channel", audioUrl, false)
                        result.success(true)
                    }
                    "getNotificationHealth" -> {
                        result.success(getNotificationHealth())
                    }
                    "openNotificationSettings" -> {
                        val intent = Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
                            putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                        }
                        startActivity(intent)
                        result.success(true)
                    }
                    "openExactAlarmSettings" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                            startActivity(Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM, Uri.parse("package:$packageName")))
                        }
                        result.success(true)
                    }
                    "openBatterySettings" -> {
                        startActivity(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS))
                        result.success(true)
                    }
                    "openDndSettings" -> {
                        startActivity(Intent(Settings.ACTION_NOTIFICATION_POLICY_ACCESS_SETTINGS))
                        result.success(true)
                    }
                    "setMosqueSilentMode" -> {
                        val enabled = call.argument<Boolean>("enabled") ?: false
                        result.success(setMosqueSilentMode(enabled))
                    }
                    "playAudio" -> {
                        val url = call.argument<String>("url") ?: ""
                        val title = call.argument<String>("title") ?: "Salah Plus Audio"
                        val subtitle = call.argument<String>("subtitle") ?: ""
                        val speed = (call.argument<Double>("speed") ?: 1.0).toFloat()
                        val intent = Intent(this, AdhanAudioService::class.java).apply {
                            action = AdhanAudioService.ACTION_PLAY
                            putExtra("url", url)
                            putExtra("title", title)
                            putExtra("subtitle", subtitle)
                            putExtra("speed", speed)
                        }
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            startForegroundService(intent)
                        } else {
                            startService(intent)
                        }
                        result.success(true)
                    }
                    "pauseAudio" -> {
                        startService(Intent(this, AdhanAudioService::class.java).apply { action = AdhanAudioService.ACTION_PAUSE })
                        result.success(true)
                    }
                    "resumeAudio" -> {
                        startService(Intent(this, AdhanAudioService::class.java).apply { action = AdhanAudioService.ACTION_RESUME })
                        result.success(true)
                    }
                    "stopAudio" -> {
                        startService(Intent(this, AdhanAudioService::class.java).apply { action = AdhanAudioService.ACTION_STOP })
                        result.success(true)
                    }
                    "updateWidgets" -> {
                        val prefs = getSharedPreferences("salah_plus_widgets", Context.MODE_PRIVATE).edit()
                        call.argument<String>("nextPrayer")?.let { prefs.putString("next_prayer", it) }
                        call.argument<String>("nextTime")?.let { prefs.putString("next_time", it) }
                        call.argument<String>("hijriDate")?.let { prefs.putString("hijri_date", it) }
                        call.argument<String>("locationLabel")?.let { prefs.putString("location_label", it) }
                        call.argument<String>("timetableTitle")?.let { prefs.putString("timetable_title", it) }
                        call.argument<String>("timetableBody")?.let { prefs.putString("timetable_body", it) }
                        call.argument<String>("dailyVerseText")?.let { prefs.putString("daily_verse_text", it) }
                        call.argument<String>("dailyVerseRef")?.let { prefs.putString("daily_verse_ref", it) }
                        prefs.apply()
                        broadcastWidgetUpdates()
                        result.success(true)
                    }
                    "getLastLocation" -> {
                        result.success(getLastKnownLocation())
                    }
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.error("NATIVE_ERROR", e.message, null)
            }
        }

        // Compass EventChannel (Rotation vector / Accelerometer + Magnetometer)
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, COMPASS_CHANNEL).setStreamHandler(
            object : EventChannel.StreamHandler {
                private var sensorManager: SensorManager? = null
                private var listener: SensorEventListener? = null
                private val accelReading = FloatArray(3)
                private val magReading = FloatArray(3)
                private var hasAccel = false
                private var hasMag = false

                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    sensorManager = getSystemService(Context.SENSOR_SERVICE) as SensorManager
                    val rot = sensorManager?.getDefaultSensor(Sensor.TYPE_ROTATION_VECTOR)
                    val accel = sensorManager?.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)
                    val mag = sensorManager?.getDefaultSensor(Sensor.TYPE_MAGNETIC_FIELD)
                    if (rot == null && (accel == null || mag == null)) {
                        events?.success(mapOf("available" to false, "heading" to 0.0, "accuracy" to 0, "magneticField" to 0.0))
                        return
                    }
                    listener = object : SensorEventListener {
                        override fun onSensorChanged(event: SensorEvent) {
                            when (event.sensor.type) {
                                Sensor.TYPE_ROTATION_VECTOR -> {
                                    val r = FloatArray(9)
                                    val o = FloatArray(3)
                                    SensorManager.getRotationMatrixFromVector(r, event.values)
                                    SensorManager.getOrientation(r, o)
                                    val deg = (Math.toDegrees(o[0].toDouble()) + 360.0) % 360.0
                                    events?.success(mapOf("available" to true, "heading" to deg, "accuracy" to event.accuracy, "magneticField" to 45.0))
                                }
                                Sensor.TYPE_ACCELEROMETER -> {
                                    System.arraycopy(event.values, 0, accelReading, 0, 3)
                                    hasAccel = true
                                }
                                Sensor.TYPE_MAGNETIC_FIELD -> {
                                    System.arraycopy(event.values, 0, magReading, 0, 3)
                                    hasMag = true
                                    val strength = sqrt((magReading[0]*magReading[0] + magReading[1]*magReading[1] + magReading[2]*magReading[2]).toDouble())
                                    if (hasAccel && hasMag && rot == null) {
                                        val r = FloatArray(9)
                                        val o = FloatArray(3)
                                        if (SensorManager.getRotationMatrix(r, null, accelReading, magReading)) {
                                            SensorManager.getOrientation(r, o)
                                            val deg = (Math.toDegrees(o[0].toDouble()) + 360.0) % 360.0
                                            events?.success(mapOf("available" to true, "heading" to deg, "accuracy" to event.accuracy, "magneticField" to strength))
                                        }
                                    }
                                }
                            }
                        }
                        override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}
                    }
                    if (rot != null) {
                        sensorManager?.registerListener(listener, rot, SensorManager.SENSOR_DELAY_UI)
                    }
                    if (accel != null) sensorManager?.registerListener(listener, accel, SensorManager.SENSOR_DELAY_UI)
                    if (mag != null) sensorManager?.registerListener(listener, mag, SensorManager.SENSOR_DELAY_UI)
                }

                override fun onCancel(arguments: Any?) {
                    listener?.let { sensorManager?.unregisterListener(it) }
                    listener = null
                }
            }
        )
    }

    private fun scheduleAlarms(alarmsJson: String) {
        getSharedPreferences("salah_plus_alarms", Context.MODE_PRIVATE)
            .edit().putString("alarms_json", alarmsJson).apply()
        val arr = JSONArray(alarmsJson)
        val am = getSystemService(Context.ALARM_SERVICE) as AlarmManager
        cancelAllAlarms()
        val now = System.currentTimeMillis()
        for (i in 0 until arr.length()) {
            val obj = arr.getJSONObject(i)
            val triggerAt = obj.getLong("triggerAtMs")
            if (triggerAt <= now) continue
            val reqCode = obj.getInt("id")
            val intent = Intent(this, AdhanAlarmReceiver::class.java).apply {
                action = AdhanAlarmReceiver.ACTION_PRAYER_ALARM
                putExtra("id", reqCode)
                putExtra("title", obj.optString("title", "Prayer Reminder"))
                putExtra("body", obj.optString("body", ""))
                putExtra("channel", obj.optString("channel", "adhan_channel"))
                putExtra("audioUrl", obj.optString("audioUrl", ""))
                putExtra("vibrate", obj.optBoolean("vibrate", true))
            }
            val pi = PendingIntent.getBroadcast(
                this, reqCode, intent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && !am.canScheduleExactAlarms()) {
                    am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAt, pi)
                } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAt, pi)
                } else {
                    am.setExact(AlarmManager.RTC_WAKEUP, triggerAt, pi)
                }
            } catch (_: SecurityException) {
                am.set(AlarmManager.RTC_WAKEUP, triggerAt, pi)
            }
        }
        getSharedPreferences("salah_plus_alarms", Context.MODE_PRIVATE)
            .edit().putInt("alarm_count", arr.length()).apply()
    }

    private fun cancelAllAlarms() {
        val am = getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val count = getSharedPreferences("salah_plus_alarms", Context.MODE_PRIVATE).getInt("alarm_count", 60)
        for (id in 1000..(1000 + maxOf(count, 80))) {
            val intent = Intent(this, AdhanAlarmReceiver::class.java).apply { action = AdhanAlarmReceiver.ACTION_PRAYER_ALARM }
            val pi = PendingIntent.getBroadcast(this, id, intent, PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE)
            if (pi != null) am.cancel(pi)
        }
    }

    private fun getNotificationHealth(): Map<String, Any> {
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val pm = getSystemService(Context.POWER_SERVICE) as PowerManager
        val am = getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val notificationsEnabled = NotificationManagerCompat.from(this).areNotificationsEnabled()
        val exactAlarmAllowed = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) am.canScheduleExactAlarms() else true
        val ignoringBattery = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) pm.isIgnoringBatteryOptimizations(packageName) else true
        val dndAccess = nm.isNotificationPolicyAccessGranted
        val adhanMuted = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            nm.getNotificationChannel("adhan_channel")?.importance == NotificationManager.IMPORTANCE_NONE
        } else false
        val scheduledCount = getSharedPreferences("salah_plus_alarms", Context.MODE_PRIVATE).getInt("alarm_count", 0)
        return mapOf(
            "notificationsEnabled" to notificationsEnabled,
            "exactAlarmAllowed" to exactAlarmAllowed,
            "ignoringBatteryOptimization" to ignoringBattery,
            "dndAccessGranted" to dndAccess,
            "adhanChannelMuted" to adhanMuted,
            "scheduledAlarmCount" to scheduledCount,
            "manufacturer" to Build.MANUFACTURER,
            "model" to Build.MODEL,
            "sdkInt" to Build.VERSION.SDK_INT
        )
    }

    private fun setMosqueSilentMode(enabled: Boolean): Boolean {
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (!nm.isNotificationPolicyAccessGranted) return false
        return if (enabled) {
            previousInterruptionFilter = nm.currentInterruptionFilter
            nm.setInterruptionFilter(NotificationManager.INTERRUPTION_FILTER_PRIORITY)
            true
        } else {
            nm.setInterruptionFilter(previousInterruptionFilter ?: NotificationManager.INTERRUPTION_FILTER_ALL)
            true
        }
    }

    private fun getLastKnownLocation(): Map<String, Any>? {
        val lm = getSystemService(Context.LOCATION_SERVICE) as LocationManager
        val providers = listOf(LocationManager.GPS_PROVIDER, LocationManager.NETWORK_PROVIDER)
        for (p in providers) {
            try {
                val loc = lm.getLastKnownLocation(p)
                if (loc != null) {
                    return mapOf("lat" to loc.latitude, "lng" to loc.longitude, "accuracy" to loc.accuracy.toDouble())
                }
            } catch (_: SecurityException) {
                return null
            }
        }
        return null
    }

    private fun broadcastWidgetUpdates() {
        val mgr = AppWidgetManager.getInstance(this)
        val classes = listOf(
            NextPrayerWidgetProvider::class.java,
            DailyTimetableWidgetProvider::class.java,
            DailyVerseWidgetProvider::class.java
        )
        for (cls in classes) {
            val ids = mgr.getAppWidgetIds(ComponentName(this, cls))
            if (ids.isNotEmpty()) {
                val i = Intent(this, cls).apply {
                    action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
                    putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
                }
                sendBroadcast(i)
            }
        }
    }
}
