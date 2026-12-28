import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../models/shift_models.dart';
import '../theme/app_themes.dart';

class OvertimeNotesScreen extends StatefulWidget {
  final UygulamaTemasi tema;
  final Map<String, GunDetay> gunKayitlari;
  final List<String> ayIsimleri;
  final DateTime gorunenAy;
  final String kayitFiltresi;
  final ValueChanged<String> onFiltreDegistir;
  final double gunlukVardiyaSaati;
  final double aylikMaas;
  final double resmiTatilCarpani;
  final double ekOdemeAvans;
  final double kesintiTutari;
  final int yillikIzinHakki;
  final int Function(int yil) kullanilanYillikIzinSayisi;
  final double bazUcret;
  final double fazlaMesaiCarpani;
  final VardiyaTipi Function(DateTime tarih) vardiyaHesapla;
  final ResmiTatil? Function(DateTime tarih) resmiTatilKontrol;
  final DateTime Function(String key) anahtardanTarih;
  final String Function(VardiyaTipi tip) vardiyaKisaKod;
  final String Function(double saat) saatFormatla;
  final String Function(double tutar) paraFormatla;
  final String Function({
    required int ay,
    required int yil,
    required int nobetGunu,
    required int geceGunu,
    required double toplamCalismaSaati,
    required double geceSaati,
    required double tatilSaati,
    required double fazlaMesai,
    required int kullanilanIzin,
    required int kalanIzin,
    required double netTahmini,
  }) puantajOzetiOlustur;
  final VoidCallback onGelismisUcretAc;
  final VoidCallback onYillikIzinAyarAc;
  final VoidCallback onTopluIzinEkleAc;
  final VoidCallback onTopluIzinKaldirAc;
  final VoidCallback onAyNotVeMesaiSifirla;
  final ValueChanged<DateTime> onGunDuzenle;
  final VoidCallback? onPuantajKopyalandi;
  final VoidCallback? onPuantajPaylasildi;

  final List<IzinGorevi> izinGorevleri;
  final ValueChanged<IzinGorevi>? onIzinGoreviEkle;
  final ValueChanged<IzinGorevi>? onIzinGoreviDegistir;
  final ValueChanged<String>? onIzinGoreviSil;

  final List<EvIhtiyacKalemi> evIhtiyaclari;
  final ValueChanged<EvIhtiyacKalemi>? onEvIhtiyaciEkle;
  final ValueChanged<EvIhtiyacKalemi>? onEvIhtiyaciDegistir;
  final ValueChanged<String>? onEvIhtiyaciSil;

  const OvertimeNotesScreen({
    super.key,
    required this.tema,
    required this.gunKayitlari,
    required this.ayIsimleri,
    required this.gorunenAy,
    required this.kayitFiltresi,
    required this.onFiltreDegistir,
    required this.gunlukVardiyaSaati,
    required this.aylikMaas,
    required this.resmiTatilCarpani,
    required this.ekOdemeAvans,
    required this.kesintiTutari,
    required this.yillikIzinHakki,
    required this.kullanilanYillikIzinSayisi,
    required this.bazUcret,
    required this.fazlaMesaiCarpani,
    required this.vardiyaHesapla,
    required this.resmiTatilKontrol,
    required this.anahtardanTarih,
    required this.vardiyaKisaKod,
    required this.saatFormatla,
    required this.paraFormatla,
    required this.puantajOzetiOlustur,
    required this.onGelismisUcretAc,
    required this.onYillikIzinAyarAc,
    required this.onTopluIzinEkleAc,
    required this.onTopluIzinKaldirAc,
    required this.onAyNotVeMesaiSifirla,
    required this.onGunDuzenle,
    this.onPuantajKopyalandi,
    this.onPuantajPaylasildi,
    this.izinGorevleri = const [],
    this.onIzinGoreviEkle,
    this.onIzinGoreviDegistir,
    this.onIzinGoreviSil,
    this.evIhtiyaclari = const [],
    this.onEvIhtiyaciEkle,
    this.onEvIhtiyaciDegistir,
    this.onEvIhtiyaciSil,
  });

  @override
  State<OvertimeNotesScreen> createState() => _OvertimeNotesScreenState();
}

class _OvertimeNotesScreenState extends State<OvertimeNotesScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late final PageController _pageController;

  final TextEditingController _gorevCtrl = TextEditingController();
  final TextEditingController _ihtiyacAdCtrl = TextEditingController();
  final TextEditingController _ihtiyacNotCtrl = TextEditingController();
  DateTime? _seciliGorevTarihi;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _pageController = PageController();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _pageController.dispose();
    _gorevCtrl.dispose();
    _ihtiyacAdCtrl.dispose();
    _ihtiyacNotCtrl.dispose();
    super.dispose();
  }

  void _gorevKaydet() {
    final baslik = _gorevCtrl.text.trim();
    if (baslik.isEmpty || widget.onIzinGoreviEkle == null) return;
    final yeni = IzinGorevi(
      id: 'gor_${DateTime.now().millisecondsSinceEpoch}',
      baslik: baslik,
      hedefTarih: _seciliGorevTarihi,
    );
    widget.onIzinGoreviEkle!(yeni);
    _gorevCtrl.clear();
    setState(() => _seciliGorevTarihi = null);
  }

  void _tamamlananGorevleriTemizle() {
    if (widget.onIzinGoreviSil == null) return;
    final tamamlananIds = widget.izinGorevleri
        .where((g) => g.tamamlandiMi)
        .map((g) => g.id)
        .toList();
    for (final id in tamamlananIds) {
      widget.onIzinGoreviSil!(id);
    }
  }

  void _ihtiyacKaydet() {
    final ad = _ihtiyacAdCtrl.text.trim();
    if (ad.isEmpty || widget.onEvIhtiyaciEkle == null) return;
    final yeni = EvIhtiyacKalemi(
      id: 'iht_${DateTime.now().millisecondsSinceEpoch}',
      ad: ad,
      not: _ihtiyacNotCtrl.text.trim(),
    );
    widget.onEvIhtiyaciEkle!(yeni);
    _ihtiyacAdCtrl.clear();
    _ihtiyacNotCtrl.clear();
  }

  void _alinanIhtiyaclariTemizle() {
    if (widget.onEvIhtiyaciSil == null) return;
    final alinanIds = widget.evIhtiyaclari
        .where((i) => i.alindiMi)
        .map((i) => i.id)
        .toList();
    for (final id in alinanIds) {
      widget.onEvIhtiyaciSil!(id);
    }
  }

  Widget _ozetKutusu(UygulamaTemasi tema, String baslik, String deger) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(UygulamaTemasiYuzey.chipRadius),
        border: Border.all(color: Colors.white.withValues(alpha: 0.09)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            baslik,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10.5, color: Colors.white60),
          ),
          const SizedBox(height: 3),
          Text(
            deger,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: tema.anaVurgu,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = widget.tema;
    final ay = widget.gorunenAy.month;
    final yil = widget.gorunenAy.year;
    final gunSayisi = DateTime(yil, ay + 1, 0).day;

    int nobetGunu = 0;
    int gunduzGunu = 0;
    int sabahGunu = 0;
    int aksamGunu = 0;
    int geceGunu = 0;
    int mesaiGunSayisi = 0;
    double fazlaMesai = 0;
    double tatilSaati = 0;
    int aylikKayitliIzin = 0;

    for (int gun = 1; gun <= gunSayisi; gun++) {
      final tarih = DateTime(yil, ay, gun);
      final tip = widget.vardiyaHesapla(tarih);
      final kayit = widget.gunKayitlari[
          '$yil-${ay.toString().padLeft(2, '0')}-${gun.toString().padLeft(2, '0')}'];
      final mesai = kayit?.fazlaMesaiSaat ?? 0;

      if (tip != VardiyaTipi.izin) {
        nobetGunu++;
        if (widget.resmiTatilKontrol(tarih) != null) {
          tatilSaati += widget.gunlukVardiyaSaati;
        }
      } else {
        aylikKayitliIzin++;
      }

      switch (tip) {
        case VardiyaTipi.gunduz:
          gunduzGunu++;
          break;
        case VardiyaTipi.sabah:
          sabahGunu++;
          break;
        case VardiyaTipi.aksam:
          aksamGunu++;
          break;
        case VardiyaTipi.gece:
          geceGunu++;
          break;
        case VardiyaTipi.izin:
          break;
      }

      if (mesai > 0) {
        mesaiGunSayisi++;
        fazlaMesai += mesai;
      }
    }

    final toplamCalismaSaati = nobetGunu * widget.gunlukVardiyaSaati;
    final geceSaati = geceGunu * widget.gunlukVardiyaSaati;

    final hesaplananYillikIzin = widget.kullanilanYillikIzinSayisi(yil);
    final kullanilanIzin =
        hesaplananYillikIzin > 0 ? hesaplananYillikIzin : aylikKayitliIzin;
    final kalanIzin =
        (widget.yillikIzinHakki - kullanilanIzin).clamp(0, 999);

    final mesaiUcreti = widget.bazUcret > 0
        ? fazlaMesai * widget.bazUcret * widget.fazlaMesaiCarpani
        : 0.0;
    final netTahmini = widget.aylikMaas +
        mesaiUcreti +
        widget.ekOdemeAvans -
        widget.kesintiTutari;

    final puantajMetni = widget.puantajOzetiOlustur(
      ay: ay,
      yil: yil,
      nobetGunu: nobetGunu,
      geceGunu: geceGunu,
      toplamCalismaSaati: toplamCalismaSaati,
      geceSaati: geceSaati,
      tatilSaati: tatilSaati,
      fazlaMesai: fazlaMesai,
      kullanilanIzin: kullanilanIzin,
      kalanIzin: kalanIzin,
      netTahmini: netTahmini,
    );

    final ayKayitlari = widget.gunKayitlari.entries.where((e) {
      final d = widget.anahtardanTarih(e.key);
      if (d.month != ay || d.year != yil || e.value.bosMu) return false;
      final tip = widget.vardiyaHesapla(d);
      switch (widget.kayitFiltresi) {
        case 'mesai':
          return e.value.fazlaMesaiSaat > 0;
        case 'izin':
          return tip == VardiyaTipi.izin ||
              e.value.manuelVardiya == VardiyaTipi.izin;
        case 'not_devir':
          return e.value.not.isNotEmpty ||
              e.value.anaOncelik.isNotEmpty ||
              e.value.kritikDevir ||
              (e.value.degisimKisiNotu?.isNotEmpty ?? false);
        default:
          return true;
      }
    }).toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    final tamamlanmamisGorevSayisi =
        widget.izinGorevleri.where((g) => !g.tamamlandiMi).length;
    final tamamlananGorevSayisi =
        widget.izinGorevleri.length - tamamlanmamisGorevSayisi;
    final alinmamisIhtiyacSayisi =
        widget.evIhtiyaclari.where((i) => !i.alindiMi).length;
    final alinanIhtiyacSayisi =
        widget.evIhtiyaclari.length - alinmamisIhtiyacSayisi;

    final gunduzSabahToplam = gunduzGunu + sabahGunu;
    final geceOrani =
        gunSayisi > 0 ? ((geceGunu / gunSayisi) * 100).round() : 0;

    return Column(
      children: [
        Container(
          color: tema.arkaPlan,
          child: TabBar(
            controller: _tabController,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            dividerColor: Colors.white12,
            indicatorColor: tema.anaVurgu,
            indicatorWeight: 2,
            indicatorSize: TabBarIndicatorSize.label,
            labelColor: tema.anaVurgu,
            unselectedLabelColor: Colors.white60,
            labelStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w400,
            ),
            onTap: (index) {
              _pageController.animateToPage(
                index,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
              );
            },
            tabs: const [
              Tab(text: 'Puantaj'),
              Tab(text: 'Analiz'),
              Tab(text: 'İzin & Ev'),
              Tab(text: 'Kayıtlar'),
            ],
          ),
        ),
        Expanded(
          child: PageView(
            controller: _pageController,
            onPageChanged: (index) {
              if (_tabController.index != index) {
                _tabController.animateTo(index);
              }
            },
            children: [
              // 1. PUANTAJ
              ListView(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: tema.kartDekorasyonu(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '${widget.ayIsimleri[ay - 1]} $yil Puantaj Özeti',
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Ücret & Çarpan Ayarı',
                              visualDensity: VisualDensity.compact,
                              icon: Icon(
                                Icons.tune_rounded,
                                color: tema.anaVurgu,
                                size: 20,
                              ),
                              onPressed: widget.onGelismisUcretAc,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 3,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          childAspectRatio: 1.72,
                          children: [
                            _ozetKutusu(tema, 'Nöbet', '$nobetGunu Gün'),
                            _ozetKutusu(
                              tema,
                              'Çalışma',
                              '${widget.saatFormatla(toplamCalismaSaati)}s',
                            ),
                            _ozetKutusu(
                              tema,
                              'Gece',
                              '${geceGunu}g (${widget.saatFormatla(geceSaati)}s)',
                            ),
                            _ozetKutusu(
                              tema,
                              'Tatil',
                              '${widget.saatFormatla(tatilSaati)}s',
                            ),
                            _ozetKutusu(
                              tema,
                              'Fazla Mesai',
                              '${widget.saatFormatla(fazlaMesai)}s',
                            ),
                            _ozetKutusu(
                              tema,
                              'Kalan İzin',
                              '$kalanIzin/${widget.yillikIzinHakki}g',
                            ),
                          ],
                        ),
                        if (widget.bazUcret > 0 || widget.aylikMaas > 0) ...[
                          const SizedBox(height: 10),
                          Text(
                            'Tahmini Hakediş: ${widget.paraFormatla(netTahmini)}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: tema.anaVurgu,
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: tema.arkaPlan.withAlpha(130),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.08),
                            ),
                          ),
                          child: Text(
                            puantajMetni,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Colors.white70,
                              height: 1.38,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  await Clipboard.setData(
                                    ClipboardData(text: puantajMetni),
                                  );
                                  widget.onPuantajKopyalandi?.call();
                                },
                                icon: const Icon(Icons.copy_rounded, size: 15),
                                label: const Text(
                                  'Kopyala',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  await SharePlus.instance.share(
                                    ShareParams(
                                      text: puantajMetni,
                                      subject:
                                          '${widget.ayIsimleri[ay - 1]} $yil Puantaj Özeti',
                                    ),
                                  );
                                  widget.onPuantajPaylasildi?.call();
                                },
                                icon: const Icon(Icons.share_rounded, size: 15),
                                label: const Text(
                                  'Paylaş',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: tema.kartDekorasyonu(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'İzin & Ay İşlemleri',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: widget.onYillikIzinAyarAc,
                                icon: const Icon(Icons.event_note, size: 16),
                                label: const Text(
                                  'Yıllık İzin',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: tema.anaVurgu,
                                  foregroundColor: Colors.black,
                                ),
                                onPressed: widget.onTopluIzinEkleAc,
                                icon: const Icon(Icons.date_range, size: 16),
                                label: const Text(
                                  'Aralık İzin',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: widget.onTopluIzinKaldirAc,
                                icon: const Icon(Icons.event_busy, size: 16),
                                label: const Text(
                                  'İzin Kaldır',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.redAccent,
                                ),
                                onPressed: widget.onAyNotVeMesaiSifirla,
                                icon: const Icon(
                                  Icons.cleaning_services,
                                  size: 16,
                                ),
                                label: const Text(
                                  'Temizle',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // 2. ANALİZ
              ListView(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: tema.kartDekorasyonu(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Vardiya & Mesai Analizi',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: tema.anaVurgu.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: tema.anaVurgu.withValues(alpha: 0.35),
                                ),
                              ),
                              child: Text(
                                'Gece %$geceOrani',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: tema.anaVurgu,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          childAspectRatio: 2.35,
                          children: [
                            _ozetKutusu(
                              tema,
                              'Gündüz / Sabah',
                              '$gunduzSabahToplam Gün',
                            ),
                            _ozetKutusu(tema, 'Gece', '$geceGunu Gün'),
                            _ozetKutusu(
                              tema,
                              'İzin / Boş',
                              '$aylikKayitliIzin Gün',
                            ),
                            _ozetKutusu(
                              tema,
                              'Mesai Günü',
                              '$mesaiGunSayisi Gün',
                            ),
                            if (aksamGunu > 0)
                              _ozetKutusu(tema, 'Akşam', '$aksamGunu Gün'),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.035),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.08),
                            ),
                          ),
                          child: Text(
                            widget.bazUcret > 0
                                ? 'Saatlik Baz: ${widget.paraFormatla(widget.bazUcret)} • Çarpan: ${widget.fazlaMesaiCarpani.toStringAsFixed(2)}x • Mesai Kazancı: ${widget.paraFormatla(mesaiUcreti)}'
                                : 'Mesai kazancını görmek için Puantaj sekmesindeki ayar ikonundan saatlik baz ücret girebilirsin.',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Colors.white70,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // 3. İZİN & EV
              ListView(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: tema.kartDekorasyonu(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'İzin Günü Yapılacaklar',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (tamamlananGorevSayisi > 0)
                                  TextButton(
                                    onPressed: _tamamlananGorevleriTemizle,
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                      ),
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: const Text(
                                      'Bitenleri Sil',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: Colors.redAccent,
                                      ),
                                    ),
                                  ),
                                const SizedBox(width: 6),
                                Text(
                                  '$tamamlanmamisGorevSayisi bekleyen',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: tema.anaVurgu,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _gorevCtrl,
                                decoration: const InputDecoration(
                                  hintText: 'Yapılacak iş...',
                                  isDense: true,
                                ),
                                onSubmitted: (_) => _gorevKaydet(),
                              ),
                            ),
                            const SizedBox(width: 4),
                            IconButton(
                              tooltip: 'Hedef Tarih',
                              visualDensity: VisualDensity.compact,
                              icon: Icon(
                                Icons.calendar_today_outlined,
                                size: 19,
                                color: _seciliGorevTarihi != null
                                    ? tema.anaVurgu
                                    : Colors.white70,
                              ),
                              onPressed: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate:
                                      _seciliGorevTarihi ?? widget.gorunenAy,
                                  firstDate: DateTime(2020),
                                  lastDate: DateTime(2035),
                                );
                                if (picked != null) {
                                  setState(() => _seciliGorevTarihi = picked);
                                }
                              },
                            ),
                            IconButton(
                              tooltip: 'Ekle',
                              visualDensity: VisualDensity.compact,
                              icon: Icon(
                                Icons.add_circle_rounded,
                                color: tema.anaVurgu,
                                size: 28,
                              ),
                              onPressed: _gorevKaydet,
                            ),
                          ],
                        ),
                        if (_seciliGorevTarihi != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              'Hedef Tarih: ${_seciliGorevTarihi!.day}.${_seciliGorevTarihi!.month}.${_seciliGorevTarihi!.year}',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: tema.anaVurgu,
                              ),
                            ),
                          ),
                        const SizedBox(height: 8),
                        if (widget.izinGorevleri.isEmpty)
                          const Text(
                            'Henüz izin günü görevi eklenmedi.',
                            style:
                                TextStyle(fontSize: 12, color: Colors.white54),
                          )
                        else
                          ...widget.izinGorevleri.map(
                            (g) => Material(
                              color: Colors.transparent,
                              child: CheckboxListTile(
                                contentPadding: EdgeInsets.zero,
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                value: g.tamamlandiMi,
                                activeColor: tema.anaVurgu,
                                onChanged: (val) {
                                  if (val == null ||
                                      widget.onIzinGoreviDegistir == null) {
                                    return;
                                  }
                                  widget.onIzinGoreviDegistir!(
                                    g.copyWith(tamamlandiMi: val),
                                  );
                                },
                                title: Text(
                                  g.baslik,
                                  style: TextStyle(
                                    fontSize: 13,
                                    decoration: g.tamamlandiMi
                                        ? TextDecoration.lineThrough
                                        : null,
                                    color: g.tamamlandiMi
                                        ? Colors.white54
                                        : Colors.white,
                                  ),
                                ),
                                subtitle: g.hedefTarih != null
                                    ? Text(
                                        'Hedef: ${g.hedefTarih!.day}.${g.hedefTarih!.month}.${g.hedefTarih!.year}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Colors.white60,
                                        ),
                                      )
                                    : null,
                                secondary: IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    size: 19,
                                    color: Colors.redAccent,
                                  ),
                                  onPressed: () =>
                                      widget.onIzinGoreviSil?.call(g.id),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: tema.kartDekorasyonu(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Ev İhtiyaç & Stok Listesi',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (alinanIhtiyacSayisi > 0)
                                  TextButton(
                                    onPressed: _alinanIhtiyaclariTemizle,
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                      ),
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: const Text(
                                      'Alınanları Sil',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: Colors.redAccent,
                                      ),
                                    ),
                                  ),
                                const SizedBox(width: 6),
                                Text(
                                  '$alinmamisIhtiyacSayisi eksik',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: tema.anaVurgu,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: TextField(
                                controller: _ihtiyacAdCtrl,
                                decoration: const InputDecoration(
                                  hintText: 'İhtiyaç (Süt...)',
                                  isDense: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: TextField(
                                controller: _ihtiyacNotCtrl,
                                decoration: const InputDecoration(
                                  hintText: 'Adet/Not',
                                  isDense: true,
                                ),
                                onSubmitted: (_) => _ihtiyacKaydet(),
                              ),
                            ),
                            const SizedBox(width: 4),
                            IconButton(
                              tooltip: 'İhtiyaç Ekle',
                              visualDensity: VisualDensity.compact,
                              icon: Icon(
                                Icons.add_circle_rounded,
                                color: tema.anaVurgu,
                                size: 28,
                              ),
                              onPressed: _ihtiyacKaydet,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (widget.evIhtiyaclari.isEmpty)
                          const Text(
                            'Ev stok/ihtiyaç listesi boş.',
                            style:
                                TextStyle(fontSize: 12, color: Colors.white54),
                          )
                        else
                          ...widget.evIhtiyaclari.map(
                            (item) => Material(
                              color: Colors.transparent,
                              child: CheckboxListTile(
                                contentPadding: EdgeInsets.zero,
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                value: item.alindiMi,
                                activeColor: tema.anaVurgu,
                                onChanged: (val) {
                                  if (val == null ||
                                      widget.onEvIhtiyaciDegistir == null) {
                                    return;
                                  }
                                  widget.onEvIhtiyaciDegistir!(
                                    item.copyWith(alindiMi: val),
                                  );
                                },
                                title: Text(
                                  item.ad,
                                  style: TextStyle(
                                    fontSize: 13,
                                    decoration: item.alindiMi
                                        ? TextDecoration.lineThrough
                                        : null,
                                    color: item.alindiMi
                                        ? Colors.white54
                                        : Colors.white,
                                  ),
                                ),
                                subtitle: item.not.isNotEmpty
                                    ? Text(
                                        item.not,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Colors.white60,
                                        ),
                                      )
                                    : null,
                                secondary: IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    size: 19,
                                    color: Colors.redAccent,
                                  ),
                                  onPressed: () =>
                                      widget.onEvIhtiyaciSil?.call(item.id),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),

              // 4. KAYITLAR
              ListView(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: tema.kartDekorasyonu(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${widget.ayIsimleri[ay - 1]} Kayıtlı Günler & Notlar',
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              ChoiceChip(
                                label: const Text(
                                  'Tümü',
                                  style: TextStyle(fontSize: 11.5),
                                ),
                                selected: widget.kayitFiltresi == 'tumu',
                                onSelected: (_) =>
                                    widget.onFiltreDegistir('tumu'),
                              ),
                              const SizedBox(width: 6),
                              ChoiceChip(
                                label: const Text(
                                  'Fazla Mesai',
                                  style: TextStyle(fontSize: 11.5),
                                ),
                                selected: widget.kayitFiltresi == 'mesai',
                                onSelected: (_) =>
                                    widget.onFiltreDegistir('mesai'),
                              ),
                              const SizedBox(width: 6),
                              ChoiceChip(
                                label: const Text(
                                  'İzin',
                                  style: TextStyle(fontSize: 11.5),
                                ),
                                selected: widget.kayitFiltresi == 'izin',
                                onSelected: (_) =>
                                    widget.onFiltreDegistir('izin'),
                              ),
                              const SizedBox(width: 6),
                              ChoiceChip(
                                label: const Text(
                                  'Not / Devir',
                                  style: TextStyle(fontSize: 11.5),
                                ),
                                selected: widget.kayitFiltresi == 'not_devir',
                                onSelected: (_) =>
                                    widget.onFiltreDegistir('not_devir'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (ayKayitlari.isEmpty)
                          const Text(
                            'Seçili filtrede kayıtlı gün bulunmuyor.',
                            style:
                                TextStyle(fontSize: 12, color: Colors.white54),
                          )
                        else
                          ...ayKayitlari.map((entry) {
                            final d = widget.anahtardanTarih(entry.key);
                            final det = entry.value;
                            final tip = widget.vardiyaHesapla(d);
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              tileColor: Colors.transparent,
                              leading: CircleAvatar(
                                radius: 16,
                                backgroundColor: tema.anaVurgu.withAlpha(35),
                                child: Text(
                                  widget.vardiyaKisaKod(tip),
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.bold,
                                    color: tema.anaVurgu,
                                  ),
                                ),
                              ),
                              title: Text(
                                '${d.day} ${widget.ayIsimleri[d.month - 1]} ${d.year}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                [
                                  if (det.anaOncelik.isNotEmpty)
                                    'Öncelik: ${det.anaOncelik}',
                                  if (det.fazlaMesaiSaat > 0)
                                    'Mesai: +${widget.saatFormatla(det.fazlaMesaiSaat)}s',
                                  if (det.not.isNotEmpty) det.not,
                                ].join(' • '),
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: Colors.white70,
                                ),
                              ),
                              trailing:
                                  const Icon(Icons.chevron_right, size: 18),
                              onTap: () => widget.onGunDuzenle(d),
                            );
                          }),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
