import '../entities/entities.dart';

/// The contract for accounts. FirebaseAuthRepository implements it; the
/// tests use a fake, so no test talks to Firebase.
abstract class AuthRepository {
  /// The signed-in user right now, or null. The router guard reads this.
  AppUser? get currentUser;

  /// Emits whenever someone signs in or out.
  Stream<AppUser?> authStateChanges();

  Future<AppUser> signIn({required String email, required String password});

  Future<AppUser> createAccount({
    required String name,
    required String email,
    required String password,
  });

  /// Sends a reset link. Says nothing about whether the account exists.
  Future<void> sendPasswordReset(String email);

  Future<void> signOut();
}

/// A sign-in problem as a plain sentence for the screen.
class AuthException implements Exception {
  AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}
