import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Yarım daire duygu göstergesi: sol = olumsuz, sağ = olumlu.
/// İbre 0.5'ten (kararsız) sonuca doğru animasyonla döner.
class SentimentGauge extends StatelessWidget {
  const SentimentGauge({super.key, required this.probability, this.height = 170});

  final double probability;
  final double height;

  @override
  Widget build(BuildContext context) {
    final track = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.10);
    final ink = Theme.of(context).colorScheme.onSurface;
    return TweenAnimationBuilder<double>(
      key: ValueKey<double>(probability),
      tween: Tween<double>(begin: 0.5, end: probability),
      duration: const Duration(milliseconds: 1100),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(painter: _GaugePainter(value.clamp(0.0, 1.0).toDouble(), track, ink)),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter(this.p, this.track, this.ink);

  final double p;
  final Color track;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.height * 0.13;
    final radius = math.min(size.width / 2, size.height) - stroke / 2 - 4;
    final center = Offset(size.width / 2, size.height - 6);
    final rect = Rect.fromCircle(center: center, radius: radius);

    // arka iz
    canvas.drawArc(
      rect,
      math.pi,
      math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = track,
    );

    // renkli ark (kırmızı → gri → mavi)
    final gradient = SweepGradient(
      startAngle: math.pi,
      endAngle: 2 * math.pi,
      colors: const [AppColors.negative, Color(0xFF8A8FA3), AppColors.positive],
      stops: const [0.0, 0.5, 1.0],
    );
    canvas.drawArc(
      rect,
      math.pi,
      math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke * 0.55
        ..strokeCap = StrokeCap.round
        ..shader = gradient.createShader(rect),
    );

    // çentikler: 0, 0.25, 0.5, 0.75, 1
    final tick = Paint()
      ..color = ink.withValues(alpha: 0.35)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (final t in [0.0, 0.25, 0.5, 0.75, 1.0]) {
      final a = math.pi + t * math.pi;
      final r1 = radius - stroke * 0.9;
      final r2 = radius - stroke * 0.9 - (t == 0.5 ? 12 : 7);
      canvas.drawLine(center + Offset(math.cos(a) * r1, math.sin(a) * r1),
          center + Offset(math.cos(a) * r2, math.sin(a) * r2), tick);
    }

    // ibre
    final angle = math.pi + p * math.pi;
    final needleColor = Color.lerp(AppColors.negative, AppColors.positive, p)!;
    final tip = center + Offset(math.cos(angle), math.sin(angle)) * (radius - stroke * 1.1);
    canvas.drawLine(
      center,
      tip,
      Paint()
        ..color = needleColor
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(center, 11, Paint()..color = needleColor);
    canvas.drawCircle(center, 5, Paint()..color = ink.withValues(alpha: 0.9));
  }

  @override
  bool shouldRepaint(covariant _GaugePainter old) => old.p != p || old.track != track || old.ink != ink;
}

/// Dil rozeti: 🇹🇷 Türkçe / 🇬🇧 İngilizce
class LangBadge extends StatelessWidget {
  const LangBadge({super.key, required this.lang, this.compact = false});

  final String lang;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final tr = lang == 'tr';
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 12, vertical: compact ? 3 : 6),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Text(
        tr ? (compact ? '🇹🇷 TR' : '🇹🇷  Türkçe') : (compact ? '🇬🇧 EN' : '🇬🇧  İngilizce'),
        style: TextStyle(fontSize: compact ? 12 : 13, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// Kelime önem çipleri: mavi = olumluya iten, kırmızı = olumsuza iten.
class WordImportanceView extends StatelessWidget {
  const WordImportanceView({super.key, required this.words, required this.importances});

  final List<String> words;
  final List<double> importances;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    var maxAbs = 0.0;
    for (final v in importances) {
      maxAbs = math.max(maxAbs, v.abs());
    }
    if (maxAbs < 1e-6) maxAbs = 1e-6;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 700),
      builder: (context, t, _) => Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (var i = 0; i < words.length; i++)
            _chip(context, cs, words[i], i < importances.length ? importances[i] : 0.0, maxAbs, t),
        ],
      ),
    );
  }

  Widget _chip(BuildContext context, ColorScheme cs, String word, double imp, double maxAbs, double t) {
    final double strength = (imp.abs() / maxAbs).clamp(0.0, 1.0).toDouble() * t;
    final base = imp >= 0 ? AppColors.positive : AppColors.negative;
    final bg = base.withValues(alpha: 0.08 + 0.72 * strength);
    final strong = strength > 0.55;
    final puan = (imp * 100).abs().toStringAsFixed(1);
    final yon = imp >= 0 ? 'olumluya' : 'olumsuza';
    return Tooltip(
      triggerMode: TooltipTriggerMode.tap,
      showDuration: const Duration(seconds: 3),
      message: imp.abs() < 0.0005
          ? '"$word" kararı neredeyse hiç etkilemiyor'
          : '"$word" kararı $puan puan $yon itiyor',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: base.withValues(alpha: 0.15 + 0.5 * strength)),
        ),
        child: Text(
          word,
          style: TextStyle(
            fontSize: 15,
            fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
            color: strong ? Colors.white : cs.onSurface,
          ),
        ),
      ),
    );
  }
}

/// Uygulama logosu: film şeridi + nabız çizgisi
class PulseLogo extends StatelessWidget {
  const PulseLogo({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) =>
      SizedBox(width: size, height: size, child: CustomPaint(painter: _LogoPainter()));
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final frame = RRect.fromRectAndRadius(
        Rect.fromLTWH(s * 0.06, s * 0.18, s * 0.88, s * 0.64), Radius.circular(s * 0.12));
    canvas.drawRRect(
      frame,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF1E2A4A), Color(0xFF111830)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(frame.outerRect),
    );
    canvas.drawRRect(
      frame,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.025
        ..color = AppColors.accent.withValues(alpha: 0.85),
    );
    // film şeridi delikleri
    final hole = Paint()..color = AppColors.accent.withValues(alpha: 0.85);
    for (var i = 0; i < 6; i++) {
      final x = s * (0.15 + i * 0.126);
      for (final y in [s * 0.235, s * 0.725]) {
        canvas.drawRRect(
            RRect.fromRectAndRadius(Rect.fromLTWH(x, y, s * 0.07, s * 0.04), Radius.circular(s * 0.01)),
            hole);
      }
    }
    // nabız çizgisi
    final path = Path()
      ..moveTo(s * 0.12, s * 0.52)
      ..lineTo(s * 0.34, s * 0.52)
      ..lineTo(s * 0.42, s * 0.36)
      ..lineTo(s * 0.52, s * 0.66)
      ..lineTo(s * 0.60, s * 0.44)
      ..lineTo(s * 0.66, s * 0.52)
      ..lineTo(s * 0.88, s * 0.52);
    final line = Rect.fromLTWH(s * 0.12, s * 0.3, s * 0.76, s * 0.4);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.05
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..shader = const LinearGradient(colors: [AppColors.negative, AppColors.positive])
            .createShader(line),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Bölüm başlığı
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.icon});

  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 10),
      child: Row(children: [
        if (icon != null) ...[Icon(icon, size: 18, color: cs.secondary), const SizedBox(width: 8)],
        Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      ]),
    );
  }
}

/// Yuvarlak köşeli kart
class SoftCard extends StatelessWidget {
  const SoftCard({super.key, required this.child, this.padding = const EdgeInsets.all(18), this.color});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? cs.surfaceContainer,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 18, offset: const Offset(0, 6)),
        ],
      ),
      child: child,
    );
  }
}
