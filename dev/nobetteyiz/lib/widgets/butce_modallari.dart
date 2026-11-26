import 'package:flutter/material.dart';
import '../models/budget_models.dart';
import '../theme/app_themes.dart';

class ButceModallari {
  static void maasGunuAyarPenceresi({
    required BuildContext context,
    required UygulamaTemasi tema,
    required int? mevcutMaasGunu,
    required ValueChanged<int?> onKaydet,
  }) {
    int? secilenGun = mevcutMaasGunu ?? 15;

    showModalBottomSheet(
      context: context,
      backgroundColor: tema.kartRengi,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (sheetCtx, setModalState) => Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Aylık Maaş Günü',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text('Her ayın $secilenGun. günü'),
              Slider(
                value: (secilenGun ?? 15).toDouble(),
                min: 1,
                max: 28,
                divisions: 27,
                activeColor: tema.anaVurgu,
                onChanged: (v) => setModalState(() => secilenGun = v.round()),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        onKaydet(null);
                        Navigator.pop(ctx);
                      },
                      child: const Text('Temizle'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: tema.anaVurgu,
                        foregroundColor: Colors.black,
                      ),
                      onPressed: () {
                        onKaydet(secilenGun);
                        Navigator.pop(ctx);
                      },
                      child: const Text('Kaydet'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void sabitDonguPenceresi({
    required BuildContext context,
    required UygulamaTemasi tema,
    required List<SabitHarcamaSablonu> sablonlar,
    required String Function(double) paraFormatla,
    required ValueChanged<SabitHarcamaSablonu> onSablonDegistir,
    required ValueChanged<SabitHarcamaSablonu> onSablonEkle,
  }) {
    final baslikCtrl = TextEditingController();
    final tutarCtrl = TextEditingController();
    bool giderMi = true;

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
                  'Sabit Gider Şablonları',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                ...sablonlar.map(
                  (s) => SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(s.baslik),
                    subtitle: Text('-${paraFormatla(s.tutar)}'),
                    value: s.aktifMi,
                    onChanged: (v) {
                      onSablonDegistir(
                        SabitHarcamaSablonu(
                          id: s.id,
                          baslik: s.baslik,
                          tutar: s.tutar,
                          aktifMi: v,
                          kategoriId: s.kategoriId,
                        ),
                      );
                      setModalState(() {});
                    },
                  ),
                ),
                const Divider(color: Colors.white12),
                TextField(
                  controller: baslikCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Yeni Sabit Gider Adı',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: tutarCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Tutar',
                    border: OutlineInputBorder(),
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Aktif Sabit Gider'),
                  value: giderMi,
                  onChanged: (v) => setModalState(() => giderMi = v),
                ),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: tema.anaVurgu,
                      foregroundColor: Colors.black,
                    ),
                    onPressed: () {
                      final t = double.tryParse(
                              tutarCtrl.text.replaceAll(',', '.')) ??
                          0;
                      if (t <= 0 || baslikCtrl.text.trim().isEmpty) return;
                      onSablonEkle(
                        SabitHarcamaSablonu(
                          id: 'sab_${DateTime.now().millisecondsSinceEpoch}',
                          baslik: baslikCtrl.text.trim(),
                          tutar: t,
                          aktifMi: giderMi,
                        ),
                      );
                      Navigator.pop(ctx);
                    },
                    child: const Text('Şablon Ekle'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static void kategoriLimitPenceresi({
    required BuildContext context,
    required UygulamaTemasi tema,
    required List<HarcamaKategorisi> kategoriler,
    required String Function(double) paraFormatla,
    required ValueChanged<HarcamaKategorisi> onKategoriGuncelle,
    required ValueChanged<HarcamaKategorisi> onKategoriEkle,
  }) {
    final adCtrl = TextEditingController();
    final limitCtrl = TextEditingController();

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
                  'Harcama Kategorileri & Aylık Limitler',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                ...kategoriler.map(
                  (kat) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    tileColor: Colors.transparent,
                    title: Text(kat.ad),
                    subtitle: Text(kat.aylikLimit != null && kat.aylikLimit! > 0
                        ? 'Limit: ${paraFormatla(kat.aylikLimit!)}'
                        : 'Limit tanımlanmamış'),
                    trailing: IconButton(
                      icon: const Icon(Icons.edit, size: 18),
                      onPressed: () {
                        final editCtrl = TextEditingController(
                            text: kat.aylikLimit?.toStringAsFixed(0) ?? '');
                        showDialog(
                          context: sheetCtx,
                          builder: (dCtx) => AlertDialog(
                            backgroundColor: tema.kartRengi,
                            title: Text('${kat.ad} Limiti'),
                            content: TextField(
                              controller: editCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                  labelText: 'Aylık Limit (boş = sınırsız)'),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(dCtx),
                                child: const Text('İptal'),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  final val = double.tryParse(
                                      editCtrl.text.replaceAll(',', '.'));
                                  onKategoriGuncelle(
                                    HarcamaKategorisi(
                                      id: kat.id,
                                      ad: kat.ad,
                                      aylikLimit: (val != null && val > 0)
                                          ? val
                                          : null,
                                    ),
                                  );
                                  setModalState(() {});
                                  Navigator.pop(dCtx);
                                },
                                child: const Text('Kaydet'),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const Divider(color: Colors.white12),
                TextField(
                  controller: adCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Yeni Kategori Adı',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: limitCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Aylık Limit (Opsiyonel)',
                    border: OutlineInputBorder(),
                  ),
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
                      final ad = adCtrl.text.trim();
                      if (ad.isEmpty) return;
                      final lim =
                          double.tryParse(limitCtrl.text.replaceAll(',', '.'));
                      onKategoriEkle(
                        HarcamaKategorisi(
                          id: 'kat_${DateTime.now().millisecondsSinceEpoch}',
                          ad: ad,
                          aylikLimit: (lim != null && lim > 0) ? lim : null,
                        ),
                      );
                      Navigator.pop(ctx);
                    },
                    child: const Text('Kategori Ekle'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static void taksitDuzenlePenceresi({
    required BuildContext context,
    required UygulamaTemasi tema,
    OdemeTaksitKalemi? mevcut,
    required ValueChanged<OdemeTaksitKalemi> onKaydet,
  }) {
    final baslikCtrl = TextEditingController(text: mevcut?.baslik ?? '');
    final tutarCtrl = TextEditingController(
        text: mevcut != null ? mevcut.tutar.toStringAsFixed(0) : '');
    final toplamCtrl =
        TextEditingController(text: '${mevcut?.toplamTaksit ?? 6}');
    final odenenCtrl =
        TextEditingController(text: '${mevcut?.odenenTaksit ?? 0}');
    int ayinGunu = mevcut?.ayinGunu ?? 1;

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
                Text(
                  mevcut == null ? 'Taksit / Ödeme Planı Ekle' : 'Planı Düzenle',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: baslikCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Plan Adı',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: tutarCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Aylık Tutar',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: odenenCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Ödenen Taksit',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: toplamCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Toplam Taksit',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text('Ödeme Günü: Her ayın $ayinGunu. günü'),
                Slider(
                  value: ayinGunu.toDouble(),
                  min: 1,
                  max: 28,
                  divisions: 27,
                  activeColor: tema.anaVurgu,
                  onChanged: (v) => setModalState(() => ayinGunu = v.round()),
                ),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: tema.anaVurgu,
                      foregroundColor: Colors.black,
                    ),
                    onPressed: () {
                      final tutar = double.tryParse(
                              tutarCtrl.text.replaceAll(',', '.')) ??
                          0;
                      final toplam =
                          (int.tryParse(toplamCtrl.text) ?? 1).clamp(1, 240);
                      final odenen =
                          (int.tryParse(odenenCtrl.text) ?? 0).clamp(0, toplam);
                      if (tutar <= 0) return;
                      final baslik = baslikCtrl.text.trim().isEmpty
                          ? 'Taksit Planı'
                          : baslikCtrl.text.trim();
                      onKaydet(
                        OdemeTaksitKalemi(
                          id: mevcut?.id ??
                              'tak_${DateTime.now().millisecondsSinceEpoch}',
                          baslik: baslik,
                          tutar: tutar,
                          toplamTaksit: toplam,
                          odenenTaksit: odenen,
                          ayinGunu: ayinGunu,
                        ),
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

  static void birikimKalemiEklePenceresi({
    required BuildContext context,
    required UygulamaTemasi tema,
    required ValueChanged<BirikimVarlikKalemi> onKaydet,
  }) {
    final adCtrl = TextEditingController();
    final tutarCtrl = TextEditingController();
    final katkiCtrl = TextEditingController();
    final notCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      backgroundColor: tema.kartRengi,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Yeni Birikim / Varlık Satırı Ekle',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: adCtrl,
                decoration: const InputDecoration(
                  labelText: 'Varlık Adı (Örn. Altın, Döviz, Gümüş)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: tutarCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Yedek / Manuel Tutar (Opsiyonel)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: katkiCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Aylık Düzenli Katkı (Opsiyonel)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: notCtrl,
                decoration: const InputDecoration(
                  labelText: 'Miktar Notu (Örn. 10 gr altın, 100 dolar)',
                  border: OutlineInputBorder(),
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
                    final ad = adCtrl.text.trim();
                    if (ad.isEmpty) return;
                    final tutar =
                        double.tryParse(tutarCtrl.text.replaceAll(',', '.')) ??
                            0;
                    final katki =
                        double.tryParse(katkiCtrl.text.replaceAll(',', '.')) ??
                            0;
                    onKaydet(
                      BirikimVarlikKalemi(
                        id: 'bir_${DateTime.now().millisecondsSinceEpoch}',
                        ad: ad,
                        guncelTutar: tutar,
                        aylikKatki: katki,
                        miktarNotu: notCtrl.text.trim(),
                      ),
                    );
                    Navigator.pop(ctx);
                  },
                  child: const Text('Satır Ekle'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void birikimKalemiDuzenlePenceresi({
    required BuildContext context,
    required UygulamaTemasi tema,
    required BirikimVarlikKalemi kalem,
    required ValueChanged<BirikimVarlikKalemi> onKaydet,
  }) {
    final tutarCtrl =
        TextEditingController(text: kalem.guncelTutar.toStringAsFixed(0));
    final katkiCtrl =
        TextEditingController(text: kalem.aylikKatki.toStringAsFixed(0));
    final notCtrl = TextEditingController(text: kalem.miktarNotu);

    showModalBottomSheet(
      context: context,
      backgroundColor: tema.kartRengi,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${kalem.ad} - Güncelle',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: notCtrl,
                decoration: const InputDecoration(
                  labelText: 'Miktar Notu (Örn. 10 gr altın, 100 dolar)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: tutarCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Yedek / Manuel Tutar',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: katkiCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Aylık Katkı',
                  border: OutlineInputBorder(),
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
                    final guncel =
                        double.tryParse(tutarCtrl.text.replaceAll(',', '.')) ??
                            0;
                    final katki =
                        double.tryParse(katkiCtrl.text.replaceAll(',', '.')) ??
                            0;
                    onKaydet(
                      BirikimVarlikKalemi(
                        id: kalem.id,
                        ad: kalem.ad,
                        guncelTutar: guncel,
                        aylikKatki: katki,
                        miktarNotu: notCtrl.text.trim(),
                      ),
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
    );
  }
}