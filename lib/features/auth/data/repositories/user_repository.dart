import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';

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
}
