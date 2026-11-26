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

class _OvertimeNotesScreenState extends State<OvertimeNotesScreen> {
  final TextEditingController _gorevCtrl = TextEditingController();
  final TextEditingController _ihtiyacAdCtrl = TextEditingController();
  final TextEditingController _ihtiyacNotCtrl = TextEditingController();
  DateTime? _seciliGorevTarihi;

  @override
  void dispose() {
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

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: tema.kartRengi,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${widget.ayIsimleri[ay - 1]} $yil Puantaj & İzin Özeti',
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    tooltip: 'Ücret & Çarpan Ayarı',
                    icon: Icon(Icons.tune, color: tema.anaVurgu, size: 20),
                    onPressed: widget.onGelismisUcretAc,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _ozetKutusu(tema, 'Nöbet', '$nobetGunu Gün'),
                  _ozetKutusu(tema, 'Çalışma',
                      '${widget.saatFormatla(toplamCalismaSaati)}s'),
                  _ozetKutusu(tema, 'Gece',
                      '$geceGunu Gün (${widget.saatFormatla(geceSaati)}s)'),
                  _ozetKutusu(
                      tema, 'Tatil', '${widget.saatFormatla(tatilSaati)}s'),
                  _ozetKutusu(tema, 'Fazla Mesai',
                      '${widget.saatFormatla(fazlaMesai)}s'),
                  _ozetKutusu(tema, 'Kalan İzin',
                      '$kalanIzin / ${widget.yillikIzinHakki}g'),
                ],
              ),
              if (widget.bazUcret > 0 || widget.aylikMaas > 0) ...[
                const SizedBox(height: 10),
                Text(
                  'Tahmini Hakediş: ${widget.paraFormatla(netTahmini)}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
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
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      puantajMetni,
                      style: const TextStyle(
                          fontSize: 11.5, color: Colors.white70, height: 1.35),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              await Clipboard.setData(
                                  ClipboardData(text: puantajMetni));
                              widget.onPuantajKopyalandi?.call();
                            },
                            icon: const Icon(Icons.copy, size: 15),
                            label: const Text('Puantaj Kopyala',
                                style: TextStyle(fontSize: 11.5)),
                          ),
                        ),
                        const SizedBox(width: 6),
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
                            icon: const Icon(Icons.share, size: 15),
                            label: const Text('Paylaş',
                                style: TextStyle(fontSize: 11.5)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: widget.onYillikIzinAyarAc,
                      icon: const Icon(Icons.event_note, size: 17),
                      label: const Text('Yıllık İzin',
                          style: TextStyle(fontSize: 12)),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: tema.anaVurgu,
                        foregroundColor: Colors.black,
                      ),
                      onPressed: widget.onTopluIzinEkleAc,
                      icon: const Icon(Icons.date_range, size: 17),
                      label: const Text('Tarih Aralığı İzin',
                          style: TextStyle(fontSize: 12)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: widget.onTopluIzinKaldirAc,
                      icon: const Icon(Icons.event_busy, size: 17),
                      label: const Text('İzin Kaldır',
                          style: TextStyle(fontSize: 12)),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.redAccent,
                      ),
                      onPressed: widget.onAyNotVeMesaiSifirla,
                      icon: const Icon(Icons.cleaning_services, size: 17),
                      label:
                          const Text('Temizle', style: TextStyle(fontSize: 12)),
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
          decoration: BoxDecoration(
            color: tema.kartRengi,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Vardiya & Mesai Analizi',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Gece Payı: %$geceOrani',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: tema.anaVurgu,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _ozetKutusu(tema, 'Gündüz / Sabah', '$gunduzSabahToplam Gün'),
                  if (aksamGunu > 0)
                    _ozetKutusu(tema, 'Akşam', '$aksamGunu Gün'),
                  _ozetKutusu(tema, 'Gece', '$geceGunu Gün'),
                  _ozetKutusu(tema, 'İzin / Boş', '$aylikKayitliIzin Gün'),
                  _ozetKutusu(tema, 'Mesai Günü', '$mesaiGunSayisi Gün'),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                widget.bazUcret > 0
                    ? 'Saatlik Baz: ${widget.paraFormatla(widget.bazUcret)} • Çarpan: ${widget.fazlaMesaiCarpani.toStringAsFixed(2)}x • Mesai Kazancı: ${widget.paraFormatla(mesaiUcreti)}'
                    : 'Mesai kazancını görmek için sağ üstteki ayar ikonundan saatlik baz ücret girebilirsin.',
                style: const TextStyle(fontSize: 11.5, color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: tema.kartRengi,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'İzin Günü Yapılacaklar',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (tamamlananGorevSayisi > 0)
                        TextButton(
                          onPressed: _tamamlananGorevleriTemizle,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text(
                            'Bitenleri Sil',
                            style: TextStyle(
                                fontSize: 11.5, color: Colors.redAccent),
                          ),
                        ),
                      const SizedBox(width: 6),
                      Text(
                        '$tamamlanmamisGorevSayisi bekleyen',
                        style: TextStyle(fontSize: 12, color: tema.anaVurgu),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _gorevCtrl,
                      decoration: const InputDecoration(
                        hintText: 'İzin günü yapılacak iş...',
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => _gorevKaydet(),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    tooltip: 'Hedef İzin Günü Seç',
                    icon: Icon(
                      Icons.calendar_today,
                      size: 20,
                      color: _seciliGorevTarihi != null
                          ? tema.anaVurgu
                          : Colors.white70,
                    ),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _seciliGorevTarihi ?? widget.gorunenAy,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2035),
                      );
                      if (picked != null) {
                        setState(() => _seciliGorevTarihi = picked);
                      }
                    },
                  ),
                  IconButton(
                    tooltip: 'Görevi Ekle',
                    icon: Icon(Icons.add_circle, color: tema.anaVurgu, size: 28),
                    onPressed: _gorevKaydet,
                  ),
                ],
              ),
              if (_seciliGorevTarihi != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    'Hedef Tarih: ${_seciliGorevTarihi!.day}.${_seciliGorevTarihi!.month}.${_seciliGorevTarihi!.year}',
                    style: TextStyle(fontSize: 11.5, color: tema.anaVurgu),
                  ),
                ),
              const SizedBox(height: 8),
              if (widget.izinGorevleri.isEmpty)
                const Text(
                  'Henüz izin gününe bırakılmış iş yok.',
                  style: TextStyle(fontSize: 12, color: Colors.white54),
                )
              else
                ...widget.izinGorevleri.map(
                  (g) => Material(
                    color: Colors.transparent,
                    child: CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: g.tamamlandiMi,
                      activeColor: tema.anaVurgu,
                      onChanged: (val) {
                        if (val == null || widget.onIzinGoreviDegistir == null) {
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
                          color: g.tamamlandiMi ? Colors.white54 : Colors.white,
                        ),
                      ),
                      subtitle: g.hedefTarih != null
                          ? Text(
                              'Hedef: ${g.hedefTarih!.day}.${g.hedefTarih!.month}.${g.hedefTarih!.year}',
                              style: const TextStyle(
                                  fontSize: 11, color: Colors.white60),
                            )
                          : null,
                      secondary: IconButton(
                        icon: const Icon(Icons.delete_outline,
                            size: 19, color: Colors.redAccent),
                        onPressed: () => widget.onIzinGoreviSil?.call(g.id),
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
          decoration: BoxDecoration(
            color: tema.kartRengi,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Ev İhtiyaç & Stok Listesi',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (alinanIhtiyacSayisi > 0)
                        TextButton(
                          onPressed: _alinanIhtiyaclariTemizle,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text(
                            'Alınanları Sil',
                            style: TextStyle(
                                fontSize: 11.5, color: Colors.redAccent),
                          ),
                        ),
                      const SizedBox(width: 6),
                      Text(
                        '$alinmamisIhtiyacSayisi eksik',
                        style: TextStyle(fontSize: 12, color: tema.anaVurgu),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _ihtiyacAdCtrl,
                      decoration: const InputDecoration(
                        hintText: 'İhtiyaç (Süt, Deterjan...)',
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: TextField(
                      controller: _ihtiyacNotCtrl,
                      decoration: const InputDecoration(
                        hintText: 'Adet / Not',
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => _ihtiyacKaydet(),
                    ),
                  ),
                  IconButton(
                    tooltip: 'İhtiyaç Ekle',
                    icon: Icon(Icons.add_circle, color: tema.anaVurgu, size: 28),
                    onPressed: _ihtiyacKaydet,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (widget.evIhtiyaclari.isEmpty)
                const Text(
                  'Ev stok/ihtiyaç listesi boş.',
                  style: TextStyle(fontSize: 12, color: Colors.white54),
                )
              else
                ...widget.evIhtiyaclari.map(
                  (item) => Material(
                    color: Colors.transparent,
                    child: CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: item.alindiMi,
                      activeColor: tema.anaVurgu,
                      onChanged: (val) {
                        if (val == null || widget.onEvIhtiyaciDegistir == null) {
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
                          color: item.alindiMi ? Colors.white54 : Colors.white,
                        ),
                      ),
                      subtitle: item.not.isNotEmpty
                          ? Text(
                              item.not,
                              style: const TextStyle(
                                  fontSize: 11, color: Colors.white60),
                            )
                          : null,
                      secondary: IconButton(
                        icon: const Icon(Icons.delete_outline,
                            size: 19, color: Colors.redAccent),
                        onPressed: () => widget.onEvIhtiyaciSil?.call(item.id),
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
          decoration: BoxDecoration(
            color: tema.kartRengi,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${widget.ayIsimleri[ay - 1]} Kayıtlı Günler & Notlar',
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  ChoiceChip(
                    label: const Text('Tümü', style: TextStyle(fontSize: 11)),
                    selected: widget.kayitFiltresi == 'tumu',
                    onSelected: (_) => widget.onFiltreDegistir('tumu'),
                  ),
                  ChoiceChip(
                    label:
                        const Text('Fazla Mesai', style: TextStyle(fontSize: 11)),
                    selected: widget.kayitFiltresi == 'mesai',
                    onSelected: (_) => widget.onFiltreDegistir('mesai'),
                  ),
                  ChoiceChip(
                    label: const Text('İzin', style: TextStyle(fontSize: 11)),
                    selected: widget.kayitFiltresi == 'izin',
                    onSelected: (_) => widget.onFiltreDegistir('izin'),
                  ),
                  ChoiceChip(
                    label: const Text('Not / Devir',
                        style: TextStyle(fontSize: 11)),
                    selected: widget.kayitFiltresi == 'not_devir',
                    onSelected: (_) => widget.onFiltreDegistir('not_devir'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (ayKayitlari.isEmpty)
                const Text(
                  'Seçili filtrede kayıtlı gün bulunmuyor.',
                  style: TextStyle(fontSize: 12, color: Colors.white54),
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
                          fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      [
                        if (det.anaOncelik.isNotEmpty)
                          'Öncelik: ${det.anaOncelik}',
                        if (det.fazlaMesaiSaat > 0)
                          'Mesai: +${widget.saatFormatla(det.fazlaMesaiSaat)}s',
                        if (det.not.isNotEmpty) det.not,
                      ].join(' • '),
                      style:
                          const TextStyle(fontSize: 11.5, color: Colors.white70),
                    ),
                    trailing: const Icon(Icons.chevron_right, size: 18),
                    onTap: () => widget.onGunDuzenle(d),
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _ozetKutusu(UygulamaTemasi tema, String baslik, String deger) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: tema.arkaPlan.withAlpha(140),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(baslik,
              style: const TextStyle(fontSize: 10.5, color: Colors.white60)),
          const SizedBox(height: 2),
          Text(
            deger,
            style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
                color: tema.anaVurgu),
          ),
        ],
      ),
    );
  }
}