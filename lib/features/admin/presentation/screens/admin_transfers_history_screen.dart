import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../../../../core/widgets/responsive_page_container.dart';
import '../../../auth/data/repositories/user_repository.dart';
import '../../../store/data/mock_store_data.dart';
import '../../../store/widgets/app_surface_card.dart';
import '../../../store/widgets/screen_back_header.dart';

/// Displays the admin's history of balance transfers to users.
class AdminTransfersHistoryScreen extends StatelessWidget {
  final String adminUid;

  const AdminTransfersHistoryScreen({super.key, required this.adminUid});

  @override
  Widget build(BuildContext context) {
    final layout = ResponsiveLayout.of(context);
    final userRepository = UserRepository();

    return Scaffold(
      body: ResponsivePageContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: layout.itemSpacing),
            ScreenBackHeader(
              title: context.tr('سجل تحويلات الأدمن', 'Admin Transfer History'),
            ),
            SizedBox(height: layout.itemSpacing),
            Expanded(
              child: StreamBuilder<List<AdminTransferModel>>(
                stream: userRepository.watchAdminTransfers(adminUid),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final transfers = snapshot.data ?? [];
                  if (transfers.isEmpty) {
                    return Center(
                      child: Text(
                        context.tr(
                          'لا توجد تحويلات مسجلة بعد',
                          'No transfers recorded yet',
                        ),
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: EdgeInsets.only(bottom: layout.listBottomPadding),
                    itemCount: transfers.length,
                    separatorBuilder: (_, __) =>
                        SizedBox(height: layout.smallSpacing),
                    itemBuilder: (context, index) {
                      final transfer = transfers[index];
                      final timeLabel = transfer.createdAt != null
                          ? '${transfer.createdAt!.year}-${transfer.createdAt!.month.toString().padLeft(2, '0')}-${transfer.createdAt!.day.toString().padLeft(2, '0')} ${transfer.createdAt!.hour.toString().padLeft(2, '0')}:${transfer.createdAt!.minute.toString().padLeft(2, '0')}'
                          : '';

                      return AppSurfaceCard(
                        padding: EdgeInsets.all(layout.cardPadding),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: AppColors.emeraldMint
                                  .withValues(alpha: 0.16),
                              child: const Icon(
                                Icons.send_rounded,
                                color: AppColors.emeraldMint,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    transfer.targetUserName.isNotEmpty
                                        ? transfer.targetUserName
                                        : transfer.targetUserEmail,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                  if (timeLabel.isNotEmpty)
                                    Text(
                                      timeLabel,
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                    ),
                                ],
                              ),
                            ),
                            Text(
                              '+${transfer.amount.toStringAsFixed(2)} ${MockStoreData.currencyLabel}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.emeraldMint,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
