import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../../../../core/widgets/responsive_page_container.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../store/widgets/screen_back_header.dart';
import '../../data/models/chat_models.dart';
import '../../data/repositories/chat_repository.dart';

/// Real-time support chat screen between a user and an admin.
class ChatScreen extends StatefulWidget {
  final String chatUserId;
  final String chatUserName;
  final String chatUserEmail;
  final UserModel currentUser;

  const ChatScreen({
    super.key,
    required this.chatUserId,
    required this.chatUserName,
    required this.chatUserEmail,
    required this.currentUser,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ChatRepository _chatRepository = ChatRepository();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    if (widget.currentUser.isAdmin) {
      _chatRepository.markReadByAdmin(widget.chatUserId);
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _isSending) return;

    setState(() => _isSending = true);
    _messageController.clear();
    try {
      await _chatRepository.sendMessage(
        chatUserId: widget.chatUserId,
        userName: widget.chatUserName,
        userEmail: widget.chatUserEmail,
        senderId: widget.currentUser.uid,
        senderName: widget.currentUser.name,
        isAdmin: widget.currentUser.isAdmin,
        text: text,
      );
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 80,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              backgroundColor: AppColors.accentRed,
              content: Text(
                context.tr(
                  'تعذر إرسال الرسالة، يرجى المحاولة مرة أخرى',
                  'Could not send message, please try again',
                ),
              ),
            ),
          );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmittingReset());
      }
    }
  }

  void _isSubmittingReset() {
    _isSending = false;
  }

  @override
  Widget build(BuildContext context) {
    final layout = ResponsiveLayout.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headerTitle = widget.currentUser.isAdmin
        ? (widget.chatUserName.isNotEmpty
            ? widget.chatUserName
            : widget.chatUserEmail)
        : context.tr('مراسلة الإدارة', 'Support Chat');

    return Scaffold(
      body: ResponsivePageContainer(
        child: Column(
          children: [
            SizedBox(height: layout.itemSpacing),
            ScreenBackHeader(title: headerTitle),
            SizedBox(height: layout.smallSpacing),
            Expanded(
              child: StreamBuilder<List<ChatMessage>>(
                stream: _chatRepository.watchMessages(widget.chatUserId),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final messages = snapshot.data ?? [];
                  if (messages.isEmpty) {
                    return Center(
                      child: Text(
                        context.tr(
                          'ابدأ المحادثة مع الإدارة الآن',
                          'Start a conversation with support now',
                        ),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    );
                  }

                  return ListView.separated(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: messages.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final msg = messages[index];
                      final isMine = msg.senderId == widget.currentUser.uid;
                      return Align(
                        alignment: isMine
                            ? AlignmentDirectional.centerEnd
                            : AlignmentDirectional.centerStart,
                        child: Container(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.sizeOf(context).width * 0.72,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isMine
                                ? AppColors.primaryViolet
                                : (isDark
                                    ? AppColors.darkElevatedSurface
                                    : AppColors.lightElevatedSurface),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (!isMine)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Text(
                                    msg.isAdmin
                                        ? context.tr('الإدارة', 'Admin')
                                        : msg.senderName,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primaryViolet,
                                    ),
                                  ),
                                ),
                              Text(
                                msg.text,
                                style: TextStyle(
                                  color: isMine ? Colors.white : null,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: InputDecoration(
                        hintText: context.tr(
                          'اكتب رسالتك هنا...',
                          'Type your message...',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _isSending ? null : _sendMessage,
                    icon: const Icon(Icons.send_rounded),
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
