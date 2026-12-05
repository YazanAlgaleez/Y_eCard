import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_cubit.dart';
import '../../../core/utils/app_animations.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../core/widgets/responsive_page_container.dart';
import '../../../core/widgets/skeleton_card.dart';
import '../../admin/presentation/screens/admin_users_screen.dart';
import '../../auth/logic/cubit/user_profile_cubit.dart';
import '../../auth/logic/cubit/user_profile_state.dart';
import '../../chat/presentation/screens/admin_chats_screen.dart';
import '../../chat/presentation/screens/chat_screen.dart';
import '../../printer/cubit/printer_cubit.dart';
import '../../printer/cubit/printer_state.dart';
import '../data/mock_store_data.dart';
import '../models/product_model.dart';
import '../utils/merchant_level_helper.dart';
import '../widgets/app_surface_card.dart';
import '../widgets/category_filter_bar.dart';
import '../widgets/product_grid_card.dart';
import '../widgets/store_header.dart';
import '../widgets/wallet_summary_row.dart';
import 'account_settings_screen.dart';
import 'levels_screen.dart';
import 'printer_settings_screen.dart';
import 'product_details_screen.dart';
import 'transactions_history_screen.dart';

/// Main store catalog screen with wallet summary, search, category filters,
/// shimmer skeleton loading states, and product grid with staggered entrance.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedCategory = MockStoreData.allCategory;
  String _searchQuery = '';
  bool _isLoading = false;

  List<ProductModel> get _filteredProducts {
    final normalizedQuery = _searchQuery.trim();
    return MockStoreData.products.where((product) {
      final matchesSearch =
          normalizedQuery.isEmpty || product.title.contains(normalizedQuery);
      if (!matchesSearch) return false;

      if (_selectedCategory == MockStoreData.allCategory) return true;
      if (_selectedCategory == MockStoreData.directIdCategory) {
        return product.supportsDirectId;
      }
      if (_selectedCategory == MockStoreData.codesCategory) {
        return product.supportsVoucherCode;
      }
      return product.category == _selectedCategory;
    }).toList();
  }

  void _onCategoryChanged(String category) {
    if (_selectedCategory == category) return;
    setState(() {
      _selectedCategory = category;
      _isLoading = true;
    });

    Future.delayed(const Duration(milliseconds: 220), () {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    });
  }

  void _openAccountSettings() {
    Navigator.push(
      context,
      SmoothPageRoute(page: const AccountSettingsScreen()),
    );
  }

  void _openTransactionsHistory() {
    Navigator.push(
      context,
      SmoothPageRoute(page: const TransactionsHistoryScreen()),
    );
  }

  void _openPrinterSettings() {
    Navigator.push(
      context,
      SmoothPageRoute(page: const PrinterSettingsScreen()),
    );
  }

  void _openMerchantLevels() {
    Navigator.push(
      context,
      SmoothPageRoute(page: const LevelsScreen()),
    );
  }

  void _openSupportChat() {
    final profileState = context.read<UserProfileCubit>().state;
    if (profileState is! UserProfileLoaded) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              context.tr(
                'يرجى تسجيل الدخول لمراسلة الإدارة',
                'Please sign in to message support',
              ),
            ),
          ),
        );
      return;
    }

    final user = profileState.user;
    Navigator.push(
      context,
      SmoothPageRoute(
        page: user.isAdmin
            ? AdminChatsScreen(adminUser: user)
            : ChatScreen(
                chatUserId: user.uid,
                chatUserName: user.name,
                chatUserEmail: user.email,
                currentUser: user,
              ),
      ),
    );
  }

  void _openProductDetails(ProductModel product) {
    Navigator.push(
      context,
      SmoothPageRoute(
        page: ProductDetailsScreen(product: product),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final layout = ResponsiveLayout.of(context);
    final filteredProducts = _filteredProducts;

    final quickActionButtons = <Widget>[
      AnimatedPressCard(
        onTap: _openTransactionsHistory,
        pressedScale: 0.95,
        child: OutlinedButton.icon(
          onPressed: _openTransactionsHistory,
          icon: const Icon(Icons.receipt_long_rounded, size: 18),
          label: Text(
            context.tr('السجل', 'History'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
      BlocBuilder<PrinterCubit, PrinterState>(
        builder: (context, printerState) {
          return AnimatedPressCard(
            onTap: _openPrinterSettings,
            pressedScale: 0.95,
            child: OutlinedButton.icon(
              onPressed: _openPrinterSettings,
              icon: const Icon(Icons.print_rounded, size: 18),
              label: Text(
                printerState.isConnected
          ? context.tr('الطابعة: متصل', 'Printer: Connected')
          : context.tr('الطابعة', 'Printer'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          );
        },
      ),
    ];

    return Scaffold(
      body: ResponsivePageContainer(
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(
              child: StaggeredEntranceItem(
                index: 0,
                duration: const Duration(milliseconds: 350),
                child: Column(
                  children: [
                    SizedBox(height: layout.itemSpacing),
                    StoreHeader(
                      isDarkMode: isDarkMode,
                      onSupportPressed: _openSupportChat,
                      onToggleThemePressed: () =>
                          context.read<ThemeCubit>().toggleTheme(),
                      onAccountPressed: _openAccountSettings,
                    ),
                    SizedBox(height: layout.smallSpacing),
                    if (layout.isUltraCompactWidth)
                      Column(
                        children: [
                          quickActionButtons[0],
                          SizedBox(height: layout.smallSpacing),
                          quickActionButtons[1],
                        ],
                      )
                    else
                      Row(
                        children: [
                          Expanded(child: quickActionButtons[0]),
                          SizedBox(width: layout.smallSpacing),
                          Expanded(child: quickActionButtons[1]),
                        ],
                      ),
                    BlocBuilder<UserProfileCubit, UserProfileState>(
                      builder: (context, profileState) {
                        if (profileState is! UserProfileLoaded ||
                            !profileState.user.isAdmin) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: EdgeInsets.only(top: layout.smallSpacing),
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  SmoothPageRoute(
                                    page: AdminUsersScreen(
                                      adminUser: profileState.user,
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.admin_panel_settings_rounded,
                                size: 18,
                              ),
                              label: Text(
                                context.tr(
                                  'إدارة المستخدمين وتحويل الرصيد',
                                  'User Management & Transfers',
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    SizedBox(height: layout.itemSpacing),
                    ShimmerSweepEffect(
                      duration: const Duration(milliseconds: 2600),
                      child: BlocBuilder<UserProfileCubit, UserProfileState>(
                        builder: (context, profileState) {
                          String balanceLabel;
                          String tierLabel;
                          double tierProgress = 0.0;

                          if (profileState is UserProfileLoaded) {
                            final user = profileState.user;
                            final levelStatus =
                                MerchantLevelHelper.fromWithdrawals(
                                    user.totalWithdrawn);
                            balanceLabel =
                                '${user.balance.toStringAsFixed(2)} ${MockStoreData.currencyLabel}';
                            tierLabel = context.tr(
                                '${levelStatus.currentLevel.title} • مسحوبات: ${user.totalWithdrawn.toStringAsFixed(2)}',
                                'Level ${levelStatus.currentLevel.levelNumber} • Withdrawn: ${user.totalWithdrawn.toStringAsFixed(2)}',
                              );
                            tierProgress = levelStatus.progress;
                          } else if (profileState is UserProfileLoading ||
                              profileState is UserProfileInitial) {
                            balanceLabel = '...';
                            tierLabel = context.tr('جاري المزامنة...', 'Syncing...');
                          } else if (profileState is UserProfileError) {
                            balanceLabel = '--';
                            tierLabel = context.tr('تعذر المزامنة', 'Sync failed');
                          } else {
                            balanceLabel =
                                '0.00 ${MockStoreData.currencyLabel}';
                            tierLabel = context.tr('زائر (وضع تجريبي)', 'Guest (Demo Mode)');
                          }

                          return WalletSummaryRow(
                            balanceLabel: balanceLabel,
                            tierLabel: tierLabel,
                            tierProgress: tierProgress,
                            onTierTap: _openMerchantLevels,
                          );
                        },
                      ),
                    ),
                    SizedBox(height: layout.itemSpacing),
                    AppSurfaceCard(
                      padding: EdgeInsets.symmetric(
                        horizontal: layout.cardPadding,
                        vertical: 2,
                      ),
                      borderRadius: AppDimensions.inputRadius,
                      child: TextField(
                        textInputAction: TextInputAction.search,
                        onChanged: (query) =>
                            setState(() => _searchQuery = query),
                        decoration: InputDecoration(
                          icon: const Icon(Icons.search_rounded, size: 20),
                          hintText: context.tr('ابحث عن ألعاب، بطاقات...', 'Search games, cards...'),
                        ),
                      ),
                    ),
                    SizedBox(height: layout.itemSpacing),
                    CategoryFilterBar(
                      categories: MockStoreData.categories,
                      selectedCategory: _selectedCategory,
                      onCategorySelected: _onCategoryChanged,
                    ),
                    SizedBox(height: layout.itemSpacing),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.only(bottom: layout.listBottomPadding),
              sliver: SliverToBoxAdapter(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 380),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.0, 0.05),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: _isLoading
                      ? SkeletonProductGrid(
                          key: const ValueKey('skeleton_grid'),
                          crossAxisCount: layout.productGridColumns,
                          childAspectRatio: layout.productCardAspectRatio,
                          spacing: layout.itemSpacing,
                        )
                      : GridView.builder(
                          key: ValueKey('grid_${_selectedCategory}_${_searchQuery.isNotEmpty}'),
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: layout.productGridColumns,
                            crossAxisSpacing: layout.itemSpacing,
                            mainAxisSpacing: layout.itemSpacing,
                            childAspectRatio: layout.productCardAspectRatio,
                          ),
                          itemCount: filteredProducts.length,
                          itemBuilder: (context, index) {
                            final product = filteredProducts[index];
                            return StaggeredEntranceItem(
                              key: ValueKey('${_selectedCategory}_${product.title}'),
                              index: index,
                              itemDelay: const Duration(milliseconds: 60),
                              duration: AppAnimations.entrance,
                              child: ProductGridCard(
                                product: product,
                                onTap: () => _openProductDetails(product),
                              ),
                            );
                          },
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
