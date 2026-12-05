import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../store/models/order_model.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/user_repository.dart';
import 'user_profile_state.dart';

/// Cubit managing live user profile updates from Cloud Firestore.
class UserProfileCubit extends Cubit<UserProfileState> {
  final UserRepository _userRepository;
  StreamSubscription<UserModel?>? _subscription;
  String? _activeUid;

  UserProfileCubit({required UserRepository userRepository})
      : _userRepository = userRepository,
        super(const UserProfileInitial());

  /// Starts watching the Firestore user document for [uid].
  void watchUser(String uid) {
    if (_activeUid == uid && _subscription != null) return;

    _subscription?.cancel();
    _activeUid = uid;
    emit(const UserProfileLoading());

    _subscription = _userRepository.watchUser(uid).listen(
      (user) {
        if (user != null) {
          emit(UserProfileLoaded(user));
        } else {
          emit(const UserProfileEmpty());
        }
      },
      onError: (_) {
        emit(const UserProfileError('تعذر مزامنة بيانات الحساب حالياً.'));
      },
    );
  }

  /// Deducts [amount] from the active user's balance and updates withdrawals/tier.
  Future<void> recordPurchase({
    required double amount,
    required String newTier,
  }) async {
    final uid = _activeUid;
    if (uid == null) {
      throw StateError('No active user.');
    }
    await _userRepository.recordPurchase(
      uid: uid,
      amount: amount,
      newTier: newTier,
    );
    final currentState = state;
    if (currentState is UserProfileLoaded) {
      final user = currentState.user;
      emit(
        UserProfileLoaded(
          user.copyWith(
            balance: user.balance - amount,
            totalWithdrawn: user.totalWithdrawn + amount,
            tier: newTier,
          ),
        ),
      );
    }
  }

  /// Saves a purchased order under the active user's Firestore orders subcollection.
  Future<void> saveUserOrder(OrderModel order) async {
    final uid = _activeUid;
    if (uid == null) return;
    await _userRepository.saveUserOrder(uid, order);
  }

  /// Updates the active user's display name.
  Future<void> updateName(String newName) async {
    final uid = _activeUid;
    if (uid == null) return;
    await _userRepository.updateUserName(uid, newName);
  }

  /// Deletes the active user's Firestore profile document.
  Future<void> deleteAccountDocument() async {
    final uid = _activeUid;
    if (uid == null) return;
    await _userRepository.deleteUserDocument(uid);
  }

  /// Stops watching and resets the profile state to empty.
  void clear() {
    _subscription?.cancel();
    _subscription = null;
    _activeUid = null;
    emit(const UserProfileEmpty());
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
