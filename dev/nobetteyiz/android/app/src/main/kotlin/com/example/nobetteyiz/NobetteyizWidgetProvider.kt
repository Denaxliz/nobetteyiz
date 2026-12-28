package com.example.nobetteyiz

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.util.Log
import android.widget.RemoteViews
import org.json.JSONArray
import org.json.JSONObject
import java.util.Calendar
import java.util.Locale
import java.util.TimeZone

class NobetteyizWidgetProvider : AppWidgetProvider() {

    companion object {
        private const val TAG = "NobetteyizWidget"
        const val ACTION_WIDGET_REFRESH = "com.example.nobetteyiz.ACTION_WIDGET_REFRESH"
        const val ACTION_GECE_YARISI_YENILE = "com.example.nobetteyiz.action.GECE_YARISI_YENILE"
        private const val PREFS_NAME = "FlutterSharedPreferences"
        private const val DOUBLE_PREFIX = "VGhpcyBpcyB0aGUgcHJlZml4IGZvciBEb3VibGUu"

        private val KISA_AYLAR = arrayOf(
            "Oca", "Şub", "Mar", "Nis", "May", "Haz",
            "Tem", "Ağu", "Eyl", "Eki", "Kas", "Ara"
        )

        private val VARDIYA_ADLARI = arrayOf(
            "Gündüz Vardiyası",
            "Sabah Vardiyası",
            "Akşam Vardiyası",
            "Gece Vardiyası",
            "İzin / İstirahat"
        )

        private val VARDIYA_KODLARI = arrayOf("GÜN", "SAB", "AKŞ", "GECE", "İZİN")

        fun tumWidgetlariGuncelle(context: Context) {
            try {
                val manager = AppWidgetManager.getInstance(context)
                val component = ComponentName(context, NobetteyizWidgetProvider::class.java)
                val ids = manager.getAppWidgetIds(component)
                if (ids != null && ids.isNotEmpty()) {
                    val provider = NobetteyizWidgetProvider()
                    provider.onUpdate(context, manager, ids)
                }
            } catch (e: Exception) {
                Log.e(TAG, "tumWidgetlariGuncelle hatası", e)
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
            action == ACTION_GECE_YARISI_YENILE ||
            action == Intent.ACTION_TIME_CHANGED ||
            action == Intent.ACTION_TIMEZONE_CHANGED ||
            action == Intent.ACTION_DATE_CHANGED ||
            action == Intent.ACTION_BOOT_COMPLETED
        ) {
            tumWidgetlariGuncelle(context)
            return
        }
        super.onReceive(context, intent)
    }

    private fun readFlutterDouble(prefs: SharedPreferences, key: String, fallback: Double): Double {
        return try {
            val all = prefs.all
            when (val raw = all[key]) {
                is Double -> raw
                is Float -> raw.toDouble()
                is Long -> raw.toDouble()
                is Int -> raw.toDouble()
                is String -> {
                    val cleaned = if (raw.startsWith(DOUBLE_PREFIX)) {
                        raw.removePrefix(DOUBLE_PREFIX)
                    } else {
                        raw
                    }
                    cleaned.toDoubleOrNull() ?: fallback
                }
                else -> fallback
            }
        } catch (_: Exception) {
            fallback
        }
    }

    private fun readFlutterLong(prefs: SharedPreferences, key: String): Long? {
        return try {
            when (val raw = prefs.all[key]) {
                is Long -> raw
                is Int -> raw.toLong()
                is String -> raw.toLongOrNull()
                else -> null
            }
        } catch (_: Exception) {
            null
        }
    }

    private fun gunAnahtari(cal: Calendar): String {
        val y = cal.get(Calendar.YEAR)
        val m = cal.get(Calendar.MONTH) + 1
        val d = cal.get(Calendar.DAY_OF_MONTH)
        return String.format(Locale.US, "%04d-%02d-%02d", y, m, d)
    }

    private fun kisaTarih(cal: Calendar): String {
        val d = cal.get(Calendar.DAY_OF_MONTH)
        val m = cal.get(Calendar.MONTH).coerceIn(0, 11)
        return "$d ${KISA_AYLAR[m]}"
    }

    private fun saatFormatla(saat: Double): String {
        return if (saat % 1.0 == 0.0) {
            saat.toInt().toString()
        } else {
            String.format(Locale.US, "%.1f", saat)
        }
    }

    private fun utcGunNumarasi(year: Int, monthZeroBased: Int, dayOfMonth: Int): Long {
        val cal = Calendar.getInstance(TimeZone.getTimeZone("UTC")).apply {
            set(Calendar.YEAR, year)
            set(Calendar.MONTH, monthZeroBased)
            set(Calendar.DAY_OF_MONTH, dayOfMonth)
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
        return cal.timeInMillis / 86_400_000L
    }

    private fun dinamikVardiyaHesapla(
        hedefCal: Calendar,
        dongu: List<Int>,
        baslangicCal: Calendar,
        gunKayitlari: JSONObject?
    ): Int {
        val key = gunAnahtari(hedefCal)
        val detay = gunKayitlari?.optJSONObject(key)
        if (detay != null && detay.has("manuelVardiya") && !detay.isNull("manuelVardiya")) {
            val manuel = detay.optInt("manuelVardiya", -1)
            if (manuel in 0..4) return manuel
        }
        if (dongu.isEmpty()) return 4

        val hedefGun = utcGunNumarasi(
            hedefCal.get(Calendar.YEAR),
            hedefCal.get(Calendar.MONTH),
            hedefCal.get(Calendar.DAY_OF_MONTH)
        )
        val basGun = utcGunNumarasi(
            baslangicCal.get(Calendar.YEAR),
            baslangicCal.get(Calendar.MONTH),
            baslangicCal.get(Calendar.DAY_OF_MONTH)
        )
        val fark = hedefGun - basGun
        val mod = ((fark % dongu.size) + dongu.size) % dongu.size
        return dongu[mod.toInt()].coerceIn(0, 4)
    }

    private fun widgetGuncelle(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int
    ) {
        try {
            val views = RemoteViews(context.packageName, R.layout.nobetteyiz_widget)
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

            val bugunCal = Calendar.getInstance()
            val yarinCal = Calendar.getInstance().apply { add(Calendar.DAY_OF_MONTH, 1) }

            val donguStr = prefs.getString("flutter.aktifDongu", null)
            val baslangicMs = readFlutterLong(prefs, "flutter.donguBaslangicMs")

            val bugunTarih: String
            val bugunKod: String
            val bugunBaslik: String
            val bugunSaat: String
            val notOzeti: String
            val yarinSatiri: String

            if (!donguStr.isNullOrEmpty() && baslangicMs != null) {
                val donguList = mutableListOf<Int>()
                val arr = JSONArray(donguStr)
                for (i in 0 until arr.length()) {
                    donguList.add(arr.optInt(i, 4).coerceIn(0, 4))
                }
                val baslangicCal = Calendar.getInstance().apply { timeInMillis = baslangicMs }
                val gunKayitlariStr = prefs.getString("flutter.gunKayitlari", null)
                val gunKayitlari = if (!gunKayitlariStr.isNullOrEmpty()) {
                    try {
                        JSONObject(gunKayitlariStr)
                    } catch (_: Exception) {
                        null
                    }
                } else {
                    null
                }

                val gunlukSaat = readFlutterDouble(prefs, "flutter.gunlukVardiyaSaati", 12.0)
                val bugunTip = dinamikVardiyaHesapla(bugunCal, donguList, baslangicCal, gunKayitlari)
                val yarinTip = dinamikVardiyaHesapla(yarinCal, donguList, baslangicCal, gunKayitlari)

                bugunTarih = kisaTarih(bugunCal)
                bugunKod = VARDIYA_KODLARI[bugunTip]
                bugunBaslik = VARDIYA_ADLARI[bugunTip]
                bugunSaat = if (bugunTip == 4) {
                    "İstirahat Günü"
                } else {
                    "${saatFormatla(gunlukSaat)} Saatlik Nöbet"
                }

                val bugunDetay = gunKayitlari?.optJSONObject(gunAnahtari(bugunCal))
                val hamNot = bugunDetay?.optString("not", "")?.trim().orEmpty()
                notOzeti = if (hamNot.isNotEmpty()) hamNot else "Nöbet detayı için dokun"

                val yarinTarihStr = kisaTarih(yarinCal)
                yarinSatiri = "Yarın ($yarinTarihStr): ${VARDIYA_ADLARI[yarinTip]} [${VARDIYA_KODLARI[yarinTip]}]"
            } else {
                bugunTarih = prefs.getString("flutter.widget_bugun_tarih", null) ?: kisaTarih(bugunCal)
                bugunKod = prefs.getString("flutter.widget_bugun_kod", null) ?: "--"
                bugunBaslik = prefs.getString("flutter.widget_bugun_baslik", null) ?: "Senkronizasyon Bekleniyor"
                bugunSaat = prefs.getString("flutter.widget_bugun_saat", null) ?: "Uygulamayı açın"
                notOzeti = prefs.getString("flutter.widget_not_ozeti", null) ?: "Nöbet detayı için dokun"
                yarinSatiri = prefs.getString("flutter.widget_yarin_satiri", null)
                    ?: "Yarın (${kisaTarih(yarinCal)}): Uygulamayı açarak güncelleyin"
            }

            views.setTextViewText(R.id.widget_bugun_tarih, bugunTarih)
            views.setTextViewText(R.id.widget_bugun_kod, bugunKod)
            views.setTextViewText(R.id.widget_bugun_baslik, bugunBaslik)
            views.setTextViewText(R.id.widget_bugun_saat, bugunSaat)
            views.setTextViewText(R.id.widget_not_ozeti, notOzeti)
            views.setTextViewText(R.id.widget_yarin_satiri, yarinSatiri)

            val launchIntent = (context.packageManager.getLaunchIntentForPackage(context.packageName)
                ?: Intent(context, MainActivity::class.java)).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val openPending = PendingIntent.getActivity(
                context,
                appWidgetId,
                launchIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_root, openPending)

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
        } catch (e: Exception) {
            Log.e(TAG, "widgetGuncelle hatası (id=$appWidgetId)", e)
        }
    }
}