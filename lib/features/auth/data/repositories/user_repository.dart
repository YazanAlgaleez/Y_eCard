import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../store/models/order_model.dart';
import '../models/user_model.dart';

/// Represents a balance transfer performed by an admin to a user.
class AdminTransferModel {
  final String id;
  final String adminId;
  final String adminName;
  final String targetUserId;
  final String targetUserName;
  final String targetUserEmail;
  final double amount;
  final DateTime? createdAt;

  const AdminTransferModel({
    required this.id,
    required this.adminId,
    required this.adminName,
    required this.targetUserId,
    required this.targetUserName,
    required this.targetUserEmail,
    required this.amount,
    this.createdAt,
  });

  factory AdminTransferModel.fromMap(Map<String, dynamic> map, {required String id}) {
    final rawTime = map['createdAt'];
    return AdminTransferModel(
      id: id,
      adminId: (map['adminId'] as String?) ?? '',
      adminName: (map['adminName'] as String?) ?? '',
      targetUserId: (map['targetUserId'] as String?) ?? '',
      targetUserName: (map['targetUserName'] as String?) ?? '',
      targetUserEmail: (map['targetUserEmail'] as String?) ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      createdAt: rawTime is Timestamp ? rawTime.toDate() : null,
    );
  }
}

/// Repository for live user profile synchronization from Cloud Firestore.
class UserRepository {
  final FirebaseFirestore _firestore;

  UserRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Watches the `users/{uid}` document in real time.
  Stream<UserModel?> watchUser(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((snapshot) {
      if (!snapshot.exists) return null;
      final data = snapshot.data();
      if (data == null) return null;
      return UserModel.fromMap({
        ...data,
        'uid': data['uid'] ?? snapshot.id,
      });
    });
  }

  /// Atomically deducts [amount] from `balance`, adds it to `totalWithdrawn`,
  /// and updates `tier` to [newTier].
  Future<void> recordPurchase({
    required String uid,
    required double amount,
    required String newTier,
  }) async {
    final docRef = _firestore.collection('users').doc(uid);
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);
      if (!snapshot.exists) {
        throw StateError('User document does not exist.');
      }
      final data = snapshot.data() ?? {};
      final currentBalance = (data['balance'] as num?)?.toDouble() ?? 0.0;
      final currentWithdrawn =
          (data['totalWithdrawn'] as num?)?.toDouble() ?? 0.0;

      if (currentBalance < amount) {
        throw StateError('Insufficient balance.');
      }

      transaction.update(docRef, {
        'balance': currentBalance - amount,
        'totalWithdrawn': currentWithdrawn + amount,
        'tier': newTier,
      });
    });
  }

  /// Streams all users from Firestore (for admin user management).
  Stream<List<UserModel>> watchAllUsers() {
    return _firestore.collection('users').snapshots().map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => UserModel.fromMap({
                  ...doc.data(),
                  'uid': doc.data()['uid'] ?? doc.id,
                }),
              )
              .toList(),
        );
  }

  /// Saves a purchased order under `users/{uid}/orders/{orderNumber}`.
  Future<void> saveUserOrder(String uid, OrderModel order) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('orders')
        .doc(order.orderNumber)
        .set({
      ...order.toJson(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Streams all purchased orders for [uid] ordered by newest first.
  Stream<List<OrderModel>> watchUserOrders(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('orders')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => OrderModel.fromJson(doc.data()))
              .toList(),
        );
  }

  /// Atomically adds [amount] to [targetUser]'s balance and logs the transfer.
  Future<void> transferBalanceToUser({
    required String adminUid,
    required String adminName,
    required UserModel targetUser,
    required double amount,
  }) async {
    if (amount <= 0) {
      throw ArgumentError('Transfer amount must be positive.');
    }

    final userRef = _firestore.collection('users').doc(targetUser.uid);
    final transferRef = _firestore.collection('admin_transfers').doc();

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(userRef);
      if (!snapshot.exists) {
        throw StateError('Target user document does not exist.');
      }
      final currentBalance =
          (snapshot.data()?['balance'] as num?)?.toDouble() ?? 0.0;

      transaction.update(userRef, {
        'balance': currentBalance + amount,
      });
      transaction.set(transferRef, {
        'adminId': adminUid,
        'adminName': adminName,
        'targetUserId': targetUser.uid,
        'targetUserName': targetUser.name,
        'targetUserEmail': targetUser.email,
        'amount': amount,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// Allows an admin to directly update a user's name, balance, withdrawals, tier, or admin role.
  Future<void> updateUserByAdmin({
    required String targetUid,
    String? name,
    double? balance,
    double? totalWithdrawn,
    String? tier,
    bool? isAdmin,
  }) async {
    final updates = <String, dynamic>{};
    if (name != null && name.trim().isNotEmpty) updates['name'] = name.trim();
    if (balance != null) updates['balance'] = balance;
    if (totalWithdrawn != null) updates['totalWithdrawn'] = totalWithdrawn;
    if (tier != null) updates['tier'] = tier;
    if (isAdmin != null) updates['isAdmin'] = isAdmin;
    if (updates.isEmpty) return;

    await _firestore.collection('users').doc(targetUid).update(updates);
  }

  /// Updates the current user's display name in Firestore.
  Future<void> updateUserName(String uid, String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;
    await _firestore.collection('users').doc(uid).update({'name': trimmed});
  }

  /// Deletes a user's Firestore document.
  Future<void> deleteUserDocument(String uid) async {
    await _firestore.collection('users').doc(uid).delete();
  }

  /// Streams all transfers received by [targetUid] ordered by newest first.
  Stream<List<AdminTransferModel>> watchUserReceivedTransfers(String targetUid) {
    return _firestore
        .collection('admin_transfers')
        .where('targetUserId', isEqualTo: targetUid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => AdminTransferModel.fromMap(doc.data(), id: doc.id))
              .toList(),
        );
  }

  /// Streams all transfers performed by [adminUid] ordered by newest first.
  Stream<List<AdminTransferModel>> watchAdminTransfers(String adminUid) {
    return _firestore
        .collection('admin_transfers')
        .where('adminId', isEqualTo: adminUid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => AdminTransferModel.fromMap(doc.data(), id: doc.id))
              .toList(),
        );
  }
}
