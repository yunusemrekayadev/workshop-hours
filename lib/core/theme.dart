import 'package:flutter/material.dart';

ThemeData workshopTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final colors = ColorScheme.fromSeed(
    seedColor: const Color(0xff224490),
    brightness: brightness,
    surface: dark ? const Color(0xff141923) : const Color(0xfff5f6fb),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: colors,
    appBarTheme: AppBarTheme(
      centerTitle: false,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        color: colors.onSurface,
        fontWeight: FontWeight.w800,
        fontSize: 22,
        letterSpacing: -0.6,
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
  );
}
