/// Accounts with Firebase Authentication (email and password), plus the
/// public profile in Firestore at users/{uid}.
library;

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/entities.dart';
import '../../domain/repositories/auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth, this._db);
  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  @override
  AppUser? get currentUser => _toUser(_auth.currentUser);

  @override
  Stream<AppUser?> authStateChanges() => _auth.authStateChanges().map(_toUser);

  @override
  Future<AppUser> signIn({required String email, required String password}) =>
      _guard(() async {
        final result = await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
        return _toUser(result.user)!;
      });

  @override
  Future<AppUser> createAccount({
    required String name,
    required String email,
    required String password,
  }) => _guard(() async {
    final result = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = result.user!;
    await user.updateDisplayName(name);
    // The profile other users can see: a name, never the email address.
    // Not awaited: offline, Firestore keeps the write and sends it later.
    unawaited(
      _db.collection('users').doc(user.uid).set({
        'name': name,
        'createdAt': FieldValue.serverTimestamp(),
      }),
    );
    return AppUser(
      uid: user.uid,
      email: user.email ?? email,
      displayName: name,
    );
  });

  @override
  Future<void> sendPasswordReset(String email) =>
      _guard(() => _auth.sendPasswordResetEmail(email: email));

  @override
  Future<void> signOut() => _auth.signOut();

  static AppUser? _toUser(User? u) => u == null
      ? null
      : AppUser(
          uid: u.uid,
          email: u.email ?? '',
          displayName: u.displayName ?? '',
        );

  static Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on FirebaseAuthException catch (e) {
      throw AuthException(authMessage(e.code));
    }
  }
}

/// Firebase error codes as sentences. New projects answer a wrong password
/// and an unknown email with the same "invalid-credential", on purpose.
String authMessage(String code) => switch (code) {
  'invalid-credential' ||
  'invalid-login-credentials' ||
  'wrong-password' ||
  'user-not-found' => 'Email or password is incorrect',
  'invalid-email' => 'Enter a valid email address',
  'email-already-in-use' => 'An account already uses this email',
  'weak-password' => 'Choose a longer password',
  'too-many-requests' => 'Too many attempts. Try again in a few minutes',
  'network-request-failed' => 'No connection',
  'user-disabled' => 'This account has been turned off',
  _ => 'Could not sign in ($code)',
};
