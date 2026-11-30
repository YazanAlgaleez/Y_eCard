import '../../../core/storage/app_local_storage.dart';
import '../models/order_model.dart';
import '../models/store_transaction_model.dart';
import 'mock_store_data.dart';

/// Repository that manages store transactions and persistent order history.
class OrdersRepository {
  final AppLocalStorage? _storage;

  const OrdersRepository({AppLocalStorage? storage}) : _storage = storage;

  /// Loads all transactions combining persistent user orders and initial store activity.
  List<StoreTransactionModel> getTransactions() {
    final persistentOrders = _storage?.getOrders() ?? [];

    if (persistentOrders.isEmpty) {
      return MockStoreData.recentTransactions;
    }

    final convertedOrders =
        persistentOrders.map((order) => order.toStoreTransaction()).toList();

    return [
      ...convertedOrders,
      ...MockStoreData.recentTransactions,
    ];
  }

  /// Saves a newly completed order into persistent local storage.
  Future<bool> recordOrder(OrderModel order) async {
    final storage = _storage;
    if (storage == null) return false;
    return await storage.addOrder(order);
  }
}
