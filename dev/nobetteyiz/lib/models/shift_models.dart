import 'package:flutter/material.dart';

enum VardiyaTipi { gunduz, sabah, aksam, gece, izin }

class VardiyaSistemi {
  final String ad;
  final String aciklama;
  final List<VardiyaTipi> dongu;
  final double? varsayilanSaat;

  const VardiyaSistemi({
    required this.ad,
    required this.aciklama,
    required this.dongu,
    this.varsayilanSaat,
  });
}

class ResmiTatil {
  final String ad;
  final double carpan;

  const ResmiTatil(this.ad, {this.carpan = 1.0});
}

class GunSticker {
  final String id;
  final String ad;
  final IconData ikon;
  final Color renk;

  const GunSticker({
    required this.id,
    required this.ad,
    required this.ikon,
    required this.renk,
  });
}

class IzinGorevi {
  final String id;
  final String baslik;
  final DateTime? hedefTarih;
  final bool tamamlandiMi;

  const IzinGorevi({
    required this.id,
    required this.baslik,
    this.hedefTarih,
    this.tamamlandiMi = false,
  });

  IzinGorevi copyWith({
    String? id,
    String? baslik,
    DateTime? hedefTarih,
    bool? tamamlandiMi,
  }) {
    return IzinGorevi(
      id: id ?? this.id,
      baslik: baslik ?? this.baslik,
      hedefTarih: hedefTarih ?? this.hedefTarih,
      tamamlandiMi: tamamlandiMi ?? this.tamamlandiMi,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'baslik': baslik,
        'hedefTarihMs': hedefTarih?.millisecondsSinceEpoch,
        'tamamlandiMi': tamamlandiMi,
      };

  factory IzinGorevi.fromJson(Map<String, dynamic> json) {
    final ms = json['hedefTarihMs'] as int?;
    return IzinGorevi(
      id: (json['id'] as String?) ?? '',
      baslik: (json['baslik'] as String?) ?? '',
      hedefTarih: ms != null ? DateTime.fromMillisecondsSinceEpoch(ms) : null,
      tamamlandiMi: (json['tamamlandiMi'] as bool?) ?? false,
    );
  }
}

class EvIhtiyacKalemi {
  final String id;
  final String ad;
  final String not;
  final bool alindiMi;

  const EvIhtiyacKalemi({
    required this.id,
    required this.ad,
    this.not = '',
    this.alindiMi = false,
  });

  EvIhtiyacKalemi copyWith({
    String? id,
    String? ad,
    String? not,
    bool? alindiMi,
  }) {
    return EvIhtiyacKalemi(
      id: id ?? this.id,
      ad: ad ?? this.ad,
      not: not ?? this.not,
      alindiMi: alindiMi ?? this.alindiMi,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'ad': ad,
        'not': not,
        'alindiMi': alindiMi,
      };

  factory EvIhtiyacKalemi.fromJson(Map<String, dynamic> json) {
    return EvIhtiyacKalemi(
      id: (json['id'] as String?) ?? '',
      ad: (json['ad'] as String?) ?? '',
      not: (json['not'] as String?) ?? '',
      alindiMi: (json['alindiMi'] as bool?) ?? false,
    );
  }
}

class GunDetay {
  final VardiyaTipi? manuelVardiya;
  final double fazlaMesaiSaat;
  final String not;
  final String? stickerId;
  final bool kritikDevir;
  final String? degisimKisiNotu;
  final String anaOncelik;

  const GunDetay({
    this.manuelVardiya,
    this.fazlaMesaiSaat = 0,
    this.not = '',
    this.stickerId,
    this.kritikDevir = false,
    this.degisimKisiNotu,
    this.anaOncelik = '',
  });

  bool get bosMu =>
      manuelVardiya == null &&
      fazlaMesaiSaat <= 0 &&
      not.trim().isEmpty &&
      stickerId == null &&
      !kritikDevir &&
      (degisimKisiNotu == null || degisimKisiNotu!.trim().isEmpty) &&
      anaOncelik.trim().isEmpty;

  GunDetay copyWith({
    VardiyaTipi? manuelVardiya,
    bool manuelVardiyaTemizle = false,
    double? fazlaMesaiSaat,
    String? not,
    String? stickerId,
    bool stickerTemizle = false,
    bool? kritikDevir,
    String? degisimKisiNotu,
    bool degisimNotuTemizle = false,
    String? anaOncelik,
  }) {
    return GunDetay(
      manuelVardiya:
          manuelVardiyaTemizle ? null : (manuelVardiya ?? this.manuelVardiya),
      fazlaMesaiSaat: fazlaMesaiSaat ?? this.fazlaMesaiSaat,
      not: not ?? this.not,
      stickerId: stickerTemizle ? null : (stickerId ?? this.stickerId),
      kritikDevir: kritikDevir ?? this.kritikDevir,
      degisimKisiNotu: degisimNotuTemizle
          ? null
          : (degisimKisiNotu ?? this.degisimKisiNotu),
      anaOncelik: anaOncelik ?? this.anaOncelik,
    );
  }

  Map<String, dynamic> toJson() => {
        'manuelVardiya': manuelVardiya?.index,
        'fazlaMesaiSaat': fazlaMesaiSaat,
        'not': not,
        'stickerId': stickerId,
        'kritikDevir': kritikDevir,
        'degisimKisiNotu': degisimKisiNotu,
        'anaOncelik': anaOncelik,
      };

  factory GunDetay.fromJson(Map<String, dynamic> json) {
    final mvIndex = json['manuelVardiya'] as int?;
    return GunDetay(
      manuelVardiya: mvIndex != null
          ? VardiyaTipi.values[mvIndex.clamp(0, VardiyaTipi.values.length - 1)]
          : null,
      fazlaMesaiSaat: (json['fazlaMesaiSaat'] as num?)?.toDouble() ?? 0,
      not: (json['not'] as String?) ?? '',
      stickerId: json['stickerId'] as String?,
      kritikDevir: (json['kritikDevir'] as bool?) ?? false,
      degisimKisiNotu: json['degisimKisiNotu'] as String?,
      anaOncelik: (json['anaOncelik'] as String?) ?? '',
    );
  }
}

final List<GunSticker> gunStickerListesi = [
  const GunSticker(
    id: 'rapor',
    ad: 'Rapor',
    ikon: Icons.medical_services_rounded,
    renk: Colors.redAccent,
  ),
  const GunSticker(
    id: 'degisim',
    ad: 'Değişim',
    ikon: Icons.swap_horiz_rounded,
    renk: Colors.lightBlueAccent,
  ),
  const GunSticker(
    id: 'egitim',
    ad: 'Eğitim / Sınav',
    ikon: Icons.school_rounded,
    renk: Colors.amberAccent,
  ),
  const GunSticker(
    id: 'izin_ozel',
    ad: 'Mazeret / İzin',
    ikon: Icons.event_available_rounded,
    renk: Color(0xFF34D399),
  ),
];

GunSticker? stickerBul(String? id) {
  if (id == null) return null;
  for (final s in gunStickerListesi) {
    if (s.id == id) return s;
  }
  return null;
}

final List<VardiyaSistemi> hazirVardiyaSistemleri = [
  VardiyaSistemi(
    ad: '8 Gece - 8 Gündüz',
    aciklama: '8 gece vardiyası, 8 gündüz vardiyası (12s)',
    dongu: [
      ...List.filled(8, VardiyaTipi.gece),
      ...List.filled(8, VardiyaTipi.gunduz),
    ],
    varsayilanSaat: 12,
  ),
  const VardiyaSistemi(
    ad: '12/24 Nöbet Sistemi',
    aciklama: '1 gün gündüz, 1 gün gece, 2 gün izin',
    dongu: [
      VardiyaTipi.gunduz,
      VardiyaTipi.gece,
      VardiyaTipi.izin,
      VardiyaTipi.izin,
    ],
    varsayilanSaat: 12,
  ),
  const VardiyaSistemi(
    ad: '24/48 Nöbet Sistemi',
    aciklama: '1 gün gece nöbeti, 2 gün izin',
    dongu: [
      VardiyaTipi.gece,
      VardiyaTipi.izin,
      VardiyaTipi.izin,
    ],
    varsayilanSaat: 24,
  ),
  const VardiyaSistemi(
    ad: '3 Vardiyalı (S-A-G)',
    aciklama: 'Sabah, Akşam ve Gece dönüşümlü vardiya',
    dongu: [
      VardiyaTipi.sabah,
      VardiyaTipi.aksam,
      VardiyaTipi.gece,
      VardiyaTipi.izin,
    ],
    varsayilanSaat: 8,
  ),
];

typedef NobetSticker = GunSticker;
final List<VardiyaSistemi> hazirSistemler = hazirVardiyaSistemleri;
final List<GunSticker> tumStickerlar = gunStickerListesi;