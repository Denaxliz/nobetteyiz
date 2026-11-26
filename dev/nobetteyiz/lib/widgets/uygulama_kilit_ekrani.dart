import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import '../theme/app_themes.dart';

class UygulamaKilitEkrani extends StatefulWidget {
  final UygulamaTemasi tema;
  final String? dogruPin;
  final bool biyometrikAktifMi;
  final VoidCallback onKilidiAc;

  const UygulamaKilitEkrani({
    super.key,
    required this.tema,
    required this.dogruPin,
    required this.biyometrikAktifMi,
    required this.onKilidiAc,
  });

  @override
  State<UygulamaKilitEkrani> createState() => _UygulamaKilitEkraniState();
}

class _UygulamaKilitEkraniState extends State<UygulamaKilitEkrani> {
  final LocalAuthentication _localAuth = LocalAuthentication();
  String _girilenPin = '';
  String? _hataMesaji;
  bool _biyometrikKontrolEdiliyor = false;
  bool _kilitAciliyor = false;

  bool get _pinTanimliMi =>
      widget.dogruPin != null && widget.dogruPin!.isNotEmpty;

  int get _hedefUzunluk {
    if (_pinTanimliMi) return widget.dogruPin!.length;
    return 4;
  }

  @override
  void initState() {
    super.initState();
    if (widget.biyometrikAktifMi) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_kilitAciliyor) {
          _biyometrikDogrula();
        }
      });
    }
  }

  void _kilidiBasariylaAc() {
    if (_kilitAciliyor) return;
    _kilitAciliyor = true;
    widget.onKilidiAc();
  }

  Future<void> _biyometrikDogrula() async {
    if (!widget.biyometrikAktifMi ||
        _biyometrikKontrolEdiliyor ||
        _kilitAciliyor) {
      return;
    }
    setState(() {
      _biyometrikKontrolEdiliyor = true;
      _hataMesaji = null;
    });

    try {
      final destekleniyor = await _localAuth.canCheckBiometrics;
      final cihazDestekli = await _localAuth.isDeviceSupported();
      if (!destekleniyor && !cihazDestekli) {
        if (mounted) {
          setState(() {
            _biyometrikKontrolEdiliyor = false;
            _hataMesaji = _pinTanimliMi
                ? 'Bu cihazda biyometrik doğrulama bulunamadı; parolanı gir.'
                : 'Bu cihazda biyometrik doğrulama bulunamadı.';
          });
        }
        return;
      }

      final dogrulandi = await _localAuth.authenticate(
        localizedReason: 'Nöbetteyiz kilit ekranını açmak için doğrula',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );

      if (!mounted || _kilitAciliyor) return;
      setState(() => _biyometrikKontrolEdiliyor = false);

      if (dogrulandi) {
        _kilidiBasariylaAc();
      } else {
        setState(() => _hataMesaji = 'Biyometrik doğrulama tamamlanmadı.');
      }
    } on PlatformException {
      if (!mounted || _kilitAciliyor) return;
      setState(() {
        _biyometrikKontrolEdiliyor = false;
        _hataMesaji = _pinTanimliMi
            ? 'Biyometrik sensör açılamadı; parolanı kullanabilirsin.'
            : 'Biyometrik sensör açılamadı.';
      });
    } catch (_) {
      if (!mounted || _kilitAciliyor) return;
      setState(() {
        _biyometrikKontrolEdiliyor = false;
        _hataMesaji = _pinTanimliMi
            ? 'Doğrulama sırasında bir sorun oluştu; parolanı gir.'
            : 'Doğrulama sırasında bir sorun oluştu.';
      });
    }
  }

  void _rakamEkle(String rakam) {
    if (_kilitAciliyor) return;
    if (!_pinTanimliMi) {
      setState(() {
        _hataMesaji = 'Parola tanımlı değil; biyometrik doğrulama kullan.';
      });
      return;
    }
    if (_girilenPin.length >= _hedefUzunluk) return;

    final yeniPin = _girilenPin + rakam;
    setState(() {
      _girilenPin = yeniPin;
      _hataMesaji = null;
    });

    if (yeniPin.length == widget.dogruPin!.length) {
      if (yeniPin == widget.dogruPin) {
        _kilidiBasariylaAc();
      } else {
        setState(() {
          _hataMesaji = 'Parola hatalı, tekrar dene.';
          _girilenPin = '';
        });
      }
    }
  }

  void _rakamSil() {
    if (_kilitAciliyor || _girilenPin.isEmpty) return;
    setState(() {
      _girilenPin = _girilenPin.substring(0, _girilenPin.length - 1);
      _hataMesaji = null;
    });
  }

  Widget _tusButonu({
    required Widget child,
    required VoidCallback? onTap,
  }) {
    return Material(
      color: widget.tema.kartRengi,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          height: 58,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white12),
          ),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final noktalar = List.generate(_hedefUzunluk, (index) {
      final dolu = index < _girilenPin.length;
      return Container(
        width: 14,
        height: 14,
        margin: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: dolu ? widget.tema.anaVurgu : Colors.transparent,
          border: Border.all(
            color: dolu ? widget.tema.anaVurgu : Colors.white38,
            width: 1.8,
          ),
        ),
      );
    });

    return Scaffold(
      backgroundColor: widget.tema.arkaPlan,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                children: [
                  const SizedBox(height: 16),
                  CircleAvatar(
                    radius: 34,
                    backgroundColor: widget.tema.anaVurgu.withAlpha(35),
                    child: Icon(
                      Icons.lock_rounded,
                      size: 34,
                      color: widget.tema.anaVurgu,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Nöbetteyiz Kilitli',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: widget.tema.anaVurgu,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Devam etmek için parolanı gir veya biyometrik doğrulama yap',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12.5, color: Colors.white60),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: noktalar,
                  ),
                  if (_hataMesaji != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _hataMesaji!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.redAccent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
              Column(
                children: [
                  for (final satir in [
                    ['1', '2', '3'],
                    ['4', '5', '6'],
                    ['7', '8', '9'],
                  ]) ...[
                    Row(
                      children: [
                        for (int i = 0; i < satir.length; i++) ...[
                          if (i > 0) const SizedBox(width: 10),
                          Expanded(
                            child: _tusButonu(
                              onTap: () => _rakamEkle(satir[i]),
                              child: Text(
                                satir[i],
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: _tusButonu(
                          onTap: widget.biyometrikAktifMi
                              ? _biyometrikDogrula
                              : null,
                          child: widget.biyometrikAktifMi
                              ? Icon(
                                  Icons.fingerprint,
                                  size: 26,
                                  color: _biyometrikKontrolEdiliyor
                                      ? Colors.white38
                                      : widget.tema.anaVurgu,
                                )
                              : const SizedBox.shrink(),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _tusButonu(
                          onTap: () => _rakamEkle('0'),
                          child: const Text(
                            '0',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _tusButonu(
                          onTap: _rakamSil,
                          child: const Icon(
                            Icons.backspace_outlined,
                            size: 22,
                            color: Colors.white70,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}