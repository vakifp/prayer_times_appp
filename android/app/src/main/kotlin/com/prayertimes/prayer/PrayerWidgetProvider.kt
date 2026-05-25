package com.prayertimes.prayer

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import com.prayertimes.prayer.R

class PrayerWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray, widgetData: android.content.SharedPreferences) {
        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.prayer_widget).apply {
                setTextViewText(R.id.city_name, widgetData.getString("city_name", "Unknown Location"))
                setTextViewText(R.id.next_prayer_name, widgetData.getString("next_prayer_name", "Next Prayer"))
                setTextViewText(R.id.next_prayer_time, widgetData.getString("next_prayer_time", "--:--"))
                
                setTextViewText(R.id.subhi, widgetData.getString("subhi", "--:--"))
                setTextViewText(R.id.dhuhr, widgetData.getString("dhuhr", "--:--"))
                setTextViewText(R.id.asr, widgetData.getString("asr", "--:--"))
                setTextViewText(R.id.maghrib, widgetData.getString("maghrib", "--:--"))
                setTextViewText(R.id.isha, widgetData.getString("isha", "--:--"))
            }
            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
