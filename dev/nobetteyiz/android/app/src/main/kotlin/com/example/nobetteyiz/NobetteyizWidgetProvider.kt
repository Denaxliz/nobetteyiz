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

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            guncelleWidget(context, appWidgetManager, appWidgetId)
        }
    }

    companion object {
        private const val PREFS_NAME = "FlutterSharedPreferences"

        private fun prefsIntGuvenli(
            prefs: android.content.SharedPreferences,
            key: String,
            varsayilan: Int
        ): Int {
            val raw = prefs.all[key] ?: return varsayilan
            return when (raw) {
                is Int -> raw
                is Long -> raw.toInt()
                is Number -> raw.toInt()
                else -> varsayilan
            }
        }

        fun tumWidgetlariGuncelle(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(
                ComponentName(context, NobetteyizWidgetProvider::class.java)
            )
            if (ids.isNotEmpty()) {
                for (id in ids) {
                    guncelleWidget(context, manager, id)
                }
            }
        }

        fun guncelleWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

            val bugunBaslik = prefs.getString("flutter.widget_bugun_baslik", "Nöbet Bilgisi") ?: "Nöbet Bilgisi"
            val bugunKod = prefs.getString("flutter.widget_bugun_kod", "NÖBET") ?: "NÖBET"
            val bugunTarih = prefs.getString("flutter.widget_bugun_tarih", "") ?: ""
            val bugunSaat = prefs.getString("flutter.widget_bugun_saat", "Uygulamayı açarak güncelle") ?: "Uygulamayı açarak güncelle"
            val bugunRenk = prefsIntGuvenli(prefs, "flutter.widget_bugun_renk", Color.parseColor("#3B82F6"))

            val yarinBaslik = prefs.getString("flutter.widget_yarin_baslik", "Planlanmadı") ?: "Planlanmadı"
            val yarinKod = prefs.getString("flutter.widget_yarin_kod", "") ?: ""
            val yarinTarih = prefs.getString("flutter.widget_yarin_tarih", "") ?: ""
            val notOzeti = prefs.getString("flutter.widget_not_ozeti", "Nöbet detayı için dokun") ?: "Nöbet detayı için dokun"

            val views = RemoteViews(context.packageName, R.layout.nobetteyiz_widget)
            views.setTextViewText(R.id.widget_bugun_baslik, bugunBaslik)
            views.setTextViewText(R.id.widget_bugun_kod, bugunKod)
            views.setTextViewText(R.id.widget_bugun_tarih, bugunTarih)
            views.setTextViewText(R.id.widget_bugun_saat, bugunSaat)
            views.setTextViewText(R.id.widget_not_ozeti, notOzeti)

            val yarinMetni = if (yarinKod.isNotEmpty()) {
                "Yarın ($yarinTarih): $yarinBaslik [$yarinKod]"
            } else {
                "Yarın ($yarinTarih): $yarinBaslik"
            }
            views.setTextViewText(R.id.widget_yarin_satiri, yarinMetni)
            views.setInt(R.id.widget_bugun_kod, "setBackgroundColor", bugunRenk)

            val launchIntent = context.packageManager.getLaunchIntentForPackage(context.packageName)
            if (launchIntent != null) {
                launchIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
                val pendingIntent = PendingIntent.getActivity(
                    context,
                    0,
                    launchIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                views.setOnClickPendingIntent(R.id.widget_root, pendingIntent)
            }

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}