import 'package:flutter/material.dart';

enum TemaKategorisi { klasik, taraftar, erkek, kadin }

class UygulamaTemasi {
  final String id;
  final String ad;
  final String altBaslik;
  final TemaKategorisi kategori;
  final Color arkaPlan;
  final Color kartRengi;
  final Color anaVurgu;
  final Color ikincilVurgu;
  final bool ucretsizMi;

  const UygulamaTemasi({
    required this.id,
    required this.ad,
    required this.altBaslik,
    required this.kategori,
    required this.arkaPlan,
    required this.kartRengi,
    required this.anaVurgu,
    required this.ikincilVurgu,
    this.ucretsizMi = false,
  });
}

const List<UygulamaTemasi> tumTemalar = [
  UygulamaTemasi(
    id: 'klasik_kalkan',
    ad: 'Gece Laciverti & Altın',
    altBaslik: 'Klasik Kalkan Teması (Ücretsiz)',
    kategori: TemaKategorisi.klasik,
    arkaPlan: Color(0xFF0F172A),
    kartRengi: Color(0xFF1E293B),
    anaVurgu: Color(0xFFF59E0B),
    ikincilVurgu: Color(0xFF1E3A8A),
    ucretsizMi: true,
  ),
  UygulamaTemasi(
    id: 'sari_kirmizi',
    ad: 'Sarı & Kırmızı',
    altBaslik: 'Aslan Ateşi Koleksiyonu',
    kategori: TemaKategorisi.taraftar,
    arkaPlan: Color(0xFF17090C),
    kartRengi: Color(0xFF281116),
    anaVurgu: Color(0xFFFBBF24),
    ikincilVurgu: Color(0xFF991B1B),
  ),
  UygulamaTemasi(
    id: 'sari_lacivert',
    ad: 'Sarı & Lacivert',
    altBaslik: 'Kanarya Gecesi Koleksiyonu',
    kategori: TemaKategorisi.taraftar,
    arkaPlan: Color(0xFF091226),
    kartRengi: Color(0xFF122142),
    anaVurgu: Color(0xFFFACC15),
    ikincilVurgu: Color(0xFF1D4ED8),
  ),
  UygulamaTemasi(
    id: 'siyah_beyaz',
    ad: 'Siyah & Beyaz',
    altBaslik: 'Kara Kartal Koleksiyonu',
    kategori: TemaKategorisi.taraftar,
    arkaPlan: Color(0xFF09090B),
    kartRengi: Color(0xFF18181B),
    anaVurgu: Color(0xFFF4F4F5),
    ikincilVurgu: Color(0xFF3F3F46),
  ),
  UygulamaTemasi(
    id: 'bordo_mavi',
    ad: 'Bordo & Mavi',
    altBaslik: 'Karadeniz Fırtınası Koleksiyonu',
    kategori: TemaKategorisi.taraftar,
    arkaPlan: Color(0xFF160B14),
    kartRengi: Color(0xFF261423),
    anaVurgu: Color(0xFF38BDF8),
    ikincilVurgu: Color(0xFF881337),
  ),
  UygulamaTemasi(
    id: 'taktik_haki',
    ad: 'Taktik Haki & Kamuflaj',
    altBaslik: 'Güvenlik & Operasyon Serisi',
    kategori: TemaKategorisi.erkek,
    arkaPlan: Color(0xFF0E140F),
    kartRengi: Color(0xFF19241B),
    anaVurgu: Color(0xFFA3E635),
    ikincilVurgu: Color(0xFF365314),
  ),
  UygulamaTemasi(
    id: 'karbon_kirmizi',
    ad: 'Karbon Antrasit & Kızıl',
    altBaslik: 'Sportif & Güçlü Tasarım',
    kategori: TemaKategorisi.erkek,
    arkaPlan: Color(0xFF111113),
    kartRengi: Color(0xFF1E1E22),
    anaVurgu: Color(0xFFEF4444),
    ikincilVurgu: Color(0xFF7F1D1D),
  ),
  UygulamaTemasi(
    id: 'gul_kurusu',
    ad: 'Gül Kurusu & Soft Gece',
    altBaslik: 'Zarif & Modern Kadın Serisi',
    kategori: TemaKategorisi.kadin,
    arkaPlan: Color(0xFF190E15),
    kartRengi: Color(0xFF291723),
    anaVurgu: Color(0xFFF472B6),
    ikincilVurgu: Color(0xFF831843),
  ),
  UygulamaTemasi(
    id: 'lavanta_mor',
    ad: 'Lavanta & Mor Gece',
    altBaslik: 'Asil & Dinlendirici Tonlar',
    kategori: TemaKategorisi.kadin,
    arkaPlan: Color(0xFF130D1E),
    kartRengi: Color(0xFF211633),
    anaVurgu: Color(0xFFC084FC),
    ikincilVurgu: Color(0xFF581C87),
  ),
  UygulamaTemasi(
    id: 'zumrut_sampanya',
    ad: 'Zümrüt & Şampanya',
    altBaslik: 'Şık & Prestijli Koleksiyon',
    kategori: TemaKategorisi.kadin,
    arkaPlan: Color(0xFF091714),
    kartRengi: Color(0xFF122924),
    anaVurgu: Color(0xFFFDE68A),
    ikincilVurgu: Color(0xFF065F46),
  ),
];

UygulamaTemasi temaBul(String? id) {
  if (id != null) {
    for (final t in tumTemalar) {
      if (t.id == id) return t;
    }
  }
  return tumTemalar.first;
}

extension UygulamaTemasiYuzey on UygulamaTemasi {
  static const double kartRadius = 16;
  static const double chipRadius = 12;
  static const double inputRadius = 14;

  Color get ustYuzey => Color.lerp(kartRengi, Colors.white, 0.045)!;
  Color get altYuzey => Color.lerp(kartRengi, arkaPlan, 0.32)!;

  BoxDecoration kartDekorasyonu({
    double radius = kartRadius,
    Color? vurguRenk,
    bool secili = false,
    bool parlama = false,
    double kenarKalinlik = 0.9,
  }) {
    final kenar = secili
        ? (vurguRenk ?? anaVurgu).withValues(alpha: 0.72)
        : (vurguRenk != null
            ? vurguRenk.withValues(alpha: 0.30)
            : Colors.white.withValues(alpha: 0.10));

    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [ustYuzey, altYuzey],
      ),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: kenar,
        width: secili ? 1.25 : kenarKalinlik,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.24),
          blurRadius: secili ? 14 : 10,
          offset: const Offset(0, 4),
        ),
        if (parlama)
          BoxShadow(
            color: (vurguRenk ?? anaVurgu).withValues(alpha: 0.18),
            blurRadius: 12,
            spreadRadius: 0.5,
          ),
      ],
    );
  }

  BoxDecoration altNavDekorasyonu() {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [ustYuzey, altYuzey],
      ),
      border: Border(
        top: BorderSide(
          color: Colors.white.withValues(alpha: 0.10),
          width: 0.8,
        ),
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.28),
          blurRadius: 16,
          offset: const Offset(0, -4),
        ),
      ],
    );
  }
}

const int varsayilanManuelMesaiRenkArgb = 0xFF8B5CF6;

const List<Color> manuelMesaiRenkSecenekleri = [
  Color(0xFF8B5CF6), // Yumuşak Mor
  Color(0xFFD97706), // Kehribar
  Color(0xFF0EA5E9), // Okyanus Mavisi
  Color(0xFF14B8A6), // Turkuaz
  Color(0xFFEC4899), // Gül Kurusu
  Color(0xFF64748B), // Sakin Arduvaz
];