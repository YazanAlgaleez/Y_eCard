import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_animations.dart';
import '../../../core/utils/responsive_layout.dart';
import '../utils/store_localization.dart';

/// Horizontal scrollable category filter chips for the product catalog with smooth transitions.
class CategoryFilterBar extends StatelessWidget {
  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onCategorySelected;

  const CategoryFilterBar({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inactiveBackground =
        isDark ? AppColors.darkElevatedSurface : AppColors.lightElevatedSurface;

    final layout = ResponsiveLayout.of(context);

    return SizedBox(
      height: layout.filterBarHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => SizedBox(width: layout.smallSpacing),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = selectedCategory == category;

          return InteractiveScaleBounce(
            onTap: () => onCategorySelected(category),
            pressedScale: 0.95,
            child: AnimatedContainer(
              duration: AppAnimations.fast,
              curve: AppAnimations.defaultCurve,
              padding: EdgeInsets.symmetric(
                horizontal: layout.scaleWidth(16, minFactor: 0.88, maxFactor: 1.2),
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primaryViolet
                    : inactiveBackground,
                borderRadius: BorderRadius.circular(AppDimensions.chipRadius),
              ),
              child: Center(
                child: AnimatedDefaultTextStyle(
                  duration: AppAnimations.fast,
                  curve: AppAnimations.defaultCurve,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                    color: isSelected ? AppColors.pureWhite : Theme.of(context).textTheme.bodyMedium?.color,
                  ),
                  child: Text(
                    StoreLocalization.category(context, category),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
