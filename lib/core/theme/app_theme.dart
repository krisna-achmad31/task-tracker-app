import 'package:flutter/material.dart';

/// Centralized visual language for the app. Deliberately plain (no custom
/// fonts, no heavy theming) per the test brief: "tidak perlu design
/// mewah" - the goal here is consistency (one place to change a color),
/// not visual flair.
class AppTheme {
  const AppTheme._();

  static const Color pendingColor = Color(0xFFB7791F);
  static const Color pendingBackground = Color(0xFFFFF3E0);
  static const Color doneColor = Color(0xFF2E7D32);
  static const Color doneBackground = Color(0xFFE8F5E9);

  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3B5BDB)),
    );

    return base.copyWith(
      scaffoldBackgroundColor: const Color(0xFFF7F8FA),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
      ),
      // NOTE: Flutter renamed CardTheme -> CardThemeData (and similar for
      // DialogTheme, etc.) in a fairly recent stable release. If your SDK
      // predates that rename, this line is the one to revert to
      // `CardTheme(...)`.
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.grey.shade200),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }
}
