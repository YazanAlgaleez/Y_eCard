import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Reusable visual effects including shadows, gradients, and border radii.
abstract final class AppEffects {
  // Border Radii
  static const BorderRadius radius8 = BorderRadius.all(Radius.circular(8.0));
  static const BorderRadius radius10 = BorderRadius.all(Radius.circular(10.0));
  static const BorderRadius radius12 = BorderRadius.all(Radius.circular(12.0));
  static const BorderRadius radius16 = BorderRadius.all(Radius.circular(16.0));
  static const BorderRadius radius18 = BorderRadius.all(Radius.circular(18.0));
  static const BorderRadius radius20 = BorderRadius.all(Radius.circular(20.0));
  static const BorderRadius radius22 = BorderRadius.all(Radius.circular(22.0));

  static const BorderRadius bottomSheetRadius = BorderRadius.vertical(
    top: Radius.circular(20.0),
  );

  // Common Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [
      AppColors.primaryViolet,
      AppColors.accentPurple,
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient mintGradient = LinearGradient(
    colors: [
      AppColors.emeraldMint,
      Color(0xFF059669),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkCardGradient = LinearGradient(
    colors: [
      Color(0xFF1E2638),
      Color(0xFF141923),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Box Shadows
  static const List<BoxShadow> lightSoftShadow = [
    BoxShadow(
      color: Color(0x0D000000), // ~5% opacity black
      blurRadius: 10,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> darkSoftShadow = [
    BoxShadow(
      color: Color(0x33000000), // ~20% opacity black
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> primaryGlow = [
    BoxShadow(
      color: Color(0x407C3AED), // 25% primaryViolet
      blurRadius: 16,
      offset: Offset(0, 6),
    ),
  ];
}
