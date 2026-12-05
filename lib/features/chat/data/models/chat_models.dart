import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a support chat thread between a user and an admin.
class ChatThread {
  final String userId;
  final String userName;
  final String userEmail;
  final String lastMessage;
  final DateTime? lastMessageAt;
  final bool unreadByAdmin;

  const ChatThread({
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.lastMessage,
    this.lastMessageAt,
    this.unreadByAdmin = false,
  });

  factory ChatThread.fromMap(Map<String, dynamic> map, {required String id}) {
    final rawTime = map['lastMessageAt'];
    return ChatThread(
      userId: (map['userId'] as String?) ?? id,
      userName: (map['userName'] as String?) ?? '',
      userEmail: (map['userEmail'] as String?) ?? '',
      lastMessage: (map['lastMessage'] as String?) ?? '',
      lastMessageAt: rawTime is Timestamp ? rawTime.toDate() : null,
      unreadByAdmin: (map['unreadByAdmin'] as bool?) ?? false,
    );
  }
}

/// Represents a single message inside a support chat thread.
class ChatMessage {
  final String id;
  final String senderId;
  final String senderName;
  final bool isAdmin;
  final String text;
  final DateTime? createdAt;

  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.isAdmin,
    required this.text,
    this.createdAt,
  });

  factory ChatMessage.fromMap(Map<String, dynamic> map, {required String id}) {
    final rawTime = map['createdAt'];
    return ChatMessage(
      id: id,
      senderId: (map['senderId'] as String?) ?? '',
      senderName: (map['senderName'] as String?) ?? '',
      isAdmin: (map['isAdmin'] as bool?) ?? false,
      text: (map['text'] as String?) ?? '',
      createdAt: rawTime is Timestamp ? rawTime.toDate() : null,
    );
  }
}
