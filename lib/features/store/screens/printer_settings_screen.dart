import 'package:flutter/material.dart';

import '../../../core/localization/app_strings.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../core/widgets/responsive_page_container.dart';
import '../../printer/cubit/printer_cubit.dart';
import '../../printer/cubit/printer_state.dart';
import '../../printer/models/receipt_print_data.dart';
import '../widgets/app_surface_card.dart';
import '../widgets/screen_back_header.dart';

/// Independent Bluetooth thermal printer settings screen.
class PrinterSettingsScreen extends StatefulWidget {
  const PrinterSettingsScreen({super.key});

  @override
  State<PrinterSettingsScreen> createState() => _PrinterSettingsScreenState();
}

class _PrinterSettingsScreenState extends State<PrinterSettingsScreen> {
  ReceiptPrintData _buildTestReceipt() {
    return const ReceiptPrintData(
      operationType: 'اختبار طباعة',
      itemTitle: 'إيصال تجريبي - الطابعة الحرارية',
      quantity: 1,
      totalPrice: 0.0,
      currencyLabel: 'د.أ',
      referenceLabel: 'المرجع',
      referenceValue: 'TEST-PRINT',
      orderNumber: 'ORD-1001',
      timestamp: '2026-11-27 17:45',
      remainingBalance: 0.0,
      divby: 'by ENG YAZAN ALGALEEZ',
    );
  }

  @override
  Widget build(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;
    final layout = ResponsiveLayout.of(context);

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          context.read<PrinterCubit>().clearFeedback();
        }
      },
      child: Scaffold(
        body: ResponsivePageContainer(
          child: Column(
            children: [
              SizedBox(height: layout.itemSpacing),
              ScreenBackHeader(
              title: context.tr('إعدادات الطابعة', 'Printer Settings'),
            ),
              SizedBox(height: layout.itemSpacing),
              Expanded(
                child: BlocConsumer<PrinterCubit, PrinterState>(
                  listenWhen: (previous, current) =>
                      previous.errorMessage != current.errorMessage ||
                      previous.statusMessage != current.statusMessage ||
                      previous.status != current.status,
                  listener: (context, printerState) {
                    final messenger = ScaffoldMessenger.of(context);
                    final errorMsg = printerState.errorMessage;
                    final statusMsg = printerState.statusMessage;

                    if (errorMsg != null && errorMsg.isNotEmpty) {
                      messenger
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            width: layout.floatingSnackBarWidth,
                            content: Text(errorMsg),
                            backgroundColor: errorColor,
                          ),
                        );
                    } else if (printerState.status ==
                            PrinterStatus.printSuccess &&
                        statusMsg != null &&
                        statusMsg.isNotEmpty) {
                      messenger
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            width: layout.floatingSnackBarWidth,
                            content: Text(statusMsg),
                            backgroundColor: AppColors.emeraldMint,
                          ),
                        );
                    }
                  },
                  builder: (context, printerState) {
                    final cubit = context.read<PrinterCubit>();
                    final isConnected = printerState.isConnected;
                    final isPrinting =
                        printerState.status == PrinterStatus.printing;
                    final devices = printerState.pairedDevices;
                    final showQuickConnect =
                        !isConnected && printerState.hasSavedPrinter;

                    return SingleChildScrollView(
                      padding: EdgeInsets.only(bottom: layout.listBottomPadding),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AppSurfaceCard(
                            padding: EdgeInsets.all(layout.cardPadding),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.print_rounded,
                                      color: isConnected
                                          ? AppColors.emeraldMint
                                          : Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.color,
                                    ),
                                    SizedBox(width: layout.smallSpacing),
                                    Expanded(
                                      child: Text(
                                        isConnected
                                            ? 'متصل: ${printerState.printerName ?? 'طابعة بلوتوث'}'
                                            : 'غير متصل',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: isConnected
                                              ? AppColors.emeraldMint
                                              : null,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: layout.itemSpacing),
                                if (isConnected)
                                  ElevatedButton(
                                    onPressed: printerState.isBusy
                                        ? null
                                        : cubit.disconnectPrinter,
                                    child: const Text(
                                      'فصل الطابعة',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  )
                                else ...[
                                  if (showQuickConnect) ...[
                                    ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.emeraldMint,
                                        foregroundColor: Colors.white,
                                      ),
                                      onPressed: printerState.isBusy
                                          ? null
                                          : cubit.connectToLastPrinter,
                                      icon: printerState.isConnecting
                                          ? const SizedBox(
                                              width: 16,
                                              height: 16,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: Colors.white,
                                              ),
                                            )
                                          : const Icon(Icons.flash_on_rounded),
                                      label: Text(
                                        context.tr(
                                  'اتصال سريع بـ ${printerState.lastPrinterName!}',
                                  'Quick connect to ${printerState.lastPrinterName!}',
                                ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    SizedBox(height: layout.smallSpacing),
                                  ],
                                  ElevatedButton(
                                    onPressed: printerState.isBusy
                                        ? null
                                        : cubit.loadPairedPrinters,
                                    child: Text(
                                      printerState.isScanning
                                          ? 'جاري البحث...'
                                          : 'بحث عن الطابعات المقترنة',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (printerState.errorMessage != null) ...[
                            SizedBox(height: layout.smallSpacing),
                            Text(
                              printerState.errorMessage!,
                              style: TextStyle(color: errorColor, fontSize: 13),
                            ),
                          ],
                          if (printerState.statusMessage != null) ...[
                            SizedBox(height: layout.smallSpacing),
                            Text(
                              printerState.statusMessage!,
                              style: const TextStyle(
                                color: AppColors.emeraldMint,
                                fontSize: 13,
                              ),
                            ),
                          ],
                          if (devices.isNotEmpty) ...[
                            SizedBox(height: layout.sectionSpacing),
                            Text(
                              'الطابعات المقترنة:',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            SizedBox(height: layout.smallSpacing),
                            for (final device in devices)
                              Padding(
                                padding: EdgeInsets.only(
                                  bottom: layout.smallSpacing,
                                ),
                                child: AppSurfaceCard(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: layout.cardPadding,
                                    vertical: 12,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              device.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleSmall,
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              printerState.lastPrinterMacAddress ==
                                                      device.macAddress
                                                  ? 'آخر طابعة مستخدمة • ${device.macAddress}'
                                                  : device.macAddress,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall,
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(width: layout.smallSpacing),
                                      ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          minWidth: 88,
                                          minHeight: 44,
                                        ),
                                        child: OutlinedButton(
                                          style: OutlinedButton.styleFrom(
                                            minimumSize: const Size(88, 44),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 14,
                                            ),
                                          ),
                                          onPressed: printerState.isBusy ||
                                                  printerState.connectedPrinter
                                                          ?.macAddress ==
                                                      device.macAddress
                                              ? null
                                              : () =>
                                                  cubit.connectToPrinter(device),
                                          child: Text(
                                            printerState.connectedPrinter
                                                        ?.macAddress ==
                                                    device.macAddress
                                                ? 'متصل'
                                                : 'اتصال',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                          if (isConnected) ...[
                            SizedBox(height: layout.itemSpacing),
                            ElevatedButton(
                              onPressed: isPrinting
                                  ? null
                                  : () => cubit.printReceipt(_buildTestReceipt()),
                              child: Text(
                                isPrinting
                                    ? 'جاري طباعة الإيصال التجريبي...'
                                    : 'طباعة إيصال تجريبي',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}