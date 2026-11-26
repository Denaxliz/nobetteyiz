import 'package:flutter/material.dart';
import '../models/shift_models.dart';

class VardiyaServisi {
  static VardiyaTipi vardiyaHesapla({
    required DateTime tarih,
    required List<VardiyaTipi> aktifDongu,
    required DateTime donguBaslangicTarihi,
    GunDetay? gunKaydi,
  }) {
    if (gunKaydi?.manuelVardiya != null) return gunKaydi!.manuelVardiya!;
    if (aktifDongu.isEmpty) return VardiyaTipi.izin;

    final utcBaslangic = DateTime.utc(
      donguBaslangicTarihi.year,
      donguBaslangicTarihi.month,
      donguBaslangicTarihi.day,
    );
    final utcHedef = DateTime.utc(tarih.year, tarih.month, tarih.day);
    final gunFarki = utcHedef.difference(utcBaslangic).inDays;
    final indeks = gunFarki % aktifDongu.length;
    return aktifDongu[indeks < 0 ? indeks + aktifDongu.length : indeks];
  }

  static ResmiTatil? resmiTatilKontrol(DateTime tarih) {
    final m = tarih.month;
    final d = tarih.day;
    if (m == 1 && d == 1) return const ResmiTatil('Yılbaşı');
    if (m == 4 && d == 23) return const ResmiTatil('23 Nisan Ulusal Egemenlik');
    if (m == 5 && d == 1) return const ResmiTatil('1 Mayıs Emek ve Dayanışma');
    if (m == 5 && d == 19) {
      return const ResmiTatil('19 Mayıs Atatürk\'ü Anma');
    }
    if (m == 7 && d == 15) {
      return const ResmiTatil('15 Temmuz Demokrasi ve Milli Birlik');
    }
    if (m == 8 && d == 30) return const ResmiTatil('30 Ağustos Zafer Bayramı');
    if (m == 10 && d == 29) return const ResmiTatil('29 Ekim Cumhuriyet');
    return null;
  }

  static bool dinlenmeUyarisiVarMi({
    required DateTime tarih,
    required VardiyaTipi Function(DateTime) vardiyaGetir,
  }) {
    final bugunVardiya = vardiyaGetir(tarih);
    final oncekiVardiya = vardiyaGetir(tarih.subtract(const Duration(days: 1)));
    final geceSonrasiGunduz = oncekiVardiya == VardiyaTipi.gece &&
        (bugunVardiya == VardiyaTipi.gunduz || bugunVardiya == VardiyaTipi.sabah);
    return geceSonrasiGunduz;
  }

  static int ardisikGeceSayisi({
    required DateTime tarih,
    required VardiyaTipi Function(DateTime) vardiyaGetir,
  }) {
    if (vardiyaGetir(tarih) != VardiyaTipi.gece) return 0;
    int sayac = 1;
    var cursor = tarih.subtract(const Duration(days: 1));
    while (vardiyaGetir(cursor) == VardiyaTipi.gece) {
      sayac++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return sayac;
  }

  static String vardiyaAdi(VardiyaTipi tip) {
    switch (tip) {
      case VardiyaTipi.gunduz:
        return 'Gündüz Vardiyası';
      case VardiyaTipi.sabah:
        return 'Sabah Vardiyası';
      case VardiyaTipi.aksam:
        return 'Akşam Vardiyası';
      case VardiyaTipi.gece:
        return 'Gece Vardiyası';
      case VardiyaTipi.izin:
        return 'İzin / İstirahat';
    }
  }

  static String vardiyaKisaKod(VardiyaTipi tip) {
    switch (tip) {
      case VardiyaTipi.gunduz:
        return 'GÜN';
      case VardiyaTipi.sabah:
        return 'SAB';
      case VardiyaTipi.aksam:
        return 'AKŞ';
      case VardiyaTipi.gece:
        return 'GECE';
      case VardiyaTipi.izin:
        return 'İZİN';
    }
  }

  static Color vardiyaRengi(VardiyaTipi tip) {
    switch (tip) {
      case VardiyaTipi.gunduz:
      case VardiyaTipi.sabah:
        return const Color(0xFFF59E0B);
      case VardiyaTipi.aksam:
        return const Color(0xFFA855F7);
      case VardiyaTipi.gece:
        return const Color(0xFF3B82F6);
      case VardiyaTipi.izin:
        return const Color(0xFF10B981);
    }
  }

  static IconData vardiyaIkonu(VardiyaTipi tip) {
    switch (tip) {
      case VardiyaTipi.gunduz:
      case VardiyaTipi.sabah:
        return Icons.wb_sunny_rounded;
      case VardiyaTipi.aksam:
        return Icons.wb_twilight_rounded;
      case VardiyaTipi.gece:
        return Icons.nights_stay_rounded;
      case VardiyaTipi.izin:
        return Icons.beach_access_rounded;
    }
  }

  static String saatFormatla(double saat) {
    if (saat.truncateToDouble() == saat) return saat.toStringAsFixed(0);
    return saat.toStringAsFixed(1);
  }

  static String paraFormatla(
    double tutar,
    String paraBirimi, {
    bool ondalikGoster = false,
  }) {
    final negatif = tutar < 0;
    final absVal = tutar.abs();
    final tam = absVal.floor().toString();
    final buf = StringBuffer();
    for (int i = 0; i < tam.length; i++) {
      if (i > 0 && (tam.length - i) % 3 == 0) buf.write('.');
      buf.write(tam[i]);
    }
    if (!ondalikGoster) {
      return '${negatif ? '-' : ''}$buf $paraBirimi';
    }
    final kurus = ((absVal - absVal.floor()) * 100).round().clamp(0, 99);
    final kurusStr = kurus.toString().padLeft(2, '0');
    return '${negatif ? '-' : ''}$buf,$kurusStr $paraBirimi';
  }
}