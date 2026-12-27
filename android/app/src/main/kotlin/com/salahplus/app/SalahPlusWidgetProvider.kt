package com.salahplus.app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

class NextPrayerWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val prefs = context.getSharedPreferences("salah_plus_widgets", Context.MODE_PRIVATE)
        val openPi = PendingIntent.getActivity(
            context, 0, Intent(context, MainActivity::class.java),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        for (id in ids) {
            val rv = RemoteViews(context.packageName, R.layout.widget_next_prayer)
            rv.setTextViewText(R.id.tv_next_prayer, prefs.getString("next_prayer", "Dhuhr"))
            rv.setTextViewText(R.id.tv_prayer_time, prefs.getString("next_time", "Open Salah Plus"))
            rv.setTextViewText(R.id.tv_hijri, prefs.getString("hijri_date", ""))
            rv.setTextViewText(R.id.tv_location, prefs.getString("location_label", "Kolkata • Tap to open"))
            rv.setOnClickPendingIntent(R.id.widget_root, openPi)
            manager.updateAppWidget(id, rv)
        }
    }
}

class DailyTimetableWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val prefs = context.getSharedPreferences("salah_plus_widgets", Context.MODE_PRIVATE)
        val openPi = PendingIntent.getActivity(
            context, 0, Intent(context, MainActivity::class.java),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        for (id in ids) {
            val rv = RemoteViews(context.packageName, R.layout.widget_daily_timetable)
            rv.setTextViewText(R.id.tv_timetable_title, prefs.getString("timetable_title", "SALAH PLUS • MASJID TIMETABLE"))
            rv.setTextViewText(R.id.tv_timetable_body, prefs.getString("timetable_body", "Open Salah Plus to sync today's timetable."))
            rv.setOnClickPendingIntent(R.id.widget_root, openPi)
            manager.updateAppWidget(id, rv)
        }
    }
}

class DailyVerseWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val prefs = context.getSharedPreferences("salah_plus_widgets", Context.MODE_PRIVATE)
        val openPi = PendingIntent.getActivity(
            context, 0, Intent(context, MainActivity::class.java),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        for (id in ids) {
            val rv = RemoteViews(context.packageName, R.layout.widget_daily_verse)
            rv.setTextViewText(R.id.tv_verse_text, prefs.getString("daily_verse_text", "Open Salah Plus for today's verified Quran verse."))
            rv.setTextViewText(R.id.tv_verse_ref, prefs.getString("daily_verse_ref", ""))
            rv.setOnClickPendingIntent(R.id.widget_root, openPi)
            manager.updateAppWidget(id, rv)
        }
    }
}
