import 'package:flutter/material.dart';

/// Central palette for the dark, book-like reading UI.
class AppColors {
  AppColors._();

  static const Color background = Color(0xFF0E0E0F);
  static const Color surface = Color(0xFF161618);
  static const Color card = Color(0xFF1C1C1F);
  static const Color gold = Color(0xFFC9A063);
  static const Color goldSoft = Color(0xFFCBAE86);
  static const Color textPrimary = Color(0xFFEDEBE8);
  static const Color textSecondary = Color(0xFF8E8E93);
  static const Color divider = Color(0xFF26262A);
}

/// Serif font used for titles, headings and scripture references.
/// We rely on the platform serif (Noto Serif / Times) so nothing is
/// downloaded at runtime — the app stays fully offline.
const String kSerif = 'serif';

class AppText {
  AppText._();

  static const TextStyle serifTitle = TextStyle(
    fontFamily: kSerif,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static const TextStyle reference = TextStyle(
    fontFamily: kSerif,
    fontWeight: FontWeight.w600,
    fontSize: 20,
    color: AppColors.textPrimary,
  );
}

class AppTheme {
  static ThemeData light() => dark(); // Single dark design to match reference.

  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: AppColors.gold,
      secondary: AppColors.goldSoft,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
    );

    final base = ThemeData(
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      useMaterial3: true,
    );

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      dividerColor: AppColors.divider,
      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        thickness: 1,
        space: 1,
      ),
      textTheme: base.textTheme.copyWith(
        bodyLarge: const TextStyle(
          fontSize: 19,
          height: 1.7,
          color: AppColors.textPrimary,
        ),
        bodyMedium: const TextStyle(
          fontSize: 15,
          height: 1.5,
          color: AppColors.textSecondary,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: kSerif,
          fontSize: 21,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
      iconTheme: const IconThemeData(color: AppColors.textPrimary),
      listTileTheme: const ListTileThemeData(
        iconColor: AppColors.gold,
        textColor: AppColors.textPrimary,
      ),
    );
  }
}
