package com.example.kickoff_widget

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

class WidgetProvider : HomeWidgetProvider() {

    companion object {
        private const val ACTION_AUTO_UPDATE = "com.example.kickoff_widget.ACTION_AUTO_UPDATE"
    }

    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray, widgetData: SharedPreferences) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.widget_layout)

            val intent = Intent(context, MainActivity::class.java)
            val flags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            } else {
                PendingIntent.FLAG_UPDATE_CURRENT
            }
            val pendingIntent = PendingIntent.getActivity(context, 0, intent, flags)
            views.setOnClickPendingIntent(R.id.widget_container, pendingIntent)

            val homeTeamName = widgetData.getString("home_team_name", "Home")
            val awayTeamName = widgetData.getString("away_team_name", "Away")
            val matchTime = widgetData.getString("match_time", "N/A")
            val matchTimestamp = widgetData.getString("match_timestamp", "0")?.toLongOrNull() ?: 0L
            val homeBadgePath = widgetData.getString("home_badge_path", null)
            val awayBadgePath = widgetData.getString("away_badge_path", null)

            val isHomeSelected = widgetData.getBoolean("is_home_team_selected", false)
            val isAwaySelected = widgetData.getBoolean("is_away_team_selected", false)

            val selectedColor = context.getColor(R.color.selected_team_gold)
            val defaultColor = Color.WHITE // Podrazumevana bela boja

            views.setTextColor(R.id.home_team_name, if (isHomeSelected) selectedColor else defaultColor)

            views.setTextColor(R.id.away_team_name, if (isAwaySelected) selectedColor else defaultColor)

            views.setTextViewText(R.id.home_team_name, homeTeamName)
            views.setTextViewText(R.id.away_team_name, awayTeamName)
            views.setTextViewText(R.id.match_time, matchTime)

            if (homeBadgePath != null) {
                val bitmap = BitmapFactory.decodeFile(homeBadgePath)
                if (bitmap != null) {
                    views.setImageViewBitmap(R.id.home_team_badge, bitmap)
                } else {
                    views.setImageViewResource(R.id.home_team_badge, R.mipmap.ic_launcher)
                }
            } else {
                views.setImageViewResource(R.id.home_team_badge, R.mipmap.ic_launcher)
            }

            if (awayBadgePath != null) {
                val bitmap = BitmapFactory.decodeFile(awayBadgePath)
                if (bitmap != null) {
                    views.setImageViewBitmap(R.id.away_team_badge, bitmap)
                } else {
                    views.setImageViewResource(R.id.away_team_badge, R.mipmap.ic_launcher)
                }
            } else {
                views.setImageViewResource(R.id.away_team_badge, R.mipmap.ic_launcher)
            }

            val countdownText = getCountdownText(matchTimestamp)
            views.setTextViewText(R.id.countdown_text, countdownText)

            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }

    private fun getCountdownText(matchTimestamp: Long): String {
        if (matchTimestamp == 0L) return ""
        val diff = matchTimestamp - System.currentTimeMillis()
        if (diff <= 0) return "Match is live!"
        val days = TimeUnit.MILLISECONDS.toDays(diff)
        val hours = TimeUnit.MILLISECONDS.toHours(diff) % 24
        val minutes = TimeUnit.MILLISECONDS.toMinutes(diff) % 60
        return "Starts in: ${days}d, ${hours}h, ${minutes}m"
    }

    // --- SVE ISPOD OVE LINIJE JE NOVO ---

    override fun onEnabled(context: Context) {
        super.onEnabled(context)
        scheduleNextUpdate(context)
    }

    override fun onDisabled(context: Context) {
        super.onDisabled(context)
        cancelAlarm(context)
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (ACTION_AUTO_UPDATE == intent.action) {
            val widgetData = context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
            val appWidgetManager = AppWidgetManager.getInstance(context)
            val appWidgetIds = appWidgetManager.getAppWidgetIds(ComponentName(context, WidgetProvider::class.java))
            
            onUpdate(context, appWidgetManager, appWidgetIds, widgetData)
            scheduleNextUpdate(context)
        }
    }

    private fun createUpdatePendingIntent(context: Context): PendingIntent {
        val intent = Intent(context, WidgetProvider::class.java).apply {
            action = ACTION_AUTO_UPDATE
        }
        val flags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        } else {
            PendingIntent.FLAG_UPDATE_CURRENT
        }
        return PendingIntent.getBroadcast(context, 0, intent, flags)
    }

    private fun scheduleNextUpdate(context: Context) {
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val currentTime = System.currentTimeMillis()
        val delay = 60000 - (currentTime % 60000)
        val nextUpdateTime = currentTime + delay
        val pendingIntent = createUpdatePendingIntent(context)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            alarmManager.setExactAndAllowWhileIdle(AlarmManager.RTC, nextUpdateTime, pendingIntent)
        } else {
            alarmManager.setExact(AlarmManager.RTC, nextUpdateTime, pendingIntent)
        }
    }

    private fun cancelAlarm(context: Context) {
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        alarmManager.cancel(createUpdatePendingIntent(context))
    }
}