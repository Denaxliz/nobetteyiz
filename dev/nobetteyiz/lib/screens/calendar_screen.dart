import 'dart:io';
import 'package:flutter/material.dart';
import '../models/shift_models.dart';
import '../theme/app_themes.dart';

class CalendarScreen extends StatefulWidget {
  final UygulamaTemasi tema;
  final Color manuelMesaiRengi;
  final GlobalKey takvimPaylasimKey;
  final String oyuncuAdi;
  final String? profilResmiYolu;
  final int seviye;
  final String unvan;
  final int? yas;
  final int kalanEmeklilikYil;
  final int kalanEmeklilikGun;
  final int toplamPrimGunu;
  final int hedefPrimGunu;
  final DateTime gorunenAy;
  final DateTime seciliGun;
  final List<String> ayIsimleri;
  final List<String> gunKisaltmalari;
  final double gunlukVardiyaSaati;
  final double aylikHedefSaat;
  final double fazlaMesaiCarpani;
  final double bazUcret;
  final VardiyaTipi Function(DateTime) vardiyaHesapla;
  final GunDetay? Function(DateTime) kayitGetir;
  final ResmiTatil? Function(DateTime) resmiTatilKontrol;
  final bool Function(DateTime) dinlenmeUyarisiVarMi;
  final int Function(DateTime) ardisikGeceSayisi;
  final String Function(VardiyaTipi) vardiyaAdi;
  final String Function(VardiyaTipi) vardiyaKisaKod;
  final Color Function(VardiyaTipi) vardiyaRengi;
  final IconData Function(VardiyaTipi) vardiyaIkonu;
  final String Function(double) saatFormatla;
  final String Function(double) paraFormatla;
  final VoidCallback onProfilAc;
  final VoidCallback onOncekiAy;
  final VoidCallback onSonrakiAy;
  final ValueChanged<DateTime> onGunSec;
  final ValueChanged<DateTime> onGunDuzenle;
  final void Function(List<DateTime> tarihler, VardiyaTipi? vardiyaTipi)?
      onTopluVardiyaAta;

  const CalendarScreen({
    super.key,
    required this.tema,
    this.manuelMesaiRengi = const Color(varsayilanManuelMesaiRenkArgb),
    required this.takvimPaylasimKey,
    required this.oyuncuAdi,
    required this.profilResmiYolu,
    required this.seviye,
    required this.unvan,
    required this.yas,
    required this.kalanEmeklilikYil,
    required this.kalanEmeklilikGun,
    required this.toplamPrimGunu,
    required this.hedefPrimGunu,
    required this.gorunenAy,
    required this.seciliGun,
    required this.ayIsimleri,
    required this.gunKisaltmalari,
    required this.gunlukVardiyaSaati,
    required this.aylikHedefSaat,
    required this.fazlaMesaiCarpani,
    required this.bazUcret,
    required this.vardiyaHesapla,
    required this.kayitGetir,
    required this.resmiTatilKontrol,
    required this.dinlenmeUyarisiVarMi,
    required this.ardisikGeceSayisi,
    required this.vardiyaAdi,
    required this.vardiyaKisaKod,
    required this.vardiyaRengi,
    required this.vardiyaIkonu,
    required this.saatFormatla,
    required this.paraFormatla,
    required this.onProfilAc,
    required this.onOncekiAy,
    required this.onSonrakiAy,
    required this.onGunSec,
    required this.onGunDuzenle,
    this.onTopluVardiyaAta,
  });

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  bool _topluSecimModu = false;
  final Set<String> _seciliTarihAnahtarlari = {};
  final Map<String, DateTime> _seciliTarihHaritasi = {};

  String _anahtar(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final g = d.day.toString().padLeft(2, '0');
    return '$y-$m-$g';
  }

  DateTime _sadeceGun(DateTime d) => DateTime(d.year, d.month, d.day);

  void _topluModuDegistir(bool aktif) {
    setState(() {
      _topluSecimModu = aktif;
      if (!aktif) {
        _seciliTarihAnahtarlari.clear();
        _seciliTarihHaritasi.clear();
      } else if (_seciliTarihAnahtarlari.isEmpty) {
        final s = _sadeceGun(widget.seciliGun);
        final k = _anahtar(s);
        _seciliTarihAnahtarlari.add(k);
        _seciliTarihHaritasi[k] = s;
      }
    });
  }

  void _gunSeciminiDegistir(DateTime tarih) {
    final s = _sadeceGun(tarih);
    final k = _anahtar(s);
    setState(() {
      if (_seciliTarihAnahtarlari.contains(k)) {
        _seciliTarihAnahtarlari.remove(k);
        _seciliTarihHaritasi.remove(k);
      } else {
        _seciliTarihAnahtarlari.add(k);
        _seciliTarihHaritasi[k] = s;
      }
    });
  }

  Future<void> _tarihAraligiSec(BuildContext context) async {
    final ilkGun = _sadeceGun(widget.seciliGun);
    final aralik = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020, 1, 1),
      lastDate: DateTime(2035, 12, 31),
      initialDateRange: DateTimeRange(
        start: ilkGun,
        end: ilkGun.add(const Duration(days: 2)),
      ),
    );
    if (aralik == null) return;

    final baslangic = _sadeceGun(aralik.start);
    final bitis = _sadeceGun(aralik.end);
    final gunSayisi = bitis.difference(baslangic).inDays;

    setState(() {
      _topluSecimModu = true;
      for (int i = 0; i <= gunSayisi; i++) {
        final d = baslangic.add(Duration(days: i));
        final k = _anahtar(d);
        _seciliTarihAnahtarlari.add(k);
        _seciliTarihHaritasi[k] = d;
      }
    });
  }

  void _topluAtamaUygula(VardiyaTipi? tip) {
    if (_seciliTarihHaritasi.isEmpty) return;
    final siraliTarihler = _seciliTarihHaritasi.values.toList()
      ..sort((a, b) => a.compareTo(b));
    widget.onTopluVardiyaAta?.call(siraliTarihler, tip);
    setState(() {
      _topluSecimModu = false;
      _seciliTarihAnahtarlari.clear();
      _seciliTarihHaritasi.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vardiya = widget.vardiyaHesapla(widget.seciliGun);
    final renk = widget.vardiyaRengi(vardiya);
    final kayit = widget.kayitGetir(widget.seciliGun);
    final sticker = stickerBul(kayit?.stickerId);
    final tatil = widget.resmiTatilKontrol(widget.seciliGun);
    final dinlenmeUyari = widget.dinlenmeUyarisiVarMi(widget.seciliGun);
    final geceSerisi = widget.ardisikGeceSayisi(widget.seciliGun);

    final bugun = DateTime.now();
    final bugunTarih = DateTime(bugun.year, bugun.month, bugun.day);
    final ayIlkGun = DateTime(widget.gorunenAy.year, widget.gorunenAy.month, 1);
    final ayGunSayisi =
        DateTime(widget.gorunenAy.year, widget.gorunenAy.month + 1, 0).day;
    final boslukSayisi = ayIlkGun.weekday - 1;

    int gunduz = 0, sabah = 0, aksam = 0, gece = 0, izin = 0;
    double aylikMesai = 0, tatilSaati = 0;

    for (int g = 1; g <= ayGunSayisi; g++) {
      final t = DateTime(widget.gorunenAy.year, widget.gorunenAy.month, g);
      final v = widget.vardiyaHesapla(t);
      if (v == VardiyaTipi.gunduz) {
        gunduz++;
      } else if (v == VardiyaTipi.sabah) {
        sabah++;
      } else if (v == VardiyaTipi.aksam) {
        aksam++;
      } else if (v == VardiyaTipi.gece) {
        gece++;
      } else {
        izin++;
      }
      if (v != VardiyaTipi.izin) {
        final rTat = widget.resmiTatilKontrol(t);
        if (rTat != null) {
          tatilSaati += widget.gunlukVardiyaSaati * rTat.carpan;
        }
      }
      final k = widget.kayitGetir(t);
      if (k != null) aylikMesai += k.fazlaMesaiSaat;
    }

    final toplamNobet = gunduz + sabah + aksam + gece;
    final toplamSaat = toplamNobet * widget.gunlukVardiyaSaati + aylikMesai;
    final hedefFark = toplamSaat - widget.aylikHedefSaat;
    final ucVardiya = sabah > 0 || aksam > 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _profilKarti(),
          _haftalikSerit(bugunTarih),
          const SizedBox(height: 12),
          if (_topluSecimModu) ...[
            _topluSecimKarti(context),
            const SizedBox(height: 12),
          ],
          _seciliGunKarti(
            vardiya,
            renk,
            kayit,
            sticker,
            tatil,
            dinlenmeUyari,
            geceSerisi,
          ),
          const SizedBox(height: 16),
          RepaintBoundary(
            key: widget.takvimPaylasimKey,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: widget.tema.arkaPlan,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _ayBasligi(context),
                  const SizedBox(height: 8),
                  _gunBasliklari(),
                  const SizedBox(height: 8),
                  _takvimIzgarasi(boslukSayisi, ayGunSayisi, bugunTarih),
                  const SizedBox(height: 14),
                  _lejant(ucVardiya),
                  const SizedBox(height: 14),
                  _aylikIstatistikKarti(
                    ucVardiya: ucVardiya,
                    toplamNobet: toplamNobet,
                    gunduz: gunduz,
                    sabah: sabah,
                    aksam: aksam,
                    gece: gece,
                    izin: izin,
                    toplamSaat: toplamSaat,
                    hedefFark: hedefFark,
                    tatilSaati: tatilSaati,
                    geceSaati: gece * widget.gunlukVardiyaSaati,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _topluSecimKarti(BuildContext context) {
    final adet = _seciliTarihAnahtarlari.length;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: widget.tema.kartRengi,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: widget.tema.anaVurgu, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.date_range_rounded, color: widget.tema.anaVurgu, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Toplu Vardiya / İzin ($adet gün seçili)',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () => _tarihAraligiSec(context),
                icon: const Icon(Icons.calendar_month, size: 16),
                label: const Text('Aralık Seç', style: TextStyle(fontSize: 12)),
              ),
              IconButton(
                onPressed: () => _topluModuDegistir(false),
                icon: const Icon(Icons.close, size: 18, color: Colors.white70),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Takvimde günlere dokunarak seçimi artırabilir veya alttan toplu atayabilirsin:',
            style: TextStyle(fontSize: 11.5, color: Colors.white70),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _topluButon(
                label: 'İzin',
                renk: widget.vardiyaRengi(VardiyaTipi.izin),
                onPressed: adet > 0 ? () => _topluAtamaUygula(VardiyaTipi.izin) : null,
              ),
              _topluButon(
                label: 'Gündüz',
                renk: widget.vardiyaRengi(VardiyaTipi.gunduz),
                onPressed: adet > 0 ? () => _topluAtamaUygula(VardiyaTipi.gunduz) : null,
              ),
              _topluButon(
                label: 'Sabah',
                renk: widget.vardiyaRengi(VardiyaTipi.sabah),
                onPressed: adet > 0 ? () => _topluAtamaUygula(VardiyaTipi.sabah) : null,
              ),
              _topluButon(
                label: 'Akşam',
                renk: widget.vardiyaRengi(VardiyaTipi.aksam),
                onPressed: adet > 0 ? () => _topluAtamaUygula(VardiyaTipi.aksam) : null,
              ),
              _topluButon(
                label: 'Gece',
                renk: widget.vardiyaRengi(VardiyaTipi.gece),
                onPressed: adet > 0 ? () => _topluAtamaUygula(VardiyaTipi.gece) : null,
              ),
              OutlinedButton(
                onPressed: adet > 0 ? () => _topluAtamaUygula(null) : null,
                child: const Text('Döngüye Dön', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _topluButon({
    required String label,
    required Color renk,
    required VoidCallback? onPressed,
  }) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: renk,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _profilKarti() {
    final yasStr = widget.yas != null ? ' • ${widget.yas} Yaş' : '';
    final primStr = widget.toplamPrimGunu > 0
        ? ' • Prim: ${widget.toplamPrimGunu}/${widget.hedefPrimGunu}'
        : '';
    final resimGecerli = widget.profilResmiYolu != null &&
        widget.profilResmiYolu!.isNotEmpty &&
        File(widget.profilResmiYolu!).existsSync();

    return InkWell(
      onTap: widget.onProfilAc,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: widget.tema.kartDekorasyonu(
          radius: UygulamaTemasiYuzey.kartRadius,
          vurguRenk: widget.tema.anaVurgu,
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: widget.tema.anaVurgu.withAlpha(45),
              backgroundImage:
                  resimGecerli ? FileImage(File(widget.profilResmiYolu!)) : null,
              child: !resimGecerli
                  ? Icon(
                      Icons.shield_rounded,
                      color: widget.tema.anaVurgu,
                      size: 20,
                    )
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${widget.oyuncuAdi} • Sv.${widget.seviye} (${widget.unvan})$yasStr',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: widget.tema.anaVurgu,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Emeklilik Planı: ${widget.kalanEmeklilikYil} Yıl (${widget.kalanEmeklilikGun} Gün)$primStr',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: Colors.white70),
                  ),
                ],
              ),
            ),
            const Icon(Icons.edit, size: 15, color: Colors.white54),
          ],
        ),
      ),
    );
  }

  Widget _haftalikSerit(DateTime bugunTarih) {
    return SizedBox(
      height: 68,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 7,
        itemBuilder: (context, idx) {
          final d = bugunTarih.add(Duration(days: idx));
          final v = widget.vardiyaHesapla(d);
          final r = widget.vardiyaRengi(v);
          final secili = d.year == widget.seciliGun.year &&
              d.month == widget.seciliGun.month &&
              d.day == widget.seciliGun.day;
          return GestureDetector(
            onTap: () => widget.onGunSec(d),
            child: Container(
              width: 64,
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              decoration: widget.tema.kartDekorasyonu(
                radius: UygulamaTemasiYuzey.chipRadius,
                vurguRenk: r,
                secili: secili,
                parlama: secili,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    idx == 0
                        ? 'Bugün'
                        : '${d.day} ${widget.ayIsimleri[d.month - 1].substring(0, 3)}',
                    style: const TextStyle(fontSize: 10.5, color: Colors.white70),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.vardiyaKisaKod(v),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: r,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _seciliGunKarti(
    VardiyaTipi vardiya,
    Color renk,
    GunDetay? kayit,
    NobetSticker? sticker,
    ResmiTatil? tatil,
    bool dinlenmeUyari,
    int geceSerisi,
  ) {
    final anaOncelikMetni = kayit?.anaOncelik.trim() ?? '';
    final detayVar = sticker != null ||
        anaOncelikMetni.isNotEmpty ||
        geceSerisi >= 3 ||
        (kayit != null &&
            (kayit.fazlaMesaiSaat > 0 ||
                kayit.not.isNotEmpty ||
                kayit.kritikDevir ||
                (kayit.degisimKisiNotu?.isNotEmpty ?? false)));

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: widget.tema.kartDekorasyonu(
        radius: 18,
        vurguRenk: renk,
        secili: true,
        parlama: true,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: renk.withAlpha(45),
                child: Icon(widget.vardiyaIkonu(vardiya), color: renk, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '${widget.seciliGun.day} ${widget.ayIsimleri[widget.seciliGun.month - 1]} ${widget.seciliGun.year}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (kayit?.manuelVardiya != null)
                          _etiket('Manuel', Colors.orangeAccent),
                        if (tatil != null)
                          _etiket('Resmi Tatil', Colors.redAccent),
                        if (dinlenmeUyari)
                          _etiket('Gece -> Gündüz Geçiş', Colors.amber),
                        if (geceSerisi >= 3)
                          _etiket(
                            '$geceSerisi. Gece Serisi',
                            Colors.lightBlueAccent,
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.vardiyaAdi(vardiya),
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    if (tatil != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        tatil.ad,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.redAccent,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton.filledTonal(
                tooltip: 'Günü Düzenle',
                onPressed: () => widget.onGunDuzenle(widget.seciliGun),
                icon: const Icon(Icons.edit, size: 20),
              ),
            ],
          ),
          if (detayVar) ...[
            const Divider(height: 20, color: Colors.white12),
            if (geceSerisi >= 3) ...[
              Text(
                '$geceSerisi. art arda gece nöbeti — vardiya sonrası dinlenme ve uyku düzenine dikkat.',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.lightBlueAccent,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
            ],
            if (anaOncelikMetni.isNotEmpty) ...[
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: widget.tema.anaVurgu.withAlpha(25),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: widget.tema.anaVurgu.withAlpha(110)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.flag_rounded,
                      size: 16,
                      color: widget.tema.anaVurgu,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Günün Önceliği: $anaOncelikMetni',
                        style: TextStyle(
                          color: widget.tema.anaVurgu,
                          fontWeight: FontWeight.bold,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
            if (sticker != null) ...[
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: sticker.renk.withAlpha(35),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: sticker.renk.withAlpha(120)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(sticker.ikon, size: 16, color: sticker.renk),
                    const SizedBox(width: 6),
                    Text(
                      sticker.ad,
                      style: TextStyle(
                        color: sticker.renk,
                        fontWeight: FontWeight.bold,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
            if (kayit != null &&
                (kayit.degisimKisiNotu?.isNotEmpty ?? false)) ...[
              Text(
                'Değişim / Kişi: ${kayit.degisimKisiNotu}',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: Colors.lightBlueAccent,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
            ],
            if (kayit != null && kayit.fazlaMesaiSaat > 0)
              Row(
                children: [
                  Icon(Icons.more_time, size: 16, color: widget.tema.anaVurgu),
                  const SizedBox(width: 6),
                  Text(
                    'Fazla Mesai: +${widget.saatFormatla(kayit.fazlaMesaiSaat)} Saat'
                    '${widget.bazUcret > 0 ? ' (${widget.paraFormatla(kayit.fazlaMesaiSaat * widget.bazUcret * widget.fazlaMesaiCarpani)})' : ''}',
                    style: TextStyle(
                      color: widget.tema.anaVurgu,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            if (kayit != null && kayit.not.isNotEmpty) ...[
              if (kayit.fazlaMesaiSaat > 0) const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    kayit.kritikDevir
                        ? Icons.priority_high_rounded
                        : Icons.sticky_note_2_outlined,
                    size: 16,
                    color: kayit.kritikDevir
                        ? Colors.orangeAccent
                        : Colors.white70,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      kayit.not,
                      style: TextStyle(
                        color: kayit.kritikDevir
                            ? Colors.orangeAccent
                            : Colors.white70,
                        fontWeight: kayit.kritikDevir
                            ? FontWeight.w600
                            : FontWeight.normal,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _etiket(String metin, Color renk) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: renk.withAlpha(45),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        metin,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: renk,
        ),
      ),
    );
  }

  Widget _ayBasligi(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: widget.onOncekiAy,
          icon: const Icon(Icons.chevron_left, size: 28),
        ),
        Expanded(
          child: Center(
            child: Text(
              '${widget.ayIsimleri[widget.gorunenAy.month - 1]} ${widget.gorunenAy.year}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Toplu Seçim',
          onPressed: () => _topluModuDegistir(!_topluSecimModu),
          icon: Icon(
            Icons.checklist_rounded,
            size: 22,
            color: _topluSecimModu ? widget.tema.anaVurgu : Colors.white70,
          ),
        ),
        IconButton(
          onPressed: widget.onSonrakiAy,
          icon: const Icon(Icons.chevron_right, size: 28),
        ),
      ],
    );
  }

  Widget _gunBasliklari() {
    return Row(
      children: widget.gunKisaltmalari
          .map(
            (g) => Expanded(
              child: Center(
                child: Text(
                  g,
                  style: const TextStyle(
                    color: Colors.white60,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _takvimIzgarasi(
    int boslukSayisi,
    int ayGunSayisi,
    DateTime bugunTarih,
  ) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
        childAspectRatio: 0.85,
      ),
      itemCount: boslukSayisi + ayGunSayisi,
      itemBuilder: (context, index) {
        if (index < boslukSayisi) return const SizedBox.shrink();
        final gunNo = index - boslukSayisi + 1;
        final tarih =
            DateTime(widget.gorunenAy.year, widget.gorunenAy.month, gunNo);
        final v = widget.vardiyaHesapla(tarih);
        final r = widget.vardiyaRengi(v);
        final kayit = widget.kayitGetir(tarih);
        final sticker = stickerBul(kayit?.stickerId);
        final ozelKayit = kayit != null && !kayit.bosMu;
        final manuelMesaiVar = kayit != null && (kayit.fazlaMesaiSaat > 0 || kayit.not.trim().isNotEmpty);
        final tatil = widget.resmiTatilKontrol(tarih);
        final secili = tarih.year == widget.seciliGun.year &&
            tarih.month == widget.seciliGun.month &&
            tarih.day == widget.seciliGun.day;
        final topluSecili =
            _topluSecimModu && _seciliTarihAnahtarlari.contains(_anahtar(tarih));
        final bugunMu = tarih.year == bugunTarih.year &&
            tarih.month == bugunTarih.month &&
            tarih.day == bugunTarih.day;

        return GestureDetector(
          onTap: () {
            if (_topluSecimModu) {
              _gunSeciminiDegistir(tarih);
            } else {
              widget.onGunSec(tarih);
            }
          },
          onLongPress: () {
            if (!_topluSecimModu) {
              _topluModuDegistir(true);
            }
            _gunSeciminiDegistir(tarih);
          },
          onDoubleTap: () {
            if (!_topluSecimModu) {
              widget.onGunSec(tarih);
              widget.onGunDuzenle(tarih);
            }
          },
          child: Stack(
            children: [
              Container(
                width: double.infinity,
                height: double.infinity,
                decoration: BoxDecoration(
                  gradient: (secili || topluSecili || manuelMesaiVar)
                      ? null
                      : LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            widget.tema.ustYuzey,
                            widget.tema.altYuzey,
                          ],
                        ),
                  color: topluSecili
                      ? widget.tema.anaVurgu.withAlpha(85)
                      : (secili
                          ? (manuelMesaiVar
                              ? widget.manuelMesaiRengi.withValues(alpha: 0.34)
                              : r.withAlpha(78))
                          : (manuelMesaiVar
                              ? widget.manuelMesaiRengi.withValues(alpha: 0.22)
                              : null)),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                    color: topluSecili
                        ? widget.tema.anaVurgu
                        : (secili
                            ? Colors.white.withValues(alpha: 0.95)
                            : (bugunMu
                                ? widget.tema.anaVurgu.withValues(alpha: 0.85)
                                : (manuelMesaiVar
                                    ? widget.manuelMesaiRengi
                                        .withValues(alpha: 0.58)
                                    : (tatil != null
                                        ? Colors.redAccent.withAlpha(140)
                                        : r.withAlpha(65))))),
                    width: topluSecili || secili || bugunMu ? 1.6 : 0.9,
                  ),
                  boxShadow: (secili || topluSecili)
                      ? [
                          BoxShadow(
                            color: (topluSecili ? widget.tema.anaVurgu : r)
                                .withValues(alpha: 0.30),
                            blurRadius: 10,
                            spreadRadius: 0.5,
                          ),
                        ]
                      : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$gunNo',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: tatil != null
                            ? Colors.redAccent
                            : (secili || topluSecili
                                ? Colors.white
                                : Colors.white.withAlpha(230)),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 3,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: r.withAlpha(45),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        widget.vardiyaKisaKod(v),
                        style: TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.bold,
                          color: r,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (tatil != null)
                const Positioned(
                  top: 4,
                  left: 4,
                  child: CircleAvatar(
                    radius: 3,
                    backgroundColor: Colors.redAccent,
                  ),
                ),
              if (sticker != null)
                Positioned(
                  top: 2,
                  right: 2,
                  child: Icon(sticker.ikon, size: 13, color: sticker.renk),
                )
              else if (ozelKayit)
                Positioned(
                  top: 4,
                  right: 4,
                  child: CircleAvatar(
                    radius: 3.5,
                    backgroundColor: widget.tema.anaVurgu,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _lejant(bool ucVardiya) {
    return Wrap(
      spacing: 14,
      runSpacing: 6,
      alignment: WrapAlignment.center,
      children: [
        _lejantOgesi(
          ucVardiya ? 'Sabah / Gün' : 'Gündüz',
          const Color(0xFFF59E0B),
        ),
        if (ucVardiya) _lejantOgesi('Akşam', const Color(0xFFA855F7)),
        _lejantOgesi('Gece', const Color(0xFF3B82F6)),
        _lejantOgesi('İzin', const Color(0xFF10B981)),
        _lejantOgesi('Manuel Mesai', widget.manuelMesaiRengi),
        _lejantOgesi('Resmi Tatil', Colors.redAccent),
      ],
    );
  }

  Widget _lejantOgesi(String etiket, Color renk) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(radius: 4.5, backgroundColor: renk),
        const SizedBox(width: 5),
        Text(
          etiket,
          style: const TextStyle(fontSize: 11.5, color: Colors.white70),
        ),
      ],
    );
  }

  Widget _aylikIstatistikKarti({
    required bool ucVardiya,
    required int toplamNobet,
    required int gunduz,
    required int sabah,
    required int aksam,
    required int gece,
    required int izin,
    required double toplamSaat,
    required double hedefFark,
    required double tatilSaati,
    required double geceSaati,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: widget.tema.kartRengi,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${widget.ayIsimleri[widget.gorunenAy.month - 1]} Ayı İstatistikleri',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$toplamNobet Nöbet (${widget.saatFormatla(widget.gunlukVardiyaSaati)}s)',
                style: const TextStyle(fontSize: 12, color: Colors.white60),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (ucVardiya)
            Row(
              children: [
                Expanded(
                  child: _istatistikKutu(
                    'Sabah / Gün',
                    '${sabah + gunduz}g',
                    const Color(0xFFF59E0B),
                    Icons.wb_sunny,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _istatistikKutu(
                    'Akşam',
                    '${aksam}g',
                    const Color(0xFFA855F7),
                    Icons.wb_twilight,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _istatistikKutu(
                    'Gece',
                    '${gece}g',
                    const Color(0xFF3B82F6),
                    Icons.nights_stay,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _istatistikKutu(
                    'İzin',
                    '${izin}g',
                    const Color(0xFF10B981),
                    Icons.beach_access,
                  ),
                ),
              ],
            )
          else
            Row(
              children: [
                Expanded(
                  child: _istatistikKutu(
                    'Gündüz',
                    '$gunduz Gün',
                    const Color(0xFFF59E0B),
                    Icons.wb_sunny,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _istatistikKutu(
                    'Gece',
                    '$gece Gün',
                    const Color(0xFF3B82F6),
                    Icons.nights_stay,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _istatistikKutu(
                    'İzin',
                    '$izin Gün',
                    const Color(0xFF10B981),
                    Icons.beach_access,
                  ),
                ),
              ],
            ),
          const Divider(height: 20, color: Colors.white12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Toplam: ${widget.saatFormatla(toplamSaat)}s  •  Hedef: ${widget.saatFormatla(widget.aylikHedefSaat)}s (${hedefFark >= 0 ? '+' : ''}${widget.saatFormatla(hedefFark)}s)',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              if (tatilSaati > 0)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withAlpha(40),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Tatil: ${widget.saatFormatla(tatilSaati)}s',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.redAccent,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Gece Mesaisi Süresi: ${widget.saatFormatla(geceSaati)} Saat',
            style: const TextStyle(fontSize: 11.5, color: Colors.white60),
          ),
        ],
      ),
    );
  }

  Widget _istatistikKutu(
    String baslik,
    String deger,
    Color renk,
    IconData ikon,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: renk.withAlpha(25),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: renk.withAlpha(70)),
      ),
      child: Column(
        children: [
          Icon(ikon, color: renk, size: 18),
          const SizedBox(height: 4),
          Text(
            deger,
            style: TextStyle(
              color: renk,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            baslik,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white70, fontSize: 10.5),
          ),
        ],
      ),
    );
  }
}