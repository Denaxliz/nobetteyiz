import 'package:flutter/material.dart';
import '../theme/app_themes.dart';

class SettingsScreen extends StatelessWidget {
  final UygulamaTemasi tema;
  final String aktifTemaId;
  final bool proAktifMi;
  final bool uygulamaKilidiAktifMi;
  final bool biyometrikKilitAktifMi;
  final String? uygulamaPinKodu;
  final ValueChanged<bool>? onUygulamaKilidiDegistir;
  final ValueChanged<bool>? onBiyometrikKilitDegistir;
  final ValueChanged<String?>? onUygulamaPinKaydet;
  final String seciliSistemAdi;
  final DateTime donguBaslangicTarihi;
  final double gunlukVardiyaSaati;
  final double aylikHedefSaat;
  final List<String> ayIsimleri;
  final String paraBirimi;
  final bool tutarlarGizliMi;
  final ValueChanged<bool>? onTutarGizliligiDegistir;
  final bool bildirimAktifMi;
  final TimeOfDay bildirimSaati;
  final bool bildirimSesliMi;
  final String seciliBildirimMuzigi;
  final Map<String, String> bildirimMuzikleri;
  final ValueChanged<UygulamaTemasi> onTemaSec;
  final VoidCallback onSistemSecAc;
  final VoidCallback onDonguBaslangicSec;
  final VoidCallback onVardiyaSaatAyarAc;
  final VoidCallback onAylikHedefSaatAyarAc;
  final VoidCallback onParaBirimiDegistir;
  final ValueChanged<bool> onBildirimAktifDegistir;
  final VoidCallback onBildirimSaatiSec;
  final ValueChanged<bool> onBildirimSesliDegistir;
  final ValueChanged<String> onBildirimMuzigiDegistir;
  final ValueChanged<String> onBildirimMuzigiOnizle;
  final VoidCallback onYedeklemePenceresiAc;

  const SettingsScreen({
    super.key,
    required this.tema,
    required this.aktifTemaId,
    required this.proAktifMi,
    this.uygulamaKilidiAktifMi = false,
    this.biyometrikKilitAktifMi = true,
    this.uygulamaPinKodu,
    this.onUygulamaKilidiDegistir,
    this.onBiyometrikKilitDegistir,
    this.onUygulamaPinKaydet,
    required this.seciliSistemAdi,
    required this.donguBaslangicTarihi,
    required this.gunlukVardiyaSaati,
    required this.aylikHedefSaat,
    required this.ayIsimleri,
    required this.paraBirimi,
    this.tutarlarGizliMi = false,
    this.onTutarGizliligiDegistir,
    required this.bildirimAktifMi,
    required this.bildirimSaati,
    required this.bildirimSesliMi,
    required this.seciliBildirimMuzigi,
    required this.bildirimMuzikleri,
    required this.onTemaSec,
    required this.onSistemSecAc,
    required this.onDonguBaslangicSec,
    required this.onVardiyaSaatAyarAc,
    required this.onAylikHedefSaatAyarAc,
    required this.onParaBirimiDegistir,
    required this.onBildirimAktifDegistir,
    required this.onBildirimSaatiSec,
    required this.onBildirimSesliDegistir,
    required this.onBildirimMuzigiDegistir,
    required this.onBildirimMuzigiOnizle,
    required this.onYedeklemePenceresiAc,
  });

  String _saatStr(double saat) {
    return saat.truncateToDouble() == saat
        ? saat.toStringAsFixed(0)
        : saat.toStringAsFixed(1);
  }

  String _ayAdiGuvenli(int ay) {
    if (ayIsimleri.isEmpty) return '$ay. Ay';
    final idx = (ay - 1).clamp(0, ayIsimleri.length - 1);
    return ayIsimleri[idx];
  }

  Future<void> _pinAyarPenceresiAc(BuildContext context) async {
    if (onUygulamaPinKaydet == null) return;
    final pinCtrl = TextEditingController(text: uygulamaPinKodu ?? '');
    String? hata;

    await showModalBottomSheet<void>(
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
                'Uygulama Parolası / PIN',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text(
                'Biyometrik doğrulama yanında veya yedek olarak kullanılacak 4–8 haneli sayısal parola gir.',
                style: TextStyle(fontSize: 12, color: Colors.white60),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: pinCtrl,
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 8,
                decoration: InputDecoration(
                  labelText: 'PIN Kodu (4-8 Hane)',
                  errorText: hata,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  if (uygulamaPinKodu != null && uygulamaPinKodu!.isNotEmpty)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          onUygulamaPinKaydet!(null);
                          Navigator.pop(ctx);
                        },
                        child: const Text('PIN Kaldır'),
                      ),
                    ),
                  if (uygulamaPinKodu != null && uygulamaPinKodu!.isNotEmpty)
                    const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: tema.anaVurgu,
                        foregroundColor: Colors.black,
                      ),
                      onPressed: () {
                        final temiz = pinCtrl.text.trim();
                        if (!RegExp(r'^\d{4,8}$').hasMatch(temiz)) {
                          setModalState(
                            () => hata = 'Lütfen 4 ile 8 arasında rakam gir.',
                          );
                          return;
                        }
                        onUygulamaPinKaydet!(temiz);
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

    pinCtrl.dispose();
  }

  Widget _temaBolumBasligi(String baslik, String altBilgi) {
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            baslik,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              color: tema.anaVurgu,
            ),
          ),
          Text(
            altBilgi,
            style: const TextStyle(fontSize: 11, color: Colors.white54),
          ),
        ],
      ),
    );
  }

  Widget _temaKartiOlustur(UygulamaTemasi t) {
    final seciliMi = t.id == aktifTemaId;
    final kilitliMi = !t.ucretsizMi && !proAktifMi;

    return Card(
      color: tema.kartRengi,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: seciliMi ? t.anaVurgu : Colors.white12,
          width: seciliMi ? 2 : 1,
        ),
      ),
      child: ListTile(
        onTap: () => onTemaSec(t),
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(radius: 11, backgroundColor: t.anaVurgu),
            const SizedBox(width: 4),
            CircleAvatar(radius: 11, backgroundColor: t.ikincilVurgu),
          ],
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                t.ad,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            if (kilitliMi)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.amber.withAlpha(35),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.lock, size: 11, color: Colors.amberAccent),
                    SizedBox(width: 3),
                    Text(
                      'PRO',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.amberAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        subtitle: Text(
          t.altBaslik,
          style: const TextStyle(fontSize: 11.5, color: Colors.white60),
        ),
        trailing: seciliMi
            ? Icon(Icons.check_circle, color: t.anaVurgu)
            : const Icon(Icons.chevron_right, color: Colors.white38),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final klasikTemalar = tumTemalar
        .where((t) => t.kategori == TemaKategorisi.klasik)
        .toList();
    final taraftarTemalari = tumTemalar
        .where((t) => t.kategori == TemaKategorisi.taraftar)
        .toList();
    final erkekTemalari = tumTemalar
        .where((t) => t.kategori == TemaKategorisi.erkek)
        .toList();
    final kadinTemalari = tumTemalar
        .where((t) => t.kategori == TemaKategorisi.kadin)
        .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Tema Mağazası & Görünüm',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        _temaBolumBasligi('Klasik', 'Ücretsiz'),
        ...klasikTemalar.map(_temaKartiOlustur),
        _temaBolumBasligi('Taraftar Koleksiyonu', 'PRO'),
        ...taraftarTemalari.map(_temaKartiOlustur),
        _temaBolumBasligi('Erkek Koleksiyonu', 'PRO'),
        ...erkekTemalari.map(_temaKartiOlustur),
        _temaBolumBasligi('Kadın Koleksiyonu', 'PRO'),
        ...kadinTemalari.map(_temaKartiOlustur),
        const SizedBox(height: 16),
        const Text(
          'Vardiya ve Çalışma Düzeni',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          '$seciliSistemAdi • ${_saatStr(gunlukVardiyaSaati)}s/nöbet • Hedef: ${_saatStr(aylikHedefSaat)}s/ay',
          style: const TextStyle(fontSize: 11.5, color: Colors.white60),
        ),
        const SizedBox(height: 8),
        Card(
          color: tema.kartRengi,
          child: ListTile(
            leading: Icon(Icons.sync, color: tema.anaVurgu),
            title: const Text('Vardiya Döngüsü'),
            subtitle: Text(seciliSistemAdi),
            trailing: const Icon(Icons.chevron_right),
            onTap: onSistemSecAc,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          color: tema.kartRengi,
          child: ListTile(
            leading: Icon(Icons.calendar_today, color: tema.anaVurgu),
            title: const Text('Döngü Başlangıç Tarihi'),
            subtitle: Text(
              '${donguBaslangicTarihi.day} ${_ayAdiGuvenli(donguBaslangicTarihi.month)} ${donguBaslangicTarihi.year}',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: onDonguBaslangicSec,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          color: tema.kartRengi,
          child: ListTile(
            leading: Icon(Icons.schedule, color: tema.anaVurgu),
            title: const Text('Günlük Vardiya Süresi'),
            subtitle: Text('${_saatStr(gunlukVardiyaSaati)} Saat / Nöbet'),
            trailing: const Icon(Icons.chevron_right),
            onTap: onVardiyaSaatAyarAc,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          color: tema.kartRengi,
          child: ListTile(
            leading: Icon(Icons.track_changes, color: tema.anaVurgu),
            title: const Text('Aylık Hedef Çalışma Saati'),
            subtitle: Text('${_saatStr(aylikHedefSaat)} Saat / Ay'),
            trailing: const Icon(Icons.chevron_right),
            onTap: onAylikHedefSaatAyarAc,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          color: tema.kartRengi,
          child: ListTile(
            leading: Icon(Icons.attach_money, color: tema.anaVurgu),
            title: const Text('Para Birimi'),
            subtitle: Text(paraBirimi),
            trailing: const Icon(Icons.swap_horiz),
            onTap: onParaBirimiDegistir,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Nöbet Hatırlatma & Bildirim',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Card(
          color: tema.kartRengi,
          child: SwitchListTile(
            secondary: Icon(Icons.notifications_active, color: tema.anaVurgu),
            title: const Text('Günlük Nöbet Hatırlatıcısı'),
            subtitle: Text(
              bildirimAktifMi
                  ? 'Aktif • Her gün seçili saatte ertesi günün vardiyasını bildirir'
                  : 'Kapalı • Etkinleştirmek için anahtarı aç',
            ),
            value: bildirimAktifMi,
            onChanged: onBildirimAktifDegistir,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          color: tema.kartRengi,
          child: ListTile(
            leading: Icon(Icons.alarm, color: tema.anaVurgu),
            title: const Text('Hatırlatma Saati'),
            subtitle: Text(
              '${bildirimSaati.hour.toString().padLeft(2, '0')}:${bildirimSaati.minute.toString().padLeft(2, '0')}',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: onBildirimSaatiSec,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          color: tema.kartRengi,
          child: SwitchListTile(
            secondary: Icon(Icons.volume_up, color: tema.anaVurgu),
            title: const Text('Bildirim Sesi'),
            subtitle: const Text('Hatırlatma bildiriminde ses çalsın'),
            value: bildirimSesliMi,
            onChanged: onBildirimSesliDegistir,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          color: tema.kartRengi,
          child: ListTile(
            leading: Icon(Icons.music_note, color: tema.anaVurgu),
            title: const Text('Bildirim Müziği / Tonu'),
            subtitle: Text(
              bildirimMuzikleri[seciliBildirimMuzigi] ?? 'Varsayılan Ton',
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Tonu Önizle',
                  icon: Icon(Icons.play_circle_fill, color: tema.anaVurgu),
                  onPressed: () => onBildirimMuzigiOnizle(seciliBildirimMuzigi),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
            onTap: () {
              showModalBottomSheet(
                context: context,
                backgroundColor: tema.kartRengi,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                builder: (ctx) => SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Padding(
                        padding: EdgeInsets.all(14),
                        child: Text(
                          'Bildirim Müziği Seç',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      ...bildirimMuzikleri.entries.map(
                        (e) => ListTile(
                          title: Text(e.value),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.play_arrow,
                                  color: Colors.white70,
                                ),
                                onPressed: () => onBildirimMuzigiOnizle(e.key),
                              ),
                              if (e.key == seciliBildirimMuzigi)
                                Icon(Icons.check, color: tema.anaVurgu),
                            ],
                          ),
                          onTap: () {
                            onBildirimMuzigiDegistir(e.key);
                            Navigator.pop(ctx);
                          },
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Veri Yedekleme & Güvenlik',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        if (onUygulamaKilidiDegistir != null) ...[
          const SizedBox(height: 8),
          Card(
            color: tema.kartRengi,
            child: SwitchListTile(
              secondary: Icon(Icons.lock_outline, color: tema.anaVurgu),
              title: const Text('Uygulama Kilidi'),
              subtitle: Text(
                uygulamaKilidiAktifMi
                    ? 'Aktif • Açılışta ve arka plandan dönüşte kilitlenir'
                    : 'Kapalı • Parola veya biyometrik doğrulama ekle',
              ),
              value: uygulamaKilidiAktifMi,
              onChanged: (aktif) {
                onUygulamaKilidiDegistir!(aktif);
                if (aktif &&
                    (uygulamaPinKodu == null || uygulamaPinKodu!.isEmpty) &&
                    !biyometrikKilitAktifMi &&
                    onUygulamaPinKaydet != null) {
                  _pinAyarPenceresiAc(context);
                }
              },
            ),
          ),
        ],
        if (onBiyometrikKilitDegistir != null) ...[
          const SizedBox(height: 8),
          Card(
            color: tema.kartRengi,
            child: SwitchListTile(
              secondary: Icon(Icons.fingerprint, color: tema.anaVurgu),
              title: const Text('Parmak İzi / Yüz Tanıma'),
              subtitle: const Text(
                'Destekleyen cihazlarda biyometrik doğrulama kullan',
              ),
              value: biyometrikKilitAktifMi,
              onChanged: onBiyometrikKilitDegistir!,
            ),
          ),
        ],
        if (onUygulamaPinKaydet != null) ...[
          const SizedBox(height: 8),
          Card(
            color: tema.kartRengi,
            child: ListTile(
              leading: Icon(Icons.pin_outlined, color: tema.anaVurgu),
              title: const Text('Uygulama Parolası / PIN'),
              subtitle: Text(
                (uygulamaPinKodu != null && uygulamaPinKodu!.isNotEmpty)
                    ? 'Tanımlı (${uygulamaPinKodu!.length} haneli) • Değiştirmek için dokun'
                    : 'Henüz belirlenmedi • Belirlemek için dokun',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _pinAyarPenceresiAc(context),
            ),
          ),
        ],
        if (onTutarGizliligiDegistir != null) ...[
          const SizedBox(height: 8),
          Card(
            color: tema.kartRengi,
            child: SwitchListTile(
              secondary: Icon(Icons.visibility_off, color: tema.anaVurgu),
              title: const Text('Bütçe & Birikim Tutarlarını Gizle'),
              subtitle: const Text(
                'Ortak alanlarda tutarları •••• olarak maskeler',
              ),
              value: tutarlarGizliMi,
              onChanged: onTutarGizliligiDegistir!,
            ),
          ),
        ],
        const SizedBox(height: 8),
        Card(
          color: tema.kartRengi,
          child: ListTile(
            leading: Icon(Icons.backup_rounded, color: tema.anaVurgu),
            title: const Text('Yedekleme & Geri Yükleme'),
            subtitle: const Text(
              '.json dosyası paylaş/seç, son sağlam yedeğe dön veya metinle aktar',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: onYedeklemePenceresiAc,
          ),
        ),
      ],
    );
  }
}