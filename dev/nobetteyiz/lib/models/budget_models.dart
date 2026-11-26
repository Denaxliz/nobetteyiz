enum VarlikBirimi {
  manuel,
  gramAltin,
  usd,
  eur,
  gbp,
}

class CozumlenenMiktar {
  final double miktar;
  final VarlikBirimi birim;

  const CozumlenenMiktar({
    required this.miktar,
    required this.birim,
  });
}

class HarcamaKategorisi {
  final String id;
  final String ad;
  final double? aylikLimit;

  const HarcamaKategorisi({
    required this.id,
    required this.ad,
    this.aylikLimit,
  });

  HarcamaKategorisi copyWith({
    String? id,
    String? ad,
    double? aylikLimit,
    bool limitTemizle = false,
  }) {
    return HarcamaKategorisi(
      id: id ?? this.id,
      ad: ad ?? this.ad,
      aylikLimit: limitTemizle ? null : (aylikLimit ?? this.aylikLimit),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'ad': ad,
        'aylikLimit': aylikLimit,
      };

  factory HarcamaKategorisi.fromJson(Map<String, dynamic> json) =>
      HarcamaKategorisi(
        id: (json['id'] as String?) ?? '',
        ad: (json['ad'] as String?) ?? '',
        aylikLimit: (json['aylikLimit'] as num?)?.toDouble(),
      );
}

const List<HarcamaKategorisi> varsayilanHarcamaKategorileri = [
  HarcamaKategorisi(id: 'pazar', ad: 'Pazar'),
  HarcamaKategorisi(id: 'market', ad: 'Market'),
  HarcamaKategorisi(id: 'giyim', ad: 'Giyim'),
  HarcamaKategorisi(id: 'saglik', ad: 'Sağlık'),
  HarcamaKategorisi(id: 'yol', ad: 'Yol Masrafı'),
  HarcamaKategorisi(id: 'servis', ad: 'Okul Servis Ücreti'),
];

class BirikimVarlikKalemi {
  final String id;
  final String ad;
  final double guncelTutar;
  final double aylikKatki;
  final String miktarNotu;

  const BirikimVarlikKalemi({
    required this.id,
    required this.ad,
    this.guncelTutar = 0,
    this.aylikKatki = 0,
    this.miktarNotu = '',
  });

  CozumlenenMiktar? miktarBilgisiniCozumle() {
    final ham = miktarNotu.trim().toLowerCase().replaceAll(',', '.');
    if (ham.isEmpty) return null;

    final sayiEslesme = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(ham);
    if (sayiEslesme == null) return null;

    final miktar = double.tryParse(sayiEslesme.group(1) ?? '');
    if (miktar == null || miktar <= 0) return null;

    if (ham.contains('altin') ||
        ham.contains('altın') ||
        ham.contains('gr') ||
        ham.contains('gram')) {
      return CozumlenenMiktar(miktar: miktar, birim: VarlikBirimi.gramAltin);
    }
    if (ham.contains('dolar') || ham.contains('usd') || ham.contains('\$')) {
      return CozumlenenMiktar(miktar: miktar, birim: VarlikBirimi.usd);
    }
    if (ham.contains('euro') || ham.contains('eur') || ham.contains('€')) {
      return CozumlenenMiktar(miktar: miktar, birim: VarlikBirimi.eur);
    }
    if (ham.contains('sterlin') ||
        ham.contains('pound') ||
        ham.contains('gbp') ||
        ham.contains('£')) {
      return CozumlenenMiktar(miktar: miktar, birim: VarlikBirimi.gbp);
    }

    return null;
  }

  BirikimVarlikKalemi copyWith({
    String? id,
    String? ad,
    double? guncelTutar,
    double? aylikKatki,
    String? miktarNotu,
  }) {
    return BirikimVarlikKalemi(
      id: id ?? this.id,
      ad: ad ?? this.ad,
      guncelTutar: guncelTutar ?? this.guncelTutar,
      aylikKatki: aylikKatki ?? this.aylikKatki,
      miktarNotu: miktarNotu ?? this.miktarNotu,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'ad': ad,
        'guncelTutar': guncelTutar,
        'aylikKatki': aylikKatki,
        'miktarNotu': miktarNotu,
      };

  factory BirikimVarlikKalemi.fromJson(Map<String, dynamic> json) =>
      BirikimVarlikKalemi(
        id: (json['id'] as String?) ?? '',
        ad: (json['ad'] as String?) ?? '',
        guncelTutar: (json['guncelTutar'] as num?)?.toDouble() ?? 0,
        aylikKatki: (json['aylikKatki'] as num?)?.toDouble() ?? 0,
        miktarNotu: (json['miktarNotu'] as String?) ?? '',
      );
}

const List<BirikimVarlikKalemi> varsayilanBirikimKalemleri = [
  BirikimVarlikKalemi(id: 'bes', ad: 'BES (Bireysel Emeklilik)'),
  BirikimVarlikKalemi(id: 'altin', ad: 'Altın'),
  BirikimVarlikKalemi(id: 'doviz', ad: 'Döviz'),
  BirikimVarlikKalemi(id: 'borsa', ad: 'Borsa / Fon'),
  BirikimVarlikKalemi(id: 'emtia', ad: 'Emtia'),
  BirikimVarlikKalemi(id: 'birikim_hedefi', ad: 'Birikim Hedefi'),
];

class ButceKalemi {
  final String id;
  final String baslik;
  final String kategoriId;
  final double tutar;
  final bool gelirMi;
  final bool maasMi;
  final bool sabitDonguMu;
  final String? sablonId;
  final int ay;
  final int yil;

  const ButceKalemi({
    required this.id,
    required this.baslik,
    this.kategoriId = '',
    required this.tutar,
    required this.gelirMi,
    this.maasMi = false,
    this.sabitDonguMu = false,
    this.sablonId,
    required this.ay,
    required this.yil,
  });

  ButceKalemi copyWith({
    String? id,
    String? baslik,
    String? kategoriId,
    double? tutar,
    bool? gelirMi,
    bool? maasMi,
    bool? sabitDonguMu,
    String? sablonId,
    int? ay,
    int? yil,
  }) {
    return ButceKalemi(
      id: id ?? this.id,
      baslik: baslik ?? this.baslik,
      kategoriId: kategoriId ?? this.kategoriId,
      tutar: tutar ?? this.tutar,
      gelirMi: gelirMi ?? this.gelirMi,
      maasMi: maasMi ?? this.maasMi,
      sabitDonguMu: sabitDonguMu ?? this.sabitDonguMu,
      sablonId: sablonId ?? this.sablonId,
      ay: ay ?? this.ay,
      yil: yil ?? this.yil,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'baslik': baslik,
        'kategoriId': kategoriId,
        'tutar': tutar,
        'gelirMi': gelirMi,
        'maasMi': maasMi,
        'sabitDonguMu': sabitDonguMu,
        'sablonId': sablonId,
        'ay': ay,
        'yil': yil,
      };

  factory ButceKalemi.fromJson(Map<String, dynamic> json) => ButceKalemi(
        id: (json['id'] as String?) ?? '',
        baslik: (json['baslik'] as String?) ?? '',
        kategoriId: (json['kategoriId'] as String?) ?? '',
        tutar: (json['tutar'] as num?)?.toDouble() ?? 0,
        gelirMi: (json['gelirMi'] as bool?) ?? false,
        maasMi: (json['maasMi'] as bool?) ?? false,
        sabitDonguMu: (json['sabitDonguMu'] as bool?) ?? false,
        sablonId: json['sablonId'] as String?,
        ay: (json['ay'] as int?) ?? 1,
        yil: (json['yil'] as int?) ?? 2026,
      );
}

class SabitHarcamaSablonu {
  final String id;
  final String baslik;
  final String kategoriId;
  final double tutar;
  final bool aktifMi;

  const SabitHarcamaSablonu({
    required this.id,
    required this.baslik,
    this.kategoriId = '',
    required this.tutar,
    this.aktifMi = true,
  });

  SabitHarcamaSablonu copyWith({
    String? id,
    String? baslik,
    String? kategoriId,
    double? tutar,
    bool? aktifMi,
  }) {
    return SabitHarcamaSablonu(
      id: id ?? this.id,
      baslik: baslik ?? this.baslik,
      kategoriId: kategoriId ?? this.kategoriId,
      tutar: tutar ?? this.tutar,
      aktifMi: aktifMi ?? this.aktifMi,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'baslik': baslik,
        'kategoriId': kategoriId,
        'tutar': tutar,
        'aktifMi': aktifMi,
      };

  factory SabitHarcamaSablonu.fromJson(Map<String, dynamic> json) =>
      SabitHarcamaSablonu(
        id: (json['id'] as String?) ?? '',
        baslik: (json['baslik'] as String?) ?? '',
        kategoriId: (json['kategoriId'] as String?) ?? '',
        tutar: (json['tutar'] as num?)?.toDouble() ?? 0,
        aktifMi: (json['aktifMi'] as bool?) ?? true,
      );
}

class OdemeTaksitKalemi {
  final String id;
  final String baslik;
  final double tutar;
  final int ayinGunu;
  final int toplamTaksit;
  final int odenenTaksit;
  final bool herAyTekrar;

  const OdemeTaksitKalemi({
    required this.id,
    required this.baslik,
    required this.tutar,
    required this.ayinGunu,
    this.toplamTaksit = 1,
    this.odenenTaksit = 0,
    this.herAyTekrar = true,
  });

  OdemeTaksitKalemi copyWith({
    String? id,
    String? baslik,
    double? tutar,
    int? ayinGunu,
    int? toplamTaksit,
    int? odenenTaksit,
    bool? herAyTekrar,
  }) {
    return OdemeTaksitKalemi(
      id: id ?? this.id,
      baslik: baslik ?? this.baslik,
      tutar: tutar ?? this.tutar,
      ayinGunu: ayinGunu ?? this.ayinGunu,
      toplamTaksit: toplamTaksit ?? this.toplamTaksit,
      odenenTaksit: odenenTaksit ?? this.odenenTaksit,
      herAyTekrar: herAyTekrar ?? this.herAyTekrar,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'baslik': baslik,
        'tutar': tutar,
        'ayinGunu': ayinGunu,
        'toplamTaksit': toplamTaksit,
        'odenenTaksit': odenenTaksit,
        'herAyTekrar': herAyTekrar,
      };

  factory OdemeTaksitKalemi.fromJson(Map<String, dynamic> json) =>
      OdemeTaksitKalemi(
        id: (json['id'] as String?) ?? '',
        baslik: (json['baslik'] as String?) ?? '',
        tutar: (json['tutar'] as num?)?.toDouble() ?? 0,
        ayinGunu: (json['ayinGunu'] as int?) ?? 1,
        toplamTaksit: (json['toplamTaksit'] as int?) ?? 1,
        odenenTaksit: (json['odenenTaksit'] as int?) ?? 0,
        herAyTekrar: (json['herAyTekrar'] as bool?) ?? true,
      );
}