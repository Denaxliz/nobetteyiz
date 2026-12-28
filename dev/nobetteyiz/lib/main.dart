import 'dart:io';
import 'dart:ui' show ImageByteFormat;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'models/budget_models.dart';
import 'models/shift_models.dart';
import 'screens/budget_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/overtime_notes_screen.dart';
import 'screens/settings_screen.dart';
import 'services/bildirim_servisi.dart';
import 'services/depo_servisi.dart';
import 'services/kur_servisi.dart';
import 'services/vardiya_servisi.dart';
import 'theme/app_themes.dart';
import 'widgets/butce_modallari.dart';
import 'widgets/common_modals.dart';
import 'widgets/profil_ve_izin_modallari.dart';
import 'widgets/uygulama_kilit_ekrani.dart';

final FlutterLocalNotificationsPlugin bildirimEklentisi =
    FlutterLocalNotificationsPlugin();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();
  try {
    tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));
  } catch (_) {}

  if (!kIsWeb) {
    const androidAyar = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initAyar = InitializationSettings(android: androidAyar);
    await bildirimEklentisi.initialize(settings: initAyar);
  }

  runApp(const NobetteyizApp());
}

class NobetteyizApp extends StatefulWidget {
  const NobetteyizApp({super.key});

  @override
  State<NobetteyizApp> createState() => _NobetteyizAppState();
}

class _NobetteyizAppState extends State<NobetteyizApp>
    with WidgetsBindingObserver {
  static const List<String> _ayIsimleri = [
    'Ocak',
    'Şubat',
    'Mart',
    'Nisan',
    'Mayıs',
    'Haziran',
    'Temmuz',
    'Ağustos',
    'Eylül',
    'Ekim',
    'Kasım',
    'Aralık',
  ];

  static const List<String> _gunKisaltmalari = [
    'Pzt',
    'Sal',
    'Çar',
    'Per',
    'Cum',
    'Cmt',
    'Paz',
  ];

  static const Map<String, String> _bildirimMuzikleri = {
    'default': 'Varsayılan Sistem Tonu',
    'nobet_zil': 'Nöbet Zili / Sabah',
    'uyari_ton': 'Sakin Hatırlatma Tonu',
    'dijital_bip': 'Dijital Vardiya Sinyali',
  };

  static const String _varsayilanSistemAdi = '8 Gece - 8 Gündüz';
  static final List<VardiyaTipi> _varsayilanDongu = [
    ...List.filled(8, VardiyaTipi.gece),
    ...List.filled(8, VardiyaTipi.gunduz),
  ];
  static final DateTime _varsayilanDonguBaslangici = DateTime(2026, 1, 1);

  final GlobalKey _takvimPaylasimKey = GlobalKey();
  final GlobalKey<ScaffoldMessengerState> _scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();
  final ImagePicker _resimSecici = ImagePicker();

  int _seciliSekme = 0;
  String _aktifTemaId = 'gece_vardiyasi';
  int _manuelMesaiRenkArgb = varsayilanManuelMesaiRenkArgb;
  bool _proAktifMi = false;
  bool _uygulamaKilidiAktifMi = false;
  bool _biyometrikKilitAktifMi = true;
  String? _uygulamaPinKodu;
  bool _uygulamaKilitliMi = false;
  DateTime? _arkaPlanZamani;
  static const Duration _kilitBeklemeSuresi = Duration(seconds: 30);
  bool _tutarlarGizliMi = false;
  String? _sonSaglamYedekTarihi;

  String _seciliSistemAdi = _varsayilanSistemAdi;
  List<VardiyaTipi> _aktifDongu = List<VardiyaTipi>.from(_varsayilanDongu);
  DateTime _donguBaslangicTarihi = _varsayilanDonguBaslangici;
  double _gunlukVardiyaSaati = 12;
  double _aylikHedefSaat = 180;
  double _fazlaMesaiCarpani = 1.5;
  double _bazUcret = 0;
  int _yillikIzinHakki = 14;
  String _paraBirimi = '₺';

  KurDurumu _kurDurumu = KurServisi.baslangicDurumu();

  DateTime _gorunenAy = DateTime(2026, 11, 1);
  DateTime _seciliGun = DateTime(2026, 11, 25);

  String _oyuncuAdi = 'Çalışan';
  String? _profilResmiYolu;
  DateTime? _dogumTarihi;
  DateTime? _iseGirisTarihi;
  DateTime? _hedefEmeklilikTarihi;
  int _mevcutPrimGunu = 0;
  int _hedefPrimGunu = 7200;

  bool _bildirimAktifMi = false;
  TimeOfDay _bildirimSaati = const TimeOfDay(hour: 21, minute: 0);
  bool _bildirimSesliMi = true;
  String _seciliBildirimMuzigi = 'default';

  int? _maasGunu;
  final Map<String, GunDetay> _gunKayitlari = {};
  final List<IzinGorevi> _izinGorevleri = [];
  final List<EvIhtiyacKalemi> _evIhtiyaclari = [];
  final List<ButceKalemi> _butceKalemleri = [];
  final List<SabitHarcamaSablonu> _sabitHarcamaSablonlari = [];
  final List<HarcamaKategorisi> _harcamaKategorileri =
      List<HarcamaKategorisi>.from(varsayilanHarcamaKategorileri);
  final List<OdemeTaksitKalemi> _odemeTaksitKalemleri = [];
  final List<BirikimVarlikKalemi> _birikimVarlikKalemleri =
      varsayilanBirikimKalemleri.map((v) => v.copyWith()).toList();

  UygulamaTemasi get _aktifTema {
    for (final t in tumTemalar) {
      if (t.id == _aktifTemaId) return t;
    }
    return tumTemalar.first;
  }

  UygulamaVeriPaketi _mevcutVeriPaketi() => UygulamaVeriPaketi(
        aktifTemaId: _aktifTemaId,
        manuelMesaiRenkArgb: _manuelMesaiRenkArgb,
        proAktifMi: _proAktifMi,
        uygulamaKilidiAktifMi: _uygulamaKilidiAktifMi,
        biyometrikKilitAktifMi: _biyometrikKilitAktifMi,
        uygulamaPinKodu: _uygulamaPinKodu,
        seciliSistemAdi: _seciliSistemAdi,
        aktifDongu: _aktifDongu,
        donguBaslangicTarihi: _donguBaslangicTarihi,
        gunlukVardiyaSaati: _gunlukVardiyaSaati,
        aylikHedefSaat: _aylikHedefSaat,
        fazlaMesaiCarpani: _fazlaMesaiCarpani,
        bazUcret: _bazUcret,
        yillikIzinHakki: _yillikIzinHakki,
        paraBirimi: _paraBirimi,
        kurDurumu: _kurDurumu,
        oyuncuAdi: _oyuncuAdi,
        profilResmiYolu: _profilResmiYolu,
        dogumTarihi: _dogumTarihi,
        iseGirisTarihi: _iseGirisTarihi,
        hedefEmeklilikTarihi: _hedefEmeklilikTarihi,
        mevcutPrimGunu: _mevcutPrimGunu,
        hedefPrimGunu: _hedefPrimGunu,
        bildirimAktifMi: _bildirimAktifMi,
        bildirimSaati: _bildirimSaati,
        bildirimSesliMi: _bildirimSesliMi,
        seciliBildirimMuzigi: _seciliBildirimMuzigi,
        maasGunu: _maasGunu,
        gunKayitlari: _gunKayitlari,
        izinGorevleri: _izinGorevleri,
        evIhtiyaclari: _evIhtiyaclari,
        butceKalemleri: _butceKalemleri,
        sabitHarcamaSablonlari: _sabitHarcamaSablonlari,
        harcamaKategorileri: _harcamaKategorileri,
        odemeTaksitKalemleri: _odemeTaksitKalemleri,
        birikimVarlikKalemleri: _birikimVarlikKalemleri,
      );

  void _paketUygula(UygulamaVeriPaketi p) {
    setState(() {
      _aktifTemaId = p.aktifTemaId;
      _manuelMesaiRenkArgb = p.manuelMesaiRenkArgb;
      _proAktifMi = p.proAktifMi;
      _uygulamaKilidiAktifMi = p.uygulamaKilidiAktifMi;
      _biyometrikKilitAktifMi = p.biyometrikKilitAktifMi;
      _uygulamaPinKodu = p.uygulamaPinKodu;
      _uygulamaKilitliMi = p.uygulamaKilidiAktifMi &&
          ((p.uygulamaPinKodu != null && p.uygulamaPinKodu!.isNotEmpty) ||
              p.biyometrikKilitAktifMi);
      _seciliSistemAdi = p.seciliSistemAdi;
      _aktifDongu = List<VardiyaTipi>.from(p.aktifDongu);
      _donguBaslangicTarihi = p.donguBaslangicTarihi;
      _gunlukVardiyaSaati = p.gunlukVardiyaSaati;
      _aylikHedefSaat = p.aylikHedefSaat;
      _fazlaMesaiCarpani = p.fazlaMesaiCarpani;
      _bazUcret = p.bazUcret;
      _yillikIzinHakki = p.yillikIzinHakki;
      _paraBirimi = p.paraBirimi;
      _kurDurumu = p.kurDurumu;
      _oyuncuAdi = p.oyuncuAdi;
      _profilResmiYolu = p.profilResmiYolu;
      _dogumTarihi = p.dogumTarihi;
      _iseGirisTarihi = p.iseGirisTarihi;
      _hedefEmeklilikTarihi = p.hedefEmeklilikTarihi;
      _mevcutPrimGunu = p.mevcutPrimGunu;
      _hedefPrimGunu = p.hedefPrimGunu;
      _bildirimAktifMi = p.bildirimAktifMi;
      _bildirimSaati = p.bildirimSaati;
      _bildirimSesliMi = p.bildirimSesliMi;
      _seciliBildirimMuzigi = p.seciliBildirimMuzigi;
      _maasGunu = p.maasGunu;
      _gunKayitlari
        ..clear()
        ..addAll(p.gunKayitlari);
      _izinGorevleri
        ..clear()
        ..addAll(p.izinGorevleri);
      _evIhtiyaclari
        ..clear()
        ..addAll(p.evIhtiyaclari);
      _butceKalemleri
        ..clear()
        ..addAll(p.butceKalemleri);
      _sabitHarcamaSablonlari
        ..clear()
        ..addAll(p.sabitHarcamaSablonlari);
      _harcamaKategorileri
        ..clear()
        ..addAll(p.harcamaKategorileri);
      _odemeTaksitKalemleri
        ..clear()
        ..addAll(p.odemeTaksitKalemleri);
      _birikimVarlikKalemleri
        ..clear()
        ..addAll(p.birikimVarlikKalemleri);
    });
  }

  Future<void> _sonSaglamYedekBilgisiniYenile() async {
    final tarih = await DepoServisi.sonSaglamYedekTarihiGetir();
    if (!mounted) return;
    setState(() => _sonSaglamYedekTarihi = tarih);
  }

  Future<void> _verileriYukle() async {
    final paket = await DepoServisi.verileriYukle(
      mevcutKurDurumu: _kurDurumu,
      varsayilanSistemAdi: _varsayilanSistemAdi,
      varsayilanDongu: _varsayilanDongu,
      varsayilanDonguBaslangici: _varsayilanDonguBaslangici,
      varsayilanKategoriler: varsayilanHarcamaKategorileri,
      varsayilanBirikimler: varsayilanBirikimKalemleri,
    );
    if (!mounted) return;
    _paketUygula(paket);
    await _sonSaglamYedekBilgisiniYenile();
    await _verileriKaydet();
    await _bildirimSenkronla();
  }

  Future<void> _verileriKaydet() => DepoServisi.verileriKaydet(_mevcutVeriPaketi());

  Future<void> _kurlariGuncelle({bool bildirimGoster = false}) async {
    final guncel = await KurServisi.internettenGuncelle(_kurDurumu);
    if (!mounted) return;

    if (guncel != null) {
      setState(() => _kurDurumu = guncel);
      if (bildirimGoster) {
        _mesajGoster(
          'Güncel kur ve altın fiyatları yenilendi (${guncel.guncellemeZamani ?? ''}).',
        );
      }
    } else if (bildirimGoster) {
      _mesajGoster('Kur verisi çekilemedi; kayıtlı son kurlar kullanılıyor.');
    }
  }

  Future<void> _bildirimSenkronla() => BildirimServisi.planlaVeyaIptal(
        eklenti: bildirimEklentisi,
        aktifMi: _bildirimAktifMi,
        saat: _bildirimSaati,
        sesliMi: _bildirimSesliMi,
        tonKey: _seciliBildirimMuzigi,
        ayIsimleri: _ayIsimleri,
        yarinVardiyaAdiGetir: (d) => VardiyaServisi.vardiyaAdi(_vardiyaHesapla(d)),
        yarinNotuGetir: (d) => _gunKayitlari[_gunAnahtari(d)]?.not,
        yarinTatilAdiGetir: (d) => VardiyaServisi.resmiTatilKontrol(d)?.ad,
        yarinUyariGetir: (d) {
          final geceSerisi = _ardisikGeceSayisi(d);
          if (geceSerisi >= 3) return '$geceSerisi. art arda gece vardiyası';
          if (_dinlenmeUyarisiVarMi(d)) return 'Gece -> Gündüz geçişi uyarısı';
          return null;
        },
      );

  String _gunAnahtari(DateTime t) =>
      '${t.year.toString().padLeft(4, '0')}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';

  DateTime _anahtardanTarih(String key) {
    final p = key.split('-');
    if (p.length != 3) return DateTime.now();
    return DateTime(
      int.tryParse(p[0]) ?? DateTime.now().year,
      int.tryParse(p[1]) ?? DateTime.now().month,
      int.tryParse(p[2]) ?? DateTime.now().day,
    );
  }

  VardiyaTipi _vardiyaHesapla(DateTime tarih) => VardiyaServisi.vardiyaHesapla(
        tarih: tarih,
        aktifDongu: _aktifDongu,
        donguBaslangicTarihi: _donguBaslangicTarihi,
        gunKaydi: _gunKayitlari[_gunAnahtari(tarih)],
      );

  bool _dinlenmeUyarisiVarMi(DateTime t) => VardiyaServisi.dinlenmeUyarisiVarMi(
        tarih: t,
        vardiyaGetir: _vardiyaHesapla,
      );

  int _ardisikGeceSayisi(DateTime t) => VardiyaServisi.ardisikGeceSayisi(
        tarih: t,
        vardiyaGetir: _vardiyaHesapla,
      );

  String _paraFormatla(double tutar) =>
      VardiyaServisi.paraFormatla(tutar, _paraBirimi);

  int _kullanilanYillikIzinSayisi(int yil) {
    int sayac = 0;
    _gunKayitlari.forEach((key, det) {
      if (det.manuelVardiya == VardiyaTipi.izin &&
          _anahtardanTarih(key).year == yil) {
        sayac++;
      }
    });
    return sayac;
  }

  double _aylikMesaiKazanciGetir(int yil, int ay) {
    if (_bazUcret <= 0) return 0.0;
    double toplamSaat = 0.0;
    _gunKayitlari.forEach((key, det) {
      if (det.fazlaMesaiSaat > 0) {
        final d = _anahtardanTarih(key);
        if (d.year == yil && d.month == ay) toplamSaat += det.fazlaMesaiSaat;
      }
    });
    return toplamSaat * _bazUcret * _fazlaMesaiCarpani;
  }

  int get _seviye =>
      (1 + (_gunKayitlari.values.where((k) => !k.bosMu).length ~/ 5)).clamp(1, 99);

  String get _unvan {
    if (_seviye >= 25) return 'Baş Vardiya Uzmanı';
    if (_seviye >= 15) return 'Kıdemli Vardiya Amiri';
    if (_seviye >= 7) return 'Tecrübeli Çalışan';
    return 'Vardiya Çalışanı';
  }

  int? get _yas {
    if (_dogumTarihi == null) return null;
    final now = DateTime.now();
    int age = now.year - _dogumTarihi!.year;
    if (now.month < _dogumTarihi!.month ||
        (now.month == _dogumTarihi!.month && now.day < _dogumTarihi!.day)) {
      age--;
    }
    return age.clamp(15, 120);
  }

  int get _toplamPrimGunu => _mevcutPrimGunu.clamp(0, 999999);

  int get _kalanEmeklilikGun {
    if (_hedefEmeklilikTarihi != null) {
      final now = DateTime.now();
      final bugun = DateTime(now.year, now.month, now.day);
      final hedef = DateTime(
        _hedefEmeklilikTarihi!.year,
        _hedefEmeklilikTarihi!.month,
        _hedefEmeklilikTarihi!.day,
      );
      final fark = hedef.difference(bugun).inDays;
      return fark > 0 ? fark : 0;
    }
    return (_hedefPrimGunu - _toplamPrimGunu).clamp(0, 999999);
  }

  int get _kalanEmeklilikYil => _kalanEmeklilikGun ~/ 365;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final simdi = DateTime.now();
    _gorunenAy = DateTime(simdi.year, simdi.month, 1);
    _seciliGun = DateTime(simdi.year, simdi.month, simdi.day);
    _verileriYukle().then((_) => _kurlariGuncelle());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _arkaPlanZamani = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      final simdi = DateTime.now();
      final sureDolduMu = _arkaPlanZamani != null &&
          simdi.difference(_arkaPlanZamani!) >= _kilitBeklemeSuresi;
      _arkaPlanZamani = null;

      if (sureDolduMu &&
          _uygulamaKilidiAktifMi &&
          ((_uygulamaPinKodu != null && _uygulamaPinKodu!.isNotEmpty) ||
              _biyometrikKilitAktifMi) &&
          !_uygulamaKilitliMi &&
          mounted) {
        setState(() => _uygulamaKilitliMi = true);
      }

      _verileriKaydet();
      _bildirimSenkronla();
    }
  }

  void _mesajGoster(String mesaj) {
    if (!mounted) return;
    _scaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(content: Text(mesaj), duration: const Duration(seconds: 2)),
    );
  }

  Future<void> _takvimGorseliPaylas() async {
    try {
      final boundary = _takvimPaylasimKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 2.5);
      final byteData = await image.toByteData(format: ImageByteFormat.png);
      if (byteData == null) return;
      final bytes = byteData.buffer.asUint8List();
      final dosyaAdi = 'nobetteyiz_${_gorunenAy.year}_${_gorunenAy.month}.png';
      final metin =
          '${_ayIsimleri[_gorunenAy.month - 1]} ${_gorunenAy.year} Nöbet Takvimi - Nöbetteyiz';

      if (kIsWeb) {
        await SharePlus.instance.share(
          ShareParams(
            files: [XFile.fromData(bytes, name: dosyaAdi, mimeType: 'image/png')],
            text: metin,
          ),
        );
        return;
      }

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$dosyaAdi');
      await file.writeAsBytes(bytes);
      await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path)], text: metin),
      );
    } catch (_) {
      _mesajGoster('Takvim görseli paylaşılırken bir sorun oluştu.');
    }
  }

  void _temaSecildi(UygulamaTemasi tema, BuildContext ctx) {
    if (!tema.ucretsizMi && !_proAktifMi) {
      showDialog(
        context: ctx,
        builder: (dCtx) => AlertDialog(
          backgroundColor: _aktifTema.kartRengi,
          title: Text('${tema.ad} (PRO)'),
          content: const Text(
            'Bu koleksiyon teması PRO sürümde açılır. Test amaçlı PRO erişimini şimdi aktif etmek ister misin?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dCtx),
              child: const Text('Vazgeç'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: tema.anaVurgu,
                foregroundColor: Colors.black,
              ),
              onPressed: () {
                setState(() {
                  _proAktifMi = true;
                  _aktifTemaId = tema.id;
                });
                _verileriKaydet();
                Navigator.pop(dCtx);
              },
              child: const Text('PRO Aktif Et'),
            ),
          ],
        ),
      );
      return;
    }
    setState(() => _aktifTemaId = tema.id);
    _verileriKaydet();
  }

  void _donguGuncelle(String ad, List<VardiyaTipi> dongu, double? saat) {
    setState(() {
      _seciliSistemAdi = ad;
      _aktifDongu = List<VardiyaTipi>.from(dongu);
      if (saat != null) _gunlukVardiyaSaati = saat;
    });
    _verileriKaydet();
    if (_bildirimAktifMi) _bildirimSenkronla();
  }

  void _sliderPenceresiAc({
    required BuildContext context,
    required UygulamaTemasi tema,
    required String baslik,
    required double deger,
    required double min,
    required double max,
    required int divisions,
    required ValueChanged<double> onKaydet,
  }) {
    double v = deger;
    showModalBottomSheet(
      context: context,
      backgroundColor: tema.kartRengi,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (_, setModal) => Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(baslik.replaceAll('{v}', VardiyaServisi.saatFormatla(v))),
              Slider(
                value: v.clamp(min, max),
                min: min,
                max: max,
                divisions: divisions,
                activeColor: tema.anaVurgu,
                onChanged: (val) => setModal(() => v = val),
              ),
              ElevatedButton(
                onPressed: () {
                  onKaydet(v);
                  Navigator.pop(ctx);
                },
                child: const Text('Kaydet'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = _aktifTema;
    final aktifKurlar = KurServisi.kurFiyatlariniHesapla(
      durum: _kurDurumu,
      paraBirimi: _paraBirimi,
    );

    final aylikKalemler = _butceKalemleri
        .where((k) => k.ay == _gorunenAy.month && k.yil == _gorunenAy.year)
        .toList();

    double ekGelir = 0, ekGider = 0, maasToplami = 0;
    for (final k in aylikKalemler) {
      if (k.gelirMi) {
        ekGelir += k.tutar;
        if (k.maasMi) maasToplami += k.tutar;
      } else {
        ekGider += k.tutar;
      }
    }

    double sabitGider = 0;
    for (final s in _sabitHarcamaSablonlari.where((s) => s.aktifMi)) {
      sabitGider += s.tutar;
    }

    double aylikTaksitToplami = 0;
    for (final t in _odemeTaksitKalemleri
        .where((t) => t.odenenTaksit < t.toplamTaksit)) {
      aylikTaksitToplami += t.tutar;
    }

    double toplamBirikimTutari = 0, aylikBirikimKatkisi = 0;
    for (final b in _birikimVarlikKalemleri) {
      toplamBirikimTutari +=
          KurServisi.kalemTutariHesapla(kalem: b, kurFiyatlari: aktifKurlar);
      aylikBirikimKatkisi += b.aylikKatki;
    }

    final toplamGelir = ekGelir;
    final toplamGider = ekGider + sabitGider + aylikTaksitToplami;
    final netBakiye = toplamGelir - toplamGider;
    final tahminiMesaiKazanci =
        _aylikMesaiKazanciGetir(_gorunenAy.year, _gorunenAy.month);
    final tahminiToplamHakedis = toplamGelir + tahminiMesaiKazanci;

    String kategoriAdiGetir(String? id) =>
        _harcamaKategorileri.where((k) => k.id == id).map((k) => k.ad).firstOrNull ?? '';

    double? kategoriLimitiGetir(String? id) =>
        _harcamaKategorileri.where((k) => k.id == id).map((k) => k.aylikLimit).firstOrNull;

    double kategoriHarcananGetir(String id) => aylikKalemler
        .where((k) => !k.gelirMi && k.kategoriId == id)
        .fold(0.0, (top, k) => top + k.tutar);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: _scaffoldMessengerKey,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('tr', 'TR'), Locale('en', 'US')],
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: tema.arkaPlan,
        colorScheme: ColorScheme.dark(
          primary: tema.anaVurgu,
          secondary: tema.ikincilVurgu,
          surface: tema.kartRengi,
        ),
        dividerTheme: DividerThemeData(
          color: Colors.white.withValues(alpha: 0.10),
          thickness: 0.8,
        ),
        cardTheme: CardThemeData(
          color: tema.kartRengi,
          elevation: 2,
          shadowColor: Colors.black.withValues(alpha: 0.35),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(UygulamaTemasiYuzey.kartRadius),
            side: BorderSide(
              color: Colors.white.withValues(alpha: 0.10),
              width: 0.8,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white.withValues(alpha: 0.04),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(UygulamaTemasiYuzey.inputRadius),
            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.10)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(UygulamaTemasiYuzey.inputRadius),
            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.10)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(UygulamaTemasiYuzey.inputRadius),
            borderSide: BorderSide(
              color: tema.anaVurgu.withValues(alpha: 0.85),
              width: 1.3,
            ),
          ),
        ),
      ),
      home: Builder(
        builder: (ctx) {
          Widget sayfa;
          if (_seciliSekme == 0) {
            sayfa = CalendarScreen(
              tema: tema,
              manuelMesaiRengi: Color(_manuelMesaiRenkArgb),
              takvimPaylasimKey: _takvimPaylasimKey,
              oyuncuAdi: _oyuncuAdi,
              profilResmiYolu: _profilResmiYolu,
              seviye: _seviye,
              unvan: _unvan,
              yas: _yas,
              kalanEmeklilikYil: _kalanEmeklilikYil,
              kalanEmeklilikGun: _kalanEmeklilikGun,
              toplamPrimGunu: _toplamPrimGunu,
              hedefPrimGunu: _hedefPrimGunu,
              gorunenAy: _gorunenAy,
              seciliGun: _seciliGun,
              ayIsimleri: _ayIsimleri,
              gunKisaltmalari: _gunKisaltmalari,
              gunlukVardiyaSaati: _gunlukVardiyaSaati,
              aylikHedefSaat: _aylikHedefSaat,
              fazlaMesaiCarpani: _fazlaMesaiCarpani,
              bazUcret: _bazUcret,
              vardiyaHesapla: _vardiyaHesapla,
              kayitGetir: (t) => _gunKayitlari[_gunAnahtari(t)],
              resmiTatilKontrol: VardiyaServisi.resmiTatilKontrol,
              dinlenmeUyarisiVarMi: _dinlenmeUyarisiVarMi,
              ardisikGeceSayisi: _ardisikGeceSayisi,
              vardiyaAdi: VardiyaServisi.vardiyaAdi,
              vardiyaKisaKod: VardiyaServisi.vardiyaKisaKod,
              vardiyaRengi: VardiyaServisi.vardiyaRengi,
              vardiyaIkonu: VardiyaServisi.vardiyaIkonu,
              saatFormatla: VardiyaServisi.saatFormatla,
              paraFormatla: _paraFormatla,
              onProfilAc: () => ProfilVeIzinModallari.profilDuzenlePenceresi(
                context: ctx,
                tema: tema,
                resimSecici: _resimSecici,
                oyuncuAdi: _oyuncuAdi,
                profilResmiYolu: _profilResmiYolu,
                dogumTarihi: _dogumTarihi,
                iseGirisTarihi: _iseGirisTarihi,
                hedefEmeklilikTarihi: _hedefEmeklilikTarihi,
                mevcutPrimGunu: _mevcutPrimGunu,
                hedefPrimGunu: _hedefPrimGunu,
                onKaydet: (res) {
                  setState(() {
                    _oyuncuAdi = res.oyuncuAdi;
                    _profilResmiYolu = res.profilResmiYolu;
                    _dogumTarihi = res.dogumTarihi;
                    _iseGirisTarihi = res.iseGirisTarihi;
                    _hedefEmeklilikTarihi = res.hedefEmeklilikTarihi;
                    _mevcutPrimGunu = res.mevcutPrimGunu;
                    _hedefPrimGunu = res.hedefPrimGunu;
                  });
                  _verileriKaydet();
                },
              ),
              onOncekiAy: () => setState(
                () => _gorunenAy = DateTime(_gorunenAy.year, _gorunenAy.month - 1, 1),
              ),
              onSonrakiAy: () => setState(
                () => _gorunenAy = DateTime(_gorunenAy.year, _gorunenAy.month + 1, 1),
              ),
              onGunSec: (d) => setState(() => _seciliGun = d),
              onGunDuzenle: (d) => CommonModals.gunDuzenlePenceresi(
                context: ctx,
                tema: tema,
                tarih: d,
                ayIsimleri: _ayIsimleri,
                hesaplananVardiya: _vardiyaHesapla(d),
                mevcutKayit: _gunKayitlari[_gunAnahtari(d)],
                vardiyaAdi: VardiyaServisi.vardiyaAdi,
                saatFormatla: VardiyaServisi.saatFormatla,
                onKaydet: ({
                  required manuelVardiya,
                  required fazlaMesaiSaat,
                  required not,
                  required stickerId,
                  required kritikDevir,
                  required degisimKisiNotu,
                  String anaOncelik = '',
                }) {
                  final key = _gunAnahtari(d);
                  final yeni = GunDetay(
                    manuelVardiya: manuelVardiya,
                    fazlaMesaiSaat: fazlaMesaiSaat,
                    not: not,
                    stickerId: stickerId,
                    kritikDevir: kritikDevir,
                    degisimKisiNotu: degisimKisiNotu,
                    anaOncelik: anaOncelik.trim(),
                  );
                  setState(
                    () => yeni.bosMu
                        ? _gunKayitlari.remove(key)
                        : _gunKayitlari[key] = yeni,
                  );
                  _verileriKaydet();
                },
              ),
              onTopluVardiyaAta: (tarihler, vardiyaTipi) {
                if (tarihler.isEmpty) return;
                setState(() {
                  for (final d in tarihler) {
                    final key = _gunAnahtari(d);
                    final mevcut = _gunKayitlari[key];
                    final yeni = GunDetay(
                      manuelVardiya: vardiyaTipi,
                      fazlaMesaiSaat: mevcut?.fazlaMesaiSaat ?? 0,
                      not: mevcut?.not ?? '',
                      stickerId: mevcut?.stickerId,
                      kritikDevir: mevcut?.kritikDevir ?? false,
                      degisimKisiNotu: mevcut?.degisimKisiNotu,
                      anaOncelik: mevcut?.anaOncelik ?? '',
                    );
                    if (yeni.bosMu) {
                      _gunKayitlari.remove(key);
                    } else {
                      _gunKayitlari[key] = yeni;
                    }
                  }
                });
                _verileriKaydet();
                if (_bildirimAktifMi) _bildirimSenkronla();
                final etiket = vardiyaTipi != null
                    ? VardiyaServisi.vardiyaAdi(vardiyaTipi)
                    : 'Döngü Varsayılanı';
                _mesajGoster(
                  '${tarihler.length} gün için "$etiket" uygulandı.',
                );
              },
            );
          } else if (_seciliSekme == 1) {
            sayfa = OvertimeNotesScreen(
              tema: tema,
              gunKayitlari: _gunKayitlari,
              ayIsimleri: _ayIsimleri,
              gorunenAy: _gorunenAy,
              kayitFiltresi: 'tumu',
              onFiltreDegistir: (_) {},
              gunlukVardiyaSaati: _gunlukVardiyaSaati,
              aylikMaas: maasToplami,
              resmiTatilCarpani: 1.0,
              ekOdemeAvans: 0,
              kesintiTutari: 0,
              yillikIzinHakki: _yillikIzinHakki,
              kullanilanYillikIzinSayisi: _kullanilanYillikIzinSayisi,
              bazUcret: _bazUcret,
              fazlaMesaiCarpani: _fazlaMesaiCarpani,
              vardiyaHesapla: _vardiyaHesapla,
              resmiTatilKontrol: VardiyaServisi.resmiTatilKontrol,
              anahtardanTarih: _anahtardanTarih,
              vardiyaKisaKod: VardiyaServisi.vardiyaKisaKod,
              saatFormatla: VardiyaServisi.saatFormatla,
              paraFormatla: _paraFormatla,
              puantajOzetiOlustur: ({
                required ay,
                required fazlaMesai,
                required geceGunu,
                required geceSaati,
                required kalanIzin,
                required kullanilanIzin,
                required netTahmini,
                required nobetGunu,
                required tatilSaati,
                required toplamCalismaSaati,
                required yil,
              }) =>
                  '${_ayIsimleri[ay - 1]} $yil | Nöbet: $nobetGunu gün (${VardiyaServisi.saatFormatla(toplamCalismaSaati)}s) | Gece: $geceGunu gün (${VardiyaServisi.saatFormatla(geceSaati)}s) | Tatil: ${VardiyaServisi.saatFormatla(tatilSaati)}s | Fazla Mesai: ${VardiyaServisi.saatFormatla(fazlaMesai)}s | İzin: $kullanilanIzin kullanıldı, $kalanIzin kaldı | Tahmini Net: ${_paraFormatla(netTahmini)}',
              onGelismisUcretAc: () => ProfilVeIzinModallari.maasVeCarpanAyarPenceresi(
                context: ctx,
                tema: tema,
                paraBirimi: _paraBirimi,
                mevcutBazUcret: _bazUcret,
                mevcutCarpan: _fazlaMesaiCarpani,
                onKaydet: (baz, carpan) {
                  setState(() {
                    _bazUcret = baz;
                    _fazlaMesaiCarpani = carpan;
                  });
                  _verileriKaydet();
                },
              ),
              onYillikIzinAyarAc: () => ProfilVeIzinModallari.yillikIzinAyarPenceresi(
                context: ctx,
                tema: tema,
                yil: _gorunenAy.year,
                mevcutHak: _yillikIzinHakki,
                kullanilanGun: _kullanilanYillikIzinSayisi(_gorunenAy.year),
                onKaydet: (hak) {
                  setState(() => _yillikIzinHakki = hak);
                  _verileriKaydet();
                },
              ),
              onTopluIzinEkleAc: () => ProfilVeIzinModallari.topluIzinEklePenceresi(
                context: ctx,
                tema: tema,
                baslangicGun: _seciliGun,
                onKaydet: (aralik) {
                  final gunSayisi =
                      aralik.bitis.difference(aralik.baslangic).inDays;
                  setState(() {
                    for (int i = 0; i <= gunSayisi; i++) {
                      final g = aralik.baslangic.add(Duration(days: i));
                      final key = _gunAnahtari(g);
                      final mevcut = _gunKayitlari[key];
                      final yeniNot = (mevcut?.not.isNotEmpty ?? false)
                          ? '${mevcut!.not} • ${aralik.etiket}'
                          : aralik.etiket;
                      _gunKayitlari[key] = GunDetay(
                        manuelVardiya: VardiyaTipi.izin,
                        fazlaMesaiSaat: mevcut?.fazlaMesaiSaat ?? 0,
                        not: yeniNot,
                        stickerId: mevcut?.stickerId,
                        kritikDevir: mevcut?.kritikDevir ?? false,
                        degisimKisiNotu: mevcut?.degisimKisiNotu,
                        anaOncelik: mevcut?.anaOncelik ?? '',
                      );
                    }
                  });
                  _verileriKaydet();
                  _mesajGoster(
                    '${aralik.etiket} kapsamında ${gunSayisi + 1} günlük izin kaydı eklendi.',
                  );
                },
              ),
              onTopluIzinKaldirAc: () => ProfilVeIzinModallari.topluIzinKaldirPenceresi(
                context: ctx,
                tema: tema,
                baslangicGun: _seciliGun,
                onKaldir: (d1, d2) {
                  final gunSayisi = d2.difference(d1).inDays;
                  int kaldirilan = 0;
                  setState(() {
                    for (int i = 0; i <= gunSayisi; i++) {
                      final g = d1.add(Duration(days: i));
                      final key = _gunAnahtari(g);
                      final mevcut = _gunKayitlari[key];
                      if (mevcut != null &&
                          mevcut.manuelVardiya == VardiyaTipi.izin) {
                        kaldirilan++;
                        final temizNot = mevcut.not
                            .replaceAll(
                              RegExp(
                                r'(\s*•\s*)?(Babalık İzni|Doğum İzni|Evlilik İzni|Ölüm İzni|1 Haftalık İzin|İzin)',
                              ),
                              '',
                            )
                            .trim();
                        final guncel = GunDetay(
                          manuelVardiya: null,
                          fazlaMesaiSaat: mevcut.fazlaMesaiSaat,
                          not: temizNot,
                          stickerId: mevcut.stickerId,
                          kritikDevir: mevcut.kritikDevir,
                          degisimKisiNotu: mevcut.degisimKisiNotu,
                          anaOncelik: mevcut.anaOncelik,
                        );
                        guncel.bosMu
                            ? _gunKayitlari.remove(key)
                            : _gunKayitlari[key] = guncel;
                      }
                    }
                  });
                  _verileriKaydet();
                  _mesajGoster(
                    kaldirilan > 0
                        ? '$kaldirilan günlük izin kaydı kaldırıldı.'
                        : 'Seçilen aralıkta kaldırılacak izin kaydı bulunamadı.',
                  );
                },
              ),
              onAyNotVeMesaiSifirla: () =>
                  ProfilVeIzinModallari.ayNotVeMesaiSifirlaOnay(
                context: ctx,
                tema: tema,
                ayAdi: _ayIsimleri[_gorunenAy.month - 1],
                yil: _gorunenAy.year,
                onOnayla: () async {
                  await DepoServisi.sonSaglamYedekAl(_mevcutVeriPaketi());
                  await _sonSaglamYedekBilgisiniYenile();
                  if (!ctx.mounted) return;
                  setState(() {
                    final silinecek = _gunKayitlari.keys.where((k) {
                      final d = _anahtardanTarih(k);
                      return d.year == _gorunenAy.year &&
                          d.month == _gorunenAy.month;
                    }).toList();
                    for (final k in silinecek) {
                      _gunKayitlari.remove(k);
                    }
                  });
                  _verileriKaydet();
                  _mesajGoster(
                    '${_ayIsimleri[_gorunenAy.month - 1]} ${_gorunenAy.year} kayıtları temizlendi (son sağlam yedek alındı).',
                  );
                },
              ),
              onGunDuzenle: (tarih) => setState(() {
                _seciliGun = tarih;
                _gorunenAy = DateTime(tarih.year, tarih.month, 1);
                _seciliSekme = 0;
              }),
              izinGorevleri: _izinGorevleri,
              onIzinGoreviEkle: (g) {
                setState(() => _izinGorevleri.add(g));
                _verileriKaydet();
              },
              onIzinGoreviDegistir: (g) {
                setState(() {
                  final idx = _izinGorevleri.indexWhere((x) => x.id == g.id);
                  if (idx != -1) _izinGorevleri[idx] = g;
                });
                _verileriKaydet();
              },
              onIzinGoreviSil: (id) {
                setState(() => _izinGorevleri.removeWhere((x) => x.id == id));
                _verileriKaydet();
              },
              evIhtiyaclari: _evIhtiyaclari,
              onEvIhtiyaciEkle: (item) {
                setState(() => _evIhtiyaclari.add(item));
                _verileriKaydet();
              },
              onEvIhtiyaciDegistir: (item) {
                setState(() {
                  final idx = _evIhtiyaclari.indexWhere((x) => x.id == item.id);
                  if (idx != -1) _evIhtiyaclari[idx] = item;
                });
                _verileriKaydet();
              },
              onEvIhtiyaciSil: (id) {
                setState(() => _evIhtiyaclari.removeWhere((x) => x.id == id));
                _verileriKaydet();
              },
            );
          } else if (_seciliSekme == 2) {
            sayfa = BudgetScreen(
              tema: tema,
              gorunenAy: _gorunenAy,
              ayIsimleri: _ayIsimleri,
              aylikButceKalemleri: aylikKalemler,
              sabitHarcamaSablonlari: _sabitHarcamaSablonlari,
              harcamaKategorileri: _harcamaKategorileri,
              odemeTaksitKalemleri: _odemeTaksitKalemleri,
              birikimVarlikKalemleri: _birikimVarlikKalemleri,
              maasGunu: _maasGunu,
              toplamGelir: toplamGelir,
              toplamGider: toplamGider,
              netBakiye: netBakiye,
              maasToplami: maasToplami,
              sabitGiderToplami: sabitGider,
              aylikTaksitToplami: aylikTaksitToplami,
              toplamBirikimTutari: toplamBirikimTutari,
              aylikBirikimKatkisi: aylikBirikimKatkisi,
              tahminiMesaiKazanci: tahminiMesaiKazanci,
              tahminiToplamHakedis: tahminiToplamHakedis,
              paraBirimi: _paraBirimi,
              kurFiyatlari: aktifKurlar,
              kurGuncellemeZamani: _kurDurumu.guncellemeZamani,
              tutarlarGizliMi: _tutarlarGizliMi,
              onTutarGizliligiDegistir: () =>
                  setState(() => _tutarlarGizliMi = !_tutarlarGizliMi),
              onKurlariYenile: () => _kurlariGuncelle(bildirimGoster: true),
              paraFormatla: _paraFormatla,
              kategoriAdiGetir: kategoriAdiGetir,
              kategoriLimitiGetir: kategoriLimitiGetir,
              kategoriHarcananGetir: kategoriHarcananGetir,
              onOncekiAy: () => setState(
                () => _gorunenAy = DateTime(_gorunenAy.year, _gorunenAy.month - 1, 1),
              ),
              onSonrakiAy: () => setState(
                () => _gorunenAy = DateTime(_gorunenAy.year, _gorunenAy.month + 1, 1),
              ),
              onMaasGunuAyarAc: () => ButceModallari.maasGunuAyarPenceresi(
                context: ctx,
                tema: tema,
                mevcutMaasGunu: _maasGunu,
                onKaydet: (gun) {
                  setState(() => _maasGunu = gun);
                  _verileriKaydet();
                },
              ),
              onSabitDonguAc: () => ButceModallari.sabitDonguPenceresi(
                context: ctx,
                tema: tema,
                sablonlar: _sabitHarcamaSablonlari,
                paraFormatla: _paraFormatla,
                onSablonDegistir: (yeni) {
                  setState(() {
                    final idx = _sabitHarcamaSablonlari
                        .indexWhere((s) => s.id == yeni.id);
                    if (idx != -1) _sabitHarcamaSablonlari[idx] = yeni;
                  });
                  _verileriKaydet();
                },
                onSablonEkle: (yeni) {
                  setState(() => _sabitHarcamaSablonlari.add(yeni));
                  _verileriKaydet();
                },
              ),
              onKategoriLimitAc: () => ButceModallari.kategoriLimitPenceresi(
                context: ctx,
                tema: tema,
                kategoriler: _harcamaKategorileri,
                paraFormatla: _paraFormatla,
                onKategoriGuncelle: (yeni) {
                  setState(() {
                    final idx =
                        _harcamaKategorileri.indexWhere((k) => k.id == yeni.id);
                    if (idx != -1) _harcamaKategorileri[idx] = yeni;
                  });
                  _verileriKaydet();
                },
                onKategoriEkle: (yeni) {
                  setState(() => _harcamaKategorileri.add(yeni));
                  _verileriKaydet();
                },
              ),
              onOdemeTaksitEkleAc: () => ButceModallari.taksitDuzenlePenceresi(
                context: ctx,
                tema: tema,
                onKaydet: (yeni) {
                  setState(() => _odemeTaksitKalemleri.add(yeni));
                  _verileriKaydet();
                },
              ),
              onTaksitOdemeAl: (taksit) {
                if (taksit.odenenTaksit < taksit.toplamTaksit) {
                  setState(() {
                    final idx = _odemeTaksitKalemleri.indexOf(taksit);
                    if (idx != -1) {
                      _odemeTaksitKalemleri[idx] =
                          taksit.copyWith(odenenTaksit: taksit.odenenTaksit + 1);
                    }
                  });
                  _verileriKaydet();
                }
              },
              onTaksitDuzenle: (taksit) => ButceModallari.taksitDuzenlePenceresi(
                context: ctx,
                tema: tema,
                mevcut: taksit,
                onKaydet: (yeni) {
                  setState(() {
                    final idx =
                        _odemeTaksitKalemleri.indexWhere((t) => t.id == yeni.id);
                    if (idx != -1) _odemeTaksitKalemleri[idx] = yeni;
                  });
                  _verileriKaydet();
                },
              ),
              onTaksitSil: (id) {
                setState(() => _odemeTaksitKalemleri.removeWhere((t) => t.id == id));
                _verileriKaydet();
              },
              onTaksitGeriAl: (taksit) {
                setState(() => _odemeTaksitKalemleri.add(taksit));
                _verileriKaydet();
              },
              onBirikimKalemiEkleAc: () =>
                  ButceModallari.birikimKalemiEklePenceresi(
                context: ctx,
                tema: tema,
                onKaydet: (yeni) {
                  setState(() => _birikimVarlikKalemleri.add(yeni));
                  _verileriKaydet();
                },
              ),
              onBirikimKalemiDuzenle: (kalem) =>
                  ButceModallari.birikimKalemiDuzenlePenceresi(
                context: ctx,
                tema: tema,
                kalem: kalem,
                onKaydet: (yeni) {
                  setState(() {
                    final idx = _birikimVarlikKalemleri
                        .indexWhere((b) => b.id == yeni.id);
                    if (idx != -1) _birikimVarlikKalemleri[idx] = yeni;
                  });
                  _verileriKaydet();
                },
              ),
              onBirikimKalemiSil: (id) {
                setState(
                  () => _birikimVarlikKalemleri.removeWhere((b) => b.id == id),
                );
                _verileriKaydet();
              },
              onBirikimKalemiGeriSil: (kalem) {
                setState(() => _birikimVarlikKalemleri.add(kalem));
                _verileriKaydet();
              },
              onKalemEkleAc: () => CommonModals.butceKalemiEklePenceresi(
                context: ctx,
                tema: tema,
                kategoriler: _harcamaKategorileri,
                paraFormatla: _paraFormatla,
                onKaydet: ({
                  required baslik,
                  required tutar,
                  required gelirMi,
                  required kategoriId,
                  required maasMi,
                  required sabitDonguMu,
                }) {
                  setState(() {
                    _butceKalemleri.add(
                      ButceKalemi(
                        id: 'but_${DateTime.now().millisecondsSinceEpoch}',
                        baslik: baslik,
                        tutar: tutar,
                        gelirMi: gelirMi,
                        ay: _gorunenAy.month,
                        yil: _gorunenAy.year,
                        kategoriId: kategoriId ?? '',
                        maasMi: maasMi,
                        sabitDonguMu: sabitDonguMu,
                      ),
                    );
                    if (sabitDonguMu && !gelirMi) {
                      _sabitHarcamaSablonlari.add(
                        SabitHarcamaSablonu(
                          id: 'sab_${DateTime.now().millisecondsSinceEpoch}',
                          baslik: baslik,
                          tutar: tutar,
                          kategoriId: kategoriId ?? '',
                        ),
                      );
                    }
                  });
                  _verileriKaydet();
                },
              ),
              onKalemDuzenle: (kalem) => CommonModals.butceKalemiEklePenceresi(
                context: ctx,
                tema: tema,
                kategoriler: _harcamaKategorileri,
                paraFormatla: _paraFormatla,
                mevcutKalem: kalem,
                onKaydet: ({
                  required baslik,
                  required tutar,
                  required gelirMi,
                  required kategoriId,
                  required maasMi,
                  required sabitDonguMu,
                }) {
                  setState(() {
                    final idx = _butceKalemleri.indexOf(kalem);
                    if (idx != -1) {
                      _butceKalemleri[idx] = kalem.copyWith(
                        baslik: baslik,
                        tutar: tutar,
                        gelirMi: gelirMi,
                        kategoriId: kategoriId ?? '',
                        maasMi: maasMi,
                        sabitDonguMu: sabitDonguMu,
                      );
                    }
                  });
                  _verileriKaydet();
                },
              ),
              onKalemSil: (id) {
                setState(() => _butceKalemleri.removeWhere((k) => k.id == id));
                _verileriKaydet();
              },
              onKalemGeriSil: (kalem) {
                setState(() => _butceKalemleri.add(kalem));
                _verileriKaydet();
              },
            );
          } else {
            sayfa = SettingsScreen(
              tema: tema,
              aktifTemaId: _aktifTemaId,
              manuelMesaiRenkArgb: _manuelMesaiRenkArgb,
              onManuelMesaiRengiSec: (argb) {
                setState(() => _manuelMesaiRenkArgb = argb);
                _verileriKaydet();
              },
              proAktifMi: _proAktifMi,
              uygulamaKilidiAktifMi: _uygulamaKilidiAktifMi,
              biyometrikKilitAktifMi: _biyometrikKilitAktifMi,
              uygulamaPinKodu: _uygulamaPinKodu,
              onUygulamaKilidiDegistir: (val) {
                setState(() {
                  _uygulamaKilidiAktifMi = val;
                  if (!val) _uygulamaKilitliMi = false;
                });
                _verileriKaydet();
              },
              onBiyometrikKilitDegistir: (val) {
                setState(() => _biyometrikKilitAktifMi = val);
                _verileriKaydet();
              },
              onUygulamaPinKaydet: (yeniPin) {
                setState(() {
                  _uygulamaPinKodu = yeniPin;
                  if (yeniPin == null || yeniPin.isEmpty) {
                    if (!_biyometrikKilitAktifMi) {
                      _uygulamaKilidiAktifMi = false;
                      _uygulamaKilitliMi = false;
                    }
                  } else {
                    _uygulamaKilidiAktifMi = true;
                  }
                });
                _verileriKaydet();
                _mesajGoster(
                  yeniPin != null && yeniPin.isNotEmpty
                      ? 'Uygulama parolası kaydedildi.'
                      : 'Uygulama parolası kaldırıldı.',
                );
              },
              seciliSistemAdi: _seciliSistemAdi,
              donguBaslangicTarihi: _donguBaslangicTarihi,
              gunlukVardiyaSaati: _gunlukVardiyaSaati,
              aylikHedefSaat: _aylikHedefSaat,
              ayIsimleri: _ayIsimleri,
              paraBirimi: _paraBirimi,
              tutarlarGizliMi: _tutarlarGizliMi,
              onTutarGizliligiDegistir: (val) =>
                  setState(() => _tutarlarGizliMi = val),
              bildirimAktifMi: _bildirimAktifMi,
              bildirimSaati: _bildirimSaati,
              bildirimSesliMi: _bildirimSesliMi,
              seciliBildirimMuzigi: _seciliBildirimMuzigi,
              bildirimMuzikleri: _bildirimMuzikleri,
              onTemaSec: (t) => _temaSecildi(t, ctx),
              onSistemSecAc: () => CommonModals.vardiyaSistemiSecPenceresi(
                context: ctx,
                tema: tema,
                seciliSistemAdi: _seciliSistemAdi,
                onSistemSecildi: (s) =>
                    _donguGuncelle(s.ad, s.dongu, s.varsayilanSaat),
                onOzelSistemAc: () => CommonModals.ozelDonguOlusturPenceresi(
                  context: ctx,
                  tema: tema,
                  vardiyaAdi: VardiyaServisi.vardiyaAdi,
                  vardiyaRengi: VardiyaServisi.vardiyaRengi,
                  onKaydet: (ad, dongu, saat) =>
                      _donguGuncelle(ad, dongu, saat),
                ),
              ),
              onDonguBaslangicSec: () async {
                final d = await showDatePicker(
                  context: ctx,
                  initialDate: _donguBaslangicTarihi,
                  firstDate: DateTime(2015),
                  lastDate: DateTime(2035),
                );
                if (!ctx.mounted) return;
                if (d != null) {
                  setState(() => _donguBaslangicTarihi = d);
                  _verileriKaydet();
                  if (_bildirimAktifMi) _bildirimSenkronla();
                }
              },
              onVardiyaSaatAyarAc: () => _sliderPenceresiAc(
                context: ctx,
                tema: tema,
                baslik: 'Günlük Vardiya Süresi: {v} Saat',
                deger: _gunlukVardiyaSaati,
                min: 4,
                max: 24,
                divisions: 40,
                onKaydet: (val) {
                  setState(() => _gunlukVardiyaSaati = val);
                  _verileriKaydet();
                },
              ),
              onAylikHedefSaatAyarAc: () => _sliderPenceresiAc(
                context: ctx,
                tema: tema,
                baslik: 'Aylık Hedef Çalışma Saati: {v}s',
                deger: _aylikHedefSaat,
                min: 60,
                max: 320,
                divisions: 52,
                onKaydet: (val) {
                  setState(() => _aylikHedefSaat = val);
                  _verileriKaydet();
                },
              ),
              onParaBirimiDegistir: () {
                const liste = ['₺', '\$', '€'];
                setState(
                  () => _paraBirimi =
                      liste[(liste.indexOf(_paraBirimi) + 1) % liste.length],
                );
                _verileriKaydet();
              },
              onBildirimAktifDegistir: (aktif) async {
                if (aktif && !kIsWeb) {
                  await bildirimEklentisi
                      .resolvePlatformSpecificImplementation<
                          AndroidFlutterLocalNotificationsPlugin>()
                      ?.requestNotificationsPermission();
                }
                if (!mounted) return;
                setState(() => _bildirimAktifMi = aktif);
                _verileriKaydet();
                await _bildirimSenkronla();
              },
              onBildirimSaatiSec: () async {
                final picked = await showTimePicker(
                  context: ctx,
                  initialTime: _bildirimSaati,
                );
                if (!ctx.mounted) return;
                if (picked != null) {
                  setState(() => _bildirimSaati = picked);
                  _verileriKaydet();
                  await _bildirimSenkronla();
                }
              },
              onBildirimSesliDegistir: (sesli) async {
                setState(() => _bildirimSesliMi = sesli);
                _verileriKaydet();
                await _bildirimSenkronla();
              },
              onBildirimMuzigiDegistir: (key) async {
                setState(() => _seciliBildirimMuzigi = key);
                _verileriKaydet();
                await _bildirimSenkronla();
              },
              onBildirimMuzigiOnizle: (tonKey) => BildirimServisi.onizle(
                eklenti: bildirimEklentisi,
                tonKey: tonKey,
                muzikler: _bildirimMuzikleri,
                sesliMi: _bildirimSesliMi,
                mesajGoster: _mesajGoster,
              ),
              onYedeklemePenceresiAc: () => ProfilVeIzinModallari.yedeklemePenceresi(
                context: ctx,
                tema: tema,
                yedekJson: DepoServisi.yedekJsonOlustur(_mevcutVeriPaketi()),
                sonSaglamYedekTarihi: _sonSaglamYedekTarihi,
                onSonSaglamYedegeDon: () async {
                  final geriDonulen =
                      await DepoServisi.sonSaglamYedegiYukle(_mevcutVeriPaketi());
                  if (!mounted || geriDonulen == null) return;
                  _paketUygula(geriDonulen);
                  await _verileriKaydet();
                  _mesajGoster('Son sağlam yedeğe geri dönüldü.');
                },
                mesajGoster: _mesajGoster,
                onGeriYukle: (metin) async {
                  try {
                    final mevcut = _mevcutVeriPaketi();
                    final yeniPaket = DepoServisi.yedektenUygula(
                      jsonMetni: metin,
                      mevcutPaket: mevcut,
                    );
                    await DepoServisi.sonSaglamYedekAl(mevcut);
                    await _sonSaglamYedekBilgisiniYenile();
                    if (!mounted) return;
                    _paketUygula(yeniPaket);
                    await _verileriKaydet();
                    _mesajGoster(
                      'Yedek verileri geri yüklendi (önceki hal son sağlam yedek olarak saklandı).',
                    );
                  } catch (_) {
                    _mesajGoster('Geçersiz JSON formatı.');
                  }
                },
              ),
            );
          }

          final anaIcerik = Scaffold(
            backgroundColor: tema.arkaPlan,
            appBar: AppBar(
              backgroundColor: tema.arkaPlan,
              elevation: 0,
              title: Row(
                children: [
                  Text(
                    'Nöbetteyiz',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: tema.anaVurgu,
                    ),
                  ),
                  if (_proAktifMi) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.amber.withAlpha(35),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'PRO',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.amberAccent,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              actions: [
                IconButton(
                  tooltip: 'Bugüne Dön',
                  icon: const Icon(Icons.today),
                  onPressed: () {
                    final now = DateTime.now();
                    setState(() {
                      _gorunenAy = DateTime(now.year, now.month, 1);
                      _seciliGun = DateTime(now.year, now.month, now.day);
                      _seciliSekme = 0;
                    });
                  },
                ),
                IconButton(
                  tooltip: 'Vardiya Döngüsü Seç',
                  icon: const Icon(Icons.sync),
                  onPressed: () => CommonModals.vardiyaSistemiSecPenceresi(
                    context: ctx,
                    tema: tema,
                    seciliSistemAdi: _seciliSistemAdi,
                    onSistemSecildi: (s) =>
                        _donguGuncelle(s.ad, s.dongu, s.varsayilanSaat),
                    onOzelSistemAc: () => CommonModals.ozelDonguOlusturPenceresi(
                      context: ctx,
                      tema: tema,
                      vardiyaAdi: VardiyaServisi.vardiyaAdi,
                      vardiyaRengi: VardiyaServisi.vardiyaRengi,
                      onKaydet: (ad, dongu, saat) =>
                          _donguGuncelle(ad, dongu, saat),
                    ),
                  ),
                ),
                if (_seciliSekme == 0)
                  IconButton(
                    tooltip: 'Takvim Görselini Paylaş',
                    icon: const Icon(Icons.share),
                    onPressed: _takvimGorseliPaylas,
                  ),
              ],
            ),
            body: sayfa,
            floatingActionButton: _seciliSekme == 2
                ? FloatingActionButton(
                    backgroundColor: tema.anaVurgu,
                    foregroundColor: Colors.black,
                    onPressed: () => CommonModals.butceKalemiEklePenceresi(
                      context: ctx,
                      tema: tema,
                      kategoriler: _harcamaKategorileri,
                      paraFormatla: _paraFormatla,
                      onKaydet: ({
                        required baslik,
                        required tutar,
                        required gelirMi,
                        required kategoriId,
                        required maasMi,
                        required sabitDonguMu,
                      }) {
                        setState(() {
                          _butceKalemleri.add(
                            ButceKalemi(
                              id: 'but_${DateTime.now().millisecondsSinceEpoch}',
                              baslik: baslik,
                              tutar: tutar,
                              gelirMi: gelirMi,
                              ay: _gorunenAy.month,
                              yil: _gorunenAy.year,
                              kategoriId: kategoriId ?? '',
                              maasMi: maasMi,
                              sabitDonguMu: sabitDonguMu,
                            ),
                          );
                          if (sabitDonguMu && !gelirMi) {
                            _sabitHarcamaSablonlari.add(
                              SabitHarcamaSablonu(
                                id: 'sab_${DateTime.now().millisecondsSinceEpoch}',
                                baslik: baslik,
                                tutar: tutar,
                                kategoriId: kategoriId ?? '',
                              ),
                            );
                          }
                        });
                        _verileriKaydet();
                      },
                    ),
                    child: const Icon(Icons.add),
                  )
                : null,
            bottomNavigationBar: Container(
              decoration: tema.altNavDekorasyonu(),
              child: BottomNavigationBar(
                currentIndex: _seciliSekme,
                elevation: 0,
                selectedItemColor: tema.anaVurgu,
                unselectedItemColor: Colors.white54,
                backgroundColor: Colors.transparent,
                selectedLabelStyle: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
                unselectedLabelStyle: const TextStyle(fontSize: 11),
                type: BottomNavigationBarType.fixed,
                onTap: (idx) => setState(() => _seciliSekme = idx),
                items: const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.calendar_month),
                    label: 'Takvim',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.work_history),
                    label: 'Mesai & Not',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.account_balance_wallet),
                    label: 'Bütçe',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.settings),
                    label: 'Ayarlar',
                  ),
                ],
              ),
            ),
          );

          if (_uygulamaKilidiAktifMi && _uygulamaKilitliMi) {
            return Stack(
              children: [
                anaIcerik,
                UygulamaKilitEkrani(
                  tema: tema,
                  dogruPin: _uygulamaPinKodu,
                  biyometrikAktifMi: _biyometrikKilitAktifMi,
                  onKilidiAc: () => setState(() => _uygulamaKilitliMi = false),
                ),
              ],
            );
          }

          return anaIcerik;
        },
      ),
    );
  }
}