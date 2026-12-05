import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../data/repositories/auth_error_mapper.dart';
import '../../data/repositories/auth_repository.dart';
import 'auth_state.dart';

/// Cubit managing authentication state and actions across the app.
class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _authRepository;
  StreamSubscription<User?>? _authSubscription;

  AuthCubit({required AuthRepository authRepository})
      : _authRepository = authRepository,
        super(const AuthInitial()) {
    _authSubscription = _authRepository.authStateChanges.listen((user) {
      if (user != null) {
        emit(AuthAuthenticated(user));
      } else if (state is AuthAuthenticated || state is AuthInitial) {
        emit(const AuthUnauthenticated());
      }
    });
  }

  /// Checks the current Firebase user immediately.
  void checkAuthStatus() {
    final user = _authRepository.currentUser;
    if (user != null) {
      emit(AuthAuthenticated(user));
    } else {
      emit(const AuthUnauthenticated());
    }
  }

  /// Signs in with email and password.
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (state is AuthLoading) return;
    emit(const AuthLoading());
    try {
      final credential = await _authRepository.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user ?? _authRepository.currentUser;
      if (user != null) {
        emit(AuthAuthenticated(user));
      } else {
        emit(const AuthError('تعذر إتمام تسجيل الدخول. يرجى المحاولة مرة أخرى.'));
      }
    } on FirebaseAuthException catch (e) {
      emit(AuthError(AuthErrorMapper.mapFirebaseAuthException(e)));
    } catch (_) {
      emit(const AuthError('حدث خطأ غير متوقع أثناء تسجيل الدخول.'));
    }
  }

  /// Registers a new user with email, password, and display name.
  Future<void> registerWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    if (state is AuthLoading) return;
    emit(const AuthLoading());
    try {
      final credential = await _authRepository.registerWithEmailAndPassword(
        name: name,
        email: email,
        password: password,
      );
      final user = _authRepository.currentUser ?? credential.user;
      if (user != null) {
        emit(AuthAuthenticated(user));
      } else {
        emit(const AuthError('تعذر إنشاء الحساب. يرجى المحاولة مرة أخرى.'));
      }
    } on FirebaseAuthException catch (e) {
      emit(AuthError(AuthErrorMapper.mapFirebaseAuthException(e)));
    } catch (_) {
      emit(const AuthError('حدث خطأ غير متوقع أثناء إنشاء الحساب.'));
    }
  }

  /// Sends a password reset link to the provided email.
  Future<void> sendPasswordReset({required String email}) async {
    if (state is AuthLoading) return;
    emit(const AuthLoading());
    try {
      await _authRepository.sendPasswordResetEmail(email: email);
      emit(AuthPasswordResetSent(email.trim()));
    } on FirebaseAuthException catch (e) {
      emit(AuthError(AuthErrorMapper.mapFirebaseAuthException(e)));
    } catch (_) {
      emit(const AuthError('تعذر إرسال رابط استعادة كلمة المرور.'));
    }
  }

  /// Signs in using Google Sign-In.
  Future<void> signInWithGoogle() async {
    if (state is AuthLoading) return;
    emit(const AuthLoading());
    try {
      final credential = await _authRepository.signInWithGoogle();
      final user = credential?.user ?? _authRepository.currentUser;
      if (user != null) {
        emit(AuthAuthenticated(user));
      } else {
        emit(const AuthUnauthenticated());
      }
    } on GoogleSignInException catch (e, stackTrace) {
      debugPrint(
        'GoogleSignInException: code=${e.code.name}, description=${e.description}, details=${e.details}',
      );
      debugPrint('StackTrace: $stackTrace');
      final message = AuthErrorMapper.mapGoogleSignInException(e);
      if (message.isEmpty) {
        emit(const AuthUnauthenticated());
      } else {
        emit(AuthError(message));
      }
    } on FirebaseAuthException catch (e, stackTrace) {
      debugPrint(
        'FirebaseAuthException (Google Sign-In): code=${e.code}, message=${e.message}',
      );
      debugPrint('StackTrace: $stackTrace');
      emit(AuthError(AuthErrorMapper.mapFirebaseAuthException(e)));
    } catch (e, stackTrace) {
      debugPrint('Unexpected Google Sign-In error: $e');
      debugPrint('StackTrace: $stackTrace');
      emit(const AuthError('حدث خطأ غير متوقع أثناء تسجيل الدخول عبر Google.'));
    }
  }

  /// Signs out the current user.
  Future<void> signOut() async {
    if (state is AuthLoading) return;
    emit(const AuthLoading());
    try {
      await _authRepository.signOut();
      emit(const AuthUnauthenticated());
    } catch (_) {
      emit(const AuthError('تعذر تسجيل الخروج. يرجى المحاولة مرة أخرى.'));
    }
  }

  @override
  Future<void> close() {
    _authSubscription?.cancel();
    return super.close();
  }
}
