import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/utils/app_animations.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../../../../core/widgets/responsive_page_container.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../auth/data/repositories/user_repository.dart';
import '../../../store/data/mock_store_data.dart';
import '../../../store/widgets/app_surface_card.dart';
import '../../../store/widgets/screen_back_header.dart';
import 'admin_transfers_history_screen.dart';
import 'admin_user_profile_screen.dart';

/// Admin screen to search users by name, inspect their profiles, and view transfer history.
class AdminUsersScreen extends StatefulWidget {
  final UserModel adminUser;

  const AdminUsersScreen({super.key, required this.adminUser});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final UserRepository _userRepository = UserRepository();
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final layout = ResponsiveLayout.of(context);

    return Scaffold(
      body: ResponsivePageContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: layout.itemSpacing),
            ScreenBackHeader(
              title: context.tr('إدارة المستخدمين', 'User Management'),
            ),
            SizedBox(height: layout.smallSpacing),
            Row(
              children: [
                Expanded(
                  child: AppSurfaceCard(
                    padding: EdgeInsets.symmetric(
                      horizontal: layout.cardPadding,
                      vertical: 2,
                    ),
                    child: TextField(
                      onChanged: (value) =>
                          setState(() => _searchQuery = value.trim()),
                      decoration: InputDecoration(
                        icon: const Icon(Icons.search_rounded, size: 20),
                        hintText: context.tr(
                          'ابحث باسم المستخدم...',
                          'Search by user name...',
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: context.tr(
                    'سجل تحويلات الأدمن',
                    'Admin Transfer History',
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      SmoothPageRoute(
                        page: AdminTransfersHistoryScreen(
                          adminUid: widget.adminUser.uid,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.history_rounded),
                ),
              ],
            ),
            SizedBox(height: layout.itemSpacing),
            Expanded(
              child: StreamBuilder<List<UserModel>>(
                stream: _userRepository.watchAllUsers(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final allUsers = snapshot.data ?? [];
                  final query = _searchQuery.toLowerCase();
                  final filtered = allUsers.where((u) {
                    if (query.isEmpty) return true;
                    return u.name.toLowerCase().contains(query) ||
                        u.email.toLowerCase().contains(query);
                  }).toList();

                  if (filtered.isEmpty) {
                    return Center(
                      child: Text(
                        context.tr(
                          'لا يوجد مستخدمون مطابقون',
                          'No matching users found',
                        ),
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: EdgeInsets.only(bottom: layout.listBottomPadding),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) =>
                        SizedBox(height: layout.smallSpacing),
                    itemBuilder: (context, index) {
                      final user = filtered[index];
                      return AppSurfaceCard(
                        padding: EdgeInsets.all(layout.cardPadding),
                        onTap: () {
                          Navigator.push(
                            context,
                            SmoothPageRoute(
                              page: AdminUserProfileScreen(
                                adminUser: widget.adminUser,
                                targetUser: user,
                              ),
                            ),
                          );
                        },
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: AppColors.primaryViolet
                                  .withValues(alpha: 0.16),
                              child: const Icon(
                                Icons.person_rounded,
                                color: AppColors.primaryViolet,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user.name.isNotEmpty
                                        ? user.name
                                        : user.email,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                  Text(
                                    '${user.balance.toStringAsFixed(2)} ${MockStoreData.currencyLabel} • ${user.tier}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              context.isArabic
                                  ? Icons.chevron_left_rounded
                                  : Icons.chevron_right_rounded,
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
        ),
      ),
    );
  }
}
