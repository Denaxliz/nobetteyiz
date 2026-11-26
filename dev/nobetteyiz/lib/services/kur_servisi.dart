import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/budget_models.dart';

class KurDurumu {
  final Map<String, double> usdKurlari;
  final double gramAltinUsd;
  final String? guncellemeZamani;

  const KurDurumu({
    required this.usdKurlari,
    required this.gramAltinUsd,
    this.guncellemeZamani,
  });

  KurDurumu copyWith({
    Map<String, double>? usdKurlari,
    double? gramAltinUsd,
    String? guncellemeZamani,
  }) {
    return KurDurumu(
      usdKurlari: usdKurlari ?? Map<String, double>.from(this.usdKurlari),
      gramAltinUsd: gramAltinUsd ?? this.gramAltinUsd,
      guncellemeZamani: guncellemeZamani ?? this.guncellemeZamani,
    );
  }
}

class KurServisi {
  static const String _usdKurlariKey = 'usdKurlariJson';
  static const String _gramAltinUsdKey = 'gramAltinUsd';
  static const String _guncellemeZamaniKey = 'kurGuncellemeZamani';
  static const double _troyOnsGram = 31.1034768;

  static const Map<String, double> varsayilanUsdKurlari = {
    'TRY': 35.0,
    'USD': 1.0,
    'EUR': 0.92,
    'GBP': 0.79,
  };

  static const double varsayilanGramAltinUsd = 86.0;

  static KurDurumu baslangicDurumu() {
    return KurDurumu(
      usdKurlari: Map<String, double>.from(varsayilanUsdKurlari),
      gramAltinUsd: varsayilanGramAltinUsd,
    );
  }

  static String paraKoduGetir(String paraBirimi) {
    if (paraBirimi == '\$') return 'USD';
    if (paraBirimi == '€') return 'EUR';
    return 'TRY';
  }

  static Future<KurDurumu> onbellektenYukle(KurDurumu mevcut) async {
    final prefs = await SharedPreferences.getInstance();
    final guncellenmisKurlar = Map<String, double>.from(mevcut.usdKurlari);
    final gramAltinUsd =
        prefs.getDouble(_gramAltinUsdKey) ?? mevcut.gramAltinUsd;
    final zaman =
        prefs.getString(_guncellemeZamaniKey) ?? mevcut.guncellemeZamani;

    final kurlarJson = prefs.getString(_usdKurlariKey);
    if (kurlarJson != null && kurlarJson.isNotEmpty) {
      try {
        final decoded = jsonDecode(kurlarJson);
        if (decoded is Map) {
          decoded.forEach((k, v) {
            final val = (v as num?)?.toDouble();
            if (val != null && val > 0) guncellenmisKurlar[k.toString()] = val;
          });
        }
      } catch (_) {}
    }

    return KurDurumu(
      usdKurlari: guncellenmisKurlar,
      gramAltinUsd: gramAltinUsd > 0 ? gramAltinUsd : mevcut.gramAltinUsd,
      guncellemeZamani: zaman,
    );
  }

  static Future<KurDurumu?> internettenGuncelle(KurDurumu mevcut) async {
    if (kIsWeb) return null;

    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 8)
      ..userAgent = 'NobetteyizApp/1.0';

    try {
      double? tryKur;
      double? eurKur;
      double? gbpKur;
      double? gramAltinUsdYeni;
      bool herhangiBirVeriGeldi = false;

      try {
        final fxReq = await client
            .getUrl(Uri.parse('https://open.er-api.com/v6/latest/USD'))
            .timeout(const Duration(seconds: 8));
        final fxRes = await fxReq.close().timeout(const Duration(seconds: 8));
        if (fxRes.statusCode == 200) {
          final fxBody = await fxRes
              .transform(utf8.decoder)
              .join()
              .timeout(const Duration(seconds: 8));
          final fxDecoded = jsonDecode(fxBody);
          if (fxDecoded is Map) {
            final rates = fxDecoded['rates'];
            if (rates is Map) {
              tryKur = (rates['TRY'] as num?)?.toDouble();
              eurKur = (rates['EUR'] as num?)?.toDouble();
              gbpKur = (rates['GBP'] as num?)?.toDouble();
              if ((tryKur != null && tryKur > 0) ||
                  (eurKur != null && eurKur > 0) ||
                  (gbpKur != null && gbpKur > 0)) {
                herhangiBirVeriGeldi = true;
              }
            }
          }
        }
      } catch (_) {}

      try {
        final goldReq = await client
            .getUrl(Uri.parse('https://data-asg.goldprice.org/dbXRates/USD'))
            .timeout(const Duration(seconds: 8));
        final goldRes =
            await goldReq.close().timeout(const Duration(seconds: 8));
        if (goldRes.statusCode == 200) {
          final goldBody = await goldRes
              .transform(utf8.decoder)
              .join()
              .timeout(const Duration(seconds: 8));
          final goldDecoded = jsonDecode(goldBody);
          if (goldDecoded is Map) {
            final items = goldDecoded['items'];
            if (items is List && items.isNotEmpty && items.first is Map) {
              final first = Map<String, dynamic>.from(items.first as Map);
              final xauUsd = (first['xauPrice'] as num?)?.toDouble();
              if (xauUsd != null && xauUsd > 0) {
                gramAltinUsdYeni = xauUsd / _troyOnsGram;
                herhangiBirVeriGeldi = true;
              }
            }
          }
        }
      } catch (_) {}

      if (!herhangiBirVeriGeldi) return null;

      final guncellenmisKurlar = Map<String, double>.from(mevcut.usdKurlari);
      if (tryKur != null && tryKur > 0) guncellenmisKurlar['TRY'] = tryKur;
      if (eurKur != null && eurKur > 0) guncellenmisKurlar['EUR'] = eurKur;
      if (gbpKur != null && gbpKur > 0) guncellenmisKurlar['GBP'] = gbpKur;

      final yeniGramAltin =
          (gramAltinUsdYeni != null && gramAltinUsdYeni > 0)
              ? gramAltinUsdYeni
              : mevcut.gramAltinUsd;

      final now = DateTime.now();
      final zamanEtiketi =
          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_usdKurlariKey, jsonEncode(guncellenmisKurlar));
      await prefs.setDouble(_gramAltinUsdKey, yeniGramAltin);
      await prefs.setString(_guncellemeZamaniKey, zamanEtiketi);

      return KurDurumu(
        usdKurlari: guncellenmisKurlar,
        gramAltinUsd: yeniGramAltin,
        guncellemeZamani: zamanEtiketi,
      );
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }

  static Map<VarlikBirimi, double> kurFiyatlariniHesapla({
    required KurDurumu durum,
    required String paraBirimi,
  }) {
    final hedefKod = paraKoduGetir(paraBirimi);
    final hedefKur = durum.usdKurlari[hedefKod] ?? 1.0;
    double usdDenHedefe(double usdTutar) => usdTutar * hedefKur;

    return {
      VarlikBirimi.usd: usdDenHedefe(1.0),
      VarlikBirimi.eur: usdDenHedefe(
        1.0 / ((durum.usdKurlari['EUR'] ?? 0.92).clamp(0.01, 999)),
      ),
      VarlikBirimi.gbp: usdDenHedefe(
        1.0 / ((durum.usdKurlari['GBP'] ?? 0.79).clamp(0.01, 999)),
      ),
      VarlikBirimi.gramAltin: usdDenHedefe(durum.gramAltinUsd),
    };
  }

  static double kalemTutariHesapla({
    required BirikimVarlikKalemi kalem,
    required Map<VarlikBirimi, double> kurFiyatlari,
  }) {
    final cozum = kalem.miktarBilgisiniCozumle();
    if (cozum == null) return kalem.guncelTutar;
    final birimFiyat = kurFiyatlari[cozum.birim];
    if (birimFiyat == null || birimFiyat <= 0) return kalem.guncelTutar;
    return cozum.miktar * birimFiyat;
  }
}