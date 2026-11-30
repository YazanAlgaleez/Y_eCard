import '../../printer/models/receipt_print_data.dart';

/// Represents a wallet or purchase history entry shown in the account screen.
class StoreTransactionModel {
  final String title;
  final String subtitle;
  final String amountLabel;
  final bool isCredit;
  final bool isPrintable;
  final String? orderNumber;
  final String? timestamp;
  final String? referenceLabel;
  final String? referenceValue;
  final double? numericAmount;

  const StoreTransactionModel({
    required this.title,
    required this.subtitle,
    required this.amountLabel,
    this.isCredit = false,
    this.isPrintable = true,
    this.orderNumber,
    this.timestamp,
    this.referenceLabel,
    this.referenceValue,
    this.numericAmount,
  });

  /// Converts this transaction into printable receipt data for thermal printing.
  ReceiptPrintData toReceiptPrintData({
    required double currentBalance,
    required String currencyLabel,
  }) {
    return ReceiptPrintData(
      operationType: isCredit ? 'إيداع رصيد' : 'شراء بطاقة/شحن',
      itemTitle: title,
      quantity: 1,
      totalPrice: numericAmount ?? 0.0,
      currencyLabel: currencyLabel,
      referenceLabel: referenceLabel ?? (isCredit ? 'طريقة الإيداع' : 'رقم المرجع'),
      referenceValue: referenceValue ?? subtitle,
      orderNumber: orderNumber ?? 'ORD-000000',
      timestamp: timestamp ?? 'الآن',
      remainingBalance: currentBalance,
    );
  }
}
