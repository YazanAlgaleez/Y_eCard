import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_animations.dart';

/// Lightweight bordered surface card with smooth touch feedback and animations.
class AppSurfaceCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final bool isSelected;
  final Color? backgroundColor;
  final VoidCallback? onTap;

  const AppSurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppDimensions.cardPadding),
    this.borderRadius = AppDimensions.cardRadius,
    this.isSelected = false,
    this.backgroundColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final resolvedSurface = backgroundColor ??
        (isDark ? AppColors.darkSurface : AppColors.lightSurface);
    final resolvedBorder = isSelected
        ? AppColors.primaryViolet
        : (isDark ? AppColors.darkBorder : AppColors.lightBorder);

    final radius = BorderRadius.circular(borderRadius);

    final cardContent = AnimatedContainer(
      duration: AppAnimations.fast,
      curve: AppAnimations.defaultCurve,
      decoration: BoxDecoration(
        color: resolvedSurface,
        borderRadius: radius,
        border: Border.all(
          color: resolvedBorder,
          width: isSelected ? 1.5 : 1.0,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: onTap == null
            ? Padding(padding: padding, child: child)
            : InkWell(
                onTap: onTap,
                borderRadius: radius,
                child: Padding(padding: padding, child: child),
              ),
      ),
    );

    if (onTap != null) {
      return InteractiveScaleBounce(
        onTap: onTap,
        pressedScale: 0.98,
        child: cardContent,
      );
    }

    return cardContent;
  }
}
