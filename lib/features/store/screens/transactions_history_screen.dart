import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/storage/app_local_storage.dart';
import '../../../core/utils/app_animations.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../core/widgets/responsive_page_container.dart';
import '../../printer/cubit/printer_cubit.dart';
import '../../printer/cubit/printer_state.dart';
import '../data/mock_store_data.dart';
import '../data/orders_repository.dart';
import '../models/store_transaction_model.dart';
import '../widgets/screen_back_header.dart';
import '../widgets/transaction_history_card.dart';

/// Independent transaction history screen with persistent order retrieval and thermal re-print functionality.
class TransactionsHistoryScreen extends StatelessWidget {
  const TransactionsHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final layout = ResponsiveLayout.of(context);
    final storage = RepositoryProvider.of<AppLocalStorage?>(context, listen: false);
    final ordersRepo = OrdersRepository(storage: storage);
    final List<StoreTransactionModel> transactions = ordersRepo.getTransactions();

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
            SizedBox(height: layout.itemSpacing),
            Expanded(
              child: BlocConsumer<PrinterCubit, PrinterState>(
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

                  if (transactions.isEmpty) {
                    return Center(
                      child: Text(
                        context.tr(
                          'لا توجد عمليات مسجلة بعد',
                          'No transactions yet',
                        ),
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: EdgeInsets.only(bottom: layout.listBottomPadding),
                    itemCount: transactions.length,
                    separatorBuilder: (_, __) =>
                        SizedBox(height: layout.smallSpacing),
                    itemBuilder: (context, index) {
                      final transaction = transactions[index];

                      return StaggeredEntranceItem(
                        index: index,
                        itemDelay: const Duration(milliseconds: 50),
                        child: TransactionHistoryCard(
                          transaction: transaction,
                          showPrintButton: printerState.isConnected,
                          isPrinting: isPrinting,
                          onPrintPressed: () {
                            if (!printerState.isConnected) {
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    width: layout.floatingSnackBarWidth,
                                    content: const Text(
                                      context.tr(
              'يرجى توصيل الطابعة الحرارية من الإعدادات أولاً',
              'Please connect the thermal printer from settings first',
            ),
                                    ),
                                  ),
                                );
                              return;
                            }

                            final printData = transaction.toReceiptPrintData(
                              currentBalance: MockStoreData.walletBalance,
                              currencyLabel: MockStoreData.currencyLabel,
                            );

                            context.read<PrinterCubit>().printReceipt(printData);
                          },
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
