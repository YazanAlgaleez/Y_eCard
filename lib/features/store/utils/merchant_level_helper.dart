import '../data/mock_store_data.dart';
import '../models/merchant_level_model.dart';

/// Computed merchant level status, progress, and discount based on actual withdrawals.
class MerchantLevelStatus {
  final MerchantLevelModel currentLevel;
  final MerchantLevelModel? nextLevel;
  final double discountRate;
  final double progress;
  final double currentWithdrawals;
  final double nextTargetWithdrawals;

  const MerchantLevelStatus({
    required this.currentLevel,
    required this.nextLevel,
    required this.discountRate,
    required this.progress,
    required this.currentWithdrawals,
    required this.nextTargetWithdrawals,
  });

  String get nextTierLabel => nextLevel?.title ?? 'أعلى مستوى (VIP)';

  double applyDiscount(double amount) {
    if (discountRate <= 0) return amount;
    return amount * (1.0 - discountRate);
  }
}

/// Resolves merchant level, progress, and discount rate from total withdrawals.
abstract final class MerchantLevelHelper {
  static MerchantLevelStatus fromWithdrawals(double totalWithdrawn) {
    final safeWithdrawals = totalWithdrawn < 0 ? 0.0 : totalWithdrawn;
    const levels = MockStoreData.merchantLevels;

    if (safeWithdrawals >= 5000.0) {
      return MerchantLevelStatus(
        currentLevel: levels[3],
        nextLevel: null,
        discountRate: 0.08,
        progress: 1.0,
        currentWithdrawals: safeWithdrawals,
        nextTargetWithdrawals: 5000.0,
      );
    }

    if (safeWithdrawals >= 2000.0) {
      return MerchantLevelStatus(
        currentLevel: levels[2],
        nextLevel: levels[3],
        discountRate: 0.05,
        progress: ((safeWithdrawals - 2000.0) / 3000.0).clamp(0.0, 1.0),
        currentWithdrawals: safeWithdrawals,
        nextTargetWithdrawals: 5000.0,
      );
    }

    if (safeWithdrawals >= 500.0) {
      return MerchantLevelStatus(
        currentLevel: levels[1],
        nextLevel: levels[2],
        discountRate: 0.03,
        progress: ((safeWithdrawals - 500.0) / 1500.0).clamp(0.0, 1.0),
        currentWithdrawals: safeWithdrawals,
        nextTargetWithdrawals: 2000.0,
      );
    }

    return MerchantLevelStatus(
      currentLevel: levels[0],
      nextLevel: levels[1],
      discountRate: 0.0,
      progress: (safeWithdrawals / 500.0).clamp(0.0, 1.0),
      currentWithdrawals: safeWithdrawals,
      nextTargetWithdrawals: 500.0,
    );
  }
}
