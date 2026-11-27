import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/shift_models.dart';
import 'vardiya_servisi.dart';

class WidgetVeriPaketi {
  final String bugunBaslik;
  final String bugunKod;
  final String bugunTarih;
  final String bugunSaatBilgisi;
  final int bugunRenkArgb;
  final String yarinBaslik;
  final String yarinKod;
  final String yarinTarih;
  final int yarinRenkArgb;
  final String yarinSatiri;
  final String notOzeti;

  const WidgetVeriPaketi({
    required this.bugunBaslik,
    required this.bugunKod,
    required this.bugunTarih,
    required this.bugunSaatBilgisi,
    required this.bugunRenkArgb,
    required this.yarinBaslik,
    required this.yarinKod,
    required this.yarinTarih,
    required this.yarinRenkArgb,
    required this.yarinSatiri,
    required this.notOzeti,
  });

  Map<String, Object> toPrefsMap() {
    return {
      'widget_bugun_baslik': bugunBaslik,
      'widget_bugun_kod': bugunKod,
      'widget_bugun_tarih': bugunTarih,
      'widget_bugun_saat': bugunSaatBilgisi,
      'widget_bugun_renk': bugunRenkArgb,
      'widget_yarin_baslik': yarinBaslik,
      'widget_yarin_kod': yarinKod,
      'widget_yarin_tarih': yarinTarih,
      'widget_yarin_renk': yarinRenkArgb,
      'widget_yarin_satiri': yarinSatiri,
      'widget_not_ozeti': notOzeti,
    };
  }
}

class WidgetServisi {
  static const MethodChannel _kanal =
      MethodChannel('com.example.nobetteyiz/widget');

  static const List<String> _kisaAylar = [
    'Oca',
    'Şub',
    'Mar',
    'Nis',
    'May',
    'Haz',
    'Tem',
    'Ağu',
    'Eyl',
    'Eki',
    'Kas',
    'Ara',
  ];

  static String _tarihKisa(DateTime tarih) {
    final ay = _kisaAylar[(tarih.month - 1).clamp(0, 11)];
    return '${tarih.day} $ay';
  }

  static WidgetVeriPaketi paketHazirla({
    required DateTime referansTarih,
    required List<VardiyaTipi> aktifDongu,
    required DateTime donguBaslangicTarihi,
    required double gunlukVardiyaSaati,
    required Map<String, GunDetay> gunKayitlari,
  }) {
    final bugun = DateTime(
      referansTarih.year,
      referansTarih.month,
      referansTarih.day,
    );
    final yarin = bugun.add(const Duration(days: 1));

    final bugunAnahtar =
        '${bugun.year.toString().padLeft(4, '0')}-${bugun.month.toString().padLeft(2, '0')}-${bugun.day.toString().padLeft(2, '0')}';
    final yarinAnahtar =
        '${yarin.year.toString().padLeft(4, '0')}-${yarin.month.toString().padLeft(2, '0')}-${yarin.day.toString().padLeft(2, '0')}';

    final bugunDetay = gunKayitlari[bugunAnahtar];
    final yarinDetay = gunKayitlari[yarinAnahtar];

    final bugunTip = VardiyaServisi.vardiyaHesapla(
      tarih: bugun,
      aktifDongu: aktifDongu,
      donguBaslangicTarihi: donguBaslangicTarihi,
      gunKaydi: bugunDetay,
    );
    final yarinTip = VardiyaServisi.vardiyaHesapla(
      tarih: yarin,
      aktifDongu: aktifDongu,
      donguBaslangicTarihi: donguBaslangicTarihi,
      gunKaydi: yarinDetay,
    );

    final saatEtiketi = bugunTip == VardiyaTipi.izin
        ? 'İstirahat Günü'
        : '${VardiyaServisi.saatFormatla(gunlukVardiyaSaati)} Saatlik Nöbet';

    final notMetni = (bugunDetay?.not ?? '').trim();
    final notOzeti = notMetni.isNotEmpty
        ? notMetni
        : 'Nöbet detayı için dokun';

    final yarinBaslik = VardiyaServisi.vardiyaAdi(yarinTip);
    final yarinKod = VardiyaServisi.vardiyaKisaKod(yarinTip);
    final yarinTarih = _tarihKisa(yarin);

    return WidgetVeriPaketi(
      bugunBaslik: VardiyaServisi.vardiyaAdi(bugunTip),
      bugunKod: VardiyaServisi.vardiyaKisaKod(bugunTip),
      bugunTarih: _tarihKisa(bugun),
      bugunSaatBilgisi: saatEtiketi,
      bugunRenkArgb: VardiyaServisi.vardiyaRengi(bugunTip).toARGB32(),
      yarinBaslik: yarinBaslik,
      yarinKod: yarinKod,
      yarinTarih: yarinTarih,
      yarinRenkArgb: VardiyaServisi.vardiyaRengi(yarinTip).toARGB32(),
      yarinSatiri: 'Yarın ($yarinTarih): $yarinBaslik [$yarinKod]',
      notOzeti: notOzeti,
    );
  }

  static Future<void> widgetVerileriniKaydet({
    required DateTime referansTarih,
    required List<VardiyaTipi> aktifDongu,
    required DateTime donguBaslangicTarihi,
    required double gunlukVardiyaSaati,
    required Map<String, GunDetay> gunKayitlari,
  }) async {
    final paket = paketHazirla(
      referansTarih: referansTarih,
      aktifDongu: aktifDongu,
      donguBaslangicTarihi: donguBaslangicTarihi,
      gunlukVardiyaSaati: gunlukVardiyaSaati,
      gunKayitlari: gunKayitlari,
    );

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('widget_bugun_baslik', paket.bugunBaslik);
    await prefs.setString('widget_bugun_kod', paket.bugunKod);
    await prefs.setString('widget_bugun_tarih', paket.bugunTarih);
    await prefs.setString('widget_bugun_saat', paket.bugunSaatBilgisi);
    await prefs.setInt('widget_bugun_renk', paket.bugunRenkArgb);
    await prefs.setString('widget_yarin_baslik', paket.yarinBaslik);
    await prefs.setString('widget_yarin_kod', paket.yarinKod);
    await prefs.setString('widget_yarin_tarih', paket.yarinTarih);
    await prefs.setInt('widget_yarin_renk', paket.yarinRenkArgb);
    await prefs.setString('widget_yarin_satiri', paket.yarinSatiri);
    await prefs.setString('widget_not_ozeti', paket.notOzeti);

    try {
      await _kanal.invokeMethod<bool>('widgetGuncelle');
    } on PlatformException {
      // Kanal hatasi uygulamanin kayit akisini kesmez
    } catch (_) {}
  }
}