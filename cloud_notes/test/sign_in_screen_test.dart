import 'package:cloud_notes/auth/sign_in_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import 'package:provider/provider.dart';

Future<void> pumpSignIn(WidgetTester tester, MockFirebaseAuth auth) {
  return tester.pumpWidget(
    Provider<FirebaseAuth>.value(
      value: auth,
      child: const MaterialApp(home: SignInScreen()),
    ),
  );
}

Future<void> submit(
  WidgetTester tester, {
  required String email,
  required String password,
}) async {
  await tester.enterText(find.widgetWithText(TextFormField, 'Email'), email);
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Password'),
    password,
  );
  await tester.tap(find.widgetWithText(FilledButton, 'Log in'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('rejects a malformed email before calling Firebase', (
    tester,
  ) async {
    final auth = MockFirebaseAuth();
    await pumpSignIn(tester, auth);

    await submit(tester, email: 'not-an-email', password: 'secret123');

    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(auth.currentUser, isNull);
  });

  testWidgets('rejects a password shorter than six characters', (tester) async {
    await pumpSignIn(tester, MockFirebaseAuth());

    await submit(tester, email: 'manya@example.com', password: '123');

    expect(
      find.text('Password must be at least 6 characters.'),
      findsOneWidget,
    );
  });

  testWidgets('shows a friendly message when the password is wrong', (
    tester,
  ) async {
    final auth = MockFirebaseAuth();
    whenCalling(
      Invocation.method(#signInWithEmailAndPassword, null),
    ).on(auth).thenThrow(FirebaseAuthException(code: 'invalid-credential'));
    await pumpSignIn(tester, auth);

    await submit(tester, email: 'manya@example.com', password: 'wrongpass');

    expect(find.text('Email or password is incorrect.'), findsOneWidget);
  });

  testWidgets('valid credentials sign the user in', (tester) async {
    final auth = MockFirebaseAuth();
    await pumpSignIn(tester, auth);

    await submit(tester, email: 'manya@example.com', password: 'secret123');

    expect(auth.currentUser, isNotNull);
  });
}
