package com.salahplus.app

import android.Manifest
import android.app.Activity
import android.app.AlarmManager
import android.app.NotificationManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.hardware.GeomagneticField
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.location.LocationManager
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.provider.OpenableColumns
import android.provider.Settings
import android.speech.tts.TextToSpeech
import android.view.Surface
import androidx.core.app.ActivityCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray
import java.io.File
import java.io.FileOutputStream
import java.net.HttpURLConnection
import java.net.URL
import java.util.Locale
import kotlin.math.atan2
import kotlin.math.cos
import kotlin.math.sin
import kotlin.math.sqrt

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.salahplus.app/native"
    private val COMPASS_CHANNEL = "com.salahplus.app/compass"
    private val AUDIO_EVENTS_CHANNEL = "com.salahplus.app/audio_events"

    private val REQ_NOTIF_PERM = 5001
    private val REQ_LOC_PERM = 5002
    private val REQ_PICK_AUDIO = 5003

    private var previousInterruptionFilter: Int? = null
    private var pendingAudioPickResult: MethodChannel.Result? = null
    private var compassLat = 22.5726f
    private var compassLng = 88.3639f
    private var tts: TextToSpeech? = null
    private var ttsReady = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        AdhanAlarmReceiver.ensureChannels(this)

        // Automatically request POST_NOTIFICATIONS on Android 13+ so prayer & hadith alerts work!
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            if (ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS)
                != PackageManager.PERMISSION_GRANTED
            ) {
                ActivityCompat.requestPermissions(
                    this,
                    arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                    REQ_NOTIF_PERM
                )
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "requestNotificationPermission" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                            ActivityCompat.requestPermissions(
                                this,
                                arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                                REQ_NOTIF_PERM
                            )
                        }
                        result.success(NotificationManagerCompat.from(this).areNotificationsEnabled())
                    }
                    "requestLocationPermission" -> {
                        if (ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_FINE_LOCATION)
                            != PackageManager.PERMISSION_GRANTED
                        ) {
                            ActivityCompat.requestPermissions(
                                this,
                                arrayOf(Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION),
                                REQ_LOC_PERM
                            )
                            result.success(false)
                        } else {
                            result.success(true)
                        }
                    }
                    "setCompassLocation" -> {
                        compassLat = (call.argument<Double>("lat") ?: 22.5726).toFloat()
                        compassLng = (call.argument<Double>("lng") ?: 88.3639).toFloat()
                        result.success(true)
                    }
                    "pickAudioFile" -> {
                        pendingAudioPickResult = result
                        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = "audio/*"
                            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION)
                        }
                        startActivityForResult(intent, REQ_PICK_AUDIO)
                    }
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
                        val title = call.argument<String>("title") ?: "Salah Plus — Test Adhan"
                        val body = call.argument<String>("body") ?: "Your prayer notification & Adhan sound are working."
                        val audioUrl = call.argument<String>("audioUrl") ?: "raw://adhan_makkah"
                        AdhanAlarmReceiver.showPrayerNotification(
                            this, 9901, title, body, "adhan_channel", audioUrl, true
                        )
                        result.success(true)
                    }
                    "getNotificationHealth" -> result.success(getNotificationHealth())
                    "openNotificationSettings" -> {
                        startActivity(Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
                            putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                        })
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
                    "playAudioQueue" -> {
                        val urls = ArrayList(call.argument<List<String>>("urls") ?: emptyList())
                        val titles = ArrayList(call.argument<List<String>>("titles") ?: emptyList())
                        val startIndex = call.argument<Int>("startIndex") ?: 0
                        val subtitle = call.argument<String>("subtitle") ?: "Quran Recitation"
                        val speed = (call.argument<Double>("speed") ?: 1.0).toFloat()
                        val intent = Intent(this, AdhanAudioService::class.java).apply {
                            action = AdhanAudioService.ACTION_PLAY_QUEUE
                            putStringArrayListExtra("urls", urls)
                            putStringArrayListExtra("titles", titles)
                            putExtra("startIndex", startIndex)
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
                    "consumeLaunchRoute" -> {
                        val route = intent?.getStringExtra("launch_route")
                        if (!route.isNullOrBlank()) {
                            val adhanId = intent?.getStringExtra("adhan_id") ?: "adhan_makkah"
                            val adhanTitle = intent?.getStringExtra("adhan_title") ?: "Adhan Call to Prayer"
                            intent?.removeExtra("launch_route")
                            result.success(mapOf("route" to route, "adhanId" to adhanId, "title" to adhanTitle))
                        } else {
                            result.success(null)
                        }
                    }
                    "downloadAndInstallApk" -> {
                        val url = call.argument<String>("url") ?: ""
                        val fileName = call.argument<String>("fileName") ?: "SalahPlus-update.apk"
                        if (url.isBlank()) {
                            result.error("INVALID_URL", "Empty APK URL", null)
                        } else {
                            downloadAndInstallApk(url, fileName)
                            result.success(true)
                        }
                    }
                    "speakText" -> {
                        val text = call.argument<String>("text") ?: ""
                        val lang = call.argument<String>("lang") ?: "ar"
                        if (tts == null) {
                            tts = TextToSpeech(this) { status ->
                                ttsReady = status == TextToSpeech.SUCCESS
                                if (ttsReady) {
                                    val loc = if (lang == "ar") Locale("ar") else Locale.ENGLISH
                                    val res = tts?.setLanguage(loc)
                                    if (res == TextToSpeech.LANG_MISSING_DATA || res == TextToSpeech.LANG_NOT_SUPPORTED) {
                                        tts?.language = Locale.ENGLISH
                                    }
                                    tts?.setSpeechRate(0.82f)
                                    tts?.speak(text, TextToSpeech.QUEUE_FLUSH, null, "salah_tts")
                                }
                            }
                        } else if (ttsReady) {
                            val loc = if (lang == "ar") Locale("ar") else Locale.ENGLISH
                            val res = tts?.setLanguage(loc)
                            if (res == TextToSpeech.LANG_MISSING_DATA || res == TextToSpeech.LANG_NOT_SUPPORTED) {
                                tts?.language = Locale.ENGLISH
                            }
                            tts?.setSpeechRate(0.82f)
                            tts?.speak(text, TextToSpeech.QUEUE_FLUSH, null, "salah_tts")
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
                    "getLastLocation" -> result.success(getLastKnownLocation())
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.error("NATIVE_ERROR", e.message, null)
            }
        }

        // Audio Playback State EventChannel
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, AUDIO_EVENTS_CHANNEL).setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    AdhanAudioService.eventSink = events
                }

                override fun onCancel(arguments: Any?) {
                    AdhanAudioService.eventSink = null
                }
            }
        )

        // True-North Declination-Corrected Compass EventChannel
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, COMPASS_CHANNEL).setStreamHandler(
            object : EventChannel.StreamHandler {
                private var sensorManager: SensorManager? = null
                private var listener: SensorEventListener? = null
                private val accelReading = FloatArray(3)
                private val magReading = FloatArray(3)
                private var hasAccel = false
                private var hasMag = false
                private var magStrength = 45.0
                private var smoothSin = 0.0
                private var smoothCos = 1.0
                private var initialized = false

                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    sensorManager = getSystemService(Context.SENSOR_SERVICE) as SensorManager
                    val rot = sensorManager?.getDefaultSensor(Sensor.TYPE_ROTATION_VECTOR)
                    val accel = sensorManager?.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)
                    val mag = sensorManager?.getDefaultSensor(Sensor.TYPE_MAGNETIC_FIELD)
                    if (rot == null && (accel == null || mag == null)) {
                        events?.success(mapOf("available" to false, "heading" to 0.0, "accuracy" to 0, "magneticField" to 0.0, "declination" to 0.0))
                        return
                    }

                    val declination = try {
                        GeomagneticField(compassLat, compassLng, 0f, System.currentTimeMillis()).declination.toDouble()
                    } catch (_: Exception) { 0.0 }

                    val alpha = 0.18 // gentle low-pass smoothing
                    fun emitHeading(magneticDeg: Double, accuracy: Int) {
                        val trueDeg = (magneticDeg + declination + 360.0) % 360.0
                        val rad = Math.toRadians(trueDeg)
                        if (!initialized) {
                            smoothSin = sin(rad)
                            smoothCos = cos(rad)
                            initialized = true
                        } else {
                            smoothSin = smoothSin * (1.0 - alpha) + sin(rad) * alpha
                            smoothCos = smoothCos * (1.0 - alpha) + cos(rad) * alpha
                        }
                        val smoothed = (Math.toDegrees(atan2(smoothSin, smoothCos)) + 360.0) % 360.0
                        events?.success(mapOf(
                            "available" to true,
                            "heading" to smoothed,
                            "accuracy" to accuracy,
                            "magneticField" to magStrength,
                            "declination" to declination
                        ))
                    }

                    fun computeAzimuth(rotationMatrix: FloatArray): Double {
                        val remapped = FloatArray(9)
                        val displayRot = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                            display?.rotation ?: Surface.ROTATION_0
                        } else {
                            @Suppress("DEPRECATION")
                            windowManager.defaultDisplay.rotation
                        }
                        when (displayRot) {
                            Surface.ROTATION_90 -> SensorManager.remapCoordinateSystem(rotationMatrix, SensorManager.AXIS_Y, SensorManager.AXIS_MINUS_X, remapped)
                            Surface.ROTATION_180 -> SensorManager.remapCoordinateSystem(rotationMatrix, SensorManager.AXIS_MINUS_X, SensorManager.AXIS_MINUS_Y, remapped)
                            Surface.ROTATION_270 -> SensorManager.remapCoordinateSystem(rotationMatrix, SensorManager.AXIS_MINUS_Y, SensorManager.AXIS_X, remapped)
                            else -> System.arraycopy(rotationMatrix, 0, remapped, 0, 9)
                        }
                        val orient = FloatArray(3)
                        SensorManager.getOrientation(remapped, orient)
                        return (Math.toDegrees(orient[0].toDouble()) + 360.0) % 360.0
                    }

                    listener = object : SensorEventListener {
                        override fun onSensorChanged(event: SensorEvent) {
                            when (event.sensor.type) {
                                Sensor.TYPE_ROTATION_VECTOR -> {
                                    val r = FloatArray(9)
                                    SensorManager.getRotationMatrixFromVector(r, event.values)
                                    emitHeading(computeAzimuth(r), event.accuracy)
                                }
                                Sensor.TYPE_ACCELEROMETER -> {
                                    System.arraycopy(event.values, 0, accelReading, 0, 3)
                                    hasAccel = true
                                }
                                Sensor.TYPE_MAGNETIC_FIELD -> {
                                    System.arraycopy(event.values, 0, magReading, 0, 3)
                                    hasMag = true
                                    magStrength = sqrt((magReading[0]*magReading[0] + magReading[1]*magReading[1] + magReading[2]*magReading[2]).toDouble())
                                    if (hasAccel && hasMag && rot == null) {
                                        val r = FloatArray(9)
                                        if (SensorManager.getRotationMatrix(r, null, accelReading, magReading)) {
                                            emitHeading(computeAzimuth(r), event.accuracy)
                                        }
                                    }
                                }
                            }
                        }
                        override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}
                    }
                    if (rot != null) sensorManager?.registerListener(listener, rot, SensorManager.SENSOR_DELAY_UI)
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

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val route = intent.getStringExtra("launch_route")
        if (!route.isNullOrBlank()) {
            val adhanId = intent.getStringExtra("adhan_id") ?: "adhan_makkah"
            val adhanTitle = intent.getStringExtra("adhan_title") ?: "Adhan Call to Prayer"
            AdhanAudioService.eventSink?.success(
                mapOf(
                    "state" to "open_adhan",
                    "route" to route,
                    "adhanId" to adhanId,
                    "title" to adhanTitle
                )
            )
            intent.removeExtra("launch_route")
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == REQ_PICK_AUDIO) {
            val res = pendingAudioPickResult
            pendingAudioPickResult = null
            if (resultCode == Activity.RESULT_OK && data?.data != null) {
                val uri = data.data!!
                try {
                    contentResolver.takePersistableUriPermission(uri, Intent.FLAG_GRANT_READ_URI_PERMISSION)
                } catch (_: Exception) {}
                var displayName = "Custom Audio"
                contentResolver.query(uri, null, null, null, null)?.use { c ->
                    if (c.moveToFirst()) {
                        val idx = c.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                        if (idx >= 0) displayName = c.getString(idx) ?: displayName
                    }
                }
                res?.success(mapOf("uri" to uri.toString(), "name" to displayName))
            } else {
                res?.success(null)
            }
        }
    }

    private fun scheduleAlarms(alarmsJson: String) {
        getSharedPreferences("salah_plus_alarms", Context.MODE_PRIVATE)
            .edit().putString("alarms_json", alarmsJson).apply()
        val arr = JSONArray(alarmsJson)
        val am = getSystemService(Context.ALARM_SERVICE) as AlarmManager
        cancelAllAlarms()
        val now = System.currentTimeMillis()
        var scheduled = 0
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
                putExtra("showVisual", obj.optBoolean("showVisual", true))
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
                scheduled++
            } catch (_: SecurityException) {
                am.set(AlarmManager.RTC_WAKEUP, triggerAt, pi)
                scheduled++
            }
        }
        getSharedPreferences("salah_plus_alarms", Context.MODE_PRIVATE)
            .edit().putInt("alarm_count", scheduled).apply()
    }

    private fun cancelAllAlarms() {
        val am = getSystemService(Context.ALARM_SERVICE) as AlarmManager
        for (id in 1000..1120) {
            val intent = Intent(this, AdhanAlarmReceiver::class.java).apply { action = AdhanAlarmReceiver.ACTION_PRAYER_ALARM }
            val pi = PendingIntent.getBroadcast(this, id, intent, PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE)
            if (pi != null) am.cancel(pi)
        }
        // Daily Hadith (2001..2007), Verse (2101..2107), and Dua (2201..2207)
        for (id in 2001..2220) {
            val intent = Intent(this, AdhanAlarmReceiver::class.java).apply { action = AdhanAlarmReceiver.ACTION_PRAYER_ALARM }
            val pi = PendingIntent.getBroadcast(this, id, intent, PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE)
            if (pi != null) am.cancel(pi)
        }
    }

    override fun onDestroy() {
        try { tts?.stop(); tts?.shutdown() } catch (_: Exception) {}
        tts = null
        super.onDestroy()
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
        for (p in listOf(LocationManager.GPS_PROVIDER, LocationManager.NETWORK_PROVIDER)) {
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

    private fun downloadAndInstallApk(apkUrl: String, fileName: String) {
        val handler = Handler(Looper.getMainLooper())
        fun emitUpdate(state: String, progress: Int, error: String = "") {
            handler.post {
                try {
                    AdhanAudioService.eventSink?.success(
                        mapOf("state" to state, "progress" to progress, "error" to error)
                    )
                } catch (_: Exception) {}
            }
        }
        Thread {
            try {
                emitUpdate("update_progress", 1)
                var currentUrl = apkUrl
                var conn: HttpURLConnection
                var redirects = 0
                while (true) {
                    conn = (URL(currentUrl).openConnection() as HttpURLConnection).apply {
                        instanceFollowRedirects = true
                        connectTimeout = 15000
                        readTimeout = 30000
                    }
                    val code = conn.responseCode
                    if (code in 300..399 && redirects < 6) {
                        val loc = conn.getHeaderField("Location")
                        conn.disconnect()
                        if (loc.isNullOrBlank()) throw IllegalStateException("Empty redirect location")
                        currentUrl = loc
                        redirects++
                    } else break
                }
                if (conn.responseCode !in 200..299) {
                    throw IllegalStateException("Server returned HTTP ${conn.responseCode}")
                }
                val total = conn.contentLengthLong.coerceAtLeast(1L)
                val dir = getExternalFilesDir(Environment.DIRECTORY_DOWNLOADS) ?: cacheDir
                if (!dir.exists()) dir.mkdirs()
                val outFile = File(dir, fileName)
                if (outFile.exists()) outFile.delete()
                conn.inputStream.use { input ->
                    FileOutputStream(outFile).use { output ->
                        val buf = ByteArray(16 * 1024)
                        var readTotal = 0L
                        var lastPct = 0
                        while (true) {
                            val r = input.read(buf)
                            if (r <= 0) break
                            output.write(buf, 0, r)
                            readTotal += r
                            val pct = ((readTotal * 100L) / total).toInt().coerceIn(0, 99)
                            if (pct > lastPct) {
                                lastPct = pct
                                emitUpdate("update_progress", pct)
                            }
                        }
                    }
                }
                conn.disconnect()
                emitUpdate("update_done", 100)
                handler.post {
                    try {
                        val uri = FileProvider.getUriForFile(this, "$packageName.fileprovider", outFile)
                        val install = Intent(Intent.ACTION_VIEW).apply {
                            setDataAndType(uri, "application/vnd.android.package-archive")
                            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
                        }
                        startActivity(install)
                    } catch (e: Exception) {
                        emitUpdate("update_error", 0, e.message ?: "Unable to launch installer")
                    }
                }
            } catch (e: Exception) {
                emitUpdate("update_error", 0, e.message ?: "Download failed")
            }
        }.start()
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
                sendBroadcast(Intent(this, cls).apply {
                    action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
                    putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
                })
            }
        }
    }
}
