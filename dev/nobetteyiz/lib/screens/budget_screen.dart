import 'package:flutter/material.dart';
import '../models/budget_models.dart';
import '../theme/app_themes.dart';

class BudgetScreen extends StatelessWidget {
  final UygulamaTemasi tema;
  final DateTime gorunenAy;
  final List<String> ayIsimleri;
  final List<ButceKalemi> aylikButceKalemleri;
  final List<SabitHarcamaSablonu> sabitHarcamaSablonlari;
  final List<HarcamaKategorisi> harcamaKategorileri;
  final List<OdemeTaksitKalemi> odemeTaksitKalemleri;
  final List<BirikimVarlikKalemi> birikimVarlikKalemleri;
  final int? maasGunu;
  final double toplamGelir;
  final double toplamGider;
  final double netBakiye;
  final double maasToplami;
  final double sabitGiderToplami;
  final double aylikTaksitToplami;
  final double toplamBirikimTutari;
  final double aylikBirikimKatkisi;
  final double tahminiMesaiKazanci;
  final double? tahminiToplamHakedis;
  final String paraBirimi;
  final Map<VarlikBirimi, double> kurFiyatlari;
  final String? kurGuncellemeZamani;
  final bool tutarlarGizliMi;
  final VoidCallback? onTutarGizliligiDegistir;
  final VoidCallback? onKurlariYenile;
  final String Function(double) paraFormatla;
  final String Function(String?) kategoriAdiGetir;
  final double? Function(String?) kategoriLimitiGetir;
  final double Function(String) kategoriHarcananGetir;
  final VoidCallback onOncekiAy;
  final VoidCallback onSonrakiAy;
  final VoidCallback onMaasGunuAyarAc;
  final VoidCallback onSabitDonguAc;
  final VoidCallback onKategoriLimitAc;
  final VoidCallback onOdemeTaksitEkleAc;
  final ValueChanged<OdemeTaksitKalemi> onTaksitOdemeAl;
  final ValueChanged<OdemeTaksitKalemi> onTaksitDuzenle;
  final ValueChanged<String> onTaksitSil;
  final ValueChanged<OdemeTaksitKalemi>? onTaksitGeriAl;
  final VoidCallback onBirikimKalemiEkleAc;
  final ValueChanged<BirikimVarlikKalemi> onBirikimKalemiDuzenle;
  final ValueChanged<String> onBirikimKalemiSil;
  final ValueChanged<BirikimVarlikKalemi>? onBirikimKalemiGeriSil;
  final VoidCallback onKalemEkleAc;
  final ValueChanged<ButceKalemi> onKalemDuzenle;
  final ValueChanged<String> onKalemSil;
  final ValueChanged<ButceKalemi>? onKalemGeriSil;

  const BudgetScreen({
    super.key,
    required this.tema,
    required this.gorunenAy,
    required this.ayIsimleri,
    required this.aylikButceKalemleri,
    required this.sabitHarcamaSablonlari,
    required this.harcamaKategorileri,
    required this.odemeTaksitKalemleri,
    required this.birikimVarlikKalemleri,
    required this.maasGunu,
    required this.toplamGelir,
    required this.toplamGider,
    required this.netBakiye,
    required this.maasToplami,
    required this.sabitGiderToplami,
    required this.aylikTaksitToplami,
    required this.toplamBirikimTutari,
    required this.aylikBirikimKatkisi,
    this.tahminiMesaiKazanci = 0,
    this.tahminiToplamHakedis,
    this.paraBirimi = 'TRY',
    this.kurFiyatlari = const {},
    this.kurGuncellemeZamani,
    this.tutarlarGizliMi = false,
    this.onTutarGizliligiDegistir,
    this.onKurlariYenile,
    required this.paraFormatla,
    required this.kategoriAdiGetir,
    required this.kategoriLimitiGetir,
    required this.kategoriHarcananGetir,
    required this.onOncekiAy,
    required this.onSonrakiAy,
    required this.onMaasGunuAyarAc,
    required this.onSabitDonguAc,
    required this.onKategoriLimitAc,
    required this.onOdemeTaksitEkleAc,
    required this.onTaksitOdemeAl,
    required this.onTaksitDuzenle,
    required this.onTaksitSil,
    this.onTaksitGeriAl,
    required this.onBirikimKalemiEkleAc,
    required this.onBirikimKalemiDuzenle,
    required this.onBirikimKalemiSil,
    this.onBirikimKalemiGeriSil,
    required this.onKalemEkleAc,
    required this.onKalemDuzenle,
    required this.onKalemSil,
    this.onKalemGeriSil,
  });

  String _formatPara(double tutar) {
    if (tutarlarGizliMi) return '••••';
    return paraFormatla(tutar);
  }

  double _kalemEfektifTutari(BirikimVarlikKalemi kalem) {
    final cozum = kalem.miktarBilgisiniCozumle();
    if (cozum == null) return kalem.guncelTutar;
    final birimFiyat = kurFiyatlari[cozum.birim];
    if (birimFiyat == null || birimFiyat <= 0) return kalem.guncelTutar;
    return cozum.miktar * birimFiyat;
  }

  String? _maasGunuDurumMetni() {
    if (maasGunu == null) return null;
    final maxGun = DateTime(gorunenAy.year, gorunenAy.month + 1, 0).day;
    final hedefGun = maasGunu!.clamp(1, maxGun);
    final maasTarihi = DateTime(gorunenAy.year, gorunenAy.month, hedefGun);
    final now = DateTime.now();
    final bugun = DateTime(now.year, now.month, now.day);
    final fark = maasTarihi.difference(bugun).inDays;

    if (fark == 0) {
      return 'Maaş günü bugün ($hedefGun ${ayIsimleri[gorunenAy.month - 1]})';
    } else if (fark > 0) {
      return 'Maaş gününe $fark gün var ($hedefGun ${ayIsimleri[gorunenAy.month - 1]})';
    } else {
      return 'Maaş günü ${fark.abs()} gün önceydi ($hedefGun ${ayIsimleri[gorunenAy.month - 1]})';
    }
  }

  String? _yaklasanTaksitOzetMetni() {
    final aktifPlanlar = odemeTaksitKalemleri
        .where((t) => t.odenenTaksit < t.toplamTaksit)
        .toList();
    if (aktifPlanlar.isEmpty) return null;
    return 'Aktif ${aktifPlanlar.length} taksit planı • Aylık yük: ${_formatPara(aylikTaksitToplami)}';
  }

  List<String> _yaklasanTaksitUyarilari() {
    final now = DateTime.now();
    final bugun = DateTime(now.year, now.month, now.day);
    final maxGun = DateTime(gorunenAy.year, gorunenAy.month + 1, 0).day;
    final uyarilar = <String>[];

    for (final t in odemeTaksitKalemleri) {
      if (t.odenenTaksit >= t.toplamTaksit) continue;
      final hedefGun = t.ayinGunu.clamp(1, maxGun);
      final odemeTarihi = DateTime(gorunenAy.year, gorunenAy.month, hedefGun);
      final fark = odemeTarihi.difference(bugun).inDays;

      if (fark == 0) {
        uyarilar.add('Bugün: ${t.baslik} (${_formatPara(t.tutar)})');
      } else if (fark > 0 && fark <= 7) {
        uyarilar.add('$fark gün sonra: ${t.baslik} (${_formatPara(t.tutar)})');
      } else if (fark < 0 && fark >= -5) {
        uyarilar.add(
            '${fark.abs()} gün geçti: ${t.baslik} (${_formatPara(t.tutar)})');
      }
    }
    return uyarilar;
  }

  void _geriAlSnackBarGoster(
    BuildContext context,
    String mesaj,
    VoidCallback onGeriAl,
  ) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text(mesaj),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'Geri Al',
          onPressed: onGeriAl,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final aktifSabitSayisi =
        sabitHarcamaSablonlari.where((s) => s.aktifMi).length;
    final ayAdiBuyuk = ayIsimleri[gorunenAy.month - 1].toUpperCase();
    final maasDurumu = _maasGunuDurumMetni();
    final taksitOzeti = _yaklasanTaksitOzetMetni();
    final taksitUyarilari = _yaklasanTaksitUyarilari();
    final sabitVeTaksitYuku = sabitGiderToplami + aylikTaksitToplami;
    final efektifHakedis =
        tahminiToplamHakedis ?? (toplamGelir + tahminiMesaiKazanci);

    double hesaplananBirikimToplami = 0;
    for (final kalem in birikimVarlikKalemleri) {
      hesaplananBirikimToplami += _kalemEfektifTutari(kalem);
    }
    final gosterilecekBirikimToplami = hesaplananBirikimToplami > 0
        ? hesaplananBirikimToplami
        : toplamBirikimTutari;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: ListView(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: tema.kartRengi,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: onOncekiAy,
                  icon: const Icon(Icons.chevron_left),
                ),
                Text(
                  '${ayIsimleri[gorunenAy.month - 1]} ${gorunenAy.year}',
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.bold),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (onTutarGizliligiDegistir != null)
                      IconButton(
                        tooltip: tutarlarGizliMi
                            ? 'Tutarları Göster'
                            : 'Tutarları Gizle',
                        onPressed: onTutarGizliligiDegistir,
                        icon: Icon(
                          tutarlarGizliMi
                              ? Icons.visibility_off
                              : Icons.visibility,
                          size: 20,
                          color: tema.anaVurgu,
                        ),
                      ),
                    IconButton(
                      onPressed: onSonrakiAy,
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [tema.ikincilVurgu, tema.kartRengi],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '$ayAdiBuyuk NET BÜTÇE DURUMU',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: tema.anaVurgu,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: onMaasGunuAyarAc,
                      child: Row(
                        children: [
                          Icon(Icons.event_available,
                              size: 14, color: tema.anaVurgu),
                          const SizedBox(width: 4),
                          Text(
                            maasGunu != null
                                ? 'Maaş Günü: $maasGunu'
                                : 'Maaş Günü Seç',
                            style: TextStyle(
                              color: tema.anaVurgu,
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (maasDurumu != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    maasDurumu,
                    style: const TextStyle(fontSize: 11.5, color: Colors.white70),
                  ),
                ],
                if (taksitOzeti != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    taksitOzeti,
                    style:
                        const TextStyle(fontSize: 11, color: Colors.amberAccent),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  _formatPara(netBakiye),
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: netBakiye >= 0
                        ? const Color(0xFF10B981)
                        : Colors.redAccent,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Gelir: ${_formatPara(toplamGelir)}',
                        style: const TextStyle(
                            color: Color(0xFF10B981),
                            fontWeight: FontWeight.w600,
                            fontSize: 13),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Gider: ${_formatPara(toplamGider)}',
                        textAlign: TextAlign.end,
                        style: const TextStyle(
                            color: Colors.redAccent,
                            fontWeight: FontWeight.w600,
                            fontSize: 13),
                      ),
                    ),
                  ],
                ),
                if (tahminiMesaiKazanci > 0) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Tahmini Mesai Kazancı: +${_formatPara(tahminiMesaiKazanci)}  •  Tahmini Hakediş: ${_formatPara(efektifHakedis)}',
                    style: const TextStyle(
                        fontSize: 11.5,
                        color: Colors.amberAccent,
                        fontWeight: FontWeight.w600),
                  ),
                ],
                if (maasToplami > 0 || sabitVeTaksitYuku > 0) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Maaş: ${_formatPara(maasToplami)}  •  Sabit + Taksit: ${_formatPara(sabitVeTaksitYuku)}',
                    style:
                        const TextStyle(fontSize: 11.5, color: Colors.white70),
                  ),
                ],
                if (aylikTaksitToplami > 0) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Aktif Ödeme / Taksit Planı: ${_formatPara(aylikTaksitToplami)}/ay',
                    style: const TextStyle(
                        fontSize: 11.5, color: Colors.amberAccent),
                  ),
                ],
                if (gosterilecekBirikimToplami > 0 ||
                    aylikBirikimKatkisi > 0) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Toplam Birikim: ${_formatPara(gosterilecekBirikimToplami)} (+${_formatPara(aylikBirikimKatkisi)}/ay)',
                    style: const TextStyle(
                        fontSize: 11.5, color: Color(0xFF34D399)),
                  ),
                ],
              ],
            ),
          ),
          if (taksitUyarilari.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.withAlpha(22),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.amberAccent.withAlpha(110)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.notifications_active_rounded,
                          size: 16, color: Colors.amberAccent),
                      SizedBox(width: 6),
                      Text(
                        'Yaklaşan Taksit & Ödeme Günleri',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.amberAccent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ...taksitUyarilari.map(
                    (uyari) => Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        '• $uyari',
                        style: const TextStyle(
                            fontSize: 11.5, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: tema.anaVurgu,
                    side: BorderSide(color: tema.anaVurgu.withAlpha(120)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  onPressed: onSabitDonguAc,
                  icon: const Icon(Icons.repeat, size: 17),
                  label: Text(
                    'Sabit Döngü ($aktifSabitSayisi)',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white24),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  onPressed: onKategoriLimitAc,
                  icon: const Icon(Icons.pie_chart_outline, size: 17),
                  label: const Text(
                    'Kategori & Limit',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
          if (harcamaKategorileri
              .any((k) => k.aylikLimit != null && k.aylikLimit! > 0)) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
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
                    'Aylık Kategori Limitleri',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13.5,
                      color: tema.anaVurgu,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...harcamaKategorileri
                      .where((k) => k.aylikLimit != null && k.aylikLimit! > 0)
                      .map((kat) {
                    final harcanan = kategoriHarcananGetir(kat.id);
                    final limit = kat.aylikLimit!;
                    final oran = (harcanan / limit).clamp(0.0, 1.0);
                    final asildiMi = harcanan > limit;
                    final renk = asildiMi
                        ? Colors.redAccent
                        : (oran >= 0.8 ? Colors.amber : const Color(0xFF10B981));

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                kat.ad,
                                style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600),
                              ),
                              Text(
                                '${_formatPara(harcanan)} / ${_formatPara(limit)}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: renk,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(5),
                            child: LinearProgressIndicator(
                              value: oran,
                              minHeight: 6,
                              backgroundColor: tema.arkaPlan,
                              valueColor: AlwaysStoppedAnimation<Color>(renk),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Ödeme & Taksit Planları',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold),
              ),
              TextButton.icon(
                onPressed: onOdemeTaksitEkleAc,
                icon: const Icon(Icons.add_card, size: 17),
                label: const Text('Taksit Ekle', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          if (odemeTaksitKalemleri.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: tema.kartRengi,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white12),
              ),
              child: const Text(
                'Henüz kayıtlı taksit veya aylık ödeme planı bulunmuyor.',
                style: TextStyle(fontSize: 12, color: Colors.white60),
              ),
            )
          else
            ...odemeTaksitKalemleri.map((taksit) {
              final kalanTaksit =
                  (taksit.toplamTaksit - taksit.odenenTaksit).clamp(0, 999);
              return Card(
                color: tema.kartRengi,
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  onTap: () => onTaksitDuzenle(taksit),
                  leading: CircleAvatar(
                    backgroundColor: Colors.amber.withAlpha(35),
                    child: const Icon(Icons.calendar_month,
                        color: Colors.amberAccent, size: 19),
                  ),
                  title: Text(
                    taksit.baslik,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 13.5),
                  ),
                  subtitle: Text(
                    'Her Ay ${taksit.ayinGunu}. Gün  •  Taksit: ${taksit.odenenTaksit}/${taksit.toplamTaksit} (Kalan: $kalanTaksit)',
                    style:
                        const TextStyle(fontSize: 11.5, color: Colors.white70),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            _formatPara(taksit.tutar),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: Colors.amberAccent,
                            ),
                          ),
                          if (kalanTaksit > 0)
                            InkWell(
                              onTap: () => onTaksitOdemeAl(taksit),
                              child: const Text(
                                '+1 Taksit Öde',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: Color(0xFF10B981),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            size: 18, color: Colors.white54),
                        onPressed: () {
                          onTaksitSil(taksit.id);
                          if (onTaksitGeriAl != null) {
                            _geriAlSnackBarGoster(
                              context,
                              '"${taksit.baslik}" taksit planı silindi.',
                              () => onTaksitGeriAl!(taksit),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            }),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: tema.kartRengi,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF34D399).withAlpha(80)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.savings_rounded,
                            size: 18, color: Color(0xFF34D399)),
                        SizedBox(width: 8),
                        Text(
                          'Birikim & Varlık Planları',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (onKurlariYenile != null) ...[
                          InkWell(
                            onTap: onKurlariYenile,
                            child: const Icon(Icons.refresh,
                                size: 17, color: Color(0xFF34D399)),
                          ),
                          const SizedBox(width: 10),
                        ],
                        InkWell(
                          onTap: onBirikimKalemiEkleAc,
                          child: const Text(
                            '+ Satır Ekle',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF34D399),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Toplam Birikim ($paraBirimi): ${_formatPara(gosterilecekBirikimToplami)}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF34D399),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  kurGuncellemeZamani != null
                      ? 'Miktar alanına "10 gr altın" veya "100 dolar" yazabilirsin • Kur: $kurGuncellemeZamani'
                      : 'Miktar alanına "10 gr altın" veya "100 dolar" yazabilirsin ($paraBirimi bazlı hesaplanır):',
                  style: const TextStyle(fontSize: 11.5, color: Colors.white60),
                ),
                const SizedBox(height: 10),
                ...birikimVarlikKalemleri.map((kalem) {
                  final ozelSatirMi = !varsayilanBirikimKalemleri
                      .any((v) => v.id == kalem.id);
                  final cozum = kalem.miktarBilgisiniCozumle();
                  final otomatikHesaplandiMi =
                      cozum != null && (kurFiyatlari[cozum.birim] ?? 0) > 0;
                  final efektifTutar = _kalemEfektifTutari(kalem);
                  final payYuzdesi = gosterilecekBirikimToplami > 0 &&
                          efektifTutar > 0
                      ? ((efektifTutar / gosterilecekBirikimToplami) * 100)
                          .round()
                      : 0;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: tema.arkaPlan.withAlpha(140),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: ListTile(
                        dense: true,
                        onTap: () => onBirikimKalemiDuzenle(kalem),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                kalem.ad,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                            ),
                            if (payYuzdesi > 0)
                              Text(
                                '%$payYuzdesi',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF34D399),
                                ),
                              ),
                          ],
                        ),
                        subtitle: Text(
                          kalem.miktarNotu.isNotEmpty
                              ? (otomatikHesaplandiMi
                                  ? '${kalem.miktarNotu} • Kur karşılığı ($paraBirimi)'
                                  : kalem.miktarNotu)
                              : (kalem.aylikKatki > 0
                                  ? 'Aylık Katkı: +${_formatPara(kalem.aylikKatki)}'
                                  : 'Dokun ve miktar (ör. 10 gr altın) gir'),
                          style: const TextStyle(
                              fontSize: 11, color: Colors.white60),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _formatPara(efektifTutar),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: efektifTutar > 0
                                    ? const Color(0xFF34D399)
                                    : Colors.white54,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(Icons.edit, size: 15, color: tema.anaVurgu),
                            if (ozelSatirMi) ...[
                              const SizedBox(width: 4),
                              InkWell(
                                onTap: () {
                                  onBirikimKalemiSil(kalem.id);
                                  if (onBirikimKalemiGeriSil != null) {
                                    _geriAlSnackBarGoster(
                                      context,
                                      '"${kalem.ad}" birikim satırı silindi.',
                                      () => onBirikimKalemiGeriSil!(kalem),
                                    );
                                  }
                                },
                                child: const Icon(Icons.delete_outline,
                                    size: 16, color: Colors.redAccent),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${ayIsimleri[gorunenAy.month - 1]} Gelir & Gider Kalemleri',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                '${aylikButceKalemleri.length} Kayıt',
                style: const TextStyle(color: Colors.white60, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (aylikButceKalemleri.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Text(
                  'Bu ay için henüz gelir veya gider kalemi girilmemiş.\nSağ alttaki + butonuyla ekleyebilirsin.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white54),
                ),
              ),
            )
          else
            ...aylikButceKalemleri.map((kalem) {
              final renk =
                  kalem.gelirMi ? const Color(0xFF10B981) : Colors.redAccent;
              final katAdi = kategoriAdiGetir(kalem.kategoriId);
              final katLimit =
                  !kalem.gelirMi ? kategoriLimitiGetir(kalem.kategoriId) : null;
              final katHarcanan = !kalem.gelirMi
                  ? kategoriHarcananGetir(kalem.kategoriId)
                  : 0.0;

              return Card(
                color: tema.kartRengi,
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  onTap: () => onKalemDuzenle(kalem),
                  leading: CircleAvatar(
                    backgroundColor: renk.withAlpha(35),
                    child: Icon(
                      kalem.maasMi
                          ? Icons.account_balance_wallet
                          : (kalem.gelirMi
                              ? Icons.arrow_downward
                              : Icons.arrow_upward),
                      color: renk,
                      size: 20,
                    ),
                  ),
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(
                          kalem.baslik,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      if (kalem.maasMi)
                        Container(
                          margin: const EdgeInsets.only(left: 6),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.amber.withAlpha(35),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Maaş',
                            style: TextStyle(
                                fontSize: 10,
                                color: Colors.amberAccent,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      if (kalem.sabitDonguMu)
                        Container(
                          margin: const EdgeInsets.only(left: 6),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.blueAccent.withAlpha(35),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Sabit',
                            style: TextStyle(
                                fontSize: 10,
                                color: Colors.lightBlueAccent,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                    ],
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        kalem.gelirMi
                            ? (kalem.maasMi ? 'Aylık Maaş Geliri' : 'Gelir')
                            : (katAdi.isNotEmpty
                                ? 'Gider • $katAdi'
                                : 'Gider'),
                        style: const TextStyle(
                            color: Colors.white60, fontSize: 12),
                      ),
                      if (!kalem.gelirMi &&
                          katLimit != null &&
                          katLimit > 0)
                        Text(
                          'Kategori: ${_formatPara(katHarcanan)} / ${_formatPara(katLimit)}',
                          style: TextStyle(
                            fontSize: 11,
                            color: katHarcanan > katLimit
                                ? Colors.redAccent
                                : Colors.white54,
                          ),
                        ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${kalem.gelirMi ? '+' : '-'}${_formatPara(kalem.tutar)}',
                        style: TextStyle(
                          color: renk,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            size: 20, color: Colors.white54),
                        onPressed: () {
                          onKalemSil(kalem.id);
                          if (onKalemGeriSil != null) {
                            _geriAlSnackBarGoster(
                              context,
                              '"${kalem.baslik}" kalemi silindi.',
                              () => onKalemGeriSil!(kalem),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}