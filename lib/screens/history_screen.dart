import 'package:flutter/material.dart';

import '../app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/visuals.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.onOpen});

  final void Function(String text) onOpen;

  String _tarih(DateTime t) {
    String iki(int v) => v.toString().padLeft(2, '0');
    return '${iki(t.day)}.${iki(t.month)}.${t.year} ${iki(t.hour)}:${iki(t.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final items = state.history.items;
    final thr = state.config?.threshold ?? 0.5;
    final olumlu = items.where((e) => e.probability >= thr).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
      children: [
        Row(children: [
          const Expanded(child: Text('Geçmiş', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800))),
          if (items.isNotEmpty)
            TextButton.icon(
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (c) => AlertDialog(
                    title: const Text('Geçmiş silinsin mi?'),
                    content: Text('${items.length} analiz kalıcı olarak silinecek.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Vazgeç')),
                      FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Sil')),
                    ],
                  ),
                );
                if (ok == true) await state.clearHistory();
              },
              icon: const Icon(Icons.delete_sweep_outlined),
              label: const Text('Tümünü temizle'),
            ),
        ]),
        const SizedBox(height: 14),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 60),
            child: Column(children: [
              Icon(Icons.history_toggle_off, size: 52, color: cs.onSurface.withValues(alpha: 0.25)),
              const SizedBox(height: 10),
              Text('Henüz analiz yok.\nYaptığın analizler burada, telefonunda saklanır.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: cs.onSurface.withValues(alpha: 0.5), height: 1.5)),
            ]),
          )
        else ...[
          SoftCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text('${items.length}', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                const SizedBox(width: 8),
                Text('analiz', style: TextStyle(color: cs.onSurface.withValues(alpha: 0.6))),
                const Spacer(),
                Text('$olumlu olumlu · ${items.length - olumlu} olumsuz',
                    style: TextStyle(fontSize: 13, color: cs.onSurface.withValues(alpha: 0.7))),
              ]),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: SizedBox(
                  height: 10,
                  child: Row(children: [
                    if (olumlu > 0) Expanded(flex: olumlu, child: Container(color: AppColors.positive)),
                    if (olumlu > 0 && items.length - olumlu > 0) Container(width: 2, color: cs.surface),
                    if (items.length - olumlu > 0)
                      Expanded(flex: items.length - olumlu, child: Container(color: AppColors.negative)),
                  ]),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < items.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Dismissible(
                key: ValueKey('${items[i].time.millisecondsSinceEpoch}_$i'),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 22),
                  decoration: BoxDecoration(
                    color: AppColors.negative.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(Icons.delete_outline, color: Colors.white),
                ),
                onDismissed: (_) => state.removeHistory(i),
                child: _HistoryTile(
                  text: items[i].text,
                  lang: items[i].lang,
                  p: items[i].probability,
                  positive: items[i].probability >= thr,
                  date: _tarih(items[i].time),
                  onTap: () => onOpen(items[i].text),
                ),
              ),
            ),
          const SizedBox(height: 4),
          Text('Silmek için sola kaydır, yeniden incelemek için dokun.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: cs.onSurface.withValues(alpha: 0.45))),
        ],
      ],
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({
    required this.text,
    required this.lang,
    required this.p,
    required this.positive,
    required this.date,
    required this.onTap,
  });

  final String text;
  final String lang;
  final double p;
  final bool positive;
  final String date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final renk = positive ? AppColors.positive : AppColors.negative;
    final yuzde = ((positive ? p : 1 - p) * 100).round();
    return Material(
      color: cs.surfaceContainer,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border(left: BorderSide(color: renk, width: 4)),
          ),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(text, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14.5, height: 1.35)),
                const SizedBox(height: 8),
                Row(children: [
                  LangBadge(lang: lang, compact: true),
                  const SizedBox(width: 8),
                  Text(date, style: TextStyle(fontSize: 11.5, color: cs.onSurface.withValues(alpha: 0.5))),
                ]),
              ]),
            ),
            const SizedBox(width: 12),
            Column(children: [
              Text('%$yuzde', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: renk)),
              Text(positive ? 'olumlu' : 'olumsuz', style: TextStyle(fontSize: 12, color: renk)),
            ]),
          ]),
        ),
      ),
    );
  }
}
