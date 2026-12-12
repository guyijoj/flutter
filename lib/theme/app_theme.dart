import 'package:flutter/material.dart';

class AppTheme {
  static final ThemeData light = _create(Brightness.light);
  static final ThemeData dark = _create(Brightness.dark);

  static ThemeData _create(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final colors = ColorScheme.fromSeed(
      seedColor: Colors.green,
      brightness: brightness,
    );
    final buttonStyle = ElevatedButton.styleFrom(
      backgroundColor: colors.primary,
      foregroundColor: colors.onPrimary,
      minimumSize: const Size(180, 44),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
    return ThemeData(
      colorScheme: colors,
      scaffoldBackgroundColor: isDark
          ? const Color(0xFF121A13)
          : const Color(0xFFF6FAF3),
      appBarTheme: AppBarTheme(
        backgroundColor: isDark
            ? const Color(0xFF203A25)
            : const Color(0xFFCFE8CF),
        foregroundColor: isDark ? Colors.white : const Color(0xFF172B1A),
      ),
      textTheme: ThemeData(brightness: brightness).textTheme
          .apply(bodyColor: colors.onSurface, displayColor: colors.onSurface),
      cardTheme: CardThemeData(
        color: isDark ? const Color(0xFF27362A) : Colors.white,
      ),
      iconTheme: IconThemeData(color: colors.primary),
      listTileTheme: ListTileThemeData(iconColor: colors.primary),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark
            ? const Color(0xFF203A25)
            : const Color(0xFFE7F3E7),
        indicatorColor: colors.secondaryContainer,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
        errorMaxLines: 3,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(style: buttonStyle),
      filledButtonTheme: FilledButtonThemeData(style: buttonStyle),
    );
  }
}
