import 'package:flutter/material.dart';

import 'app_fonts.dart';

/// Centralized typographic text styles for titles, body, and action buttons.
abstract final class AppTextStyles {
  // Headings
  static const TextStyle headlineSmall = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: 21,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.4,
  );

  static const TextStyle titleLarge = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: 19,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle titleMedium = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: 15,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle titleSmall = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: 14,
    fontWeight: FontWeight.bold,
  );

  // Body Texts
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: 14,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: 13,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: 12,
  );

  // Labels & Actions
  static const TextStyle labelMedium = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: 12,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle primaryButton = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: 15,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle secondaryButton = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: 14,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle inputHint = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: 13,
  );
}
