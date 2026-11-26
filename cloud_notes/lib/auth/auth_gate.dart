import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../notes/notes_list_screen.dart';
import '../notes/notes_repository.dart';
import 'sign_in_screen.dart';

/// Shows sign-in or the user's notes, driven by Firebase's auth-state stream.
/// Firebase persists the session on device, so a returning user lands
/// straight on their notes and sign-out flips back here automatically.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<User?>();
    if (user == null) return const SignInScreen();
    // Keyed by uid so switching accounts builds a fresh repository instead
    // of reusing the previous user's.
    return Provider<NotesRepository>(
      key: ValueKey(user.uid),
      create: (context) =>
          NotesRepository(context.read<FirebaseFirestore>(), userId: user.uid),
      child: const NotesListScreen(),
    );
  }
}
