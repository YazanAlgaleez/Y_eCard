import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/localization/app_strings.dart';
import '../../../core/storage/app_local_storage.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_animations.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../core/widgets/responsive_page_container.dart';
import '../../auth/logic/cubit/user_profile_cubit.dart';
import '../../auth/logic/cubit/user_profile_state.dart';
import '../../printer/cubit/printer_cubit.dart';
import '../../printer/cubit/printer_state.dart';
import '../data/mock_store_data.dart';
import '../models/order_model.dart';
import '../models/product_model.dart';
import '../utils/merchant_level_helper.dart';
import '../utils/store_localization.dart';
import '../widgets/app_surface_card.dart';
import '../widgets/delivery_type_selector.dart';
import '../widgets/package_option_grid.dart';
import '../widgets/player_id_input_card.dart';
import '../widgets/quantity_selector.dart';
import '../widgets/region_selector_bar.dart';
import '../widgets/screen_back_header.dart';
import 'receipt_screen.dart';

/// Displays package options, delivery type, Player ID input, and purchase summary
/// for a selected [ProductModel] with Hero transitions, animated prices, and shimmer effects.
class ProductDetailsScreen extends StatefulWidget {
  final ProductModel product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  late bool _isDirectIdDelivery;
  late String _selectedRegion;
  int _selectedPackageIndex = 2;
  int _selectedQuantity = 1;
  bool _isSubmitting = false;
  final TextEditingController _playerIdController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _isDirectIdDelivery = widget.product.supportsDirectId;
    _selectedRegion = widget.product.regions.first;
  }

  @override
  void dispose() {
    _playerIdController.dispose();
    super.dispose();
  }

  MerchantLevelStatus _resolveLevelStatus(UserProfileState profileState) {
    final totalWithdrawn = profileState is UserProfileLoaded
        ? profileState.user.totalWithdrawn
        : 0.0;
    return MerchantLevelHelper.fromWithdrawals(totalWithdrawn);
  }

  Future<void> _confirmPurchase() async {
    if (_isSubmitting) return;
    _isSubmitting = true;
    try {
      final selectedPackage =
          MockStoreData.packageOptions[_selectedPackageIndex];
      final profileState = context.read<UserProfileCubit>().state;
      final levelStatus = _resolveLevelStatus(profileState);
      final rawTotalPrice = selectedPackage.price * _selectedQuantity;
      final totalPrice = levelStatus.applyDiscount(rawTotalPrice);

      if (profileState is! UserProfileLoaded) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                context.tr(
                  'يرجى تسجيل الدخول لإتمام عملية الشراء',
                  'Please sign in to complete the purchase',
                ),
              ),
            ),
          );
        return;
      }

      final user = profileState.user;
      if (user.balance < totalPrice) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              backgroundColor: AppColors.accentRed,
              content: Text(
                context.tr(
                  'الرصيد غير كافٍ لإتمام العملية',
                  'Insufficient balance to complete this purchase',
                ),
              ),
            ),
          );
        return;
      }

      final newLevelStatus =
          MerchantLevelHelper.fromWithdrawals(user.totalWithdrawn + totalPrice);
      await context.read<UserProfileCubit>().recordPurchase(
            amount: totalPrice,
            newTier: newLevelStatus.currentLevel.title,
          );
      if (!mounted) return;
    final enteredPlayerId = _playerIdController.text.trim();
    final effectivePlayerId = enteredPlayerId.isEmpty
        ? MockStoreData.fallbackPlayerId
        : enteredPlayerId;
    final generatedOrderNum =
        'ORD-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    final now = DateTime.now();
    final timeStr =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    final order = OrderModel(
      orderNumber: generatedOrderNum,
      title: '${widget.product.title} - ${selectedPackage.label}',
      subtitle: _isDirectIdDelivery
          ? context.tr('معرف: $effectivePlayerId', 'ID: $effectivePlayerId')
          : context.tr('كود رقمي', 'Digital Code'),
      amount: totalPrice,
      currency: MockStoreData.currencyLabel,
      timestamp: timeStr,
      isDirectId: _isDirectIdDelivery,
      referenceLabel: _isDirectIdDelivery
          ? context.tr('معرف اللاعب', 'Player ID')
          : context.tr('رمز الكود', 'Voucher Code'),
      referenceValue:
          _isDirectIdDelivery ? effectivePlayerId : MockStoreData.sampleVoucherCode,
      voucherCode:
          _isDirectIdDelivery ? null : MockStoreData.sampleVoucherCode,
      quantity: _selectedQuantity,
      isPrintable: true,
    );

      final storage =
          RepositoryProvider.of<AppLocalStorage?>(context, listen: false);
      storage?.addOrder(order);
      await context.read<UserProfileCubit>().saveUserOrder(order);
      if (!mounted) return;

    Navigator.push(
      context,
      SmoothPageRoute(
        page: ReceiptScreen(
          productTitle: '${widget.product.title} - ${selectedPackage.label}',
          isDirectIdDelivery: _isDirectIdDelivery,
          playerId: effectivePlayerId,
          voucherCode:
              _isDirectIdDelivery ? null : MockStoreData.sampleVoucherCode,
          quantity: _selectedQuantity,
          totalPaid: totalPrice,
        ),
      ),
    );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              backgroundColor: AppColors.accentRed,
              content: Text(
                context.tr(
                  'تعذر إتمام عملية الشراء، يرجى المحاولة مرة أخرى',
                  'Could not complete purchase, please try again',
                ),
              ),
            ),
          );
      }
    } finally {
      _isSubmitting = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final layout = ResponsiveLayout.of(context);
    final selectedPackage = MockStoreData.packageOptions[_selectedPackageIndex];
    final profileState = context.watch<UserProfileCubit>().state;
    final levelStatus = _resolveLevelStatus(profileState);
    final rawTotalPrice = selectedPackage.price * _selectedQuantity;
    final totalPrice = levelStatus.applyDiscount(rawTotalPrice);
    final currentBalance =
        profileState is UserProfileLoaded ? profileState.user.balance : 0.0;
    final formattedBalance =
        '${currentBalance.toStringAsFixed(2)} ${MockStoreData.currencyLabel}';

    return Scaffold(
      body: ResponsivePageContainer(
        child: Column(
          children: [
            SizedBox(height: layout.itemSpacing),
            ScreenBackHeader(
              title: StoreLocalization.productTitle(context, widget.product.title),
              titleWidget: Hero(
                tag: UniqueKey(),
                child: Material(
                  color: Colors.transparent,
                  child: Text(
                    StoreLocalization.productTitle(context, widget.product.title),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
            ),
            SizedBox(height: layout.itemSpacing),
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ProductWalletBanner(
                      product: widget.product,
                      balanceLabel: formattedBalance,
                      tierLabel: StoreLocalization.levelTitle(
                        context,
                        levelStatus.currentLevel.levelNumber,
                        levelStatus.currentLevel.title,
                      ),
                    ),
                    SizedBox(height: layout.itemSpacing),
                    if (widget.product.supportsDirectId &&
                        widget.product.supportsVoucherCode) ...[
                      DeliveryTypeSelector(
                        isDirectIdSelected: _isDirectIdDelivery,
                        onDeliveryTypeChanged: (isDirectId) =>
                            setState(() => _isDirectIdDelivery = isDirectId),
                      ),
                      SizedBox(height: layout.smallSpacing),
                    ],
                    if (widget.product.regions.length > 1) ...[
                      RegionSelectorBar(
                        regions: widget.product.regions,
                        selectedRegion: _selectedRegion,
                        onRegionSelected: (region) =>
                            setState(() => _selectedRegion = region),
                      ),
                      SizedBox(height: layout.itemSpacing),
                    ],
                    PackageOptionGrid(
                      packageOptions: MockStoreData.packageOptions,
                      selectedIndex: _selectedPackageIndex,
                      currencyLabel: MockStoreData.currencyLabel,
                      onPackageSelected: (index) =>
                          setState(() => _selectedPackageIndex = index),
                    ),
                    SizedBox(height: layout.sectionSpacing),
                    if (_isDirectIdDelivery) ...[
                      PlayerIdInputCard(controller: _playerIdController),
                      SizedBox(height: layout.sectionSpacing),
                    ],
                    QuantitySelector(
                      quantityOptions: MockStoreData.quantityOptions,
                      selectedQuantity: _selectedQuantity,
                      onQuantitySelected: (quantity) =>
                          setState(() => _selectedQuantity = quantity),
                    ),
                    SizedBox(height: layout.smallSpacing),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(vertical: layout.itemSpacing),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          levelStatus.discountRate > 0
                              ? context.tr(
                                  'السعر الإجمالي (${StoreLocalization.levelTitle(context, levelStatus.currentLevel.levelNumber, levelStatus.currentLevel.title)} • ${StoreLocalization.levelDiscount(context, levelStatus.currentLevel.levelNumber, levelStatus.currentLevel.discountLabel)})',
                                  'Total Price (${StoreLocalization.levelTitle(context, levelStatus.currentLevel.levelNumber, levelStatus.currentLevel.title)} • ${StoreLocalization.levelDiscount(context, levelStatus.currentLevel.levelNumber, levelStatus.currentLevel.discountLabel)})',
                                )
                              : context.tr(
                                  'السعر الإجمالي (${StoreLocalization.levelTitle(context, levelStatus.currentLevel.levelNumber, levelStatus.currentLevel.title)})',
                                  'Total Price (${StoreLocalization.levelTitle(context, levelStatus.currentLevel.levelNumber, levelStatus.currentLevel.title)})',
                                ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: AnimatedPriceText(
                          targetPrice: totalPrice,
                          currency: MockStoreData.currencyLabel,
                          style: TextStyle(
                            fontSize: layout.scaledFontSize(20),
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryViolet,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: layout.smallSpacing),
                  BlocBuilder<PrinterCubit, PrinterState>(
                    builder: (context, printerState) {
                      return ShimmerSweepEffect(
                        child: AnimatedPressCard(
                          onTap: _confirmPurchase,
                          pressedScale: 0.96,
                          child: ElevatedButton(
                            onPressed: _confirmPurchase,
                            child: Text(
                              printerState.isConnected
                                  ? context.tr(
                                      'تأكيد الشراء وطباعة الإيصال',
                                      'Confirm & Print Receipt',
                                    )
                                  : context.tr(
                                      'تأكيد الشراء',
                                      'Confirm Purchase',
                                    ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductWalletBanner extends StatelessWidget {
  final ProductModel product;
  final String balanceLabel;
  final String tierLabel;

  const _ProductWalletBanner({
    required this.product,
    required this.balanceLabel,
    required this.tierLabel,
  });

  @override
  Widget build(BuildContext context) {
    final layout = ResponsiveLayout.of(context);

    return AppSurfaceCard(
      padding: EdgeInsets.all(layout.cardPadding),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 3,
            child: Row(
              children: [
                Hero(
                  tag: UniqueKey(),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: product.accentColor.withValues(alpha: 0.18),
                      borderRadius:
                          BorderRadius.circular(AppDimensions.badgeRadius),
                    ),
                    child: Icon(product.icon, color: product.accentColor),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        balanceLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        context.tr('الرصيد المتاح', 'Available Balance'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.primaryViolet.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(AppDimensions.badgeRadius),
              ),
              child: Text(
                tierLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryViolet,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
