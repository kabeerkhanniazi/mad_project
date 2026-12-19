import 'package:fitness_habit_tracker/app/router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support.dart';

String location(LabApp a) =>
    a.router.routerDelegate.currentConfiguration.uri.toString();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);

  test('The guard rules', () {
    expect(
      authRedirect(signedIn: false, location: Uri.parse('/home')),
      '/login?from=%2Fhome',
    );
    expect(
      authRedirect(signedIn: false, location: Uri.parse('/login?mode=create')),
      isNull,
    );
    expect(authRedirect(signedIn: false, location: Uri.parse('/')), isNull);
    expect(authRedirect(signedIn: true, location: Uri.parse('/home')), isNull);
  });

  testWidgets('Signed out: a private screen sends you to Sign in, then back', (
    t,
  ) async {
    final a = await LabApp.open(t, '/workouts', signedIn: false);
    expect(location(a), '/login?from=%2Fworkouts');
    expect(find.byKey(const Key('login-submit')), findsOneWidget);
    a.auth.accounts['runner@example.com'] = 'runner1';
    await a.type(find.byKey(const Key('login-email')), 'runner@example.com');
    await a.type(find.byKey(const Key('login-password')), 'runner1');
    await a.key('login-submit');
    expect(location(a), '/workouts');
  });

  testWidgets('A wrong password shows a message and keeps the form', (t) async {
    final a = await LabApp.open(t, '/login', signedIn: false);
    a.auth.accounts['runner@example.com'] = 'runner1';
    await a.type(find.byKey(const Key('login-email')), 'runner@example.com');
    await a.type(find.byKey(const Key('login-password')), 'wrong-pass');
    await a.key('login-submit');
    expect(find.text('Email or password is incorrect'), findsOneWidget);
    expect(a.auth.currentUser, isNull);
    expect(location(a), '/login');
  });

  testWidgets('Sign out shows Welcome and locks the private screens', (
    t,
  ) async {
    final a = await LabApp.open(t, '/settings');
    await a.key('sign-out');
    expect(find.text('Get started'), findsOneWidget);
    expect(a.auth.currentUser, isNull);
    await a.go('/home');
    expect(location(a), '/login?from=%2Fhome');
  });
}
