import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/utils/app_animations.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../../../../core/widgets/responsive_page_container.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../store/widgets/app_surface_card.dart';
import '../../../store/widgets/screen_back_header.dart';
import '../../data/models/chat_models.dart';
import '../../data/repositories/chat_repository.dart';
import 'chat_screen.dart';

/// Admin inbox listing all user support conversations in real time.
class AdminChatsScreen extends StatelessWidget {
  final UserModel adminUser;

  const AdminChatsScreen({super.key, required this.adminUser});

  @override
  Widget build(BuildContext context) {
    final layout = ResponsiveLayout.of(context);
    final chatRepository = ChatRepository();

    return Scaffold(
      body: ResponsivePageContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: layout.itemSpacing),
            ScreenBackHeader(
              title: context.tr('محادثات المستخدمين', 'User Conversations'),
            ),
            SizedBox(height: layout.itemSpacing),
            Expanded(
              child: StreamBuilder<List<ChatThread>>(
                stream: chatRepository.watchThreads(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final threads = snapshot.data ?? [];
                  if (threads.isEmpty) {
                    return Center(
                      child: Text(
                        context.tr(
                          'لا توجد محادثات بعد',
                          'No conversations yet',
                        ),
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: EdgeInsets.only(bottom: layout.listBottomPadding),
                    itemCount: threads.length,
                    separatorBuilder: (_, __) =>
                        SizedBox(height: layout.smallSpacing),
                    itemBuilder: (context, index) {
                      final thread = threads[index];
                      return AppSurfaceCard(
                        padding: EdgeInsets.all(layout.cardPadding),
                        onTap: () {
                          Navigator.push(
                            context,
                            SmoothPageRoute(
                              page: ChatScreen(
                                chatUserId: thread.userId,
                                chatUserName: thread.userName,
                                chatUserEmail: thread.userEmail,
                                currentUser: adminUser,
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
                                    thread.userName.isNotEmpty
                                        ? thread.userName
                                        : thread.userEmail,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    thread.lastMessage,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            if (thread.unreadByAdmin)
                              Container(
                                width: 10,
                                height: 10,
                                decoration: const BoxDecoration(
                                  color: AppColors.emeraldMint,
                                  shape: BoxShape.circle,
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
        ),
      ),
    );
  }
}
