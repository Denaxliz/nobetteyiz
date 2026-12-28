import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

class BildirimServisi {
  static const int _gunlukBaslangicId = 1001;
  static const int _planlananGunSayisi = 14;

  static const Map<String, String> _tonKanalEkleri = {
    'default': 'v1',
    'nobet_zil': 'v1_zil',
    'uyari_ton': 'v1_sakin',
    'dijital_bip': 'v1_dijital',
  };

  static Future<void> planlaVeyaIptal({
    required FlutterLocalNotificationsPlugin eklenti,
    required bool aktifMi,
    required TimeOfDay saat,
    required bool sesliMi,
    required String tonKey,
    required List<String> ayIsimleri,
    required String Function(DateTime) yarinVardiyaAdiGetir,
    String? Function(DateTime)? yarinNotuGetir,
    String? Function(DateTime)? yarinTatilAdiGetir,
    String? Function(DateTime)? yarinUyariGetir,
  }) async {
    if (kIsWeb) return;

    for (int i = 0; i < _planlananGunSayisi; i++) {
      await eklenti.cancel(id: _gunlukBaslangicId + i);
    }
    if (!aktifMi) return;

    final now = tz.TZDateTime.now(tz.local);
    var ilkHedef = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      saat.hour,
      saat.minute,
    );
    if (!ilkHedef.isAfter(now)) {
      ilkHedef = tz.TZDateTime(
        tz.local,
        ilkHedef.year,
        ilkHedef.month,
        ilkHedef.day + 1,
        saat.hour,
        saat.minute,
      );
    }

    final kanalEk = _tonKanalEkleri[tonKey] ?? 'v1';

    for (int i = 0; i < _planlananGunSayisi; i++) {
      final hedef = tz.TZDateTime(
        tz.local,
        ilkHedef.year,
        ilkHedef.month,
        ilkHedef.day + i,
        saat.hour,
        saat.minute,
      );
      final yarin = DateTime(hedef.year, hedef.month, hedef.day + 1);
      final yarinVardiya = yarinVardiyaAdiGetir(yarin);
      final ayAdi = (yarin.month >= 1 && yarin.month <= ayIsimleri.length)
          ? ayIsimleri[yarin.month - 1]
          : '${yarin.month}. Ay';

      final tatilAdi = yarinTatilAdiGetir?.call(yarin)?.trim();
      final notMetni = yarinNotuGetir?.call(yarin)?.trim();
      final uyariMetni = yarinUyariGetir?.call(yarin)?.trim();

      final satirlar = <String>[
        '${yarin.day} $ayAdi ${yarin.year} için planın hazır.',
        if (tatilAdi != null && tatilAdi.isNotEmpty) 'Resmi Tatil: $tatilAdi',
        if (uyariMetni != null && uyariMetni.isNotEmpty) uyariMetni,
        if (notMetni != null && notMetni.isNotEmpty) 'Not: $notMetni',
      ];

      final androidDetails = AndroidNotificationDetails(
        'nobetteyiz_gunluk_$kanalEk${sesliMi ? '_sesli' : '_sessiz'}',
        'Nöbetteyiz Hatırlatıcı',
        channelDescription: 'Günlük vardiya ve nöbet hatırlatıcı bildirimleri',
        importance: Importance.high,
        priority: Priority.high,
        playSound: sesliMi,
        styleInformation: satirlar.length > 1
            ? BigTextStyleInformation(satirlar.join('\n'))
            : null,
      );

      final details = NotificationDetails(android: androidDetails);
      final baslik = 'Yarınki Vardiya: $yarinVardiya';
      final icerik = satirlar.join(' • ');
      final bildirimId = _gunlukBaslangicId + i;

      try {
        await eklenti.zonedSchedule(
          id: bildirimId,
          title: baslik,
          body: icerik,
          scheduledDate: hedef,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        );
      } catch (e) {
        debugPrint(
          'BildirimServisi exact schedule başarısız (id=$bildirimId): $e',
        );
        await eklenti.zonedSchedule(
          id: bildirimId,
          title: baslik,
          body: icerik,
          scheduledDate: hedef,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    }
  }

  static Future<void> onizle({
    required FlutterLocalNotificationsPlugin eklenti,
    required String tonKey,
    required Map<String, String> muzikler,
    required bool sesliMi,
    required void Function(String) mesajGoster,
  }) async {
    final ad = muzikler[tonKey] ?? 'Varsayılan Ton';
    if (kIsWeb) {
      mesajGoster('Bildirim önizleme mobil cihazlarda desteklenir ($ad).');
      return;
    }
    if (!sesliMi) {
      mesajGoster('Bildirim sesi kapalı ($ad)');
      return;
    }

    final kanalEk = _tonKanalEkleri[tonKey] ?? 'v1';
    final androidDetails = AndroidNotificationDetails(
      'nobetteyiz_onizleme_$kanalEk',
      'Ton Önizleme',
      channelDescription: 'Seçilen bildirim tonunu test bildirimi',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      playSound: true,
    );

    await eklenti.show(
      id: 1002,
      title: 'Bildirim Tonu Önizleme',
      body: 'Seçili ton: $ad',
      notificationDetails: NotificationDetails(android: androidDetails),
    );
  }
}