import '../../../core/storage/app_local_storage.dart';
import '../models/order_model.dart';
import '../models/store_transaction_model.dart';

/// Repository that manages store transactions and persistent order history.
class OrdersRepository {
  final AppLocalStorage? _storage;

  const OrdersRepository({AppLocalStorage? storage}) : _storage = storage;

  /// Loads all real user transactions from persistent local storage.
  List<StoreTransactionModel> getTransactions() {
    final persistentOrders = _storage?.getOrders() ?? [];
    return persistentOrders
        .map((order) => order.toStoreTransaction())
        .toList();
  }

  /// Saves a newly completed order into persistent local storage.
  Future<bool> recordOrder(OrderModel order) async {
    final storage = _storage;
    if (storage == null) return false;
    return await storage.addOrder(order);
  }
}
