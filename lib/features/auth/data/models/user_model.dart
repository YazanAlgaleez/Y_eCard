import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents an authenticated user profile stored in Cloud Firestore.
class UserModel {
  final String uid;
  final String name;
  final String email;
  final double balance;
  final double totalWithdrawn;
  final String tier;
  final bool isAdmin;
  final DateTime? createdAt;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.balance = 0.0,
    this.totalWithdrawn = 0.0,
    this.tier = 'برونزي',
    this.isAdmin = false,
    this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    final rawCreatedAt = map['createdAt'];
    DateTime? parsedCreatedAt;
    if (rawCreatedAt is Timestamp) {
      parsedCreatedAt = rawCreatedAt.toDate();
    } else if (rawCreatedAt is DateTime) {
      parsedCreatedAt = rawCreatedAt;
    }

    final rawTier = (map['tier'] as String?)?.trim();

    return UserModel(
      uid: (map['uid'] as String?) ?? '',
      name: (map['name'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      balance: (map['balance'] as num?)?.toDouble() ?? 0.0,
      totalWithdrawn: (map['totalWithdrawn'] as num?)?.toDouble() ?? 0.0,
      tier: (rawTier != null && rawTier.isNotEmpty) ? rawTier : 'برونزي',
      isAdmin: (map['isAdmin'] as bool?) ?? false,
      createdAt: parsedCreatedAt,
    );
  }

  Map<String, dynamic> toMap({bool includeServerTimestamp = false}) {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'balance': balance,
      'totalWithdrawn': totalWithdrawn,
      'tier': tier,
      'isAdmin': isAdmin,
      'createdAt': includeServerTimestamp
          ? FieldValue.serverTimestamp()
          : (createdAt != null ? Timestamp.fromDate(createdAt!) : null),
    };
  }

  UserModel copyWith({
    String? uid,
    String? name,
    String? email,
    double? balance,
    double? totalWithdrawn,
    String? tier,
    bool? isAdmin,
    DateTime? createdAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      balance: balance ?? this.balance,
      totalWithdrawn: totalWithdrawn ?? this.totalWithdrawn,
      tier: tier ?? this.tier,
      isAdmin: isAdmin ?? this.isAdmin,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
