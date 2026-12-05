import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/utils/app_animations.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../../../../core/widgets/responsive_page_container.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../auth/data/repositories/user_repository.dart';
import '../../../chat/presentation/screens/chat_screen.dart';
import '../../../store/data/mock_store_data.dart';
import '../../../store/models/order_model.dart';
import '../../../store/utils/merchant_level_helper.dart';
import '../../../store/widgets/app_surface_card.dart';
import '../../../store/widgets/screen_back_header.dart';

/// Displays full user details, balance transfer action, and purchased cards for an admin.
class AdminUserProfileScreen extends StatefulWidget {
  final UserModel adminUser;
  final UserModel targetUser;

  const AdminUserProfileScreen({
    super.key,
    required this.adminUser,
    required this.targetUser,
  });

  @override
  State<AdminUserProfileScreen> createState() => _AdminUserProfileScreenState();
}

class _AdminUserProfileScreenState extends State<AdminUserProfileScreen> {
  final UserRepository _userRepository = UserRepository();

  Future<void> _showTransferDialog(UserModel liveUser) async {
    final amountController = TextEditingController();
    final confirmed = await showDialog<double>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          context.tr(
            'تحويل رصيد إلى ${liveUser.name}',
            'Transfer Balance to ${liveUser.name}',
          ),
        ),
        content: TextField(
          controller: amountController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: context.tr('المبلغ', 'Amount'),
            hintText: '0.00',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(context.tr('إلغاء', 'Cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              final parsed = double.tryParse(amountController.text.trim());
              if (parsed != null && parsed > 0) {
                Navigator.of(dialogContext).pop(parsed);
              }
            },
            child: Text(context.tr('تحويل', 'Transfer')),
          ),
        ],
      ),
    );
    if (confirmed == null || !mounted) return;
    try {
      await _userRepository.transferBalanceToUser(
        adminUid: widget.adminUser.uid,
        adminName: widget.adminUser.name,
        targetUser: liveUser,
        amount: confirmed,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: AppColors.emeraldMint,
            content: Text(
              context.tr(
                'تم تحويل ${confirmed.toStringAsFixed(2)} ${MockStoreData.currencyLabel} بنجاح',
                'Transferred ${confirmed.toStringAsFixed(2)} ${MockStoreData.currencyLabel} successfully',
              ),
            ),
          ),
        );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: AppColors.accentRed,
            content: Text(
              context.tr(
                'تعذر إتمام التحويل، يرجى المحاولة مرة أخرى',
                'Transfer failed, please try again',
              ),
            ),
          ),
        );
    }
  }

  Future<void> _showEditUserDialog(UserModel liveUser) async {
    final nameController = TextEditingController(text: liveUser.name);
    final balanceController =
        TextEditingController(text: liveUser.balance.toStringAsFixed(2));
    final withdrawnController = TextEditingController(
      text: liveUser.totalWithdrawn.toStringAsFixed(2),
    );
    var isAdmin = liveUser.isAdmin;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(context.tr('تعديل صلاحيات وبيانات المستخدم', 'Edit User & Permissions')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: context.tr('الاسم', 'Name'),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: balanceController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: context.tr('الرصيد', 'Balance'),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: withdrawnController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText:
                        context.tr('إجمالي المسحوبات', 'Total Withdrawals'),
                  ),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.tr('صلاحية الأدمن', 'Admin Access')),
                  value: isAdmin,
                  onChanged: (val) => setDialogState(() => isAdmin = val),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(context.tr('إلغاء', 'Cancel')),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(context.tr('حفظ', 'Save')),
            ),
          ],
        ),
      ),
    );

    final newName = nameController.text.trim();
    final newBalance = double.tryParse(balanceController.text.trim());
    final newWithdrawn = double.tryParse(withdrawnController.text.trim());

    if (saved != true || !mounted) return;
    final newTier = newWithdrawn != null
        ? MerchantLevelHelper.fromWithdrawals(newWithdrawn).currentLevel.title
        : null;

    await _userRepository.updateUserByAdmin(
      targetUid: liveUser.uid,
      name: newName.isNotEmpty ? newName : null,
      balance: newBalance,
      totalWithdrawn: newWithdrawn,
      tier: newTier,
      isAdmin: isAdmin,
    );
  }

  Future<void> _showBuyCardForUserDialog(UserModel liveUser) async {
    var selectedProductIndex = 0;
    var selectedPackageIndex = 0;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          final product = MockStoreData.products[selectedProductIndex];
          final pkg = MockStoreData.packageOptions[selectedPackageIndex];
          return AlertDialog(
            title: Text(
              context.tr('شراء بطاقة من حساب المستخدم', 'Buy Card for User'),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<int>(
                  initialValue: selectedProductIndex,
                  decoration: InputDecoration(
                    labelText: context.tr('البطاقة', 'Card'),
                  ),
                  items: List.generate(
                    MockStoreData.products.length,
                    (i) => DropdownMenuItem(
                      value: i,
                      child: Text(MockStoreData.products[i].title),
                    ),
                  ),
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() => selectedProductIndex = val);
                    }
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<int>(
                  initialValue: selectedPackageIndex,
                  decoration: InputDecoration(
                    labelText: context.tr('الفئة / السعر', 'Package / Price'),
                  ),
                  items: List.generate(
                    MockStoreData.packageOptions.length,
                    (i) => DropdownMenuItem(
                      value: i,
                      child: Text(
                        '${MockStoreData.packageOptions[i].label} (${MockStoreData.packageOptions[i].price.toStringAsFixed(2)} ${MockStoreData.currencyLabel})',
                      ),
                    ),
                  ),
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() => selectedPackageIndex = val);
                    }
                  },
                ),
                const SizedBox(height: 10),
                Text(
                  '${product.title} - ${pkg.label}: ${pkg.price.toStringAsFixed(2)} ${MockStoreData.currencyLabel}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(context.tr('إلغاء', 'Cancel')),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(context.tr('شراء', 'Buy')),
              ),
            ],
          );
        },
      ),
    );

    if (confirmed != true || !mounted) return;
    final product = MockStoreData.products[selectedProductIndex];
    final pkg = MockStoreData.packageOptions[selectedPackageIndex];

    if (liveUser.balance < pkg.price) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: AppColors.accentRed,
            content: Text(
              context.tr('رصيد المستخدم غير كافٍ', 'User balance is insufficient'),
            ),
          ),
        );
      return;
    }

    final newTier =
        MerchantLevelHelper.fromWithdrawals(liveUser.totalWithdrawn + pkg.price)
            .currentLevel
            .title;
    await _userRepository.recordPurchase(
      uid: liveUser.uid,
      amount: pkg.price,
      newTier: newTier,
    );

    final now = DateTime.now();
    final order = OrderModel(
      orderNumber:
          'ORD-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      title: '${product.title} - ${pkg.label}',
      subtitle: context.tr('شراء بواسطة الأدمن', 'Purchased by Admin'),
      amount: pkg.price,
      currency: MockStoreData.currencyLabel,
      timestamp:
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
      referenceLabel: context.tr('رمز الكود', 'Voucher Code'),
      referenceValue: MockStoreData.sampleVoucherCode,
      voucherCode: MockStoreData.sampleVoucherCode,
    );
    await _userRepository.saveUserOrder(liveUser.uid, order);
  }

  Future<void> _confirmDeleteUser(UserModel liveUser) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('إلغاء حساب المستخدم', 'Delete User Account')),
        content: Text(
          context.tr(
            'هل أنت متأكد من حذف حساب ${liveUser.name}؟',
            'Are you sure you want to delete ${liveUser.name}?',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.tr('إلغاء', 'Cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(context.tr('حذف', 'Delete')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _userRepository.deleteUserDocument(liveUser.uid);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final layout = ResponsiveLayout.of(context);

    return Scaffold(
      body: ResponsivePageContainer(
        child: StreamBuilder<UserModel?>(
          stream: _userRepository.watchUser(widget.targetUser.uid),
          builder: (context, userSnapshot) {
            final user = userSnapshot.data ?? widget.targetUser;
            final levelStatus =
                MerchantLevelHelper.fromWithdrawals(user.totalWithdrawn);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: layout.itemSpacing),
                ScreenBackHeader(
                  title: user.name.isNotEmpty ? user.name : user.email,
                ),
                SizedBox(height: layout.itemSpacing),
                AppSurfaceCard(
                  padding: EdgeInsets.all(layout.cardPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.email,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(context.tr('الرصيد الحالي', 'Current Balance')),
                          Text(
                            '${user.balance.toStringAsFixed(2)} ${MockStoreData.currencyLabel}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.emeraldMint,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(context.tr(
                            'إجمالي المسحوبات',
                            'Total Withdrawals',
                          )),
                          Text(
                            '${user.totalWithdrawn.toStringAsFixed(2)} ${MockStoreData.currencyLabel}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(context.tr('المستوى', 'Level')),
                          Text(
                            levelStatus.currentLevel.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryViolet,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _showTransferDialog(user),
                              icon: const Icon(Icons.send_rounded, size: 18),
                              label: Text(
                                context.tr('تحويل رصيد', 'Transfer'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _showEditUserDialog(user),
                              icon: const Icon(Icons.edit_rounded, size: 18),
                              label: Text(
                                context.tr('تعديل', 'Edit'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton.filledTonal(
                            tooltip: context.tr('مراسلة', 'Chat'),
                            onPressed: () {
                              Navigator.push(
                                context,
                                SmoothPageRoute(
                                  page: ChatScreen(
                                    chatUserId: user.uid,
                                    chatUserName: user.name,
                                    chatUserEmail: user.email,
                                    currentUser: widget.adminUser,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.chat_bubble_outline_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _showBuyCardForUserDialog(user),
                              icon: const Icon(
                                Icons.shopping_bag_outlined,
                                size: 18,
                              ),
                              label: Text(
                                context.tr('شراء بطاقة', 'Buy Card'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.accentRed,
                                side: const BorderSide(
                                  color: AppColors.accentRed,
                                ),
                              ),
                              onPressed: () => _confirmDeleteUser(user),
                              icon: const Icon(
                                Icons.delete_forever_rounded,
                                size: 18,
                              ),
                              label: Text(
                                context.tr('إلغاء الحساب', 'Delete'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: layout.itemSpacing),
                Text(
                  context.tr('البطاقات المشتراة', 'Purchased Cards'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                SizedBox(height: layout.smallSpacing),
                Expanded(
                  child: StreamBuilder<List<OrderModel>>(
                    stream: _userRepository.watchUserOrders(user.uid),
                    builder: (context, ordersSnapshot) {
                      if (ordersSnapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final orders = ordersSnapshot.data ?? [];
                      if (orders.isEmpty) {
                        return Center(
                          child: Text(
                            context.tr(
                              'لا توجد مشتريات لهذا المستخدم بعد',
                              'No purchases for this user yet',
                            ),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        );
                      }

                      return ListView.separated(
                        padding:
                            EdgeInsets.only(bottom: layout.listBottomPadding),
                        itemCount: orders.length,
                        separatorBuilder: (_, __) =>
                            SizedBox(height: layout.smallSpacing),
                        itemBuilder: (context, index) {
                          final order = orders[index];
                          return AppSurfaceCard(
                            padding: EdgeInsets.all(layout.cardPadding),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        order.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${order.orderNumber} • ${order.timestamp}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '${order.amount.toStringAsFixed(2)} ${order.currency}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primaryViolet,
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
            );
          },
        ),
      ),
    );
  }
}
