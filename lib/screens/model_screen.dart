import 'package:flutter/material.dart';

import '../app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/visuals.dart';
import 'verify_screen.dart';

/// "Hakkında" ekranında görünen öğrenci bilgisi. Değiştirmek için sadece burayı düzenle.
const ogrenciAdi = 'Sude Demiroğlu';
const dersBilgisi = 'Atatürk Üniversitesi · Veri Bilimi ve Analitiği\nDerin Öğrenme Dersi Final Projesi';

class ModelScreen extends StatelessWidget {
  const ModelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final cfg = state.config!;
    final cs = Theme.of(context).colorScheme;
    final r = state.last;
    final wp = state.wordPiece!;
    String yuzde(String k) => '%${(cfg.metric(k) * 100).toStringAsFixed(1)}';
    final tip = cfg.modelType.toUpperCase();
    final mb = (state.modelBytes / (1024 * 1024)).toStringAsFixed(1);

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
      children: [
        const Text('Model', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
        SoftCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.positive.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.memory, color: AppColors.positive),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Embedding + $tip', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  Text('Sıfırdan eğitildi · TensorFlow Lite · $mb MB',
                      style: TextStyle(fontSize: 12.5, color: cs.onSurface.withValues(alpha: 0.6))),
                ]),
              ),
            ]),
            const SizedBox(height: 14),
            Text(
              'IMDB, Rotten Tomatoes ve iki Türkçe Beyazperde veri setiyle eğitilen iki dilli bir duygu analizi modeli. '
              'Tamamen telefonun içinde çalışır; yazdığın yorumlar cihazdan hiçbir yere gönderilmez.',
              style: TextStyle(fontSize: 13.5, height: 1.45, color: cs.onSurface.withValues(alpha: 0.8)),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        const SectionTitle('Test başarısı (sabit test kümesi)', icon: Icons.insights),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.9,
          children: [
            _Stat(baslik: 'Genel doğruluk', deger: yuzde('genel_accuracy'), renk: AppColors.positive),
            _Stat(baslik: 'Macro F1', deger: cfg.metric('genel_f1_macro').toStringAsFixed(3), renk: AppColors.accent),
            _Stat(baslik: '🇬🇧 İngilizce', deger: yuzde('en_accuracy'), renk: AppColors.positive),
            _Stat(baslik: '🇹🇷 Türkçe', deger: yuzde('tr_accuracy'), renk: AppColors.negative),
            _Stat(baslik: 'Eğitim yorumu', deger: _binlik(cfg.metric('egitim_yorum_sayisi').round()), renk: cs.primary),
            _Stat(baslik: 'Test yorumu', deger: _binlik(cfg.metric('test_yorum_sayisi').round()), renk: cs.primary),
          ],
        ),
        const SizedBox(height: 8),
        Text('Sözlük: ${_binlik(wp.size)} alt-kelime · Giriş uzunluğu: ${cfg.maxlen} parça',
            style: TextStyle(fontSize: 12, color: cs.onSurface.withValues(alpha: 0.55))),
        const SizedBox(height: 18),
        const SectionTitle('Nasıl çalışıyor?', icon: Icons.account_tree_outlined),
        if (r == null)
          SoftCard(
            child: Text('Analiz ekranında bir yorum analiz et; yorumun her adımda nasıl dönüştüğünü burada görebilirsin.',
                style: TextStyle(fontSize: 13.5, color: cs.onSurface.withValues(alpha: 0.7), height: 1.45)),
          )
        else
          SoftCard(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
            child: Column(children: [
              _Adim(no: 1, baslik: 'Dil tespiti', ozet: r.lang == 'tr' ? 'Türkçe' : 'İngilizce',
                  detay: 'Türkçe harfler (ç, ğ, ı, ö, ş, ü) ve iki dilin sık kelimeleri sayılarak dil bulunur.'),
              _Adim(no: 2, baslik: 'Normalizasyon', ozet: 'Küçük harf, temizlik', detay: r.normalized),
              _Adim(no: 3, baslik: 'ASCII sadeleştirme', ozet: 'ç→c, ş→s, ı→i …', detay: r.modelText),
              _Adim(
                  no: 4,
                  baslik: 'WordPiece',
                  ozet: '${r.ids.length} parça',
                  detayWidget: Wrap(spacing: 4, runSpacing: 4, children: [
                    for (final t in wp.tokensOf(r.ids.length > 80 ? r.ids.sublist(0, 80) : r.ids))
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                            color: cs.surfaceContainerHighest, borderRadius: BorderRadius.circular(6)),
                        child: Text(t, style: const TextStyle(fontSize: 12, fontFamily: 'monospace')),
                      ),
                    if (r.ids.length > 80) const Text(' …'),
                  ])),
              _Adim(
                  no: 5,
                  baslik: 'Model girişi',
                  ozet: '${cfg.maxlen} sayı',
                  detay: 'Başa ${r.input.where((v) => v == 0).length} adet 0 eklendi. Son sayılar: '
                      '${r.input.sublist(r.input.length - 8).join(', ')}'),
              _Adim(
                  no: 6,
                  baslik: '$tip → olasılık',
                  ozet: r.probability.toStringAsFixed(3),
                  detay: 'Embedding katmanı her parçayı 128 boyutlu bir vektöre çevirir, $tip katmanı diziyi '
                      'baştan sona okur, son katman olumlu olma olasılığını verir. '
                      '${cfg.threshold} eşiğinin üstü olumlu sayılır.'),
            ]),
          ),
        const SizedBox(height: 18),
        const SectionTitle('Doğrulama', icon: Icons.verified_outlined),
        SoftCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              'Telefondaki ön işleme ve modelin, Colab\'daki Python koduyla birebir aynı sonucu verdiğini '
              'test cümleleri üzerinde kontrol eder.',
              style: TextStyle(fontSize: 13.5, height: 1.45, color: cs.onSurface.withValues(alpha: 0.8)),
            ),
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const VerifyScreen())),
              icon: const Icon(Icons.fact_check_outlined),
              label: const Text('Model doğrulama testini çalıştır'),
            ),
          ]),
        ),
        const SizedBox(height: 18),
        const SectionTitle('Veri kaynakları', icon: Icons.dataset_outlined),
        SoftCard(
          child: Column(children: const [
            _Kaynak('🇬🇧', 'IMDB Large Movie Review', 'Başlangıç veri seti · uzun yorumlar'),
            _Kaynak('🇬🇧', 'Rotten Tomatoes (Pang & Lee)', 'Genişletme · kısa eleştiri cümleleri'),
            _Kaynak('🇹🇷', 'Turkish Movie Sentiment (Beyazperde)', 'Genişletme · puanlı yorumlar'),
            _Kaynak('🇹🇷', 'Demirtaş & Pechenizkiy (2013)', 'Genişletme · kısa yorumlar'),
          ]),
        ),
        const SizedBox(height: 18),
        const SectionTitle('Görünüm', icon: Icons.palette_outlined),
        SegmentedButton<ThemeMode>(
          segments: const [
            ButtonSegment(value: ThemeMode.system, label: Text('Sistem'), icon: Icon(Icons.settings_suggest_outlined)),
            ButtonSegment(value: ThemeMode.light, label: Text('Açık'), icon: Icon(Icons.light_mode_outlined)),
            ButtonSegment(value: ThemeMode.dark, label: Text('Koyu'), icon: Icon(Icons.dark_mode_outlined)),
          ],
          selected: {state.themeMode},
          onSelectionChanged: (s) => state.setThemeMode(s.first),
        ),
        const SizedBox(height: 24),
        Center(
          child: Column(children: [
            const PulseLogo(size: 40),
            const SizedBox(height: 8),
            const Text(ogrenciAdi, style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(dersBilgisi,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, height: 1.4, color: cs.onSurface.withValues(alpha: 0.55))),
          ]),
        ),
      ],
    );
  }

  static String _binlik(int v) {
    final s = v.toString();
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
      b.write(s[i]);
    }
    return b.toString();
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.baslik, required this.deger, required this.renk});

  final String baslik;
  final String deger;
  final Color renk;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: cs.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.35)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(baslik, style: TextStyle(fontSize: 12, color: cs.onSurface.withValues(alpha: 0.6))),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(deger, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: renk)),
        ),
      ]),
    );
  }
}

class _Adim extends StatelessWidget {
  const _Adim({required this.no, required this.baslik, required this.ozet, this.detay, this.detayWidget});

  final int no;
  final String baslik;
  final String ozet;
  final String? detay;
  final Widget? detayWidget;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        leading: CircleAvatar(
          radius: 14,
          backgroundColor: AppColors.positive.withValues(alpha: 0.18),
          child: Text('$no', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.positive)),
        ),
        title: Text(baslik, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(ozet, style: TextStyle(fontSize: 12.5, color: cs.onSurface.withValues(alpha: 0.6))),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          detayWidget ??
              SelectableText(detay ?? '',
                  style: TextStyle(fontSize: 13, height: 1.45, color: cs.onSurface.withValues(alpha: 0.85))),
        ],
      ),
    );
  }
}

class _Kaynak extends StatelessWidget {
  const _Kaynak(this.bayrak, this.ad, this.aciklama);

  final String bayrak;
  final String ad;
  final String aciklama;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(children: [
        Text(bayrak, style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(ad, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            Text(aciklama, style: TextStyle(fontSize: 12, color: cs.onSurface.withValues(alpha: 0.6))),
          ]),
        ),
      ]),
    );
  }
}
