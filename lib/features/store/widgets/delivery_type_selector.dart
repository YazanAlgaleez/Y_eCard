import 'package:flutter/material.dart';

import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import 'app_surface_card.dart';

/// Segmented control allowing the user to pick between direct Player ID top-up
/// and instant voucher code delivery.
class DeliveryTypeSelector extends StatelessWidget {
  final bool isDirectIdSelected;
  final ValueChanged<bool> onDeliveryTypeChanged;

  const DeliveryTypeSelector({
    super.key,
    required this.isDirectIdSelected,
    required this.onDeliveryTypeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      padding: const EdgeInsets.all(4),
      borderRadius: AppDimensions.inputRadius,
      child: Row(
        children: [
          Expanded(
            child: _DeliverySegmentButton(
              label: context.tr('شحن مباشر ID', 'Direct Top-Up ID'),
              isSelected: isDirectIdSelected,
              onTap: () => onDeliveryTypeChanged(true),
            ),
          ),
          Expanded(
            child: _DeliverySegmentButton(
              label: context.tr('شراء كود', 'Buy Code'),
              isSelected: !isDirectIdSelected,
              onTap: () => onDeliveryTypeChanged(false),
            ),
          ),
        ],
      ),
    );
  }
}

class _DeliverySegmentButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _DeliverySegmentButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.badgeRadius),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 42),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryViolet : Colors.transparent,
            borderRadius: BorderRadius.circular(AppDimensions.badgeRadius),
          ),
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: isSelected ? AppColors.pureWhite : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
