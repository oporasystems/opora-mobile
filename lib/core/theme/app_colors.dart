import 'package:flutter/material.dart';

/// App color palette.
/// Change these values to update the entire app's color scheme.
abstract class AppColors {
  // ===========================================
  // PRIMARY COLORS - Change these to rebrand
  // ===========================================

  /// Main brand color (soft blue)
  static const Color primary = Color(0xFF7EB8DA);

  /// Darker shade of primary
  static const Color primaryDark = Color(0xFF5A9BC4);

  /// Lighter shade of primary
  static const Color primaryLight = Color(0xFFB5D8EC);

  /// Very light shade for backgrounds
  static const Color primarySurface = Color(0xFFE8F4FA);

  // ===========================================
  // SEMANTIC COLORS
  // ===========================================

  /// Success / All good
  static const Color success = Color(0xFF81C784);

  /// Warning
  static const Color warning = Color(0xFFFFB74D);

  /// Error / Alert
  static const Color error = Color(0xFFE57373);

  /// Info
  static const Color info = Color(0xFF64B5F6);

  // ===========================================
  // NEUTRAL COLORS
  // ===========================================

  /// Text primary
  static const Color textPrimary = Color(0xFF2D3142);

  /// Text secondary
  static const Color textSecondary = Color(0xFF6B7280);

  /// Text hint / disabled
  static const Color textHint = Color(0xFF9CA3AF);

  /// Background
  static const Color background = Color(0xFFF9FAFB);

  /// Surface (cards, etc.)
  static const Color surface = Color(0xFFFFFFFF);

  /// Border / Divider
  static const Color border = Color(0xFFE5E7EB);
}

/// Alternative color schemes for easy switching.
/// To use: replace AppColors values with one of these palettes.
abstract class AppColorPalettes {
  /// Soft pink palette
  static const softPink = (
    primary: Color(0xFFF2A7B3),
    primaryDark: Color(0xFFE0899A),
    primaryLight: Color(0xFFFAD0D6),
    primarySurface: Color(0xFFFDF0F2),
  );

  /// Soft green palette
  static const softGreen = (
    primary: Color(0xFF90C9A7),
    primaryDark: Color(0xFF6FB88A),
    primaryLight: Color(0xFFBFE0CB),
    primarySurface: Color(0xFFEDF7F0),
  );

  /// Soft purple palette
  static const softPurple = (
    primary: Color(0xFFB5A8D5),
    primaryDark: Color(0xFF9688C2),
    primaryLight: Color(0xFFD6CEE8),
    primarySurface: Color(0xFFF3F0F9),
  );
}
