import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/budget_models.dart';
import '../models/shift_models.dart';
import '../theme/app_themes.dart';
import 'kur_servisi.dart';
import 'widget_servisi.dart';

class UygulamaVeriPaketi {
  final String aktifTemaId;
  final int manuelMesaiRenkArgb;
  final bool proAktifMi;
  final bool uygulamaKilidiAktifMi;
  final bool biyometrikKilitAktifMi;
  final String? uygulamaPinKodu;
  final String seciliSistemAdi;
  final List<VardiyaTipi> aktifDongu;
  final DateTime donguBaslangicTarihi;
  final double gunlukVardiyaSaati;
  final double aylikHedefSaat;
  final double fazlaMesaiCarpani;
  final double bazUcret;
  final int yillikIzinHakki;
  final String paraBirimi;
  final KurDurumu kurDurumu;
  final String oyuncuAdi;
  final String? profilResmiYolu;
  final DateTime? dogumTarihi;
  final DateTime? iseGirisTarihi;
  final DateTime? hedefEmeklilikTarihi;
  final int mevcutPrimGunu;
  final int hedefPrimGunu;
  final bool bildirimAktifMi;
  final TimeOfDay bildirimSaati;
  final bool bildirimSesliMi;
  final String seciliBildirimMuzigi;
  final int? maasGunu;
  final Map<String, GunDetay> gunKayitlari;
  final List<IzinGorevi> izinGorevleri;
  final List<EvIhtiyacKalemi> evIhtiyaclari;
  final List<ButceKalemi> butceKalemleri;
  final List<SabitHarcamaSablonu> sabitHarcamaSablonlari;
  final List<HarcamaKategorisi> harcamaKategorileri;
  final List<OdemeTaksitKalemi> odemeTaksitKalemleri;
  final List<BirikimVarlikKalemi> birikimVarlikKalemleri;

  const UygulamaVeriPaketi({
    required this.aktifTemaId,
    this.manuelMesaiRenkArgb = varsayilanManuelMesaiRenkArgb,
    required this.proAktifMi,
    this.uygulamaKilidiAktifMi = false,
    this.biyometrikKilitAktifMi = true,
    this.uygulamaPinKodu,
    required this.seciliSistemAdi,
    required this.aktifDongu,
    required this.donguBaslangicTarihi,
    required this.gunlukVardiyaSaati,
    required this.aylikHedefSaat,
    required this.fazlaMesaiCarpani,
    required this.bazUcret,
    required this.yillikIzinHakki,
    required this.paraBirimi,
    required this.kurDurumu,
    required this.oyuncuAdi,
    this.profilResmiYolu,
    this.dogumTarihi,
    this.iseGirisTarihi,
    this.hedefEmeklilikTarihi,
    required this.mevcutPrimGunu,
    required this.hedefPrimGunu,
    required this.bildirimAktifMi,
    required this.bildirimSaati,
    required this.bildirimSesliMi,
    required this.seciliBildirimMuzigi,
    this.maasGunu,
    required this.gunKayitlari,
    required this.izinGorevleri,
    required this.evIhtiyaclari,
    required this.butceKalemleri,
    required this.sabitHarcamaSablonlari,
    required this.harcamaKategorileri,
    required this.odemeTaksitKalemleri,
    required this.birikimVarlikKalemleri,
  });
}

class DepoServisi {
  static const String _sonSaglamYedekKey = 'sonSaglamYedekJson';
  static const String _sonSaglamYedekTarihiKey = 'sonSaglamYedekTarihi';

  static List<VardiyaTipi>? _donguListesindenCoz(dynamic raw) {
    if (raw is! List) return null;
    final sonuc = <VardiyaTipi>[];
    for (final item in raw) {
      if (item is int) {
        sonuc.add(
          VardiyaTipi.values[item.clamp(0, VardiyaTipi.values.length - 1)],
        );
      } else if (item is String) {
        final eslesen =
            VardiyaTipi.values.where((v) => v.name == item).firstOrNull;
        if (eslesen != null) sonuc.add(eslesen);
      }
    }
    return sonuc.isNotEmpty ? sonuc : null;
  }

  static List<T> _listeCoz<T>(
    dynamic raw,
    T Function(Map<String, dynamic>) fromJson,
    List<T> yedek,
  ) {
    if (raw is! List) return List<T>.from(yedek);
    try {
      return raw
          .whereType()
          .map((e) => fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return List<T>.from(yedek);
    }
  }

  static Future<UygulamaVeriPaketi> verileriYukle({
    required KurDurumu mevcutKurDurumu,
    required String varsayilanSistemAdi,
    required List<VardiyaTipi> varsayilanDongu,
    required DateTime varsayilanDonguBaslangici,
    required List<HarcamaKategorisi> varsayilanKategoriler,
    required List<BirikimVarlikKalemi> varsayilanBirikimler,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final yuklenenKurlar =
        await KurServisi.onbellektenYukle(mevcutKurDurumu);

    final aktifTemaId = prefs.getString('aktifTemaId') ?? 'gece_vardiyasi';
    final manuelMesaiRenkArgb = prefs.getInt('manuelMesaiRenkArgb') ?? varsayilanManuelMesaiRenkArgb;
    final proAktifMi = prefs.getBool('proAktifMi') ?? false;
    final uygulamaKilidiAktifMi =
        prefs.getBool('uygulamaKilidiAktifMi') ?? false;
    final biyometrikKilitAktifMi =
        prefs.getBool('biyometrikKilitAktifMi') ?? true;
    final uygulamaPinKodu = prefs.getString('uygulamaPinKodu');
    final seciliSistemAdi =
        prefs.getString('seciliSistemAdi') ?? varsayilanSistemAdi;
    final gunlukVardiyaSaati = prefs.getDouble('gunlukVardiyaSaati') ?? 12;
    final aylikHedefSaat = prefs.getDouble('aylikHedefSaat') ?? 180;
    final fazlaMesaiCarpani = prefs.getDouble('fazlaMesaiCarpani') ?? 1.5;
    final bazUcret = prefs.getDouble('bazUcret') ?? 0;
    final yillikIzinHakki = prefs.getInt('yillikIzinHakki') ?? 14;
    final paraBirimi = prefs.getString('paraBirimi') ?? '₺';
    final oyuncuAdi = prefs.getString('oyuncuAdi') ?? 'Çalışan';
    final profilResmiYolu = prefs.getString('profilResmiYolu');
    final mevcutPrimGunu = prefs.getInt('mevcutPrimGunu') ?? 0;
    final hedefPrimGunu = prefs.getInt('hedefPrimGunu') ?? 7200;
    final maasGunu =
        prefs.containsKey('maasGunu') ? prefs.getInt('maasGunu') : null;

    final bildirimAktifMi = prefs.getBool('bildirimAktifMi') ?? false;
    final bildirimSaati = TimeOfDay(
      hour: prefs.getInt('bildirimSaat') ?? 21,
      minute: prefs.getInt('bildirimDakika') ?? 0,
    );
    final bildirimSesliMi = prefs.getBool('bildirimSesliMi') ?? true;
    final seciliBildirimMuzigi =
        prefs.getString('seciliBildirimMuzigi') ?? 'default';

    final baslangicMs = prefs.getInt('donguBaslangicMs');
    final donguBaslangicTarihi = baslangicMs != null
        ? DateTime.fromMillisecondsSinceEpoch(baslangicMs)
        : varsayilanDonguBaslangici;

    final dogumMs = prefs.getInt('dogumTarihiMs');
    final dogumTarihi =
        dogumMs != null ? DateTime.fromMillisecondsSinceEpoch(dogumMs) : null;

    final iseGirisMs = prefs.getInt('iseGirisTarihiMs');
    final iseGirisTarihi = iseGirisMs != null
        ? DateTime.fromMillisecondsSinceEpoch(iseGirisMs)
        : null;

    final emeklilikMs = prefs.getInt('hedefEmeklilikTarihiMs');
    final hedefEmeklilikTarihi = emeklilikMs != null
        ? DateTime.fromMillisecondsSinceEpoch(emeklilikMs)
        : null;

    var aktifDongu = List<VardiyaTipi>.from(varsayilanDongu);
    final donguJson = prefs.getString('aktifDongu');
    if (donguJson != null) {
      try {
        final cozulen = _donguListesindenCoz(jsonDecode(donguJson));
        if (cozulen != null) aktifDongu = cozulen;
      } catch (_) {}
    }

    final gunKayitlari = <String, GunDetay>{};
    final gunlerJson = prefs.getString('gunKayitlari');
    if (gunlerJson != null) {
      try {
        final decoded = jsonDecode(gunlerJson);
        if (decoded is Map) {
          decoded.forEach((k, v) {
            if (v is Map) {
              gunKayitlari[k.toString()] =
                  GunDetay.fromJson(Map<String, dynamic>.from(v));
            }
          });
        }
      } catch (_) {}
    }

    List<IzinGorevi> izinGorevleri = [];
    final gorevlerJson = prefs.getString('izinGorevleri');
    if (gorevlerJson != null) {
      try {
        izinGorevleri = _listeCoz(
          jsonDecode(gorevlerJson),
          IzinGorevi.fromJson,
          const [],
        );
      } catch (_) {}
    }

    List<EvIhtiyacKalemi> evIhtiyaclari = [];
    final ihtiyaclarJson = prefs.getString('evIhtiyaclari');
    if (ihtiyaclarJson != null) {
      try {
        evIhtiyaclari = _listeCoz(
          jsonDecode(ihtiyaclarJson),
          EvIhtiyacKalemi.fromJson,
          const [],
        );
      } catch (_) {}
    }

    List<ButceKalemi> butceKalemleri = [];
    final butceJson = prefs.getString('butceKalemleri');
    if (butceJson != null) {
      try {
        butceKalemleri = _listeCoz(
          jsonDecode(butceJson),
          ButceKalemi.fromJson,
          const [],
        );
      } catch (_) {}
    }

    List<SabitHarcamaSablonu> sabitHarcamaSablonlari = [];
    final sabitJson = prefs.getString('sabitHarcamaSablonlari');
    if (sabitJson != null) {
      try {
        sabitHarcamaSablonlari = _listeCoz(
          jsonDecode(sabitJson),
          SabitHarcamaSablonu.fromJson,
          const [],
        );
      } catch (_) {}
    }

    var harcamaKategorileri =
        List<HarcamaKategorisi>.from(varsayilanKategoriler);
    final katJson = prefs.getString('harcamaKategorileri');
    if (katJson != null) {
      try {
        final cozulen = _listeCoz(
          jsonDecode(katJson),
          HarcamaKategorisi.fromJson,
          varsayilanKategoriler,
        );
        if (cozulen.isNotEmpty) harcamaKategorileri = cozulen;
      } catch (_) {}
    }

    List<OdemeTaksitKalemi> odemeTaksitKalemleri = [];
    final taksitJson = prefs.getString('odemeTaksitKalemleri');
    if (taksitJson != null) {
      try {
        odemeTaksitKalemleri = _listeCoz(
          jsonDecode(taksitJson),
          OdemeTaksitKalemi.fromJson,
          const [],
        );
      } catch (_) {}
    }

    var birikimVarlikKalemleri =
        List<BirikimVarlikKalemi>.from(varsayilanBirikimler);
    final birikimJson = prefs.getString('birikimVarlikKalemleri');
    if (birikimJson != null) {
      try {
        final cozulen = _listeCoz(
          jsonDecode(birikimJson),
          BirikimVarlikKalemi.fromJson,
          varsayilanBirikimler,
        );
        if (cozulen.isNotEmpty) birikimVarlikKalemleri = cozulen;
      } catch (_) {}
    }

    return UygulamaVeriPaketi(
      aktifTemaId: aktifTemaId,
      manuelMesaiRenkArgb: manuelMesaiRenkArgb,
      proAktifMi: proAktifMi,
      uygulamaKilidiAktifMi: uygulamaKilidiAktifMi,
      biyometrikKilitAktifMi: biyometrikKilitAktifMi,
      uygulamaPinKodu: uygulamaPinKodu,
      seciliSistemAdi: seciliSistemAdi,
      aktifDongu: aktifDongu,
      donguBaslangicTarihi: donguBaslangicTarihi,
      gunlukVardiyaSaati: gunlukVardiyaSaati,
      aylikHedefSaat: aylikHedefSaat,
      fazlaMesaiCarpani: fazlaMesaiCarpani,
      bazUcret: bazUcret,
      yillikIzinHakki: yillikIzinHakki,
      paraBirimi: paraBirimi,
      kurDurumu: yuklenenKurlar,
      oyuncuAdi: oyuncuAdi,
      profilResmiYolu: profilResmiYolu,
      dogumTarihi: dogumTarihi,
      iseGirisTarihi: iseGirisTarihi,
      hedefEmeklilikTarihi: hedefEmeklilikTarihi,
      mevcutPrimGunu: mevcutPrimGunu,
      hedefPrimGunu: hedefPrimGunu,
      bildirimAktifMi: bildirimAktifMi,
      bildirimSaati: bildirimSaati,
      bildirimSesliMi: bildirimSesliMi,
      seciliBildirimMuzigi: seciliBildirimMuzigi,
      maasGunu: maasGunu,
      gunKayitlari: gunKayitlari,
      izinGorevleri: izinGorevleri,
      evIhtiyaclari: evIhtiyaclari,
      butceKalemleri: butceKalemleri,
      sabitHarcamaSablonlari: sabitHarcamaSablonlari,
      harcamaKategorileri: harcamaKategorileri,
      odemeTaksitKalemleri: odemeTaksitKalemleri,
      birikimVarlikKalemleri: birikimVarlikKalemleri,
    );
  }

  static Future<void> verileriKaydet(UygulamaVeriPaketi paket) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('aktifTemaId', paket.aktifTemaId);
    await prefs.setInt('manuelMesaiRenkArgb', paket.manuelMesaiRenkArgb);
    await prefs.setBool('proAktifMi', paket.proAktifMi);
    await prefs.setBool('uygulamaKilidiAktifMi', paket.uygulamaKilidiAktifMi);
    await prefs.setBool('biyometrikKilitAktifMi', paket.biyometrikKilitAktifMi);
    if (paket.uygulamaPinKodu != null && paket.uygulamaPinKodu!.isNotEmpty) {
      await prefs.setString('uygulamaPinKodu', paket.uygulamaPinKodu!);
    } else {
      await prefs.remove('uygulamaPinKodu');
    }
    await prefs.setString('seciliSistemAdi', paket.seciliSistemAdi);
    await prefs.setString(
      'aktifDongu',
      jsonEncode(paket.aktifDongu.map((e) => e.index).toList()),
    );
    await prefs.setInt(
      'donguBaslangicMs',
      paket.donguBaslangicTarihi.millisecondsSinceEpoch,
    );
    await prefs.setDouble('gunlukVardiyaSaati', paket.gunlukVardiyaSaati);
    await prefs.setDouble('aylikHedefSaat', paket.aylikHedefSaat);
    await prefs.setDouble('fazlaMesaiCarpani', paket.fazlaMesaiCarpani);
    await prefs.setDouble('bazUcret', paket.bazUcret);
    await prefs.setInt('yillikIzinHakki', paket.yillikIzinHakki);
    await prefs.setString('paraBirimi', paket.paraBirimi);
    await prefs.setString('oyuncuAdi', paket.oyuncuAdi);

    if (paket.profilResmiYolu != null) {
      await prefs.setString('profilResmiYolu', paket.profilResmiYolu!);
    } else {
      await prefs.remove('profilResmiYolu');
    }
    if (paket.dogumTarihi != null) {
      await prefs.setInt(
        'dogumTarihiMs',
        paket.dogumTarihi!.millisecondsSinceEpoch,
      );
    } else {
      await prefs.remove('dogumTarihiMs');
    }
    if (paket.iseGirisTarihi != null) {
      await prefs.setInt(
        'iseGirisTarihiMs',
        paket.iseGirisTarihi!.millisecondsSinceEpoch,
      );
    } else {
      await prefs.remove('iseGirisTarihiMs');
    }
    if (paket.hedefEmeklilikTarihi != null) {
      await prefs.setInt(
        'hedefEmeklilikTarihiMs',
        paket.hedefEmeklilikTarihi!.millisecondsSinceEpoch,
      );
    } else {
      await prefs.remove('hedefEmeklilikTarihiMs');
    }
    await prefs.setInt('mevcutPrimGunu', paket.mevcutPrimGunu);
    await prefs.setInt('hedefPrimGunu', paket.hedefPrimGunu);

    await prefs.setBool('bildirimAktifMi', paket.bildirimAktifMi);
    await prefs.setInt('bildirimSaat', paket.bildirimSaati.hour);
    await prefs.setInt('bildirimDakika', paket.bildirimSaati.minute);
    await prefs.setBool('bildirimSesliMi', paket.bildirimSesliMi);
    await prefs.setString('seciliBildirimMuzigi', paket.seciliBildirimMuzigi);

    if (paket.maasGunu != null) {
      await prefs.setInt('maasGunu', paket.maasGunu!);
    } else {
      await prefs.remove('maasGunu');
    }

    await prefs.setString(
      'gunKayitlari',
      jsonEncode(paket.gunKayitlari.map((k, v) => MapEntry(k, v.toJson()))),
    );
    await prefs.setString(
      'izinGorevleri',
      jsonEncode(paket.izinGorevleri.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      'evIhtiyaclari',
      jsonEncode(paket.evIhtiyaclari.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      'butceKalemleri',
      jsonEncode(paket.butceKalemleri.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      'sabitHarcamaSablonlari',
      jsonEncode(paket.sabitHarcamaSablonlari.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      'harcamaKategorileri',
      jsonEncode(paket.harcamaKategorileri.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      'odemeTaksitKalemleri',
      jsonEncode(paket.odemeTaksitKalemleri.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      'birikimVarlikKalemleri',
      jsonEncode(paket.birikimVarlikKalemleri.map((e) => e.toJson()).toList()),
    );

    await WidgetServisi.widgetVerileriniKaydet(
      referansTarih: DateTime.now(),
      aktifDongu: paket.aktifDongu,
      donguBaslangicTarihi: paket.donguBaslangicTarihi,
      gunlukVardiyaSaati: paket.gunlukVardiyaSaati,
      gunKayitlari: paket.gunKayitlari,
    );
  }

  static Future<void> sonSaglamYedekAl(UygulamaVeriPaketi paket) async {
    final prefs = await SharedPreferences.getInstance();
    final simdi = DateTime.now();
    final damga =
        '${simdi.day.toString().padLeft(2, '0')}.${simdi.month.toString().padLeft(2, '0')}.${simdi.year} '
        '${simdi.hour.toString().padLeft(2, '0')}:${simdi.minute.toString().padLeft(2, '0')}';
    await prefs.setString(_sonSaglamYedekKey, yedekJsonOlustur(paket));
    await prefs.setString(_sonSaglamYedekTarihiKey, damga);
  }

  static Future<String?> sonSaglamYedekTarihiGetir() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_sonSaglamYedekKey);
    if (jsonStr == null || jsonStr.isEmpty) return null;
    return prefs.getString(_sonSaglamYedekTarihiKey);
  }

  static Future<UygulamaVeriPaketi?> sonSaglamYedegiYukle(
    UygulamaVeriPaketi mevcutPaket,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_sonSaglamYedekKey);
    if (jsonStr == null || jsonStr.isEmpty) return null;
    return yedektenUygula(jsonMetni: jsonStr, mevcutPaket: mevcutPaket);
  }

  static String yedekJsonOlustur(UygulamaVeriPaketi paket) {
    return const JsonEncoder.withIndent('  ').convert({
      'aktifTemaId': paket.aktifTemaId,
      'seciliSistemAdi': paket.seciliSistemAdi,
      'aktifDongu': paket.aktifDongu.map((e) => e.index).toList(),
      'donguBaslangicMs': paket.donguBaslangicTarihi.millisecondsSinceEpoch,
      'gunlukVardiyaSaati': paket.gunlukVardiyaSaati,
      'aylikHedefSaat': paket.aylikHedefSaat,
      'fazlaMesaiCarpani': paket.fazlaMesaiCarpani,
      'bazUcret': paket.bazUcret,
      'yillikIzinHakki': paket.yillikIzinHakki,
      'paraBirimi': paket.paraBirimi,
      'maasGunu': paket.maasGunu,
      'gunKayitlari':
          paket.gunKayitlari.map((k, v) => MapEntry(k, v.toJson())),
      'izinGorevleri': paket.izinGorevleri.map((e) => e.toJson()).toList(),
      'evIhtiyaclari': paket.evIhtiyaclari.map((e) => e.toJson()).toList(),
      'butceKalemleri': paket.butceKalemleri.map((e) => e.toJson()).toList(),
      'sabitHarcamaSablonlari':
          paket.sabitHarcamaSablonlari.map((e) => e.toJson()).toList(),
      'harcamaKategorileri':
          paket.harcamaKategorileri.map((e) => e.toJson()).toList(),
      'odemeTaksitKalemleri':
          paket.odemeTaksitKalemleri.map((e) => e.toJson()).toList(),
      'birikimVarlikKalemleri':
          paket.birikimVarlikKalemleri.map((e) => e.toJson()).toList(),
    });
  }

  static UygulamaVeriPaketi yedektenUygula({
    required String jsonMetni,
    required UygulamaVeriPaketi mevcutPaket,
  }) {
    final decoded = jsonDecode(jsonMetni);
    if (decoded is! Map) {
      throw const FormatException('Yedek JSON bir nesne olmalıdır.');
    }
    final data = Map<String, dynamic>.from(decoded);

    final aktifTemaId = data['aktifTemaId'] is String &&
            (data['aktifTemaId'] as String).isNotEmpty
        ? data['aktifTemaId'] as String
        : mevcutPaket.aktifTemaId;

    final seciliSistemAdi = data['seciliSistemAdi'] is String &&
            (data['seciliSistemAdi'] as String).isNotEmpty
        ? data['seciliSistemAdi'] as String
        : mevcutPaket.seciliSistemAdi;

    final aktifDongu =
        _donguListesindenCoz(data['aktifDongu']) ?? mevcutPaket.aktifDongu;

    final donguBaslangicTarihi = data['donguBaslangicMs'] is int
        ? DateTime.fromMillisecondsSinceEpoch(data['donguBaslangicMs'] as int)
        : mevcutPaket.donguBaslangicTarihi;

    final gunlukVardiyaSaati = data['gunlukVardiyaSaati'] is num
        ? (data['gunlukVardiyaSaati'] as num).clamp(1, 24).toDouble()
        : mevcutPaket.gunlukVardiyaSaati;

    final aylikHedefSaat = data['aylikHedefSaat'] is num
        ? (data['aylikHedefSaat'] as num).clamp(1, 500).toDouble()
        : mevcutPaket.aylikHedefSaat;

    final fazlaMesaiCarpani = data['fazlaMesaiCarpani'] is num
        ? (data['fazlaMesaiCarpani'] as num).clamp(0.5, 10).toDouble()
        : mevcutPaket.fazlaMesaiCarpani;

    final bazUcret = data['bazUcret'] is num
        ? (data['bazUcret'] as num).clamp(0, 1e12).toDouble()
        : mevcutPaket.bazUcret;

    final yillikIzinHakki = data['yillikIzinHakki'] is int
        ? (data['yillikIzinHakki'] as int).clamp(1, 90)
        : mevcutPaket.yillikIzinHakki;

    final paraBirimi = data['paraBirimi'] is String &&
            (data['paraBirimi'] as String).isNotEmpty
        ? data['paraBirimi'] as String
        : mevcutPaket.paraBirimi;

    final maasGunu = data.containsKey('maasGunu')
        ? (data['maasGunu'] is int ? data['maasGunu'] as int : null)
        : mevcutPaket.maasGunu;

    final gunKayitlari = <String, GunDetay>{};
    if (data['gunKayitlari'] is Map) {
      (data['gunKayitlari'] as Map).forEach((k, v) {
        if (v is Map) {
          gunKayitlari[k.toString()] =
              GunDetay.fromJson(Map<String, dynamic>.from(v));
        }
      });
    } else {
      gunKayitlari.addAll(mevcutPaket.gunKayitlari);
    }

    final izinGorevleri = _listeCoz(
      data['izinGorevleri'],
      IzinGorevi.fromJson,
      mevcutPaket.izinGorevleri,
    );

    final evIhtiyaclari = _listeCoz(
      data['evIhtiyaclari'],
      EvIhtiyacKalemi.fromJson,
      mevcutPaket.evIhtiyaclari,
    );

    final butceKalemleri = _listeCoz(
      data['butceKalemleri'],
      ButceKalemi.fromJson,
      mevcutPaket.butceKalemleri,
    );

    final sabitHarcamaSablonlari = _listeCoz(
      data['sabitHarcamaSablonlari'],
      SabitHarcamaSablonu.fromJson,
      mevcutPaket.sabitHarcamaSablonlari,
    );

    final harcamaKategorileri = _listeCoz(
      data['harcamaKategorileri'],
      HarcamaKategorisi.fromJson,
      mevcutPaket.harcamaKategorileri,
    );

    final odemeTaksitKalemleri = _listeCoz(
      data['odemeTaksitKalemleri'],
      OdemeTaksitKalemi.fromJson,
      mevcutPaket.odemeTaksitKalemleri,
    );

    final birikimVarlikKalemleri = _listeCoz(
      data['birikimVarlikKalemleri'],
      BirikimVarlikKalemi.fromJson,
      mevcutPaket.birikimVarlikKalemleri,
    );

    return UygulamaVeriPaketi(
      aktifTemaId: aktifTemaId,
      manuelMesaiRenkArgb: mevcutPaket.manuelMesaiRenkArgb,
      proAktifMi: mevcutPaket.proAktifMi,
      uygulamaKilidiAktifMi: mevcutPaket.uygulamaKilidiAktifMi,
      biyometrikKilitAktifMi: mevcutPaket.biyometrikKilitAktifMi,
      uygulamaPinKodu: mevcutPaket.uygulamaPinKodu,
      seciliSistemAdi: seciliSistemAdi,
      aktifDongu: aktifDongu,
      donguBaslangicTarihi: donguBaslangicTarihi,
      gunlukVardiyaSaati: gunlukVardiyaSaati,
      aylikHedefSaat: aylikHedefSaat,
      fazlaMesaiCarpani: fazlaMesaiCarpani,
      bazUcret: bazUcret,
      yillikIzinHakki: yillikIzinHakki,
      paraBirimi: paraBirimi,
      kurDurumu: mevcutPaket.kurDurumu,
      oyuncuAdi: mevcutPaket.oyuncuAdi,
      profilResmiYolu: mevcutPaket.profilResmiYolu,
      dogumTarihi: mevcutPaket.dogumTarihi,
      iseGirisTarihi: mevcutPaket.iseGirisTarihi,
      hedefEmeklilikTarihi: mevcutPaket.hedefEmeklilikTarihi,
      mevcutPrimGunu: mevcutPaket.mevcutPrimGunu,
      hedefPrimGunu: mevcutPaket.hedefPrimGunu,
      bildirimAktifMi: mevcutPaket.bildirimAktifMi,
      bildirimSaati: mevcutPaket.bildirimSaati,
      bildirimSesliMi: mevcutPaket.bildirimSesliMi,
      seciliBildirimMuzigi: mevcutPaket.seciliBildirimMuzigi,
      maasGunu: maasGunu,
      gunKayitlari: gunKayitlari,
      izinGorevleri: izinGorevleri,
      evIhtiyaclari: evIhtiyaclari,
      butceKalemleri: butceKalemleri,
      sabitHarcamaSablonlari: sabitHarcamaSablonlari,
      harcamaKategorileri: harcamaKategorileri,
      odemeTaksitKalemleri: odemeTaksitKalemleri,
      birikimVarlikKalemleri: birikimVarlikKalemleri,
    );
  }
}