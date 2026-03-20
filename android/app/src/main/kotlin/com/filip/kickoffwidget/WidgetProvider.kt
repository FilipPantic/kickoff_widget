package com.filip.kickoffwidget

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.BitmapFactory
import android.os.Build
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import java.util.concurrent.TimeUnit
import android.graphics.Color
import android.util.Log

class WidgetProvider : HomeWidgetProvider() {

    companion object {
        private const val ACTION_AUTO_UPDATE = "com.filip.kickoffwidget.ACTION_AUTO_UPDATE"
    }

    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray, widgetData: SharedPreferences) {
        // Koristimo widgetData koji nam obezbeđuje biblioteka
        updateUI(context, appWidgetManager, appWidgetIds, widgetData)
    }

    private fun updateUI(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray, widgetData: SharedPreferences) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.widget_layout)

            val homeTeamName = widgetData.getString("home_team_name", "Home")
            val awayTeamName = widgetData.getString("away_team_name", "Away")
            val matchTime = widgetData.getString("match_time", "N/A")
            val matchTimestamp = widgetData.getString("match_timestamp", "0")?.toLongOrNull() ?: 0L
            
            val homeBadgePath = widgetData.getString("home_badge_path", null)
            val awayBadgePath = widgetData.getString("away_badge_path", null)

            // Boje
            val gold = Color.parseColor("#FFD700")
            val white = Color.WHITE
            val isHome = widgetData.getBoolean("is_home_team_selected", false)
            val isAway = widgetData.getBoolean("is_away_team_selected", false)

            views.setTextColor(R.id.home_team_name, if (isHome) gold else white)
            views.setTextColor(R.id.away_team_name, if (isAway) gold else white)

            views.setTextViewText(R.id.home_team_name, homeTeamName)
            views.setTextViewText(R.id.away_team_name, awayTeamName)
            views.setTextViewText(R.id.match_time, matchTime)

            // Slike
            try {
                if (homeBadgePath != null) {
                    val bmp = BitmapFactory.decodeFile(homeBadgePath)
                    if (bmp != null) views.setImageViewBitmap(R.id.home_team_badge, bmp)
                }
                if (awayBadgePath != null) {
                    val bmp = BitmapFactory.decodeFile(awayBadgePath)
                    if (bmp != null) views.setImageViewBitmap(R.id.away_team_badge, bmp)
                }
            } catch (e: Exception) { }

            views.setTextViewText(R.id.countdown_text, getCountdownText(matchTimestamp))

            // Klik otvara aplikaciju
            val intent = Intent(context, MainActivity::class.java)
            val pendingIntent = PendingIntent.getActivity(context, 0, intent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
            views.setOnClickPendingIntent(R.id.widget_container, pendingIntent)

            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }

    private fun getCountdownText(timestamp: Long): String {
        if (timestamp <= 0L) return ""
        val diff = timestamp - System.currentTimeMillis()
        if (diff <= 0) return "Match is live!"
        val d = TimeUnit.MILLISECONDS.toDays(diff)
        val h = TimeUnit.MILLISECONDS.toHours(diff) % 24
        val m = TimeUnit.MILLISECONDS.toMinutes(diff) % 60
        return "Starts in: ${d}d, ${h}h, ${m}m"
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (intent.action == ACTION_AUTO_UPDATE) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, WidgetProvider::class.java))
            // OVDE JE REŠENJE: Uzimamo bazu pod tačnim imenom koje Flutter koristi
            val prefs = context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
            updateUI(context, manager, ids, prefs)
            scheduleNextUpdate(context)
        }
    }

    private fun scheduleNextUpdate(context: Context) {
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(context, WidgetProvider::class.java).apply { action = ACTION_AUTO_UPDATE }
        val pendingIntent = PendingIntent.getBroadcast(context, 0, intent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        val nextUpdate = System.currentTimeMillis() + (60000 - System.currentTimeMillis() % 60000)
        alarmManager.setExactAndAllowWhileIdle(AlarmManager.RTC, nextUpdate, pendingIntent)
    }

    override fun onEnabled(context: Context) {
        super.onEnabled(context)
        scheduleNextUpdate(context)
    }
}