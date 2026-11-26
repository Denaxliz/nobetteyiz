import 'package:flutter/material.dart';
import '../models/budget_models.dart';
import '../models/shift_models.dart';
import '../theme/app_themes.dart';

class CommonModals {
  static void vardiyaSistemiSecPenceresi({
    required BuildContext context,
    required UygulamaTemasi tema,
    required String seciliSistemAdi,
    required ValueChanged<VardiyaSistemi> onSistemSecildi,
    required VoidCallback onOzelSistemAc,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: tema.kartRengi,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Vardiya Sistemi Seç',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...hazirSistemler.map(
                (sistem) => ListTile(
                  title: Text(sistem.ad),
                  subtitle: Text(sistem.aciklama),
                  trailing: sistem.ad == seciliSistemAdi
                      ? Icon(Icons.check_circle, color: tema.anaVurgu)
                      : null,
                  onTap: () {
                    onSistemSecildi(sistem);
                    Navigator.pop(ctx);
                  },
                ),
              ),
              const Divider(color: Colors.white12),
              ListTile(
                leading: Icon(Icons.tune, color: tema.anaVurgu),
                title: const Text('Özel Döngü Oluştur'),
                subtitle: const Text(
                    'Gün sayısı ve sırasını kendin belirle (ör. 8 Gece - 8 Gündüz)'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.pop(ctx);
                  onOzelSistemAc();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void ozelDonguOlusturPenceresi({
    required BuildContext context,
    required UygulamaTemasi tema,
    required String Function(VardiyaTipi) vardiyaAdi,
    required Color Function(VardiyaTipi) vardiyaRengi,
    required void Function(String ad, List<VardiyaTipi> dongu, double saat)
        onKaydet,
  }) {
    final adController = TextEditingController(text: 'Özel Vardiya Döngüm');
    final List<VardiyaTipi> secilenDongu = [
      VardiyaTipi.gunduz,
      VardiyaTipi.gunduz,
      VardiyaTipi.gece,
      VardiyaTipi.gece,
      VardiyaTipi.izin,
      VardiyaTipi.izin,
    ];
    double secilenSaat = 12;

    showModalBottomSheet(
      context: context,
      backgroundColor: tema.kartRengi,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Özel Vardiya Döngüsü Oluştur',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: adController,
                  decoration: const InputDecoration(
                    labelText: 'Sistem Adı',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Döngüye Gün Ekle:',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: VardiyaTipi.values.map((tip) {
                    final r = vardiyaRengi(tip);
                    return ActionChip(
                      backgroundColor: r.withAlpha(35),
                      side: BorderSide(color: r),
                      label: Text(
                        '+ ${vardiyaAdi(tip)}',
                        style: TextStyle(
                            color: r,
                            fontWeight: FontWeight.bold,
                            fontSize: 12),
                      ),
                      onPressed: () =>
                          setModalState(() => secilenDongu.add(tip)),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Döngü Sırası (${secilenDongu.length} Gün):',
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                    if (secilenDongu.isNotEmpty)
                      TextButton(
                        onPressed: () =>
                            setModalState(() => secilenDongu.clear()),
                        child: const Text('Temizle'),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                if (secilenDongu.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'Henüz gün eklenmedi. Yukarıdaki butonlarla gün ekleyebilirsin.',
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                  )
                else
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: List.generate(secilenDongu.length, (i) {
                      final tip = secilenDongu[i];
                      final r = vardiyaRengi(tip);
                      return Chip(
                        backgroundColor: r.withAlpha(45),
                        label: Text(
                          '${i + 1}. ${vardiyaAdi(tip)}',
                          style: TextStyle(
                              color: r,
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold),
                        ),
                        deleteIcon: const Icon(Icons.close, size: 15),
                        onDeleted: () =>
                            setModalState(() => secilenDongu.removeAt(i)),
                      );
                    }),
                  ),
                const SizedBox(height: 12),
                Text(
                  'Günlük Çalışma Süresi: ${secilenSaat.toStringAsFixed(secilenSaat.truncateToDouble() == secilenSaat ? 0 : 1)} Saat',
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13),
                ),
                Slider(
                  value: secilenSaat,
                  min: 4,
                  max: 24,
                  divisions: 40,
                  activeColor: tema.anaVurgu,
                  onChanged: (v) => setModalState(() => secilenSaat = v),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: tema.anaVurgu,
                      foregroundColor: Colors.black,
                    ),
                    onPressed: () {
                      if (secilenDongu.isEmpty) return;
                      final sistemAdi = adController.text.trim().isEmpty
                          ? 'Özel Vardiya Döngüsü'
                          : adController.text.trim();
                      onKaydet(sistemAdi, List<VardiyaTipi>.from(secilenDongu),
                          secilenSaat);
                      Navigator.pop(ctx);
                    },
                    child: const Text('Döngüyü Kaydet ve Uygula'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static void gunDuzenlePenceresi({
    required BuildContext context,
    required UygulamaTemasi tema,
    required DateTime tarih,
    required List<String> ayIsimleri,
    required VardiyaTipi hesaplananVardiya,
    required GunDetay? mevcutKayit,
    required String Function(VardiyaTipi) vardiyaAdi,
    required String Function(double) saatFormatla,
    required void Function({
      required VardiyaTipi? manuelVardiya,
      required double fazlaMesaiSaat,
      required String not,
      required String? stickerId,
      required bool kritikDevir,
      required String? degisimKisiNotu,
      String anaOncelik,
    }) onKaydet,
  }) {
    VardiyaTipi? seciliManuel = mevcutKayit?.manuelVardiya;
    double fazlaMesai = mevcutKayit?.fazlaMesaiSaat ?? 0;
    String? seciliStickerId = mevcutKayit?.stickerId;
    bool kritikDevir = mevcutKayit?.kritikDevir ?? false;
    final oncelikController =
        TextEditingController(text: mevcutKayit?.anaOncelik ?? '');
    final notController = TextEditingController(text: mevcutKayit?.not ?? '');
    final degisimController =
        TextEditingController(text: mevcutKayit?.degisimKisiNotu ?? '');

    showModalBottomSheet(
      context: context,
      backgroundColor: tema.kartRengi,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${tarih.day} ${ayIsimleri[tarih.month - 1]} ${tarih.year} - Gün Düzenle',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                const Text('Vardiya Durumu:',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: Text('Otomatik (${vardiyaAdi(hesaplananVardiya)})'),
                      selected: seciliManuel == null,
                      onSelected: (_) =>
                          setModalState(() => seciliManuel = null),
                    ),
                    ...VardiyaTipi.values.map(
                      (tip) => ChoiceChip(
                        label: Text(vardiyaAdi(tip)),
                        selected: seciliManuel == tip,
                        onSelected: (_) =>
                            setModalState(() => seciliManuel = tip),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Text('Gün Etiketi / Sticker:',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Etiket Yok'),
                      selected: seciliStickerId == null,
                      onSelected: (_) =>
                          setModalState(() => seciliStickerId = null),
                    ),
                    ...tumStickerlar.map(
                      (s) => ChoiceChip(
                        avatar: Icon(s.ikon, size: 16, color: s.renk),
                        label: Text(s.ad),
                        selected: seciliStickerId == s.id,
                        onSelected: (_) =>
                            setModalState(() => seciliStickerId = s.id),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'Fazla Mesai: +${saatFormatla(fazlaMesai)} Saat',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final ekSaat in [1.0, 2.0, 4.0, 12.0])
                      ActionChip(
                        backgroundColor: tema.anaVurgu.withAlpha(30),
                        side: BorderSide(color: tema.anaVurgu.withAlpha(110)),
                        label: Text(
                          '+${ekSaat.toStringAsFixed(0)}s',
                          style: TextStyle(
                            color: tema.anaVurgu,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        onPressed: () => setModalState(
                          () => fazlaMesai = (fazlaMesai + ekSaat).clamp(0, 16),
                        ),
                      ),
                    if (fazlaMesai > 0)
                      ActionChip(
                        backgroundColor: Colors.redAccent.withAlpha(25),
                        side: const BorderSide(color: Colors.redAccent),
                        label: const Text(
                          'Sıfırla',
                          style: TextStyle(
                            color: Colors.redAccent,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        onPressed: () => setModalState(() => fazlaMesai = 0),
                      ),
                  ],
                ),
                Slider(
                  value: fazlaMesai.clamp(0, 16),
                  min: 0,
                  max: 16,
                  divisions: 32,
                  activeColor: tema.anaVurgu,
                  onChanged: (val) => setModalState(() => fazlaMesai = val),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: oncelikController,
                  decoration: const InputDecoration(
                    labelText: 'Günün Ana Önceliği (Opsiyonel)',
                    hintText:
                        'Bugün mutlaka tamamlanması gereken 1-2 kritik iş...',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: degisimController,
                  decoration: const InputDecoration(
                    labelText: 'Nöbet Değişimi / Kişi Notu (Opsiyonel)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Kritik Devir Notu'),
                  subtitle: const Text(
                      'Vardiya tesliminde öncelikli dikkat edilmesi gereken durum'),
                  value: kritikDevir,
                  onChanged: (v) => setModalState(() => kritikDevir = v),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: notController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Gün Notu',
                    hintText: 'Vardiya notu, görev detayı veya hatırlatma...',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: tema.anaVurgu,
                      foregroundColor: Colors.black,
                    ),
                    onPressed: () {
                      onKaydet(
                        manuelVardiya: seciliManuel,
                        fazlaMesaiSaat: fazlaMesai,
                        not: notController.text.trim(),
                        stickerId: seciliStickerId,
                        kritikDevir: kritikDevir,
                        degisimKisiNotu: degisimController.text.trim().isEmpty
                            ? null
                            : degisimController.text.trim(),
                        anaOncelik: oncelikController.text.trim(),
                      );
                      Navigator.pop(ctx);
                    },
                    child: const Text('Kaydet'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static void butceKalemiEklePenceresi({
    required BuildContext context,
    required UygulamaTemasi tema,
    required List<HarcamaKategorisi> kategoriler,
    required String Function(double) paraFormatla,
    ButceKalemi? mevcutKalem,
    required void Function({
      required String baslik,
      required double tutar,
      required bool gelirMi,
      required String? kategoriId,
      required bool maasMi,
      required bool sabitDonguMu,
    }) onKaydet,
  }) {
    final baslikController =
        TextEditingController(text: mevcutKalem?.baslik ?? '');
    final tutarController = TextEditingController(
      text: mevcutKalem != null ? mevcutKalem.tutar.toStringAsFixed(0) : '',
    );
    bool gelirMi = mevcutKalem?.gelirMi ?? false;
    bool maasMi = mevcutKalem?.maasMi ?? false;
    bool sabitDonguMu = mevcutKalem?.sabitDonguMu ?? false;
    String? seciliKategoriId = mevcutKalem?.kategoriId ??
        (kategoriler.isNotEmpty ? kategoriler.first.id : null);

    showModalBottomSheet(
      context: context,
      backgroundColor: tema.kartRengi,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mevcutKalem == null
                      ? 'Gelir / Gider Kalemi Ekle'
                      : 'Kalemi Düzenle',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(child: Text('Gider')),
                        selected: !gelirMi,
                        onSelected: (_) => setModalState(() {
                          gelirMi = false;
                          maasMi = false;
                        }),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(child: Text('Gelir')),
                        selected: gelirMi,
                        onSelected: (_) => setModalState(() => gelirMi = true),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: baslikController,
                  decoration: const InputDecoration(
                    labelText: 'Başlık',
                    hintText: 'Örn. Maaş, Kira, Market, Ulaşım...',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: tutarController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Tutar',
                    border: OutlineInputBorder(),
                  ),
                ),
                if (!gelirMi && kategoriler.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text('Kategori:',
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: kategoriler.map((kat) {
                      final limitStr =
                          kat.aylikLimit != null && kat.aylikLimit! > 0
                              ? ' (${paraFormatla(kat.aylikLimit!)})'
                              : '';
                      return ChoiceChip(
                        label: Text('${kat.ad}$limitStr'),
                        selected: seciliKategoriId == kat.id,
                        onSelected: (_) =>
                            setModalState(() => seciliKategoriId = kat.id),
                      );
                    }).toList(),
                  ),
                ],
                if (gelirMi)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Aylık Maaş Geliri'),
                    value: maasMi,
                    onChanged: (v) => setModalState(() => maasMi = v),
                  ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Sabit Döngüye Ekle'),
                  subtitle: const Text(
                      'Her ay otomatik olarak bütçeye yansıtılsın'),
                  value: sabitDonguMu,
                  onChanged: (v) => setModalState(() => sabitDonguMu = v),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: tema.anaVurgu,
                      foregroundColor: Colors.black,
                    ),
                    onPressed: () {
                      final tutar = double.tryParse(
                              tutarController.text.replaceAll(',', '.')) ??
                          0;
                      if (tutar <= 0) return;
                      final baslik = baslikController.text.trim().isEmpty
                          ? (gelirMi ? 'Gelir' : 'Gider')
                          : baslikController.text.trim();
                      onKaydet(
                        baslik: baslik,
                        tutar: tutar,
                        gelirMi: gelirMi,
                        kategoriId: gelirMi ? null : seciliKategoriId,
                        maasMi: gelirMi && maasMi,
                        sabitDonguMu: sabitDonguMu,
                      );
                      Navigator.pop(ctx);
                    },
                    child: const Text('Kaydet'),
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