import 'package:cloud_notes/auth/auth_error_messages.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';

String messageFor(String code, {String? message}) =>
    describeAuthError(FirebaseAuthException(code: code, message: message));

void main() {
  test('wrong password and unknown user share one message', () {
    expect(messageFor('wrong-password'), messageFor('user-not-found'));
    expect(messageFor('invalid-credential'), 'Email or password is incorrect.');
  });

  test('an existing email suggests logging in instead', () {
    expect(messageFor('email-already-in-use'), contains('Log in instead'));
  });

  test('a network failure mentions the internet connection', () {
    expect(messageFor('network-request-failed'), contains('internet'));
  });

  test("an unmapped code falls back to Firebase's own message", () {
    expect(
      messageFor('some-new-code', message: 'Firebase said no'),
      'Firebase said no',
    );
  });
}
