import '../../printer/models/receipt_print_data.dart';
import 'store_transaction_model.dart';

/// Represents a persistent order or transaction in the local storage and store history.
class OrderModel {
  final String orderNumber;
  final String title;
  final String subtitle;
  final double amount;
  final String currency;
  final String timestamp;
  final bool isDirectId;
  final String referenceLabel;
  final String referenceValue;
  final String? voucherCode;
  final int quantity;
  final bool isPrintable;

  const OrderModel({
    required this.orderNumber,
    required this.title,
    required this.subtitle,
    required this.amount,
    this.currency = 'د.أ',
    required this.timestamp,
    this.isDirectId = false,
    required this.referenceLabel,
    required this.referenceValue,
    this.voucherCode,
    this.quantity = 1,
    this.isPrintable = true,
  });

  /// Serializes [OrderModel] to JSON map for local storage.
  Map<String, dynamic> toJson() {
    return {
      'orderNumber': orderNumber,
      'title': title,
      'subtitle': subtitle,
      'amount': amount,
      'currency': currency,
      'timestamp': timestamp,
      'isDirectId': isDirectId,
      'referenceLabel': referenceLabel,
      'referenceValue': referenceValue,
      'voucherCode': voucherCode,
      'quantity': quantity,
      'isPrintable': isPrintable,
    };
  }

  /// Deserializes JSON map to [OrderModel] with safe fallbacks.
  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      orderNumber: json['orderNumber'] as String? ?? 'ORD-000000',
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] as String? ?? 'د.أ',
      timestamp: json['timestamp'] as String? ?? '',
      isDirectId: json['isDirectId'] as bool? ?? false,
      referenceLabel: json['referenceLabel'] as String? ?? 'رقم المرجع',
      referenceValue: json['referenceValue'] as String? ?? '',
      voucherCode: json['voucherCode'] as String?,
      quantity: json['quantity'] as int? ?? 1,
      isPrintable: json['isPrintable'] as bool? ?? true,
    );
  }

  /// Converts this [OrderModel] to a [StoreTransactionModel] for display in transaction lists.
  StoreTransactionModel toStoreTransaction() {
    return StoreTransactionModel(
      title: title,
      subtitle: subtitle,
      amountLabel: '-${amount.toStringAsFixed(2)} $currency',
      orderNumber: orderNumber,
      timestamp: timestamp,
      referenceLabel: referenceLabel,
      referenceValue: referenceValue,
      numericAmount: amount,
      isPrintable: isPrintable,
    );
  }

  /// Converts this [OrderModel] to printable receipt data for thermal printer.
  ReceiptPrintData toReceiptPrintData({
    required double currentBalance,
  }) {
    return ReceiptPrintData(
      operationType: isDirectId ? 'شحن مباشر ID' : 'شراء كود',
      itemTitle: title,
      quantity: quantity,
      totalPrice: amount,
      currencyLabel: currency,
      referenceLabel: referenceLabel,
      referenceValue: referenceValue,
      orderNumber: orderNumber,
      timestamp: timestamp,
      remainingBalance: currentBalance,
    );
  }
}
