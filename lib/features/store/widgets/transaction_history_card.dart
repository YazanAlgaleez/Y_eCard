import 'package:flutter/material.dart';

import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_animations.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../core/widgets/copy_badge_button.dart';
import '../models/store_transaction_model.dart';
import 'app_surface_card.dart';

/// Displays a single wallet or purchase history entry with interactive re-print and copy actions.
class TransactionHistoryCard extends StatelessWidget {
  final StoreTransactionModel transaction;
  final bool showPrintButton;
  final bool isPrinting;
  final VoidCallback? onPrintPressed;

  const TransactionHistoryCard({
    super.key,
    required this.transaction,
    required this.showPrintButton,
    this.isPrinting = false,
    this.onPrintPressed,
  });

  @override
  Widget build(BuildContext context) {
    final layout = ResponsiveLayout.of(context);
    final copyValue = transaction.referenceValue ??
        (transaction.subtitle.contains(': ')
            ? transaction.subtitle.split(': ').last
            : transaction.subtitle);

    return AppSurfaceCard(
      padding: EdgeInsets.all(layout.cardPadding),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: (transaction.isCredit
                      ? AppColors.emeraldMint
                      : AppColors.primaryViolet)
                  .withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppDimensions.badgeRadius),
            ),
            child: Icon(
              transaction.isCredit
                  ? Icons.account_balance_wallet_rounded
                  : Icons.shopping_bag_rounded,
              color: transaction.isCredit
                  ? AppColors.emeraldMint
                  : AppColors.primaryViolet,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        transaction.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    if (transaction.isPrintable && copyValue.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      CopyBadgeButton(
                        textToCopy: copyValue,
                        showLabel: false,
                        padding: const EdgeInsets.all(4),
                      ),
                    ],
                    if (transaction.timestamp != null) ...[
                      const SizedBox(width: 6),
                      Text(
                        '• ${transaction.timestamp}',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 10),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                transaction.amountLabel,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: transaction.isCredit ? AppColors.emeraldMint : null,
                ),
              ),
              if (transaction.isPrintable) ...[
                const SizedBox(height: 4),
                AnimatedPressCard(
                  onTap: onPrintPressed,
                  pressedScale: 0.92,
                  child: InkWell(
                    onTap: onPrintPressed,
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: showPrintButton
                            ? AppColors.emeraldMint.withValues(alpha: 0.15)
                            : Theme.of(context).dividerColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isPrinting)
                            const SizedBox(
                              width: 12,
                              height: 12,
                              child: CircularProgressIndicator(strokeWidth: 1.5),
                            )
                          else
                            Icon(
                              Icons.print_rounded,
                              size: 13,
                              color: showPrintButton
                                  ? AppColors.emeraldMint
                                  : Theme.of(context).textTheme.bodySmall?.color,
                            ),
                          const SizedBox(width: 4),
                          Text(
                            context.tr('إعادة طباعة', 'Reprint'),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: showPrintButton
                                  ? AppColors.emeraldMint
                                  : Theme.of(context).textTheme.bodySmall?.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
