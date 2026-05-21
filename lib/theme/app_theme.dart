import 'package:flutter/material.dart';

class AppColors {
  // ── SUMMAV3 Core Palette ──
  static const gold = Color(0xFFD4AF37);
  static const goldDark = Color(0xFFB8860B);
  static const accent = gold; // alias for backward compatibility
  static const bg = Color(0xFF1A1A1A);
  static const surface = Color(0xFF2C2C2C);
  static const surfaceAlt = Color(0xFF222222);
  static const stroke = Color(0xFF3A3A3A);
  static const text = Color(0xFFFFFFFF);
  static const muted = Color(0xFFAAAAAA);
  static const red = Color(0xFFFF0000);
  static const danger = Color(0xFFFF0000);
  static const ok = Color(0xFF22C55E);

  // Team colors
  static const teamBlack = Color(0xFF000000);
  static const teamYellow = Color(0xFFD4AF37);

  // Glassmorphism helpers
  static const glassWhite = Color(0x0DFFFFFF);
  static const glassBorder = Color(0x1AFFFFFF);
  static const double cardBlur = 24.0;

  // Billboard
  static const billboardSky = Color(0xFFB7DCF7);
  static const billboardInk = Color(0xFF0B0D0E);

  // Badge colors (for team badges)
  static const badgeColors = <Color>[
    Color(0xFF000000), // 0 black (BLACK TEAM)
    Color(0xFFD4AF37), // 1 gold (YELLOW TEAM)
    Color(0xFFFF0000), // 2 red
    Color(0xFF22C55E), // 3 green
    Color(0xFF8B5CF6), // 4 purple
    Color(0xFFEC4899), // 5 pink
    Color(0xFF14B8A6), // 6 teal
    Color(0xFF94A3B8), // 7 grey
  ];

  // Gradient helpers
  static const goldGradient = LinearGradient(
    colors: [gold, goldDark],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const goldGradient135 = LinearGradient(
    colors: [gold, goldDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

ThemeData buildDarkTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: base.colorScheme.copyWith(
      primary: AppColors.gold,
      secondary: AppColors.goldDark,
      surface: AppColors.surface,
      onSurface: AppColors.text,
    ),
    textTheme: base.textTheme.apply(
      fontFamily: 'Anton',
      bodyColor: AppColors.text,
      displayColor: AppColors.text,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.bg,
      elevation: 0,
      foregroundColor: AppColors.text,
      titleTextStyle: TextStyle(
        fontFamily: 'Anton',
        fontSize: 18,
        fontStyle: FontStyle.italic,
        color: AppColors.text,
        letterSpacing: 1.0,
      ),
    ),
  );
}
