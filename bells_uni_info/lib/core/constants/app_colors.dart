// Bells University of Technology brand colors
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Brand — Deep Navy Blue
  static const Color primary = Color(0xFF0A1628);
  static const Color primaryLight = Color(0xFF1E3A5F);
  static const Color primaryMid = Color(0xFF153254);

  // Accent — Gold (University color)
  static const Color accent = Color(0xFFD4A017);
  static const Color accentLight = Color(0xFFE8C547);
  static const Color accentDark = Color(0xFFB8860B);

  // Secondary — Teal
  static const Color secondary = Color(0xFF00897B);
  static const Color secondaryLight = Color(0xFF4DB6AC);

  // Neutrals
  static const Color white = Color(0xFFFFFFFF);
  static const Color offWhite = Color(0xFFF8F9FC);
  static const Color surface = Color(0xFFF2F4F8);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFF1A2744);

  // Dark Mode Surfaces
  static const Color darkBg = Color(0xFF080F1E);
  static const Color darkSurface = Color(0xFF111C30);
  static const Color darkCard = Color(0xFF162038);
  static const Color darkBorder = Color(0xFF243456);

  // Text
  static const Color textPrimary = Color(0xFF0A1628);
  static const Color textSecondary = Color(0xFF4A5568);
  static const Color textMuted = Color(0xFF8896A7);
  static const Color textLight = Color(0xFFFFFFFF);
  static const Color textDarkPrimary = Color(0xFFEDF2FF);
  static const Color textDarkSecondary = Color(0xFFA0AEC0);

  // Status
  static const Color success = Color(0xFF38A169);
  static const Color error = Color(0xFFE53E3E);
  static const Color warning = Color(0xFFDD6B20);
  static const Color info = Color(0xFF3182CE);

  // Role Colors
  static const Color studentColor = Color(0xFF4299E1);
  static const Color staffColor = Color(0xFF9F7AEA);
  static const Color secretaryColor = Color(0xFF48BB78);
  static const Color adminColor = Color(0xFFED8936);
  static const Color hodColor = Color(0xFFE53E3E);
  static const Color deanColor = Color(0xFFD4A017);

  // Gradient presets
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryLight, primary],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accentLight, accentDark],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0A1628), Color(0xFF1E3A5F)],
  );
}
