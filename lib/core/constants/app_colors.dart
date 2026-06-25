import 'package:flutter/material.dart';

abstract final class AppColors {
  static bool isDark = false;

  // Brand
  static Color get primary => const Color(0xFF1A73E8);
  static Color get primaryDark => const Color(0xFF0D47A1);
  static Color get primaryLight => const Color(0xFF4FC3F7);
  static Color get secondary => const Color(0xFF00BCD4);
  static Color get accent => const Color(0xFF00E5FF);

  // Surfaces
  static Color get background => isDark ? const Color(0xFF0A0E1A) : const Color(0xFFF4F6FA);
  static Color get surface => isDark ? const Color(0xFF121828) : Colors.white;
  static Color get surfaceCard => isDark ? const Color(0xFF1C2438) : const Color(0xFFFFFFFF);
  static Color get surfaceElevated => isDark ? const Color(0xFF232D42) : const Color(0xFFF2F4F7);
  static Color get surfaceVariant => isDark ? const Color(0xFF2A3550) : const Color(0xFFE4E7EC);

  // Text
  static Color get textPrimary => isDark ? const Color(0xFFE8EDF5) : const Color(0xFF1D2939);
  static Color get textSecondary => isDark ? const Color(0xFF8A9BBE) : const Color(0xFF475467);
  static Color get textHint => isDark ? const Color(0xFF4A5568) : const Color(0xFF98A2B3);

  // High Contrast
  static Color get onPrimary => Colors.white;
  static Color get onSecondary => Colors.white;
  static Color get onSurface => isDark ? const Color(0xFFE8EDF5) : const Color(0xFF1D2939);
  static Color get onBackground => isDark ? const Color(0xFFE8EDF5) : const Color(0xFF1D2939);

  // Utility
  static Color get border => isDark ? const Color(0xFF2A3550) : const Color(0xFFE4E7EC);
  static Color get divider => isDark ? const Color(0xFF1E2A40) : const Color(0xFFF2F4F7);

  // Status
  static Color get error => const Color(0xFFFF5252);
  static Color get onError => Colors.white;
  static Color get success => const Color(0xFF00E676);
  static Color get warning => const Color(0xFFFFD740);
  static Color get info => const Color(0xFF40C4FF);

  // Network Status
  static Color get online => const Color(0xFF00E676);
  static Color get offline => const Color(0xFFFF5252);
  static Color get scanning => const Color(0xFF40C4FF);
  static Color get limited => const Color(0xFFFFD740);

  // Gradients
  static List<Color> get primaryGradient => [const Color(0xFF1A73E8), const Color(0xFF0D47A1)];
  static List<Color> get successGradient => [const Color(0xFF00E676), const Color(0xFF00BFA5)];
  static List<Color> get cardGradient => isDark 
      ? [const Color(0xFF1C2438), const Color(0xFF232D42)]
      : [const Color(0xFFFFFFFF), const Color(0xFFF2F4F7)];
  static List<Color> get scanGradient => [const Color(0xFF1A73E8), const Color(0xFF00BCD4)];
}