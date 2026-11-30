import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/app_animations.dart';

/// An elegant skeleton loading placeholder card with a smooth shimmer sweep effect.
class SkeletonCard extends StatelessWidget {
  final double? width;
  final double? height;
  final double borderRadius;

  const SkeletonCard({
    super.key,
    this.width,
    this.height,
    this.borderRadius = AppDimensions.cardRadius,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? AppColors.darkElevatedSurface : const Color(0xFFE2E8F0);
    final highlightColor = isDark ? const Color(0xFF263042) : const Color(0xFFF1F5F9);

    return ShimmerSweepEffect(
      duration: const Duration(milliseconds: 1500),
      shimmerColor: highlightColor,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: baseColor,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            width: 1.0,
          ),
        ),
      ),
    );
  }
}

/// A grid of skeleton product cards to show during loading states.
class SkeletonProductGrid extends StatelessWidget {
  final int itemCount;
  final int crossAxisCount;
  final double childAspectRatio;
  final double spacing;

  const SkeletonProductGrid({
    super.key,
    this.itemCount = 6,
    this.crossAxisCount = 2,
    this.childAspectRatio = 0.82,
    this.spacing = AppDimensions.itemSpacing,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: spacing,
        mainAxisSpacing: spacing,
        childAspectRatio: childAspectRatio,
      ),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        return const SkeletonCard();
      },
    );
  }
}
