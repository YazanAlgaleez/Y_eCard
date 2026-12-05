import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/chat_models.dart';

/// Repository handling real-time Firestore chat between users and admins.
class ChatRepository {
  final FirebaseFirestore _firestore;

  ChatRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _chatsRef =>
      _firestore.collection('chats');

  /// Streams all chat threads ordered by latest message (for admins).
  Stream<List<ChatThread>> watchThreads() {
    return _chatsRef
        .orderBy('lastMessageAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ChatThread.fromMap(doc.data(), id: doc.id))
              .toList(),
        );
  }

  /// Streams messages for a specific user's chat thread.
  Stream<List<ChatMessage>> watchMessages(String chatUserId) {
    return _chatsRef
        .doc(chatUserId)
        .collection('messages')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ChatMessage.fromMap(doc.data(), id: doc.id))
              .toList(),
        );
  }

  /// Marks a thread as read by admin.
  Future<void> markReadByAdmin(String chatUserId) async {
    await _chatsRef.doc(chatUserId).set(
      {'unreadByAdmin': false},
      SetOptions(merge: true),
    );
  }

  /// Sends a message in [chatUserId]'s thread and updates thread metadata.
  Future<void> sendMessage({
    required String chatUserId,
    required String userName,
    required String userEmail,
    required String senderId,
    required String senderName,
    required bool isAdmin,
    required String text,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final threadRef = _chatsRef.doc(chatUserId);
    final messageRef = threadRef.collection('messages').doc();

    final batch = _firestore.batch();
    batch.set(
      threadRef,
      {
        'userId': chatUserId,
        if (!isAdmin) ...{
          'userName': userName,
          'userEmail': userEmail,
        },
        'lastMessage': trimmed,
        'lastMessageAt': FieldValue.serverTimestamp(),
        'unreadByAdmin': !isAdmin,
      },
      SetOptions(merge: true),
    );
    batch.set(messageRef, {
      'senderId': senderId,
      'senderName': senderName,
      'isAdmin': isAdmin,
      'text': trimmed,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }
}
