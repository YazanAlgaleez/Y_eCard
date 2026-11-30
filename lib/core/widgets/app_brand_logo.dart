import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Centralized brand emblem for Y eCard with gradient styling and soft glow.
class AppBrandLogo extends StatelessWidget {
  final double size;
  final double fontSize;
  final double borderRadius;
  final bool showGlow;

  const AppBrandLogo({
    super.key,
    this.size = 56.0,
    this.fontSize = 30.0,
    this.borderRadius = 16.0,
    this.showGlow = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryViolet,
            AppColors.emeraldMint,
          ],
        ),
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: AppColors.primaryViolet.withValues(alpha: 0.35),
                  blurRadius: size * 0.45,
                  offset: Offset(0, size * 0.15),
                ),
                BoxShadow(
                  color: AppColors.emeraldMint.withValues(alpha: 0.25),
                  blurRadius: size * 0.35,
                  offset: Offset(0, size * 0.1),
                ),
              ]
            : null,
      ),
      child: Center(
        child: Text(
          'Y',
          style: TextStyle(
            color: AppColors.pureWhite,
            fontWeight: FontWeight.w900,
            fontSize: fontSize,
            letterSpacing: -0.5,
          ),
        ),
      ),
    );
  }
}