import 'package:flutter/material.dart';

import '../app_state.dart';
import '../core/analyzer.dart';
import '../theme/app_theme.dart';
import '../widgets/visuals.dart';

/// Hazır örnekler. Hepsi notebook'ta modelle denendi ve doğru sınıflandırıldı.
const _ornekler = <(String, String, String)>[
  ('tr', 'Sürükleyici', 'Senaryo çok sürükleyiciydi, oyunculuklar da harikaydı. Kesinlikle tekrar izlerim.'),
  ('en', 'Heartfelt', 'A beautiful, heartfelt story with stunning performances. Loved every minute.'),
  ('tr', 'Ama ile dönüş', 'Başı biraz sıkıcıydı ama sonu muhteşemdi, kesinlikle izleyin.'),
  ('en', 'Letdown', 'The trailer was amazing but the movie was a huge letdown.'),
  ('tr', 'Sıkıldım', 'Efektler güzel ama hikâye o kadar zayıf ki film boyunca sıkıldım.'),
  ('en', 'Surprise', 'Not what I expected, but in a good way. Surprisingly fun!'),
  ('tr', 'Fena değil', 'Hiç fena değil, beklediğimden iyiydi.'),
  ('en', 'Predictable', 'Predictable plot, flat characters and a painfully long runtime.'),
  ('tr', 'Karaktersiz', 'cok guzel bir filmdi herkese tavsiye ederim'),
  ('tr', 'Merak etmedim', 'İki saat boyunca hiçbir şey olmadı, sonunu bile merak etmedim.'),
];

class AnalyzeScreen extends StatefulWidget {
  const AnalyzeScreen({super.key, required this.controller});

  final TextEditingController controller;

  @override
  State<AnalyzeScreen> createState() => _AnalyzeScreenState();
}

class _AnalyzeScreenState extends State<AnalyzeScreen> {
  final _scroll = ScrollController();
  final _resultKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onText);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onText);
    _scroll.dispose();
    super.dispose();
  }

  void _onText() => setState(() {});

  Future<void> _analyze() async {
    final text = widget.controller.text.trim();
    if (text.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Biraz daha uzun bir yorum yazar mısın?')),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    final state = AppScope.of(context);
    final future = state.analyze(text);
    await Future<void>.delayed(const Duration(milliseconds: 120));
    final ctx = _resultKey.currentContext;
    if (ctx != null && ctx.mounted) {
      await Scrollable.ensureVisible(ctx,
          duration: const Duration(milliseconds: 500), curve: Curves.easeOutCubic, alignment: 0.05);
    }
    await future;
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final r = state.last;
    final textLen = widget.controller.text.length;

    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
      children: [
        Row(children: [
          const PulseLogo(size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Film Nabzı', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
              Text('Yorumun duygusunu cihazında ölç',
                  style: TextStyle(fontSize: 13, color: cs.onSurface.withValues(alpha: 0.6))),
            ]),
          ),
          IconButton(
            tooltip: 'Tema',
            onPressed: () => state.setThemeMode(
                Theme.of(context).brightness == Brightness.dark ? ThemeMode.light : ThemeMode.dark),
            icon: Icon(Theme.of(context).brightness == Brightness.dark
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined),
          ),
        ]),
        const SizedBox(height: 18),
        SoftCard(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            TextField(
              controller: widget.controller,
              minLines: 4,
              maxLines: 8,
              textInputAction: TextInputAction.newline,
              style: const TextStyle(fontSize: 16, height: 1.4),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: 'Bir film yorumu yaz…\n(Türkçe veya İngilizce)',
                hintStyle: TextStyle(color: cs.onSurface.withValues(alpha: 0.4)),
              ),
            ),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              Text('$textLen karakter',
                  style: TextStyle(fontSize: 12, color: cs.onSurface.withValues(alpha: 0.5))),
              IconButton(
                tooltip: 'Temizle',
                onPressed: textLen == 0 ? null : () => widget.controller.clear(),
                icon: const Icon(Icons.close_rounded, size: 20),
              ),
            ]),
          ]),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _ornekler.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final o = _ornekler[i];
              return ActionChip(
                avatar: Text(o.$1 == 'tr' ? '🇹🇷' : '🇬🇧'),
                label: Text(o.$2),
                onPressed: () {
                  widget.controller.text = o.$3;
                  widget.controller.selection = TextSelection.collapsed(offset: o.$3.length);
                },
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 56,
          child: FilledButton.icon(
            onPressed: textLen == 0 ? null : _analyze,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.positive,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            icon: const Icon(Icons.auto_awesome),
            label: const Text('Analiz Et'),
          ),
        ),
        const SizedBox(height: 20),
        AnimatedSwitcher(
          key: _resultKey,
          duration: const Duration(milliseconds: 450),
          switchInCurve: Curves.easeOutCubic,
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: SlideTransition(
              position: Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(anim),
              child: child,
            ),
          ),
          child: r == null
              ? _EmptyHint(key: const ValueKey('bos'))
              : ResultCard(key: ValueKey(r), result: r, importanceRunning: state.importanceRunning),
        ),
      ],
    );
  }
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(children: [
        Icon(Icons.theaters_outlined, size: 48, color: cs.onSurface.withValues(alpha: 0.25)),
        const SizedBox(height: 10),
        Text(
          'Bir yorum yaz ya da yukarıdaki örneklerden birine dokun.\nModel tamamen telefonunda çalışır, internet gerekmez.',
          textAlign: TextAlign.center,
          style: TextStyle(color: cs.onSurface.withValues(alpha: 0.5), height: 1.5),
        ),
      ]),
    );
  }
}

class ResultCard extends StatelessWidget {
  const ResultCard({super.key, required this.result, required this.importanceRunning});

  final AnalysisResult result;
  final bool importanceRunning;

  String _guvenMetni(double c) {
    if (c >= 0.90) return 'Çok emin';
    if (c >= 0.70) return 'Emin';
    if (c >= 0.55) return 'Kararsız sayılır';
    return 'Kararsız';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final r = result;
    final renk = r.isPositive ? AppColors.positive : AppColors.negative;
    final yuzde = (r.confidence * 100).round();

    return SoftCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          LangBadge(lang: r.lang),
          const Spacer(),
          Icon(Icons.phone_android, size: 14, color: cs.onSurface.withValues(alpha: 0.5)),
          const SizedBox(width: 4),
          Text('${r.elapsedMs.toStringAsFixed(1)} ms',
              style: TextStyle(fontSize: 12, color: cs.onSurface.withValues(alpha: 0.6))),
        ]),
        const SizedBox(height: 8),
        SentimentGauge(probability: r.probability),
        const SizedBox(height: 6),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Olumsuz', style: TextStyle(fontSize: 12, color: AppColors.negative.withValues(alpha: 0.9))),
          Text('Olumlu', style: TextStyle(fontSize: 12, color: AppColors.positive.withValues(alpha: 0.9))),
        ]),
        const SizedBox(height: 10),
        Center(
          child: Column(children: [
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: yuzde.toDouble()),
              duration: const Duration(milliseconds: 1000),
              curve: Curves.easeOutCubic,
              builder: (context, v, _) => Text('%${v.round()}',
                  style: TextStyle(fontSize: 46, fontWeight: FontWeight.w800, color: renk, height: 1.0)),
            ),
            const SizedBox(height: 6),
            Text(r.isPositive ? 'Olumlu 😊' : 'Olumsuz 😞',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: renk.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${_guvenMetni(r.confidence)} · olumlu olasılığı ${r.probability.toStringAsFixed(3)}',
                style: TextStyle(fontSize: 12.5, color: renk, fontWeight: FontWeight.w600),
              ),
            ),
          ]),
        ),
        if (r.truncated) ...[
          const SizedBox(height: 12),
          Row(children: [
            Icon(Icons.content_cut, size: 15, color: cs.secondary),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Yorum uzun (${r.ids.length} parça). Modelde olduğu gibi son ${r.maxlen} parça değerlendirildi.',
                style: TextStyle(fontSize: 12, color: cs.onSurface.withValues(alpha: 0.65)),
              ),
            ),
          ]),
        ],
        const SizedBox(height: 18),
        Divider(color: cs.outlineVariant.withValues(alpha: 0.4)),
        const SizedBox(height: 6),
        const SectionTitle('Kararı etkileyen kelimeler', icon: Icons.highlight_alt),
        if (r.importances == null) ...[
          const LinearProgressIndicator(minHeight: 3),
          const SizedBox(height: 8),
          Text('Her kelime tek tek çıkarılarak etkisi hesaplanıyor…',
              style: TextStyle(fontSize: 12.5, color: cs.onSurface.withValues(alpha: 0.6))),
        ] else if (r.words.isEmpty) ...[
          Text('Değerlendirilecek kelime kalmadı.',
              style: TextStyle(fontSize: 12.5, color: cs.onSurface.withValues(alpha: 0.6))),
        ] else ...[
          WordImportanceView(words: r.words, importances: r.importances!),
          const SizedBox(height: 12),
          Row(children: [
            _legendDot(AppColors.positive),
            const SizedBox(width: 6),
            const Text('olumluya iten', style: TextStyle(fontSize: 12)),
            const SizedBox(width: 14),
            _legendDot(AppColors.negative),
            const SizedBox(width: 6),
            const Text('olumsuza iten', style: TextStyle(fontSize: 12)),
          ]),
          const SizedBox(height: 4),
          Text('Renk koyulaştıkça etki büyür. Kelimeye dokunarak etkisini görebilirsin.',
              style: TextStyle(fontSize: 11.5, color: cs.onSurface.withValues(alpha: 0.55))),
        ],
        const SizedBox(height: 14),
        Row(children: [
          Icon(Icons.wifi_off_rounded, size: 14, color: cs.onSurface.withValues(alpha: 0.45)),
          const SizedBox(width: 6),
          Text('Cihazda hesaplandı · internet kullanılmadı',
              style: TextStyle(fontSize: 11.5, color: cs.onSurface.withValues(alpha: 0.5))),
        ]),
      ]),
    );
  }

  Widget _legendDot(Color c) =>
      Container(width: 12, height: 12, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(4)));
}
