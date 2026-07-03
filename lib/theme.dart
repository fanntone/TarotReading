import 'package:flutter/material.dart';

/// 星夜儀式風格色票（提案 Style A）
abstract class StarTheme {
  static const deepNight = Color(0xFF100B22);
  static const night = Color(0xFF171130);
  static const nightHigh = Color(0xFF231B45);
  static const surface = Color(0xFF2A2150);
  static const surfaceHigh = Color(0xFF3B2D6B);
  static const gold = Color(0xFFE3B858);
  static const goldSoft = Color(0xFFECC873);
  static const goldPale = Color(0xFFFFE9B0);
  static const lavender = Color(0xFFB7A5EC);
  static const lavenderDim = Color(0xFF8F7CCC);
  static const pink = Color(0xFFF2A6C0);
  static const cream = Color(0xFFFFF6E8);
  static const ink = Color(0xFFEFE8FA);
  static const muted = Color(0xFFB1A3D6);

  static const nightGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [nightHigh, night, deepNight],
    stops: [0.0, 0.55, 1.0],
  );

  static const ctaGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFFE8C06A), Color(0xFFD89EC9)],
  );

  static ThemeData themeData() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: night,
      colorScheme: const ColorScheme.dark(
        primary: gold,
        secondary: pink,
        surface: surface,
        onPrimary: Color(0xFF241A05),
        onSurface: ink,
      ),
    );
    return base.copyWith(
      textTheme: base.textTheme.apply(bodyColor: ink, displayColor: ink),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: surfaceHigh,
        contentTextStyle: TextStyle(color: ink),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
