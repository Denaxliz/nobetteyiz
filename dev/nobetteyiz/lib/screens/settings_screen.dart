import 'package:flutter/material.dart';
import '../theme/app_themes.dart';

class SettingsScreen extends StatefulWidget {
  final UygulamaTemasi tema;
  final String aktifTemaId;
  final int manuelMesaiRenkArgb;
  final ValueChanged<int>? onManuelMesaiRengiSec;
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
    this.manuelMesaiRenkArgb = varsayilanManuelMesaiRenkArgb,
    this.onManuelMesaiRengiSec,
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

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late final PageController _pageController;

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
    super.dispose();
  }

  String _saatStr(double saat) {
    return saat.truncateToDouble() == saat
        ? saat.toStringAsFixed(0)
        : saat.toStringAsFixed(1);
  }

  String _ayAdiKisa(int ay) {
    if (widget.ayIsimleri.isEmpty) return '$ay';
    final idx = (ay - 1).clamp(0, widget.ayIsimleri.length - 1);
    final ad = widget.ayIsimleri[idx];
    return ad.length > 3 ? ad.substring(0, 3) : ad;
  }

  Future<void> _pinAyarPenceresiAc(BuildContext context) async {
    if (widget.onUygulamaPinKaydet == null) return;
    final pinCtrl = TextEditingController(text: widget.uygulamaPinKodu ?? '');
    String? hata;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: widget.tema.kartRengi,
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
                'Biyometrik doğrulama yanında veya yedek olarak 4–8 haneli sayısal parola gir.',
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
                  if (widget.uygulamaPinKodu != null &&
                      widget.uygulamaPinKodu!.isNotEmpty)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          widget.onUygulamaPinKaydet!(null);
                          Navigator.pop(ctx);
                        },
                        child: const Text('PIN Kaldır'),
                      ),
                    ),
                  if (widget.uygulamaPinKodu != null &&
                      widget.uygulamaPinKodu!.isNotEmpty)
                    const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: widget.tema.anaVurgu,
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
                        widget.onUygulamaPinKaydet!(temiz);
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

  void _bildirimTonuSeciciAc(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: widget.tema.kartRengi,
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
                'Bildirim Tonu Seç',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
            const Divider(height: 1, color: Colors.white12),
            ...widget.bildirimMuzikleri.entries.map(
              (e) => ListTile(
                dense: true,
                title: Text(e.value, style: const TextStyle(fontSize: 13.5)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.play_arrow_rounded, size: 20),
                      tooltip: 'Önizle',
                      onPressed: () => widget.onBildirimMuzigiOnizle(e.key),
                    ),
                    if (e.key == widget.seciliBildirimMuzigi)
                      Icon(Icons.check_rounded,
                          size: 18, color: widget.tema.anaVurgu),
                  ],
                ),
                onTap: () {
                  widget.onBildirimMuzigiDegistir(e.key);
                  Navigator.pop(ctx);
                },
              ),
            ),
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }

  Widget _temaKisaChip(UygulamaTemasi t) {
    final seciliMi = t.id == widget.aktifTemaId;
    final kilitliMi = !t.ucretsizMi && !widget.proAktifMi;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => widget.onTemaSec(t),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: widget.tema.kartDekorasyonu(
          radius: UygulamaTemasiYuzey.chipRadius,
          secili: seciliMi,
          parlama: seciliMi,
        ),
        child: Row(
          children: [
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: t.anaVurgu,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: t.ikincilVurgu,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                t.ad,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 4),
            if (seciliMi)
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: widget.tema.anaVurgu,
                  shape: BoxShape.circle,
                ),
              )
            else if (kilitliMi)
              const Icon(Icons.lock_outline, size: 13, color: Colors.white38),
          ],
        ),
      ),
    );
  }

  Widget _temaGrup(String baslik, List<UygulamaTemasi> temalar) {
    if (temalar.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 6, left: 2),
          child: Text(
            baslik,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: widget.tema.anaVurgu.withValues(alpha: 0.9),
              letterSpacing: 0.2,
            ),
          ),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: temalar.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            mainAxisExtent: 44,
          ),
          itemBuilder: (_, idx) => _temaKisaChip(temalar[idx]),
        ),
      ],
    );
  }

  Widget _manuelMesaiRenkSecici() {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(12),
      decoration: widget.tema.kartDekorasyonu(
        radius: UygulamaTemasiYuzey.inputRadius,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Manuel Mesai Rengi',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: widget.tema.anaVurgu,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'Fazla mesai veya not eklenen günlerin takvim zemini',
            style: TextStyle(fontSize: 11, color: Colors.white60),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: manuelMesaiRenkSecenekleri.map((renk) {
              final argb = renk.toARGB32();
              final secili = argb == widget.manuelMesaiRenkArgb;
              return GestureDetector(
                onTap: () => widget.onManuelMesaiRengiSec?.call(argb),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: renk.withValues(alpha: 0.85),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: secili ? Colors.white : Colors.white24,
                      width: secili ? 2 : 1,
                    ),
                    boxShadow: secili
                        ? [
                            BoxShadow(
                              color: renk.withValues(alpha: 0.45),
                              blurRadius: 10,
                            ),
                          ]
                        : null,
                  ),
                  child: secili
                      ? const Icon(Icons.check_rounded,
                          size: 16, color: Colors.white)
                      : null,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
  Widget _temaSekmesi() {
    final klasik =
        tumTemalar.where((t) => t.kategori == TemaKategorisi.klasik).toList();
    final taraftar =
        tumTemalar.where((t) => t.kategori == TemaKategorisi.taraftar).toList();
    final erkek =
        tumTemalar.where((t) => t.kategori == TemaKategorisi.erkek).toList();
    final kadin =
        tumTemalar.where((t) => t.kategori == TemaKategorisi.kadin).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
      children: [
        _temaGrup('Klasik', klasik),
        _temaGrup('Taraftar', taraftar),
        _temaGrup('Erkek', erkek),
        _temaGrup('Kadın', kadin),
        _manuelMesaiRenkSecici(),
      ],
    );
  }

  Widget _kompaktAyarKarti({
    required IconData icon,
    required String baslik,
    required String altSatir,
    VoidCallback? onTap,
    Widget? sagEk,
    bool vurguAktif = false,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(11),
        decoration: widget.tema.kartDekorasyonu(
          radius: UygulamaTemasiYuzey.inputRadius,
          secili: vurguAktif,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: widget.tema.anaVurgu),
                const Spacer(),
                ?sagEk,
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  baslik,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  altSatir,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.white60,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _vardiyaSekmesi() {
    final t = widget.donguBaslangicTarihi;
    final basStr = '${t.day} ${_ayAdiKisa(t.month)} ${t.year}';

    final kartlar = <Widget>[
      _kompaktAyarKarti(
        icon: Icons.repeat_rounded,
        baslik: 'Vardiya Sistemi',
        altSatir: widget.seciliSistemAdi,
        onTap: widget.onSistemSecAc,
      ),
      _kompaktAyarKarti(
        icon: Icons.event_available_rounded,
        baslik: 'Döngü Başlangıcı',
        altSatir: basStr,
        onTap: widget.onDonguBaslangicSec,
      ),
      _kompaktAyarKarti(
        icon: Icons.schedule_rounded,
        baslik: 'Günlük Süre',
        altSatir: '${_saatStr(widget.gunlukVardiyaSaati)} saat / nöbet',
        onTap: widget.onVardiyaSaatAyarAc,
      ),
      _kompaktAyarKarti(
        icon: Icons.track_changes_rounded,
        baslik: 'Aylık Hedef',
        altSatir: '${_saatStr(widget.aylikHedefSaat)} saat',
        onTap: widget.onAylikHedefSaatAyarAc,
      ),
      _kompaktAyarKarti(
        icon: Icons.currency_exchange_rounded,
        baslik: 'Para Birimi',
        altSatir: widget.paraBirimi,
        onTap: widget.onParaBirimiDegistir,
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
      children: [
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.55,
          children: kartlar,
        ),
      ],
    );
  }

  Widget _tekSatirKutu({
    required IconData icon,
    required String baslik,
    String? deger,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: widget.tema.kartDekorasyonu(
        radius: UygulamaTemasiYuzey.inputRadius,
      ),
      child: Material(
        color: Colors.transparent,
        child: ListTile(
          dense: true,
          minLeadingWidth: 24,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(UygulamaTemasiYuzey.inputRadius),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          leading: Icon(icon, size: 19, color: widget.tema.anaVurgu),
          title: Text(
            baslik,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
          trailing: trailing ??
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (deger != null)
                    Flexible(
                      child: Text(
                        deger,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:
                            const TextStyle(fontSize: 12, color: Colors.white60),
                      ),
                    ),
                  const SizedBox(width: 4),
                  const Icon(Icons.chevron_right_rounded,
                      size: 18, color: Colors.white38),
                ],
              ),
          onTap: onTap,
        ),
      ),
    );
  }

  Widget _bildirimVeYedekSekmesi() {
    final saatStr =
        '${widget.bildirimSaati.hour.toString().padLeft(2, '0')}:${widget.bildirimSaati.minute.toString().padLeft(2, '0')}';
    final tonAdi =
        widget.bildirimMuzikleri[widget.seciliBildirimMuzigi] ?? 'Varsayılan';

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
      children: [
        _tekSatirKutu(
          icon: Icons.notifications_active_outlined,
          baslik: 'Günlük Hatırlatıcı',
          trailing: Switch(
            value: widget.bildirimAktifMi,
            onChanged: widget.onBildirimAktifDegistir,
          ),
          onTap: () => widget.onBildirimAktifDegistir(!widget.bildirimAktifMi),
        ),
        _tekSatirKutu(
          icon: Icons.access_time_rounded,
          baslik: 'Bildirim Saati',
          deger: saatStr,
          onTap: widget.onBildirimSaatiSec,
        ),
        _tekSatirKutu(
          icon: Icons.volume_up_outlined,
          baslik: 'Bildirim Sesi',
          trailing: Switch(
            value: widget.bildirimSesliMi,
            onChanged: widget.onBildirimSesliDegistir,
          ),
          onTap: () => widget.onBildirimSesliDegistir(!widget.bildirimSesliMi),
        ),
        _tekSatirKutu(
          icon: Icons.music_note_outlined,
          baslik: 'Bildirim Tonu',
          deger: tonAdi,
          onTap: () => _bildirimTonuSeciciAc(context),
        ),
        const SizedBox(height: 8),
        _tekSatirKutu(
          icon: Icons.backup_outlined,
          baslik: 'JSON Yedekle / Geri Yükle',
          deger: 'Aktar',
          onTap: widget.onYedeklemePenceresiAc,
        ),
      ],
    );
  }

  Widget _guvenlikSekmesi() {
    final pinVar =
        widget.uygulamaPinKodu != null && widget.uygulamaPinKodu!.isNotEmpty;

    final kartlar = <Widget>[
      if (widget.onUygulamaKilidiDegistir != null)
        _kompaktAyarKarti(
          icon: Icons.lock_outline_rounded,
          baslik: 'Uygulama Kilidi',
          altSatir: widget.uygulamaKilidiAktifMi ? 'Aktif (30 sn)' : 'Kapalı',
          vurguAktif: widget.uygulamaKilidiAktifMi,
          sagEk: SizedBox(
            height: 22,
            child: Switch(
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              value: widget.uygulamaKilidiAktifMi,
              onChanged: (aktif) {
                widget.onUygulamaKilidiDegistir!(aktif);
                if (aktif &&
                    !pinVar &&
                    !widget.biyometrikKilitAktifMi &&
                    widget.onUygulamaPinKaydet != null) {
                  _pinAyarPenceresiAc(context);
                }
              },
            ),
          ),
          onTap: () {
            final yeni = !widget.uygulamaKilidiAktifMi;
            widget.onUygulamaKilidiDegistir!(yeni);
            if (yeni &&
                !pinVar &&
                !widget.biyometrikKilitAktifMi &&
                widget.onUygulamaPinKaydet != null) {
              _pinAyarPenceresiAc(context);
            }
          },
        ),
      if (widget.onBiyometrikKilitDegistir != null)
        _kompaktAyarKarti(
          icon: Icons.fingerprint_rounded,
          baslik: 'Biyometrik',
          altSatir: widget.biyometrikKilitAktifMi ? 'Aktif' : 'Kapalı',
          vurguAktif: widget.biyometrikKilitAktifMi,
          sagEk: SizedBox(
            height: 22,
            child: Switch(
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              value: widget.biyometrikKilitAktifMi,
              onChanged: widget.onBiyometrikKilitDegistir!,
            ),
          ),
          onTap: () =>
              widget.onBiyometrikKilitDegistir!(!widget.biyometrikKilitAktifMi),
        ),
      if (widget.onUygulamaPinKaydet != null)
        _kompaktAyarKarti(
          icon: Icons.pin_outlined,
          baslik: 'PIN / Parola',
          altSatir: pinVar
              ? '${widget.uygulamaPinKodu!.length} haneli tanımlı'
              : 'Belirlenmedi',
          vurguAktif: pinVar,
          onTap: () => _pinAyarPenceresiAc(context),
        ),
      if (widget.onTutarGizliligiDegistir != null)
        _kompaktAyarKarti(
          icon: Icons.visibility_off_outlined,
          baslik: 'Tutar Gizle',
          altSatir: widget.tutarlarGizliMi ? 'Maskeli (••••)' : 'Görünür',
          vurguAktif: widget.tutarlarGizliMi,
          sagEk: SizedBox(
            height: 22,
            child: Switch(
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              value: widget.tutarlarGizliMi,
              onChanged: widget.onTutarGizliligiDegistir!,
            ),
          ),
          onTap: () => widget.onTutarGizliligiDegistir!(!widget.tutarlarGizliMi),
        ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
      children: [
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.55,
          children: kartlar,
        ),
        const SizedBox(height: 12),
        Text(
          'Kısa arka plan geçişlerinde ve ekran görüntüsünde kilit hemen tetiklenmez (30 sn bekleme).',
          style: const TextStyle(fontSize: 11.5, color: Colors.white54),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: widget.tema.arkaPlan,
          child: TabBar(
            controller: _tabController,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            dividerColor: Colors.white12,
            indicatorColor: widget.tema.anaVurgu,
            indicatorWeight: 2,
            indicatorSize: TabBarIndicatorSize.label,
            labelColor: widget.tema.anaVurgu,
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
              Tab(text: 'Tema'),
              Tab(text: 'Vardiya'),
              Tab(text: 'Bildirim & Yedek'),
              Tab(text: 'Güvenlik'),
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
              _temaSekmesi(),
              _vardiyaSekmesi(),
              _bildirimVeYedekSekmesi(),
              _guvenlikSekmesi(),
            ],
          ),
        ),
      ],
    );
  }
}