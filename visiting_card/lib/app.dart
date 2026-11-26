import 'package:flutter/material.dart';

import 'profile.dart';
import 'screens/about_screen.dart';
import 'screens/contact_screen.dart';
import 'screens/home_screen.dart';
import 'screens/skills_screen.dart';
import 'theme.dart';

abstract final class AppRoutes {
  static const home = '/';
  static const about = '/about';
  static const skills = '/skills';
  static const contact = '/contact';
}

/// Root widget: theme plus a named-route table. Screens are pushed onto the
/// Navigator stack from home, and the back button pops them.
class VisitingCardApp extends StatelessWidget {
  const VisitingCardApp({super.key, required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '${profile.fullName} · Visiting Card',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      initialRoute: AppRoutes.home,
      routes: {
        AppRoutes.home: (_) => HomeScreen(profile: profile),
        AppRoutes.about: (_) => AboutScreen(profile: profile),
        AppRoutes.skills: (_) => SkillsScreen(profile: profile),
        AppRoutes.contact: (_) => ContactScreen(profile: profile),
      },
    );
  }
}
