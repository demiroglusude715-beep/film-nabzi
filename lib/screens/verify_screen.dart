// Model doğrulama ekranı: esleme_testleri.json'daki her cümle için telefondaki
// ön işleme + tokenizer + TFLite modelinin Colab'daki sonuçlarla aynı olup olmadığını kontrol eder.

import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/visuals.dart';

class _Sonuc {
  _Sonuc(this.girdi, this.adimlarTamam, this.hataliAdim, this.beklenenP, this.telefonP);

  final String girdi;
  final bool adimlarTamam;
  final String? hataliAdim;
  final double beklenenP;
  final double telefonP;

  double get fark => (beklenenP - telefonP).abs();
  bool get kararAyni => (beklenenP >= 0.5) == (telefonP >= 0.5);
  bool get basarili => adimlarTamam && kararAyni && fark <= 0.01;
}

class VerifyScreen extends StatefulWidget {
  const VerifyScreen({super.key});

  @override
  State<VerifyScreen> createState() => _VerifyScreenState();
}

class _VerifyScreenState extends State<VerifyScreen> {
  List<_Sonuc>? _sonuclar;
  bool _calisiyor = false;
  double _ortMs = 0;
  String? _hata;

  bool _listeAyni(List a, List b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  Future<void> _calistir() async {
    setState(() {
      _calisiyor = true;
      _sonuclar = null;
      _hata = null;
    });
    try {
      final state = AppScope.of(context);
      final a = state.analyzer!;
      final testler = jsonDecode(await rootBundle.loadString('assets/esleme_testleri.json')) as List;
      final sonuc = <_Sonuc>[];
      var toplamUs = 0;
      for (final t in testler.cast<Map<String, dynamic>>()) {
        final girdi = t['girdi'] as String;
        String? hata;
        final dil = a.pre.detectLanguage(girdi);
        if (dil != t['dil']) hata ??= 'dil tespiti';
        final norm = a.pre.normalize(girdi, t['dil'] as String);
        if (norm != t['normalize']) hata ??= 'normalizasyon';
        final mt = a.pre.asciiFold(norm);
        if (mt != t['model_metni']) hata ??= 'ASCII sadeleştirme';
        final ids = a.wordPiece.encode(t['model_metni'] as String);
        if (!_listeAyni(ids, t['idler'] as List)) hata ??= 'WordPiece';
        final giris = a.wordPiece.toModelInput(ids);
        if (!_listeAyni(giris, t['giris_dizisi'] as List)) hata ??= 'doldurma';

        final sw = Stopwatch()..start();
        final p = a.model.predict(List<int>.from(t['giris_dizisi'] as List));
        sw.stop();
        toplamUs += sw.elapsedMicroseconds;

        sonuc.add(_Sonuc(girdi, hata == null, hata, (t['olasilik'] as num).toDouble(), p));
        if (sonuc.length % 5 == 0) await Future<void>.delayed(Duration.zero);
      }
      setState(() {
        _sonuclar = sonuc;
        _ortMs = sonuc.isEmpty ? 0 : toplamUs / sonuc.length / 1000.0;
      });
    } catch (e) {
      setState(() => _hata = e.toString());
    } finally {
      if (mounted) setState(() => _calisiyor = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final s = _sonuclar;
    final basarili = s?.where((e) => e.basarili).length ?? 0;
    final adimTamam = s?.where((e) => e.adimlarTamam).length ?? 0;
    final maxFark = s == null || s.isEmpty ? 0.0 : s.map((e) => e.fark).reduce(math.max);
    final hepsi = s != null && basarili == s.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Model doğrulama')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        children: [
          Text(
            'Colab\'da her test cümlesi için ara adımların çıktısı (dil, normalize metin, token id\'leri, model girişi) '
            've modelin verdiği olasılık kaydedildi. Bu ekran aynı cümleleri telefonda işleyip sonuçları karşılaştırır.',
            style: TextStyle(fontSize: 13.5, height: 1.45, color: cs.onSurface.withValues(alpha: 0.75)),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: _calisiyor ? null : _calistir,
              icon: _calisiyor
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.play_arrow_rounded),
              label: Text(_calisiyor ? 'Test ediliyor…' : 'Testleri çalıştır'),
            ),
          ),
          const SizedBox(height: 18),
          if (_hata != null)
            SoftCard(child: Text('Hata: $_hata', style: const TextStyle(color: AppColors.negative))),
          if (s != null) ...[
            SoftCard(
              color: (hepsi ? AppColors.positive : AppColors.negative).withValues(alpha: 0.12),
              child: Column(children: [
                Icon(hepsi ? Icons.verified : Icons.error_outline,
                    size: 44, color: hepsi ? AppColors.positive : AppColors.negative),
                const SizedBox(height: 8),
                Text('$basarili / ${s.length} örnek eşleşti',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(hepsi ? 'Telefon ve Colab birebir aynı sonucu veriyor ✓' : 'Bazı örneklerde fark var',
                    style: TextStyle(color: cs.onSurface.withValues(alpha: 0.7))),
                const SizedBox(height: 14),
                _satir(context, 'Ön işleme + tokenizer', '$adimTamam / ${s.length} birebir aynı'),
                _satir(context, 'En büyük olasılık farkı', maxFark.toStringAsFixed(4)),
                _satir(context, 'Ortalama tahmin süresi', '${_ortMs.toStringAsFixed(1)} ms'),
              ]),
            ),
            const SizedBox(height: 14),
            for (final e in s)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(children: [
                    Icon(e.basarili ? Icons.check_circle : Icons.cancel,
                        color: e.basarili ? AppColors.positive : AppColors.negative, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(e.girdi, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
                        const SizedBox(height: 3),
                        Text(
                          'Colab ${e.beklenenP.toStringAsFixed(4)} · Telefon ${e.telefonP.toStringAsFixed(4)}'
                          '${e.hataliAdim != null ? ' · fark: ${e.hataliAdim}' : ''}',
                          style: TextStyle(fontSize: 11.5, color: cs.onSurface.withValues(alpha: 0.55)),
                        ),
                      ]),
                    ),
                  ]),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _satir(BuildContext context, String a, String b) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [
        Text(a, style: TextStyle(fontSize: 13, color: cs.onSurface.withValues(alpha: 0.7))),
        const Spacer(),
        Text(b, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
      ]),
    );
  }
}
