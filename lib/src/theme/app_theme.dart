import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF5B3A29),
      brightness: brightness,
    );
    final base = ThemeData(brightness: brightness, colorScheme: scheme);

    // Offline-first: use the platform's serif family (e.g. Noto Serif on
    // Android, Times on iOS) for a book-like reading feel, with no runtime
    // font download.
    const serif = 'serif';
    final textTheme = base.textTheme.apply(fontFamily: serif);

    return base.copyWith(
      textTheme: textTheme.copyWith(
        bodyLarge: (textTheme.bodyLarge ?? const TextStyle()).copyWith(
          fontFamily: serif,
          fontSize: 19,
          height: 1.6,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        centerTitle: true,
      ),
    );
  }
}
