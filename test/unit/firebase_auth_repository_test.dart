import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:fitness_habit_tracker/data/repositories/firebase_auth_repository.dart';
import 'package:fitness_habit_tracker/domain/repositories/auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exceptions/mock_exceptions.dart';

Matcher authError(String text) =>
    throwsA(isA<AuthException>().having((e) => '$e', 'text', text));

void main() {
  test('Create account: a name on the account and a public profile', () async {
    final db = FakeFirebaseFirestore();
    final repo = FirebaseAuthRepository(MockFirebaseAuth(), db);
    final user = await repo.createAccount(
      name: 'Kabeer Khan',
      email: 'kabeer@example.com',
      password: 'secret1',
    );
    expect(user.displayName, 'Kabeer Khan');
    expect(repo.currentUser?.uid, user.uid);
    await Future<void>.delayed(Duration.zero); // the profile write is queued
    final profile = (await db.collection('users').doc(user.uid).get()).data();
    expect(profile?['name'], 'Kabeer Khan');
    expect(profile?.containsKey('email'), isFalse); // the email stays private
  });

  test('Sign in returns the account; sign out clears it', () async {
    final repo = FirebaseAuthRepository(
      MockFirebaseAuth(
        mockUser: MockUser(uid: 'u1', email: 'runner@example.com'),
      ),
      FakeFirebaseFirestore(),
    );
    final user = await repo.signIn(
      email: 'runner@example.com',
      password: 'runner1',
    );
    expect(user.uid, 'u1');
    expect(user.email, 'runner@example.com');
    await repo.signOut();
    expect(repo.currentUser, isNull);
  });

  test('A wrong password becomes "Email or password is incorrect"', () {
    final auth = MockFirebaseAuth();
    whenCalling(
      Invocation.method(#signInWithEmailAndPassword, null, {
        #email: anything,
        #password: anything,
      }),
    ).on(auth).thenThrow(FirebaseAuthException(code: 'invalid-credential'));
    final repo = FirebaseAuthRepository(auth, FakeFirebaseFirestore());
    expect(
      repo.signIn(email: 'runner@example.com', password: 'wrong'),
      authError('Email or password is incorrect'),
    );
  });

  test('No network becomes "No connection"', () {
    final auth = MockFirebaseAuth();
    whenCalling(
      Invocation.method(#sendPasswordResetEmail, null, {
        #email: anything,
        #actionCodeSettings: anything,
      }),
    ).on(auth).thenThrow(FirebaseAuthException(code: 'network-request-failed'));
    final repo = FirebaseAuthRepository(auth, FakeFirebaseFirestore());
    expect(repo.sendPasswordReset('a@b.co'), authError('No connection'));
  });

  test('Every known Firebase code has a plain sentence', () {
    expect(authMessage('user-not-found'), 'Email or password is incorrect');
    expect(authMessage('email-already-in-use'), contains('already uses'));
    expect(authMessage('weak-password'), 'Choose a longer password');
    expect(authMessage('too-many-requests'), contains('Too many attempts'));
    expect(authMessage('user-disabled'), contains('turned off'));
    expect(authMessage('invalid-email'), 'Enter a valid email address');
    expect(authMessage('something-new'), 'Could not sign in (something-new)');
  });
}
