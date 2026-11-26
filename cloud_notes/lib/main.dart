import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'firebase_options.dart';

/// Initialises Firebase and provides the two Firebase singletons plus the
/// signed-in user to the whole tree. Screens read these through Provider,
/// which is also how tests swap in fakes.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final auth = FirebaseAuth.instance;
  runApp(
    MultiProvider(
      providers: [
        Provider<FirebaseAuth>.value(value: auth),
        Provider<FirebaseFirestore>.value(value: FirebaseFirestore.instance),
        StreamProvider<User?>.value(
          value: auth.authStateChanges(),
          initialData: auth.currentUser,
        ),
      ],
      child: const CloudNotesApp(),
    ),
  );
}
