import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/localization/locale_cubit.dart';
import '../../../core/theme/theme_cubit.dart';
import '../../../core/utils/app_animations.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../core/widgets/responsive_page_container.dart';
import '../../auth/logic/cubit/auth_cubit.dart';
import '../../auth/logic/cubit/user_profile_cubit.dart';
import '../../auth/logic/cubit/user_profile_state.dart';
import '../../auth/presentation/screens/login_screen.dart';
import '../data/mock_store_data.dart';
import '../utils/merchant_level_helper.dart';
import '../utils/store_localization.dart';
import '../widgets/app_surface_card.dart';
import '../widgets/screen_back_header.dart';
import 'levels_screen.dart';

/// Independent account & app preferences screen.
class AccountSettingsScreen extends StatelessWidget {
  const AccountSettingsScreen({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('تأكيد تسجيل الخروج', 'Confirm Sign Out')),
        content: Text(context.tr('هل أنت متأكد من رغبتك في تسجيل الخروج من حسابك؟', 'Are you sure you want to sign out of your account?')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.tr('إلغاء', 'Cancel')),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(context.tr(context.tr('تسجيل الخروج', 'Sign Out'), 'Sign Out')),
          ),
        ],
      ),
    );

    if (shouldLogout != true || !context.mounted) return;

    await context.read<AuthCubit>().signOut();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      SmoothPageRoute<void>(page: const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _showEditNameDialog(
    BuildContext context,
    String currentName,
  ) async {
    final controller = TextEditingController(text: currentName);
    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('تغيير الاسم', 'Change Name')),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: context.tr('الاسم الجديد', 'New Name'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(context.tr('إلغاء', 'Cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              final trimmed = controller.text.trim();
              if (trimmed.length >= 2) {
                Navigator.of(dialogContext).pop(trimmed);
              }
            },
            child: Text(context.tr('حفظ', 'Save')),
          ),
        ],
      ),
    );
    if (newName == null || !context.mounted) return;
    await context.read<UserProfileCubit>().updateName(newName);
    await FirebaseAuth.instance.currentUser?.updateDisplayName(newName);
  }

  Future<void> _confirmDeleteAccount(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          context.tr('تأكيد إلغاء الحساب', 'Confirm Account Deletion'),
        ),
        content: Text(
          context.tr(
            'هل أنت متأكد من حذف حسابك نهائياً؟ لا يمكن التراجع عن هذا الإجراء.',
            'Are you sure you want to permanently delete your account? This cannot be undone.',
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
            child: Text(context.tr('حذف الحساب', 'Delete Account')),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    try {
      await context.read<UserProfileCubit>().deleteAccountDocument();
      await FirebaseAuth.instance.currentUser?.delete();
      if (!context.mounted) return;
      await context.read<AuthCubit>().signOut();
      if (!context.mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        SmoothPageRoute<void>(page: const LoginScreen()),
        (route) => false,
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: AppColors.accentRed,
            content: Text(
              context.tr(
                'تعذر حذف الحساب، يرجى إعادة تسجيل الدخول والمحاولة مرة أخرى',
                'Could not delete account, please sign in again and retry',
              ),
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final layout = ResponsiveLayout.of(context);
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: ResponsivePageContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: layout.itemSpacing),
            ScreenBackHeader(title: context.tr('إعدادات الحساب', 'Account Settings')),
            SizedBox(height: layout.itemSpacing),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(bottom: layout.listBottomPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppSurfaceCard(
                      padding: EdgeInsets.all(layout.cardPadding),
                      child: BlocBuilder<UserProfileCubit, UserProfileState>(
                        builder: (context, profileState) {
                          if (profileState is UserProfileLoading ||
                              profileState is UserProfileInitial) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 20),
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              ),
                            );
                          }

                          if (profileState is UserProfileError) {
                            return Text(
                              profileState.message,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            );
                          }

                          if (profileState is! UserProfileLoaded) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.tr('بيانات الحساب', 'Account Details'),
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                                SizedBox(height: layout.smallSpacing),
                                Text(
                                  context.tr('أنت تتصفح حالياً كزائر (وضع تجريبي). سجّل الدخول لمزامنة رصيدك وبياناتك.', 'You are currently browsing as a guest (demo mode). Sign in to sync your balance and data.'),
                                ),
                              ],
                            );
                          }

                          final user = profileState.user;
                          final formattedBalance =
                              '${user.balance.toStringAsFixed(2)} ${MockStoreData.currencyLabel}';
                          final formattedWithdrawn =
                              '${user.totalWithdrawn.toStringAsFixed(2)} ${MockStoreData.currencyLabel}';

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.tr('بيانات الحساب', 'Account Details'),
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              SizedBox(height: layout.smallSpacing),
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(Icons.person_rounded),
                                title: Text(context.tr('الاسم', 'Name')),
                                subtitle: Text(
                                  user.name.isNotEmpty
                                      ? user.name
                                      : context.tr('غير محدد', 'Not set'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: IconButton(
                                  tooltip:
                                      context.tr('تعديل الاسم', 'Edit Name'),
                                  icon: const Icon(Icons.edit_rounded, size: 18),
                                  onPressed: () =>
                                      _showEditNameDialog(context, user.name),
                                ),
                              ),
                              const Divider(height: 1),
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(Icons.email_rounded),
                                title: Text(context.tr('البريد الإلكتروني', 'Email')),
                                subtitle: Text(
                                  user.email.isNotEmpty
                                      ? user.email
                                      : context.tr('غير محدد', 'Not set'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: IconButton(
                                  tooltip:
                                      context.tr('تعديل الاسم', 'Edit Name'),
                                  icon: const Icon(Icons.edit_rounded, size: 18),
                                  onPressed: () =>
                                      _showEditNameDialog(context, user.name),
                                ),
                              ),
                              const Divider(height: 1),
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(
                                    Icons.account_balance_wallet_rounded),
                                title: Text(context.tr('رصيد المحفظة', 'Wallet Balance')),
                                subtitle: Text(
                                  formattedBalance,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: IconButton(
                                  tooltip:
                                      context.tr('تعديل الاسم', 'Edit Name'),
                                  icon: const Icon(Icons.edit_rounded, size: 18),
                                  onPressed: () =>
                                      _showEditNameDialog(context, user.name),
                                ),
                              ),
                              const Divider(height: 1),
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(Icons.trending_down_rounded),
                                title: Text(context.tr('إجمالي المسحوبات', 'Total Withdrawals')),
                                subtitle: Text(
                                  formattedWithdrawn,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: IconButton(
                                  tooltip:
                                      context.tr('تعديل الاسم', 'Edit Name'),
                                  icon: const Icon(Icons.edit_rounded, size: 18),
                                  onPressed: () =>
                                      _showEditNameDialog(context, user.name),
                                ),
                              ),
                              const Divider(height: 1),
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(
                                    Icons.workspace_premium_rounded),
                                title: Text(context.tr('مستوى التاجر', 'Merchant Tier')),
                                subtitle: Text(
                                  StoreLocalization.levelTitle(
                                    context,
                                    MerchantLevelHelper.fromWithdrawals(
                                            user.totalWithdrawn)
                                        .currentLevel
                                        .levelNumber,
                                    MerchantLevelHelper.fromWithdrawals(
                                            user.totalWithdrawn)
                                        .currentLevel
                                        .title,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing:
                                    const Icon(Icons.chevron_left_rounded),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    SmoothPageRoute(
                                      page: const LevelsScreen(),
                                    ),
                                  );
                                },
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    SizedBox(height: layout.itemSpacing),
                    AppSurfaceCard(
                      padding: EdgeInsets.all(layout.cardPadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.tr('تفضيلات التطبيق', 'App Preferences'),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          SizedBox(height: layout.smallSpacing),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            secondary: Icon(
                              isDarkMode
                                  ? Icons.dark_mode_rounded
                                  : Icons.light_mode_rounded,
                            ),
                            title: Text(
                              context.tr('الوضع الداكن', 'Dark Mode'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              isDarkMode
                                  ? context.tr('مفعّل', 'Enabled')
                                  : context.tr('غير مفعّل', 'Disabled'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            value: isDarkMode,
                            onChanged: (_) =>
                                context.read<ThemeCubit>().toggleTheme(),
                          ),
                          const Divider(height: 1),
                          BlocBuilder<LocaleCubit, Locale>(
                            builder: (context, locale) {
                              final isArabic = locale.languageCode == 'ar';
                              return ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(Icons.language_rounded),
                                title: Text(
                                  context.tr('اللغة', 'Language'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                subtitle: Text(
                                  isArabic ? 'العربية' : 'English',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: SegmentedButton<String>(
                                  segments: const [
                                    ButtonSegment<String>(
                                      value: 'ar',
                                      label: Text('عربي'),
                                    ),
                                    ButtonSegment<String>(
                                      value: 'en',
                                      label: Text('EN'),
                                    ),
                                  ],
                                  selected: {locale.languageCode},
                                  onSelectionChanged: (selection) {
                                    context
                                        .read<LocaleCubit>()
                                        .setLocale(selection.first);
                                  },
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: layout.itemSpacing),
                    AppSurfaceCard(
                      padding: EdgeInsets.all(layout.cardPadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            context.tr('إدارة الجلسة', 'Session'),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          SizedBox(height: layout.smallSpacing),
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: layout.minTouchTarget,
                            ),
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor:
                                    Theme.of(context).colorScheme.error,
                                side: BorderSide(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .error
                                      .withValues(alpha: 0.4),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                              ),
                              onPressed: () => _confirmLogout(context),
                              icon: const Icon(Icons.logout_rounded),
                              label: Text(
                                context.tr('تسجيل الخروج', 'Sign Out'),
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.accentRed,
                                side: const BorderSide(color: AppColors.accentRed),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                              ),
                              onPressed: () => _confirmDeleteAccount(context),
                              icon: const Icon(Icons.delete_forever_rounded),
                              label: Text(
                                context.tr('إلغاء الحساب', 'Delete Account'),
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
