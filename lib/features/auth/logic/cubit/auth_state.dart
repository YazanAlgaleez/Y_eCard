import 'package:firebase_auth/firebase_auth.dart';

/// Base state for authentication flow.
sealed class AuthState {
  const AuthState();
}

/// Initial state before authentication status is checked.
final class AuthInitial extends AuthState {
  const AuthInitial();
}

/// Loading state during an authentication operation.
final class AuthLoading extends AuthState {
  const AuthLoading();
}

/// State when a user is authenticated.
final class AuthAuthenticated extends AuthState {
  final User user;

  const AuthAuthenticated(this.user);
}

/// State when no user is signed in.
final class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

/// State emitted when a password reset email has been sent.
final class AuthPasswordResetSent extends AuthState {
  final String email;

  const AuthPasswordResetSent(this.email);
}

/// State emitted when an authentication error occurs.
final class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);
}
