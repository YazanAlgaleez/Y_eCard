import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/app_animations.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../core/widgets/responsive_page_container.dart';
import '../../printer/cubit/printer_cubit.dart';
import '../../printer/cubit/printer_state.dart';
import '../data/mock_store_data.dart';
import '../widgets/screen_back_header.dart';
import '../widgets/transaction_history_card.dart';

/// Independent transaction history screen with instant thermal re-print functionality.
class TransactionsHistoryScreen extends StatelessWidget {
  const TransactionsHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final layout = ResponsiveLayout.of(context);

    return Scaffold(
      body: ResponsivePageContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: layout.itemSpacing),
            const ScreenBackHeader(title: 'سجل العمليات وإعادة الطباعة'),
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

                  return ListView.separated(
                    padding: EdgeInsets.only(bottom: layout.listBottomPadding),
                    itemCount: MockStoreData.recentTransactions.length,
                    separatorBuilder: (_, __) =>
                        SizedBox(height: layout.smallSpacing),
                    itemBuilder: (context, index) {
                      final transaction =
                          MockStoreData.recentTransactions[index];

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
                                      'يرجى توصيل الطابعة الحرارية من الإعدادات أولاً',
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
