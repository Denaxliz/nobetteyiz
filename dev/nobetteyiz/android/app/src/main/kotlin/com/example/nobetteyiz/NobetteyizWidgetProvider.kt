package com.example.nobetteyiz

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.os.Build
import android.widget.RemoteViews
import org.json.JSONArray
import org.json.JSONObject
import java.util.Calendar
import java.util.Locale
import java.util.TimeZone
import java.util.concurrent.TimeUnit

class NobetteyizWidgetProvider : AppWidgetProvider() {

    override fun onEnabled(context: Context) {
        super.onEnabled(context)
        geceYarisiYenilemeyiPlanla(context)
    }

    override fun onDisabled(context: Context) {
        super.onDisabled(context)
        geceYarisiYenilemeyiIptalEt(context)
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            guncelleWidget(context, appWidgetManager, appWidgetId)
        }
        geceYarisiYenilemeyiPlanla(context)
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        when (intent.action) {
            ACTION_WIDGET_ELLE_YENILE -> {
                tumWidgetlariGuncelle(context)
            }
            ACTION_GECE_YARISI_YENILE,
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_TIME_SET,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED -> {
                tumWidgetlariGuncelle(context)
                geceYarisiYenilemeyiPlanla(context)
            }
        }
    }

    companion object {
        private const val PREFS_NAME = "FlutterSharedPreferences"
        private const val ACTION_GECE_YARISI_YENILE =
            "com.example.nobetteyiz.action.GECE_YARISI_YENILE"
        private const val ACTION_WIDGET_ELLE_YENILE =
            "com.example.nobetteyiz.action.WIDGET_ELLE_YENILE"
        private const val ALARM_REQUEST_CODE = 20260001
        private const val YENILE_REQUEST_CODE = 20260002

        private val KISA_AYLAR = arrayOf(
            "Oca", "Şub", "Mar", "Nis", "May", "Haz",
            "Tem", "Ağu", "Eyl", "Eki", "Kas", "Ara"
        )

        private val VARDIYA_TIPLERI = arrayOf(
            "gunduz", "sabah", "aksam", "gece", "izin"
        )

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

        private fun prefsLongGuvenli(
            prefs: android.content.SharedPreferences,
            key: String
        ): Long? {
            val raw = prefs.all[key] ?: return null
            return when (raw) {
                is Long -> raw
                is Int -> raw.toLong()
                is Number -> raw.toLong()
                else -> null
            }
        }

        private fun prefsDoubleGuvenli(
            prefs: android.content.SharedPreferences,
            key: String,
            varsayilan: Double
        ): Double {
            val raw = prefs.all[key] ?: return varsayilan
            return when (raw) {
                is Double -> raw
                is Float -> raw.toDouble()
                is Long -> raw.toDouble()
                is Int -> raw.toDouble()
                is Number -> raw.toDouble()
                else -> varsayilan
            }
        }

        private fun tarihAnahtari(cal: Calendar): String {
            val y = cal.get(Calendar.YEAR)
            val m = cal.get(Calendar.MONTH) + 1
            val d = cal.get(Calendar.DAY_OF_MONTH)
            return String.format(Locale.US, "%04d-%02d-%02d", y, m, d)
        }

        private fun tarihKisa(cal: Calendar): String {
            val ayIdx = cal.get(Calendar.MONTH).coerceIn(0, 11)
            val gun = cal.get(Calendar.DAY_OF_MONTH)
            return "$gun ${KISA_AYLAR[ayIdx]}"
        }

        private fun vardiyaAdi(tip: String): String = when (tip) {
            "gunduz" -> "Gündüz Vardiyası"
            "sabah" -> "Sabah Vardiyası"
            "aksam" -> "Akşam Vardiyası"
            "gece" -> "Gece Vardiyası"
            "izin" -> "İzin / İstirahat"
            else -> "Nöbet Bilgisi"
        }

        private fun vardiyaKisaKod(tip: String): String = when (tip) {
            "gunduz" -> "GÜN"
            "sabah" -> "SAB"
            "aksam" -> "AKŞ"
            "gece" -> "GECE"
            "izin" -> "İZİN"
            else -> "NÖBET"
        }

        private fun vardiyaRengi(tip: String): Int = when (tip) {
            "gunduz", "sabah" -> Color.parseColor("#FFF59E0B")
            "aksam" -> Color.parseColor("#FFA855F7")
            "gece" -> Color.parseColor("#FF3B82F6")
            "izin" -> Color.parseColor("#FF10B981")
            else -> Color.parseColor("#FF3B82F6")
        }

        private fun saatFormatla(saat: Double): String {
            val tam = saat.toLong()
            return if (saat == tam.toDouble()) {
                tam.toString()
            } else {
                String.format(Locale.US, "%.1f", saat)
            }
        }

        private fun donguCoz(jsonStr: String?): List<String> {
            if (jsonStr.isNullOrEmpty()) return listOf("izin")
            return try {
                val arr = JSONArray(jsonStr)
                val liste = mutableListOf<String>()
                for (i in 0 until arr.length()) {
                    val item = arr.opt(i)
                    when (item) {
                        is Int -> liste.add(
                            VARDIYA_TIPLERI[item.coerceIn(0, VARDIYA_TIPLERI.lastIndex)]
                        )
                        is Number -> liste.add(
                            VARDIYA_TIPLERI[item.toInt().coerceIn(0, VARDIYA_TIPLERI.lastIndex)]
                        )
                        is String -> if (item in VARDIYA_TIPLERI) liste.add(item)
                    }
                }
                if (liste.isNotEmpty()) liste else listOf("izin")
            } catch (_: Exception) {
                listOf("izin")
            }
        }

        private fun gunKayitlariniCoz(jsonStr: String?): Map<String, JSONObject> {
            if (jsonStr.isNullOrEmpty()) return emptyMap()
            return try {
                val obj = JSONObject(jsonStr)
                val map = mutableMapOf<String, JSONObject>()
                val keys = obj.keys()
                while (keys.hasNext()) {
                    val key = keys.next()
                    val valObj = obj.optJSONObject(key)
                    if (valObj != null) {
                        map[key] = valObj
                    }
                }
                map
            } catch (_: Exception) {
                emptyMap()
            }
        }

        private fun gunVardiyasiniHesapla(
            hedefCal: Calendar,
            aktifDongu: List<String>,
            baslangicCal: Calendar,
            gunKaydi: JSONObject?
        ): String {
            if (gunKaydi != null && gunKaydi.has("manuelVardiya") && !gunKaydi.isNull("manuelVardiya")) {
                val rawManuel = gunKaydi.opt("manuelVardiya")
                when (rawManuel) {
                    is Int -> return VARDIYA_TIPLERI[rawManuel.coerceIn(0, VARDIYA_TIPLERI.lastIndex)]
                    is Number -> return VARDIYA_TIPLERI[rawManuel.toInt().coerceIn(0, VARDIYA_TIPLERI.lastIndex)]
                    is String -> if (rawManuel in VARDIYA_TIPLERI) return rawManuel
                }
            }
            if (aktifDongu.isEmpty()) return "izin"

            val utc = TimeZone.getTimeZone("UTC")
            val utcBaslangic = Calendar.getInstance(utc).apply {
                clear()
                set(
                    baslangicCal.get(Calendar.YEAR),
                    baslangicCal.get(Calendar.MONTH),
                    baslangicCal.get(Calendar.DAY_OF_MONTH)
                )
            }
            val utcHedef = Calendar.getInstance(utc).apply {
                clear()
                set(
                    hedefCal.get(Calendar.YEAR),
                    hedefCal.get(Calendar.MONTH),
                    hedefCal.get(Calendar.DAY_OF_MONTH)
                )
            }
            val diffMs = utcHedef.timeInMillis - utcBaslangic.timeInMillis
            val gunFarki = TimeUnit.MILLISECONDS.toDays(diffMs)
            val mod = (gunFarki % aktifDongu.size).toInt()
            val idx = if (mod < 0) mod + aktifDongu.size else mod
            return aktifDongu[idx]
        }

        private fun geceYarisiAlarmPendingIntent(context: Context): PendingIntent {
            val intent = Intent(context, NobetteyizWidgetProvider::class.java).apply {
                action = ACTION_GECE_YARISI_YENILE
            }
            val flags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            return PendingIntent.getBroadcast(context, ALARM_REQUEST_CODE, intent, flags)
        }

        private fun elleYenilePendingIntent(context: Context): PendingIntent {
            val intent = Intent(context, NobetteyizWidgetProvider::class.java).apply {
                action = ACTION_WIDGET_ELLE_YENILE
            }
            val flags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            return PendingIntent.getBroadcast(context, YENILE_REQUEST_CODE, intent, flags)
        }

        fun geceYarisiYenilemeyiPlanla(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(
                ComponentName(context, NobetteyizWidgetProvider::class.java)
            )
            if (ids.isEmpty()) {
                geceYarisiYenilemeyiIptalEt(context)
                return
            }

            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager
                ?: return

            val hedefZaman = Calendar.getInstance().apply {
                timeInMillis = System.currentTimeMillis()
                add(Calendar.DAY_OF_YEAR, 1)
                set(Calendar.HOUR_OF_DAY, 0)
                set(Calendar.MINUTE, 1)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
            }

            val pendingIntent = geceYarisiAlarmPendingIntent(context)
            alarmManager.cancel(pendingIntent)

            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    alarmManager.setAndAllowWhileIdle(
                        AlarmManager.RTC_WAKEUP,
                        hedefZaman.timeInMillis,
                        pendingIntent
                    )
                } else {
                    alarmManager.set(
                        AlarmManager.RTC_WAKEUP,
                        hedefZaman.timeInMillis,
                        pendingIntent
                    )
                }
            } catch (_: SecurityException) {
                alarmManager.set(
                    AlarmManager.RTC_WAKEUP,
                    hedefZaman.timeInMillis,
                    pendingIntent
                )
            }
        }

        fun geceYarisiYenilemeyiIptalEt(context: Context) {
            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager
                ?: return
            alarmManager.cancel(geceYarisiAlarmPendingIntent(context))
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

            val bugunCal = Calendar.getInstance()
            val yarinCal = Calendar.getInstance().apply {
                add(Calendar.DAY_OF_YEAR, 1)
            }
            val bugunKisaStr = tarihKisa(bugunCal)
            val kayitliBugunTarih = prefs.getString("flutter.widget_bugun_tarih", "") ?: ""

            val aktifDongu = donguCoz(prefs.getString("flutter.aktifDongu", null))
            val gunlukSaat = prefsDoubleGuvenli(prefs, "flutter.gunlukVardiyaSaati", 12.0)
            val gunKayitlari = gunKayitlariniCoz(prefs.getString("flutter.gunKayitlari", null))
            val baslangicMs = prefsLongGuvenli(prefs, "flutter.donguBaslangicMs")
            val baslangicCal = Calendar.getInstance().apply {
                if (baslangicMs != null) {
                    timeInMillis = baslangicMs
                }
            }

            val bugunDetay = gunKayitlari[tarihAnahtari(bugunCal)]
            val yarinDetay = gunKayitlari[tarihAnahtari(yarinCal)]

            val bugunBaslik: String
            val bugunKod: String
            val bugunTarih: String
            val bugunSaat: String
            val bugunRenk: Int
            val yarinBaslik: String
            val yarinKod: String
            val yarinTarih: String
            val notOzeti: String

            if (kayitliBugunTarih != bugunKisaStr && prefs.contains("flutter.aktifDongu")) {
                val bugunTip = gunVardiyasiniHesapla(bugunCal, aktifDongu, baslangicCal, bugunDetay)
                val yarinTip = gunVardiyasiniHesapla(yarinCal, aktifDongu, baslangicCal, yarinDetay)

                bugunBaslik = vardiyaAdi(bugunTip)
                bugunKod = vardiyaKisaKod(bugunTip)
                bugunTarih = bugunKisaStr
                bugunSaat = if (bugunTip == "izin") {
                    "İstirahat Günü"
                } else {
                    "${saatFormatla(gunlukSaat)} Saatlik Nöbet"
                }
                bugunRenk = vardiyaRengi(bugunTip)

                yarinBaslik = vardiyaAdi(yarinTip)
                yarinKod = vardiyaKisaKod(yarinTip)
                yarinTarih = tarihKisa(yarinCal)

                val notHam = bugunDetay?.optString("not", "")?.trim() ?: ""
                notOzeti = if (notHam.isNotEmpty()) notHam else "Nöbet detayı için dokun"
            } else {
                bugunBaslik = prefs.getString("flutter.widget_bugun_baslik", "Nöbet Bilgisi") ?: "Nöbet Bilgisi"
                bugunKod = prefs.getString("flutter.widget_bugun_kod", "NÖBET") ?: "NÖBET"
                bugunTarih = if (kayitliBugunTarih.isNotEmpty()) kayitliBugunTarih else bugunKisaStr
                bugunSaat = prefs.getString("flutter.widget_bugun_saat", "Uygulamayı açarak güncelle") ?: "Uygulamayı açarak güncelle"
                bugunRenk = prefsIntGuvenli(prefs, "flutter.widget_bugun_renk", Color.parseColor("#3B82F6"))

                yarinBaslik = prefs.getString("flutter.widget_yarin_baslik", "Planlanmadı") ?: "Planlanmadı"
                yarinKod = prefs.getString("flutter.widget_yarin_kod", "") ?: ""
                yarinTarih = prefs.getString("flutter.widget_yarin_tarih", "") ?: tarihKisa(yarinCal)
                notOzeti = prefs.getString("flutter.widget_not_ozeti", "Nöbet detayı için dokun") ?: "Nöbet detayı için dokun"
            }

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

            views.setOnClickPendingIntent(R.id.widget_yenile_btn, elleYenilePendingIntent(context))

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