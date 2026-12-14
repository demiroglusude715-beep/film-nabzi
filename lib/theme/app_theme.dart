import 'package:flutter/material.dart';

class AppColors {
  static const positive = Color(0xFF257DE0); // olumlu: mavi (notebook grafikleriyle aynı)
  static const negative = Color(0xFFEC4647); // olumsuz: kırmızı
  static const accent = Color(0xFFF2A600); //   sinema sarısı
  static const night = Color(0xFF0B1020);
  static const nightCard = Color(0xFF151C30);
  static const nightCard2 = Color(0xFF1C2540);
}

class AppTheme {
  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.positive,
      brightness: Brightness.dark,
    ).copyWith(
      surface: AppColors.night,
      surfaceContainerLow: AppColors.nightCard,
      surfaceContainer: AppColors.nightCard,
      surfaceContainerHigh: AppColors.nightCard2,
      surfaceContainerHighest: AppColors.nightCard2,
      primary: const Color(0xFF5AA2F0),
      secondary: AppColors.accent,
    );
    return _base(scheme);
  }

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.positive,
      brightness: Brightness.light,
    ).copyWith(secondary: const Color(0xFFC98A00));
    return _base(scheme);
  }

  static ThemeData _base(ColorScheme scheme) {
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      visualDensity: VisualDensity.standard,
      appBarTheme: AppBarThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
    );
  }
}
