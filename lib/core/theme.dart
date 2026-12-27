import 'package:flutter/material.dart';

const _brandOrange = Color(0xFFFF5500);

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: _brandOrange,
    brightness: Brightness.dark,
    primary: _brandOrange,
    onPrimary: Colors.white,
    surface: const Color(0xFF121212),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: scheme.onSurface,
        fontSize: 22,
        fontWeight: FontWeight.w700,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: const Color(0xFF1A1A1A),
      indicatorColor: _brandOrange.withValues(alpha: 0.25),
      height: 64,
    ),
    sliderTheme: const SliderThemeData(
      trackHeight: 3,
      thumbShape: RoundSliderThumbShape(enabledThumbRadius: 6),
      overlayShape: RoundSliderOverlayShape(overlayRadius: 14),
    ),
  );
}
