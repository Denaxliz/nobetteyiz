import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../theme/app_themes.dart';

class ProfilSonucu {
  final String oyuncuAdi;
  final String? profilResmiYolu;
  final DateTime? dogumTarihi;
  final DateTime? iseGirisTarihi;
  final DateTime? hedefEmeklilikTarihi;
  final int mevcutPrimGunu;
  final int hedefPrimGunu;

  const ProfilSonucu({
    required this.oyuncuAdi,
    this.profilResmiYolu,
    this.dogumTarihi,
    this.iseGirisTarihi,
    this.hedefEmeklilikTarihi,
    required this.mevcutPrimGunu,
    required this.hedefPrimGunu,
  });
}

class TopluIzinAraligi {
  final DateTime baslangic;
  final DateTime bitis;
  final String etiket;

  const TopluIzinAraligi({
    required this.baslangic,
    required this.bitis,
    required this.etiket,
  });
}

class ProfilVeIzinModallari {
  static String _tarihKisaFormat(DateTime t) {
    final g = t.day.toString().padLeft(2, '0');
    final a = t.month.toString().padLeft(2, '0');
    return '$g.$a.${t.year}';
  }

  static String _kalanYilAyMetni(int toplamGun) {
    if (toplamGun <= 0) return 'Tamamlandı';
    final yil = toplamGun ~/ 365;
    final ay = (toplamGun % 365) ~/ 30;
    if (yil > 0 && ay > 0) return '~$yil yıl $ay ay';
    if (yil > 0) return '~$yil yıl';
    if (ay > 0) return '~$ay ay';
    return '$toplamGun gün';
  }

  static void profilDuzenlePenceresi({
    required BuildContext context,
    required UygulamaTemasi tema,
    required ImagePicker resimSecici,
    required String oyuncuAdi,
    required String? profilResmiYolu,
    required DateTime? dogumTarihi,
    required DateTime? iseGirisTarihi,
    required DateTime? hedefEmeklilikTarihi,
    required int mevcutPrimGunu,
    required int hedefPrimGunu,
    required ValueChanged<ProfilSonucu> onKaydet,
  }) {
    final varsayilanAd = oyuncuAdi.trim().isEmpty ? 'Çalışan' : oyuncuAdi;
    final adCtrl = TextEditingController(text: varsayilanAd);
    final primCtrl = TextEditingController(text: '$mevcutPrimGunu');
    final hedefPrimCtrl = TextEditingController(text: '$hedefPrimGunu');
    DateTime? seciliDogum = dogumTarihi;
    DateTime? seciliGiris = iseGirisTarihi;
    DateTime? seciliEmeklilik = hedefEmeklilikTarihi;
    String? resimYolu = profilResmiYolu;
    bool fiiliHizmetAktif = false;

    final ustYuzey = Color.lerp(tema.kartRengi, Colors.white, 0.05)!;
    final altYuzey = Color.lerp(tema.kartRengi, tema.arkaPlan, 0.35)!;

    InputDecoration yumusakInput(String etiket) {
      return InputDecoration(
        labelText: etiket,
        isDense: true,
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.04),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.white12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.10)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: tema.anaVurgu.withValues(alpha: 0.85),
            width: 1.3,
          ),
        ),
      );
    }

    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      builder: (ctx) => StatefulBuilder(
        builder: (dialogCtx, setModalState) {
          final girilenPrim =
              (int.tryParse(primCtrl.text.trim()) ?? mevcutPrimGunu)
                  .clamp(0, 999999);
          final girilenHedef =
              (int.tryParse(hedefPrimCtrl.text.trim()) ?? hedefPrimGunu)
                  .clamp(1, 999999);
          final kalanPrim = (girilenHedef - girilenPrim).clamp(0, 999999);
          final ilerleme = (girilenPrim / girilenHedef).clamp(0.0, 1.0);
          final yuzde = (ilerleme * 100).round();

          final now = DateTime.now();
          final bugun = DateTime(now.year, now.month, now.day);
          int tahminiKalanGun;
          if (seciliEmeklilik != null) {
            final hedef = DateTime(
              seciliEmeklilik!.year,
              seciliEmeklilik!.month,
              seciliEmeklilik!.day,
            );
            tahminiKalanGun = hedef.difference(bugun).inDays;
          } else {
            tahminiKalanGun = kalanPrim;
          }
          if (fiiliHizmetAktif && tahminiKalanGun > 0) {
            // Yaklaşık yıpranma / fiili hizmet indirimi simülasyonu
            tahminiKalanGun = (tahminiKalanGun * 365 / 425).round();
          }
          tahminiKalanGun = tahminiKalanGun.clamp(0, 999999);
          final kalanOzet = _kalanYilAyMetni(tahminiKalanGun);

          Widget tarihKarti({
            required String etiket,
            required DateTime? tarih,
            required String bosMetin,
            required VoidCallback onSec,
            VoidCallback? onTemizle,
          }) {
            return InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: onSec,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: 0.06),
                      Colors.white.withValues(alpha: 0.025),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: tarih != null
                        ? tema.anaVurgu.withValues(alpha: 0.48)
                        : Colors.white.withValues(alpha: 0.10),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.16),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            etiket,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: Colors.white60,
                            ),
                          ),
                        ),
                        if (onTemizle != null && tarih != null)
                          GestureDetector(
                            onTap: onTemizle,
                            child: const Icon(
                              Icons.close_rounded,
                              size: 13,
                              color: Colors.white54,
                            ),
                          )
                        else
                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 12,
                            color: Colors.white38,
                          ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      tarih != null ? _tarihKisaFormat(tarih) : bosMetin,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: tarih != null ? Colors.white : Colors.white54,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            insetPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [ustYuzey, altYuzey],
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.14),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.50),
                      blurRadius: 28,
                      spreadRadius: 2,
                      offset: const Offset(0, 14),
                    ),
                    BoxShadow(
                      color: tema.anaVurgu.withValues(alpha: 0.06),
                      blurRadius: 18,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: tema.anaVurgu.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: tema.anaVurgu.withValues(alpha: 0.30),
                              ),
                            ),
                            child: Icon(
                              Icons.badge_outlined,
                              size: 18,
                              color: tema.anaVurgu,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'Vardiya Profili & Emeklilik Planı',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.1,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Kapat',
                            visualDensity: VisualDensity.compact,
                            onPressed: () => Navigator.pop(ctx),
                            icon: const Icon(Icons.close_rounded, size: 20),
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Divider(height: 1, color: Colors.white12),
                      ),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(2.5),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: tema.anaVurgu.withValues(alpha: 0.55),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.25),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: CircleAvatar(
                              radius: 27,
                              backgroundColor: tema.anaVurgu.withAlpha(40),
                              backgroundImage: !kIsWeb &&
                                      resimYolu != null &&
                                      File(resimYolu!).existsSync()
                                  ? FileImage(File(resimYolu!))
                                  : null,
                              child: resimYolu == null
                                  ? Icon(
                                      Icons.person_rounded,
                                      color: tema.anaVurgu,
                                      size: 28,
                                    )
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    side: BorderSide(
                                      color:
                                          Colors.white.withValues(alpha: 0.16),
                                    ),
                                  ),
                                  onPressed: () async {
                                    final picked = await resimSecici.pickImage(
                                      source: ImageSource.gallery,
                                    );
                                    if (picked != null) {
                                      setModalState(
                                        () => resimYolu = picked.path,
                                      );
                                    }
                                  },
                                  icon:
                                      const Icon(Icons.photo_library, size: 16),
                                  label: const Text('Fotoğraf Seç'),
                                ),
                                if (resimYolu != null)
                                  TextButton.icon(
                                    style: TextButton.styleFrom(
                                      foregroundColor: Colors.redAccent,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: () =>
                                        setModalState(() => resimYolu = null),
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      size: 16,
                                    ),
                                    label: const Text('Kaldır'),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: adCtrl,
                        decoration: yumusakInput('Görünen Ad / Unvan'),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: primCtrl,
                              keyboardType: TextInputType.number,
                              onChanged: (_) => setModalState(() {}),
                              decoration: yumusakInput('Toplam Prim (e-Devlet)'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: hedefPrimCtrl,
                              keyboardType: TextInputType.number,
                              onChanged: (_) => setModalState(() {}),
                              decoration: yumusakInput('Hedef Prim Günü'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.04),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.10),
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(
                              'Kalan: $kalanPrim gün',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: tema.anaVurgu,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Container(
                                height: 8,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.10),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: FractionallySizedBox(
                                  alignment: Alignment.centerLeft,
                                  widthFactor: ilerleme,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      gradient: LinearGradient(
                                        colors: [
                                          tema.anaVurgu
                                              .withValues(alpha: 0.78),
                                          tema.anaVurgu,
                                        ],
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: tema.anaVurgu
                                              .withValues(alpha: 0.35),
                                          blurRadius: 6,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '%$yuzde',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Tooltip(
                              message:
                                  'Mevcut e-Devlet prim günü üzerine otomatik tekrar gün eklenmez.',
                              child: Icon(
                                Icons.info_outline_rounded,
                                size: 15,
                                color: Colors.white54,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final dogumKarti = tarihKarti(
                            etiket: 'Doğum Tarihi',
                            tarih: seciliDogum,
                            bosMetin: 'Seçilmedi',
                            onSec: () async {
                              final d = await showDatePicker(
                                context: dialogCtx,
                                initialDate:
                                    seciliDogum ?? DateTime(1990, 3, 10),
                                firstDate: DateTime(1950),
                                lastDate: DateTime.now(),
                              );
                              if (d != null) {
                                setModalState(() => seciliDogum = d);
                              }
                            },
                          );
                          final girisKarti = tarihKarti(
                            etiket: 'İlk SGK Tescil',
                            tarih: seciliGiris,
                            bosMetin: 'Seçilmedi',
                            onSec: () async {
                              final d = await showDatePicker(
                                context: dialogCtx,
                                initialDate:
                                    seciliGiris ?? DateTime(2007, 12, 19),
                                firstDate: DateTime(1970),
                                lastDate: DateTime.now(),
                              );
                              if (d != null) {
                                setModalState(() => seciliGiris = d);
                              }
                            },
                          );
                          final emeklilikKarti = tarihKarti(
                            etiket: 'Hedef Emeklilik',
                            tarih: seciliEmeklilik,
                            bosMetin: 'Otomatik',
                            onTemizle: () =>
                                setModalState(() => seciliEmeklilik = null),
                            onSec: () async {
                              final d = await showDatePicker(
                                context: dialogCtx,
                                initialDate: seciliEmeklilik ??
                                    DateTime(DateTime.now().year + 5, 1, 1),
                                firstDate: DateTime.now(),
                                lastDate: DateTime(2075),
                              );
                              if (d != null) {
                                setModalState(() => seciliEmeklilik = d);
                              }
                            },
                          );

                          if (constraints.maxWidth >= 420) {
                            return Row(
                              children: [
                                Expanded(child: dogumKarti),
                                const SizedBox(width: 8),
                                Expanded(child: girisKarti),
                                const SizedBox(width: 8),
                                Expanded(child: emeklilikKarti),
                              ],
                            );
                          }
                          return Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(child: dogumKarti),
                                  const SizedBox(width: 8),
                                  Expanded(child: girisKarti),
                                ],
                              ),
                              const SizedBox(height: 8),
                              emeklilikKarti,
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.035),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: fiiliHizmetAktif
                                ? tema.anaVurgu.withValues(alpha: 0.45)
                                : Colors.white.withValues(alpha: 0.10),
                          ),
                        ),
                        child: SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: const Text(
                            'Yıpranma / Fiili Hizmet Etkisi',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          subtitle: Text(
                            'Tahmini kalan süre: $kalanOzet'
                            '${fiiliHizmetAktif ? ' (yaklaşık yıpranma etkisi dahil)' : ''}',
                            style: TextStyle(
                              fontSize: 11,
                              color: tema.anaVurgu,
                            ),
                          ),
                          value: fiiliHizmetAktif,
                          onChanged: (v) =>
                              setModalState(() => fiiliHizmetAktif = v),
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Not: Fiili hizmet / yıpranma hesabı tüm vardiya çalışanları (güvenlik, sağlık, otel, sanayi vb.) için bilgi amaçlı tahmindir; kesin süre için SGK / e-Devlet kaydını esas alın.',
                        style: TextStyle(fontSize: 10.5, color: Colors.white54),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 13),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                side: BorderSide(
                                  color: Colors.white.withValues(alpha: 0.16),
                                ),
                              ),
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('İptal'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 2,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        tema.anaVurgu.withValues(alpha: 0.28),
                                    blurRadius: 12,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: tema.anaVurgu,
                                  foregroundColor: Colors.black,
                                  elevation: 0,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 13),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                onPressed: () {
                                  onKaydet(
                                    ProfilSonucu(
                                      oyuncuAdi: adCtrl.text.trim().isEmpty
                                          ? 'Çalışan'
                                          : adCtrl.text.trim(),
                                      profilResmiYolu: resimYolu,
                                      dogumTarihi: seciliDogum,
                                      iseGirisTarihi: seciliGiris,
                                      hedefEmeklilikTarihi: seciliEmeklilik,
                                      mevcutPrimGunu:
                                          int.tryParse(primCtrl.text.trim()) ??
                                              0,
                                      hedefPrimGunu: int.tryParse(
                                              hedefPrimCtrl.text.trim()) ??
                                          7200,
                                    ),
                                  );
                                  Navigator.pop(ctx);
                                },
                                child: const Text(
                                  'Planı Kaydet',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    ).whenComplete(() {
      adCtrl.dispose();
      primCtrl.dispose();
      hedefPrimCtrl.dispose();
    });
  }
  static void maasVeCarpanAyarPenceresi({
    required BuildContext context,
    required UygulamaTemasi tema,
    required String paraBirimi,
    required double mevcutBazUcret,
    required double mevcutCarpan,
    required void Function(double bazUcret, double carpan) onKaydet,
  }) {
    final bazCtrl = TextEditingController(
        text: mevcutBazUcret > 0 ? mevcutBazUcret.toStringAsFixed(0) : '');
    double carpan = mevcutCarpan;

    showModalBottomSheet(
      context: context,
      backgroundColor: tema.kartRengi,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (sheetCtx, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Saatlik Baz Ücret & Mesai Çarpanı',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: bazCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Saatlik Baz Ücret ($paraBirimi)',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              Text('Fazla Mesai Çarpanı: ${carpan.toStringAsFixed(2)}x'),
              Slider(
                value: carpan.clamp(1.0, 3.0),
                min: 1.0,
                max: 3.0,
                divisions: 20,
                activeColor: tema.anaVurgu,
                onChanged: (v) => setModalState(() => carpan = v),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: tema.anaVurgu,
                    foregroundColor: Colors.black,
                  ),
                  onPressed: () {
                    final baz =
                        double.tryParse(bazCtrl.text.replaceAll(',', '.')) ?? 0;
                    onKaydet(baz, carpan);
                    Navigator.pop(ctx);
                  },
                  child: const Text('Kaydet'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void yillikIzinAyarPenceresi({
    required BuildContext context,
    required UygulamaTemasi tema,
    required int yil,
    required int mevcutHak,
    required int kullanilanGun,
    required ValueChanged<int> onKaydet,
  }) {
    int hak = mevcutHak.clamp(1, 90);

    showModalBottomSheet(
      context: context,
      backgroundColor: tema.kartRengi,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (sheetCtx, setModalState) {
          final kalan = (hak - kullanilanGun).clamp(0, 999);

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Yıllık İzin Hakkı Ayarı',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text('Yıllık İzin Hakkı: $hak Gün'),
                Slider(
                  value: hak.toDouble(),
                  min: 1,
                  max: 60,
                  divisions: 59,
                  activeColor: tema.anaVurgu,
                  onChanged: (v) => setModalState(() => hak = v.round()),
                ),
                Text(
                  '$yil Kullanılan: $kullanilanGun Gün • Kalan: $kalan Gün',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: tema.anaVurgu,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: tema.anaVurgu,
                      foregroundColor: Colors.black,
                    ),
                    onPressed: () {
                      onKaydet(hak);
                      Navigator.pop(ctx);
                    },
                    child: const Text('Kaydet'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  static void topluIzinEklePenceresi({
    required BuildContext context,
    required UygulamaTemasi tema,
    required DateTime baslangicGun,
    required ValueChanged<TopluIzinAraligi> onKaydet,
  }) {
    DateTime baslangic = baslangicGun;
    DateTime bitis = baslangicGun;
    String seciliSablon = 'Özel Tarih Aralığı';

    void sablonUygula(String ad, int gunSayisi, StateSetter setModalState) {
      final d1 = DateTime(baslangic.year, baslangic.month, baslangic.day);
      setModalState(() {
        seciliSablon = ad;
        bitis = d1.add(Duration(days: (gunSayisi - 1).clamp(0, 365)));
      });
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: tema.kartRengi,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (sheetCtx, setModalState) {
          final d1 = DateTime(baslangic.year, baslangic.month, baslangic.day);
          final d2 = DateTime(bitis.year, bitis.month, bitis.day);
          final toplamGun = (d2.difference(d1).inDays + 1).clamp(1, 366);

          return Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + 16,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tarih Aralığı İzin Ekle',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Hazır şablon seçerek bitiş tarihini otomatik doldurabilirsin:',
                    style: TextStyle(fontSize: 12, color: Colors.white60),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      ChoiceChip(
                        label: const Text('Babalık İzni (10 Gün)',
                            style: TextStyle(fontSize: 11.5)),
                        selected: seciliSablon == 'Babalık İzni',
                        selectedColor: tema.anaVurgu.withAlpha(65),
                        onSelected: (_) =>
                            sablonUygula('Babalık İzni', 10, setModalState),
                      ),
                      ChoiceChip(
                        label: const Text('Doğum İzni (112 Gün)',
                            style: TextStyle(fontSize: 11.5)),
                        selected: seciliSablon == 'Doğum İzni',
                        selectedColor: tema.anaVurgu.withAlpha(65),
                        onSelected: (_) =>
                            sablonUygula('Doğum İzni', 112, setModalState),
                      ),
                      ChoiceChip(
                        label: const Text('Evlilik İzni (3 Gün)',
                            style: TextStyle(fontSize: 11.5)),
                        selected: seciliSablon == 'Evlilik İzni',
                        selectedColor: tema.anaVurgu.withAlpha(65),
                        onSelected: (_) =>
                            sablonUygula('Evlilik İzni', 3, setModalState),
                      ),
                      ChoiceChip(
                        label: const Text('Ölüm İzni (3 Gün)',
                            style: TextStyle(fontSize: 11.5)),
                        selected: seciliSablon == 'Ölüm İzni',
                        selectedColor: tema.anaVurgu.withAlpha(65),
                        onSelected: (_) =>
                            sablonUygula('Ölüm İzni', 3, setModalState),
                      ),
                      ChoiceChip(
                        label: const Text('1 Haftalık İzin (7 Gün)',
                            style: TextStyle(fontSize: 11.5)),
                        selected: seciliSablon == '1 Haftalık İzin',
                        selectedColor: tema.anaVurgu.withAlpha(65),
                        onSelected: (_) =>
                            sablonUygula('1 Haftalık İzin', 7, setModalState),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    tileColor: Colors.transparent,
                    title: const Text('Başlangıç Tarihi'),
                    subtitle: Text(
                        '${baslangic.day}.${baslangic.month}.${baslangic.year}'),
                    trailing: const Icon(Icons.calendar_today, size: 18),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: sheetCtx,
                        initialDate: baslangic,
                        firstDate: DateTime(2015),
                        lastDate: DateTime(2035),
                      );
                      if (picked != null) {
                        setModalState(() {
                          baslangic = picked;
                          if (seciliSablon == 'Babalık İzni') {
                            bitis = picked.add(const Duration(days: 9));
                          } else if (seciliSablon == 'Doğum İzni') {
                            bitis = picked.add(const Duration(days: 111));
                          } else if (seciliSablon == 'Evlilik İzni' ||
                              seciliSablon == 'Ölüm İzni') {
                            bitis = picked.add(const Duration(days: 2));
                          } else if (seciliSablon == '1 Haftalık İzin') {
                            bitis = picked.add(const Duration(days: 6));
                          } else if (bitis.isBefore(baslangic)) {
                            bitis = baslangic;
                          }
                        });
                      }
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    tileColor: Colors.transparent,
                    title: const Text('Bitiş Tarihi'),
                    subtitle: Text('${bitis.day}.${bitis.month}.${bitis.year}'),
                    trailing: const Icon(Icons.calendar_today, size: 18),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: sheetCtx,
                        initialDate:
                            bitis.isBefore(baslangic) ? baslangic : bitis,
                        firstDate: baslangic,
                        lastDate: DateTime(2035),
                      );
                      if (picked != null) {
                        setModalState(() {
                          seciliSablon = 'Özel Tarih Aralığı';
                          bitis = picked;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Seçilen Süre: $toplamGun Gün ($seciliSablon)',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                      color: tema.anaVurgu,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: tema.anaVurgu,
                        foregroundColor: Colors.black,
                      ),
                      onPressed: () {
                        final etiket = seciliSablon == 'Özel Tarih Aralığı'
                            ? 'İzin'
                            : seciliSablon;
                        onKaydet(
                          TopluIzinAraligi(
                            baslangic: d1,
                            bitis: d2,
                            etiket: etiket,
                          ),
                        );
                        Navigator.pop(ctx);
                      },
                      child: const Text('İzinleri Kaydet'),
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

  static void topluIzinKaldirPenceresi({
    required BuildContext context,
    required UygulamaTemasi tema,
    required DateTime baslangicGun,
    required void Function(DateTime baslangic, DateTime bitis) onKaldir,
  }) {
    DateTime baslangic = baslangicGun;
    DateTime bitis = baslangicGun;

    showModalBottomSheet(
      context: context,
      backgroundColor: tema.kartRengi,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (sheetCtx, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tarih Aralığındaki İzinleri Kaldır',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text(
                'Seçilen aralıktaki izin kayıtları kaldırılır ve günler normal vardiya döngüsüne döner:',
                style: TextStyle(fontSize: 12, color: Colors.white60),
              ),
              const SizedBox(height: 10),
              ListTile(
                contentPadding: EdgeInsets.zero,
                tileColor: Colors.transparent,
                title: const Text('Başlangıç Tarihi'),
                subtitle: Text(
                    '${baslangic.day}.${baslangic.month}.${baslangic.year}'),
                trailing: const Icon(Icons.calendar_today, size: 18),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: sheetCtx,
                    initialDate: baslangic,
                    firstDate: DateTime(2015),
                    lastDate: DateTime(2035),
                  );
                  if (picked != null) {
                    setModalState(() {
                      baslangic = picked;
                      if (bitis.isBefore(baslangic)) {
                        bitis = baslangic;
                      }
                    });
                  }
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                tileColor: Colors.transparent,
                title: const Text('Bitiş Tarihi'),
                subtitle: Text('${bitis.day}.${bitis.month}.${bitis.year}'),
                trailing: const Icon(Icons.calendar_today, size: 18),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: sheetCtx,
                    initialDate: bitis.isBefore(baslangic) ? baslangic : bitis,
                    firstDate: baslangic,
                    lastDate: DateTime(2035),
                  );
                  if (picked != null) {
                    setModalState(() => bitis = picked);
                  }
                },
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    final d1 =
                        DateTime(baslangic.year, baslangic.month, baslangic.day);
                    final d2 = DateTime(bitis.year, bitis.month, bitis.day);
                    onKaldir(d1, d2);
                    Navigator.pop(ctx);
                  },
                  child: const Text('İzinleri Kaldır'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void ayNotVeMesaiSifirlaOnay({
    required BuildContext context,
    required UygulamaTemasi tema,
    required String ayAdi,
    required int yil,
    required VoidCallback onOnayla,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: tema.kartRengi,
        title: const Text('Aylık Kayıtları Temizle'),
        content: Text(
          '$ayAdi $yil ayındaki izin, not ve fazla mesai kayıtları temizlensin mi?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Vazgeç'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              onOnayla();
              Navigator.pop(ctx);
            },
            child: const Text('Temizle'),
          ),
        ],
      ),
    );
  }

  static void yedeklemePenceresi({
    required BuildContext context,
    required UygulamaTemasi tema,
    required String yedekJson,
    String? sonSaglamYedekTarihi,
    Future<void> Function()? onSonSaglamYedegeDon,
    required ValueChanged<String> onGeriYukle,
    required void Function(String) mesajGoster,
  }) {
    final iceriCtrl = TextEditingController();

    Future<void> jsonDosyasiPaylas() async {
      final now = DateTime.now();
      final dosyaAdi =
          'nobetteyiz_yedek_${now.year}_${now.month.toString().padLeft(2, '0')}_${now.day.toString().padLeft(2, '0')}.json';
      if (kIsWeb) {
        await SharePlus.instance.share(
          ShareParams(
            files: [
              XFile.fromData(
                Uint8List.fromList(yedekJson.codeUnits),
                name: dosyaAdi,
                mimeType: 'application/json',
              ),
            ],
            text: 'Nöbetteyiz JSON Yedeği',
          ),
        );
        return;
      }
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$dosyaAdi');
      await file.writeAsString(yedekJson);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'Nöbetteyiz JSON Yedeği',
        ),
      );
    }

    Future<void> jsonDosyasiSec(StateSetter setModalState) async {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;
      final picked = result.files.first;
      String? icerik;
      if (picked.bytes != null) {
        icerik = String.fromCharCodes(picked.bytes!);
      } else if (!kIsWeb && picked.path != null) {
        icerik = await File(picked.path!).readAsString();
      }
      if (icerik != null && icerik.trim().isNotEmpty) {
        setModalState(() => iceriCtrl.text = icerik!);
        mesajGoster('${picked.name} dosyası yüklendi; geri yükleyebilirsin.');
      }
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: tema.kartRengi,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (sheetCtx, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + 16,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Yedekleme & Geri Yükleme',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          await Clipboard.setData(
                              ClipboardData(text: yedekJson));
                          mesajGoster('Yedek JSON metni panoya kopyalandı.');
                        },
                        icon: const Icon(Icons.copy, size: 17),
                        label: const Text('Kopyala',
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
                        onPressed: jsonDosyasiPaylas,
                        icon: const Icon(Icons.file_download, size: 17),
                        label: const Text('.json Paylaş',
                            style: TextStyle(fontSize: 12)),
                      ),
                    ),
                  ],
                ),
                if (sonSaglamYedekTarihi != null &&
                    onSonSaglamYedegeDon != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: tema.arkaPlan.withAlpha(140),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Son Sağlam Yedek: $sonSaglamYedekTarihi',
                            style: const TextStyle(
                                fontSize: 11.5, color: Colors.white70),
                          ),
                        ),
                        TextButton(
                          onPressed: () async {
                            await onSonSaglamYedegeDon();
                            if (ctx.mounted) Navigator.pop(ctx);
                          },
                          child: Text(
                            'Geri Dön',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: tema.anaVurgu,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Geri Yükleme',
                      style:
                          TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    TextButton.icon(
                      onPressed: () => jsonDosyasiSec(setModalState),
                      icon: const Icon(Icons.folder_open, size: 17),
                      label: const Text('.json Dosya Seç',
                          style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
                TextField(
                  controller: iceriCtrl,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'JSON Dosyası Seç veya Metin Yapıştır',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      onGeriYukle(iceriCtrl.text);
                      Navigator.pop(ctx);
                    },
                    child: const Text('Yedeği Geri Yükle'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}