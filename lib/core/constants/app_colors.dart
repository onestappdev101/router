import 'package:flutter/material.dart';

abstract final class AppColors {
  // Brand
  static const Color primary = Color(0xFF1A73E8);
  static const Color primaryDark = Color(0xFF0D47A1);
  static const Color primaryLight = Color(0xFF4FC3F7);
  static const Color secondary = Color(0xFF00BCD4);
  static const Color accent = Color(0xFF00E5FF);

  // Surfaces
  static const Color background = Color(0xFF0A0E1A);
  static const Color surface = Color(0xFF121828);
  static const Color surfaceCard = Color(0xFF1C2438);
  static const Color surfaceElevated = Color(0xFF232D42);
  static const Color surfaceVariant = Color(0xFF2A3550);

  // Text
  static const Color textPrimary = Color(0xFFE8EDF5);
  static const Color textSecondary = Color(0xFF8A9BBE);
  static const Color textHint = Color(0xFF4A5568);

  // High Contrast
  static const Color onPrimary = Colors.white;
  static const Color onSecondary = Colors.white;
  static const Color onSurface = Color(0xFFE8EDF5);
  static const Color onBackground = Color(0xFFE8EDF5);

  // Utility
  static const Color border = Color(0xFF2A3550);
  static const Color divider = Color(0xFF1E2A40);

  // Status
  static const Color error = Color(0xFFFF5252);
  static const Color onError = Colors.white;
  static const Color success = Color(0xFF00E676);
  static const Color warning = Color(0xFFFFD740);
  static const Color info = Color(0xFF40C4FF);

  // Network Status
  static const Color online = Color(0xFF00E676);
  static const Color offline = Color(0xFFFF5252);
  static const Color scanning = Color(0xFF40C4FF);
  static const Color limited = Color(0xFFFFD740);

  // Gradients
  static const List<Color> primaryGradient = [Color(0xFF1A73E8), Color(0xFF0D47A1)];
  static const List<Color> successGradient = [Color(0xFF00E676), Color(0xFF00BFA5)];
  static const List<Color> cardGradient = [Color(0xFF1C2438), Color(0xFF232D42)];
  static const List<Color> scanGradient = [Color(0xFF1A73E8), Color(0xFF00BCD4)];
}