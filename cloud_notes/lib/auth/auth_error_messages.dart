import 'package:firebase_auth/firebase_auth.dart';

/// Turns a Firebase Auth error code into a sentence the user can act on.
/// Codes: https://firebase.google.com/docs/auth/admin/errors
String describeAuthError(FirebaseAuthException error) {
  return switch (error.code) {
    'invalid-email' => 'That email address is not valid.',
    'user-disabled' => 'This account has been disabled.',
    // Newer SDKs return invalid-credential for both of the older codes, on
    // purpose, so attackers can't probe which emails have accounts.
    'invalid-credential' ||
    'user-not-found' ||
    'wrong-password' => 'Email or password is incorrect.',
    'email-already-in-use' =>
      'An account already exists for that email. Log in instead.',
    'weak-password' => 'Choose a stronger password (at least 6 characters).',
    'too-many-requests' => 'Too many attempts. Wait a minute and try again.',
    'network-request-failed' =>
      'No internet connection. Check your network and try again.',
    'operation-not-allowed' =>
      'Email sign-in is not enabled for this Firebase project.',
    _ => error.message ?? 'Sign-in failed (${error.code}).',
  };
}
