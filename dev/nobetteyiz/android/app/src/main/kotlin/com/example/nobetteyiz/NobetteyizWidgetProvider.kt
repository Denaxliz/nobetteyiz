package com.example.nobetteyiz

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.widget.RemoteViews

class NobetteyizWidgetProvider : AppWidgetProvider() {

    companion object {
        const val ACTION_WIDGET_REFRESH = "com.example.nobetteyiz.ACTION_WIDGET_REFRESH"
        private const val PREFS_NAME = "FlutterSharedPreferences"

        fun tumWidgetlariGuncelle(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val component = ComponentName(context, NobetteyizWidgetProvider::class.java)
            val ids = manager.getAppWidgetIds(component)
            if (ids != null && ids.isNotEmpty()) {
                val provider = NobetteyizWidgetProvider()
                provider.onUpdate(context, manager, ids)
            }
        }
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            widgetGuncelle(context, appWidgetManager, appWidgetId)
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.action
        if (
            action == ACTION_WIDGET_REFRESH ||
            action == Intent.ACTION_TIME_CHANGED ||
            action == Intent.ACTION_TIMEZONE_CHANGED ||
            action == Intent.ACTION_DATE_CHANGED
        ) {
            tumWidgetlariGuncelle(context)
            return
        }
        super.onReceive(context, intent)
    }

    private fun widgetGuncelle(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int
    ) {
        val views = RemoteViews(context.packageName, R.layout.nobetteyiz_widget)
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

        val bugunTarih = prefs.getString("flutter.widget_bugun_tarih", null) ?: "27 Kas"
        val bugunKod = prefs.getString("flutter.widget_bugun_kod", null) ?: "GÜN"
        val bugunBaslik = prefs.getString("flutter.widget_bugun_baslik", null) ?: "Gündüz Vardiyası"
        val bugunSaat = prefs.getString("flutter.widget_bugun_saat", null) ?: "12 Saatlik Vardiya"
        val notOzeti = prefs.getString("flutter.widget_not_ozeti", null) ?: "Nöbet detayı için dokun"
        val yarinSatiri = prefs.getString("flutter.widget_yarin_satiri", null)
            ?: "Yarın (28 Kas): Gündüz Vardiyası [GÜN]"

        val rozetRenkHex = prefs.getString("flutter.widget_rozet_renk", null) ?: "#F59E0B"
        val rozetRenk = try {
            Color.parseColor(rozetRenkHex)
        } catch (_: Exception) {
            Color.parseColor("#3B82F6")
        }

        views.setTextViewText(R.id.widget_bugun_tarih, bugunTarih)
        views.setTextViewText(R.id.widget_bugun_kod, bugunKod)
        views.setTextViewText(R.id.widget_bugun_baslik, bugunBaslik)
        views.setTextViewText(R.id.widget_bugun_saat, bugunSaat)
        views.setTextViewText(R.id.widget_not_ozeti, notOzeti)
        views.setTextViewText(R.id.widget_yarin_satiri, yarinSatiri)
        views.setInt(R.id.widget_bugun_kod, "setBackgroundColor", rozetRenk)

        val launchIntent = context.packageManager.getLaunchIntentForPackage(context.packageName)
            ?.apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
        if (launchIntent != null) {
            val openPending = PendingIntent.getActivity(
                context,
                appWidgetId,
                launchIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_root, openPending)
        }

        val refreshIntent = Intent(context, NobetteyizWidgetProvider::class.java).apply {
            action = ACTION_WIDGET_REFRESH
        }
        val refreshPending = PendingIntent.getBroadcast(
            context,
            appWidgetId + 1000,
            refreshIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        views.setOnClickPendingIntent(R.id.widget_yenile_btn, refreshPending)

        appWidgetManager.updateAppWidget(appWidgetId, views)
    }
}