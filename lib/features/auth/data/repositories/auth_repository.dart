import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../models/user_model.dart';

/// Repository handling Firebase Authentication, Google Sign-In,
/// and user profile persistence in Cloud Firestore.
class AuthRepository {
  static const String _googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue:
        '918202312281-atacobqmocng95q2sskma336h6jjej40.apps.googleusercontent.com',
  );

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn;
  Future<void>? _googleSignInInitFuture;

  AuthRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    GoogleSignIn? googleSignIn,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  /// Stream of authentication state changes.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Currently signed-in Firebase user, if any.
  User? get currentUser => _auth.currentUser;

  /// Sign in with email and password.
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Create a new account with email and password, update displayName,
  /// and create the user document in Cloud Firestore.
  Future<UserCredential> registerWithEmailAndPassword({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;
    if (user != null) {
      final trimmedName = name.trim();
      await user.updateDisplayName(trimmedName);
      await user.reload();
      final refreshedUser = _auth.currentUser ?? user;
      await _ensureUserDocument(
        refreshedUser,
        name: trimmedName,
      );
      if (!refreshedUser.emailVerified) {
        try {
          await refreshedUser.sendEmailVerification();
        } catch (_) {
          // Non-blocking: do not interrupt registration if verification email fails.
        }
      }
    }

    return credential;
  }

  /// Send a password reset email.
  Future<void> sendPasswordResetEmail({required String email}) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> _ensureGoogleSignInInitialized() {
    return _googleSignInInitFuture ??= _googleSignIn.initialize(
      serverClientId:
          _googleServerClientId.isNotEmpty ? _googleServerClientId : null,
    );
  }

  /// Sign in with Google and ensure the user document exists in Firestore.
  Future<UserCredential?> signInWithGoogle() async {
    try {
      await _ensureGoogleSignInInitialized();

      final googleUser = await _googleSignIn.authenticate();
      final googleAuth = googleUser.authentication;
      final idToken = googleAuth.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw FirebaseAuthException(
          code: 'missing-id-token',
          message: 'Google Sign-In did not return an ID token.',
        );
      }

      final credential = GoogleAuthProvider.credential(
        idToken: idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user;
      if (user != null) {
        await _ensureUserDocument(user);
      }

      return userCredential;
    } on GoogleSignInException catch (e) {
      debugPrint(
        'GoogleSignInException: code=${e.code}, '
        'description=${e.description}, details=${e.details}',
      );
      rethrow;
    } catch (e, stackTrace) {
      debugPrint('Google Sign-In error: $e\n$stackTrace');
      rethrow;
    }
  }

  /// Sign out from Firebase and Google Sign-In.
  Future<void> signOut() async {
    await _auth.signOut();
    try {
      await _googleSignIn.signOut();
    } catch (_) {
      // Ignore if Google Sign-In was not initialized or used.
    }
  }

  /// Creates or updates the user document in the `users` collection.
  Future<void> _ensureUserDocument(User user, {String? name}) async {
    final docRef = _firestore.collection('users').doc(user.uid);
    final snapshot = await docRef.get();

    if (!snapshot.exists) {
      final userModel = UserModel(
        uid: user.uid,
        name: name ?? user.displayName ?? '',
        email: user.email ?? '',
        balance: 0.0,
        totalWithdrawn: 0.0,
        tier: 'برونزي',
      );
      await docRef.set(userModel.toMap(includeServerTimestamp: true));
    } else {
      final updates = <String, dynamic>{};
      final resolvedName = name ?? user.displayName;
      if (resolvedName != null && resolvedName.isNotEmpty) {
        updates['name'] = resolvedName;
      }
      if (user.email != null && user.email!.isNotEmpty) {
        updates['email'] = user.email;
      }
      if (updates.isNotEmpty) {
        await docRef.update(updates);
      }
    }
  }
}
