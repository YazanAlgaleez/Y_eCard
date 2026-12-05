import '../../data/models/user_model.dart';

/// Base state for live user profile synchronization.
sealed class UserProfileState {
  const UserProfileState();
}

/// Initial state before any user profile is observed.
final class UserProfileInitial extends UserProfileState {
  const UserProfileInitial();
}

/// Loading state while fetching the initial user snapshot.
final class UserProfileLoading extends UserProfileState {
  const UserProfileLoading();
}

/// Loaded state containing the live [UserModel] from Firestore.
final class UserProfileLoaded extends UserProfileState {
  final UserModel user;

  const UserProfileLoaded(this.user);
}

/// Empty state when no user is signed in (e.g. guest mode) or document is missing.
final class UserProfileEmpty extends UserProfileState {
  const UserProfileEmpty();
}

/// Error state when Firestore stream fails.
final class UserProfileError extends UserProfileState {
  final String message;

  const UserProfileError(this.message);
}
