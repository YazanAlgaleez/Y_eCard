import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/utils/app_animations.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../core/widgets/responsive_page_container.dart';
import '../../auth/data/repositories/user_repository.dart';
import '../../auth/logic/cubit/user_profile_cubit.dart';
import '../../auth/logic/cubit/user_profile_state.dart';
import '../../printer/cubit/printer_cubit.dart';
import '../../printer/cubit/printer_state.dart';
import '../data/mock_store_data.dart';
import '../models/order_model.dart';
import '../models/store_transaction_model.dart';
import '../widgets/app_surface_card.dart';
import '../widgets/screen_back_header.dart';
import '../widgets/transaction_history_card.dart';

/// Real-time transaction history screen with two tabs: Purchases and Balance transfers.
class TransactionsHistoryScreen extends StatefulWidget {
  const TransactionsHistoryScreen({super.key});

  @override
  State<TransactionsHistoryScreen> createState() =>
      _TransactionsHistoryScreenState();
}

class _TransactionsHistoryScreenState extends State<TransactionsHistoryScreen> {
  final UserRepository _userRepository = UserRepository();
  bool _showPurchases = true;

  void _reprintTransaction(
    BuildContext context,
    StoreTransactionModel transaction,
  ) {
    final printerCubit = context.read<PrinterCubit>();
    if (!printerCubit.state.isConnected) {
      final layout = ResponsiveLayout.of(context);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            width: layout.floatingSnackBarWidth,
            content: Text(
              context.tr(
                'يرجى توصيل الطابعة الحرارية من الإعدادات أولاً',
                'Please connect the thermal printer from settings first',
              ),
            ),
          ),
        );
      return;
    }

    printerCubit.printReceipt(transaction.toReceiptPrintData());
  }

  @override
  Widget build(BuildContext context) {
    final layout = ResponsiveLayout.of(context);
    final profileState = context.watch<UserProfileCubit>().state;

    return Scaffold(
      body: ResponsivePageContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: layout.itemSpacing),
            ScreenBackHeader(
              title: context.tr(
                'سجل العمليات وإعادة الطباعة',
                'Transactions & Reprint',
              ),
            ),
            SizedBox(height: layout.smallSpacing),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<bool>(
                segments: [
                  ButtonSegment<bool>(
                    value: true,
                    icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                    label: Text(
                      context.tr('عمليات الشراء', 'Purchases'),
                    ),
                  ),
                  ButtonSegment<bool>(
                    value: false,
                    icon: const Icon(
                      Icons.account_balance_wallet_outlined,
                      size: 18,
                    ),
                    label: Text(
                      context.tr('الرصيد', 'Balance'),
                    ),
                  ),
                ],
                selected: {_showPurchases},
                onSelectionChanged: (selection) {
                  setState(() => _showPurchases = selection.first);
                },
              ),
            ),
            SizedBox(height: layout.itemSpacing),
            Expanded(
              child: profileState is! UserProfileLoaded
                  ? Center(
                      child: Text(
                        context.tr(
                          'يرجى تسجيل الدخول لعرض السجل الفعلي',
                          'Please sign in to view your real history',
                        ),
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    )
                  : _showPurchases
                      ? _buildPurchasesList(
                          context,
                          profileState.user.uid,
                          layout,
                        )
                      : _buildBalanceTransfersList(
                          context,
                          profileState.user.uid,
                          layout,
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPurchasesList(
    BuildContext context,
    String uid,
    ResponsiveLayout layout,
  ) {
    return BlocConsumer<PrinterCubit, PrinterState>(
      listenWhen: (previous, current) =>
          previous.statusMessage != current.statusMessage ||
          previous.status != current.status,
      listener: (context, printerState) {
        final messenger = ScaffoldMessenger.of(context);
        if (printerState.errorMessage != null) {
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                width: layout.floatingSnackBarWidth,
                content: Text(printerState.errorMessage!),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
        } else if (printerState.status == PrinterStatus.printSuccess &&
            printerState.statusMessage != null) {
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                width: layout.floatingSnackBarWidth,
                content: Text(printerState.statusMessage!),
                backgroundColor: AppColors.emeraldMint,
              ),
            );
        }
      },
      builder: (context, printerState) {
        final isPrinting = printerState.status == PrinterStatus.printing;
        return StreamBuilder<List<OrderModel>>(
          stream: _userRepository.watchUserOrders(uid),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final orders = snapshot.data ?? [];
            if (orders.isEmpty) {
              return Center(
                child: Text(
                  context.tr(
                    'لا توجد عمليات شراء مسجلة بعد',
                    'No purchases recorded yet',
                  ),
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              );
            }

            final transactions =
                orders.map((o) => o.toStoreTransaction()).toList();

            return ListView.separated(
              padding: EdgeInsets.only(bottom: layout.listBottomPadding),
              itemCount: transactions.length,
              separatorBuilder: (_, __) =>
                  SizedBox(height: layout.smallSpacing),
              itemBuilder: (context, index) {
                final transaction = transactions[index];
                return StaggeredFadeSlideItem(
                  index: index,
                  child: TransactionHistoryCard(
                    transaction: transaction,
                    isPrinting: isPrinting,
                    onReprint: () => _reprintTransaction(context, transaction),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildBalanceTransfersList(
    BuildContext context,
    String uid,
    ResponsiveLayout layout,
  ) {
    return StreamBuilder<List<AdminTransferModel>>(
      stream: _userRepository.watchUserReceivedTransfers(uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final transfers = snapshot.data ?? [];
        if (transfers.isEmpty) {
          return Center(
            child: Text(
              context.tr(
                'لا توجد تحويلات رصيد مسجلة بعد',
                'No balance transfers recorded yet',
              ),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          );
        }

        return ListView.separated(
          padding: EdgeInsets.only(bottom: layout.listBottomPadding),
          itemCount: transfers.length,
          separatorBuilder: (_, __) => SizedBox(height: layout.smallSpacing),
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
                    backgroundColor:
                        AppColors.emeraldMint.withValues(alpha: 0.16),
                    child: const Icon(
                      Icons.arrow_downward_rounded,
                      color: AppColors.emeraldMint,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr(
                            'شحن رصيد من الإدارة',
                            'Balance Top-Up from Admin',
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        if (timeLabel.isNotEmpty)
                          Text(
                            timeLabel,
                            style: Theme.of(context).textTheme.bodySmall,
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
    );
  }
}
