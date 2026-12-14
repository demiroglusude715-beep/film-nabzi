import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/visuals.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key, this.error});

  final String? error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0B1020), Color(0xFF16213E)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0.7, end: 1),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.elasticOut,
                  builder: (context, s, child) => Transform.scale(scale: s, child: child),
                  child: const PulseLogo(size: 120),
                ),
                const SizedBox(height: 22),
                const Text('Film Nabzı',
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 0.5)),
                const SizedBox(height: 6),
                Text('Türkçe & İngilizce yorum duygu analizi',
                    style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.7))),
                const SizedBox(height: 36),
                if (error == null) ...[
                  const SizedBox(
                    width: 160,
                    child: LinearProgressIndicator(minHeight: 4, color: AppColors.accent),
                  ),
                  const SizedBox(height: 12),
                  Text('Model telefona yükleniyor…',
                      style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.6))),
                ] else ...[
                  const Icon(Icons.error_outline, color: AppColors.negative, size: 36),
                  const SizedBox(height: 10),
                  const Text('Model yüklenemedi',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
                  const SizedBox(height: 6),
                  Text(error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.6))),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
