import 'package:flutter/material.dart';

class MahOcTheme {
  static const Color bg = Color(0xFF0A0A0E);
  static const Color surface = Color(0xFF101018);
  static const Color surfaceAlt = Color(0xFF14141F);
  static const Color card = Color(0xFF151521);
  static const Color border = Color(0xFF252536);
  static const Color crimson = Color(0xFFFF1A2E);
  static const Color crimsonSoft = Color(0xFFE51930);
  static const Color textPrimary = Color(0xFFF4F5F9);
  static const Color textSecondary = Color(0xFFA0A5BA);
  static const Color textMuted = Color(0xFF6A6F85);

  static ThemeData buildTheme() {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bg,
      canvasColor: surface,
      colorScheme: const ColorScheme.dark(
        primary: crimson,
        secondary: crimsonSoft,
        surface: surface,
        onPrimary: Colors.white,
        onSurface: textPrimary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: surface,
        foregroundColor: textPrimary,
        elevation: 0,
      ),
      dividerColor: border,
      snackBarTheme: SnackBarThemeData(
        backgroundColor: surfaceAlt,
        contentTextStyle: const TextStyle(color: textPrimary, fontSize: 13),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: crimson.withValues(alpha: 0.4)),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: border),
        ),
      ),
      useMaterial3: true,
    );
  }
}
