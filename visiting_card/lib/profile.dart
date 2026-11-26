import 'package:flutter/material.dart';

/// Everything the card displays. Screens read only from a [Profile], so
/// personalising the app means editing [cardOwner] and nothing else.
class Profile {
  const Profile({
    required this.fullName,
    required this.headline,
    required this.location,
    required this.aboutParagraphs,
    required this.milestones,
    required this.skillGroups,
    required this.contacts,
  });

  final String fullName;
  final String headline;
  final String location;
  final List<String> aboutParagraphs;
  final List<Milestone> milestones;
  final List<SkillGroup> skillGroups;
  final List<ContactLink> contacts;

  /// First letter of the first and last word, e.g. "Manya Sharma" → "MS".
  String get initials {
    final words = fullName.trim().split(RegExp(r'\s+'));
    final first = words.first[0];
    final last = words.length > 1 ? words.last[0] : '';
    return (first + last).toUpperCase();
  }
}

/// One entry on the About screen's timeline (education, internship, project).
class Milestone {
  const Milestone({
    required this.title,
    required this.subtitle,
    required this.period,
  });

  final String title;
  final String subtitle;
  final String period;
}

class SkillGroup {
  const SkillGroup({
    required this.title,
    required this.icon,
    required this.skills,
  });

  final String title;
  final IconData icon;
  final List<String> skills;
}

/// A tappable contact row; [uri] is what opens (mailto:, tel:, https:).
class ContactLink {
  const ContactLink({
    required this.label,
    required this.displayValue,
    required this.icon,
    required this.uri,
  });

  final String label;
  final String displayValue;
  final IconData icon;
  final Uri uri;
}

// Placeholder details — replace with real ones before sharing the app.
final cardOwner = Profile(
  fullName: 'Manya',
  headline: 'Aspiring App Developer',
  location: 'India',
  aboutParagraphs: const [
    'I am a computer science student who enjoys turning ideas into '
        'clean, simple mobile apps.',
    'I am currently building Flutter projects as part of the Cognorise '
        'Infotech App Development Internship, focusing on good UI, '
        'clean code and real-world features like REST APIs and cloud sync.',
  ],
  milestones: const [
    Milestone(
      title: 'App Development Intern',
      subtitle: 'Cognorise Infotech',
      period: '2026',
    ),
    Milestone(
      title: 'B.Tech, Computer Science',
      subtitle: 'Your College Name',
      period: '2023 – 2027',
    ),
  ],
  skillGroups: const [
    SkillGroup(
      title: 'Mobile',
      icon: Icons.phone_android_rounded,
      skills: ['Flutter', 'Dart', 'Material Design', 'Responsive layouts'],
    ),
    SkillGroup(
      title: 'Backend & Data',
      icon: Icons.cloud_outlined,
      skills: ['Firebase Auth', 'Cloud Firestore', 'REST APIs', 'JSON'],
    ),
    SkillGroup(
      title: 'Tools',
      icon: Icons.build_outlined,
      skills: ['Git & GitHub', 'VS Code', 'Android Studio', 'Postman'],
    ),
    SkillGroup(
      title: 'Soft skills',
      icon: Icons.groups_outlined,
      skills: ['Communication', 'Teamwork', 'Problem solving'],
    ),
  ],
  contacts: [
    ContactLink(
      label: 'Email',
      displayValue: 'manya@example.com',
      icon: Icons.email_outlined,
      uri: Uri.parse('mailto:manya@example.com'),
    ),
    ContactLink(
      label: 'Phone',
      displayValue: '+91 00000 00000',
      icon: Icons.phone_outlined,
      uri: Uri.parse('tel:+910000000000'),
    ),
    ContactLink(
      label: 'LinkedIn',
      displayValue: 'linkedin.com/in/your-handle',
      icon: Icons.work_outline_rounded,
      uri: Uri.parse('https://www.linkedin.com/in/your-handle'),
    ),
    ContactLink(
      label: 'GitHub',
      displayValue: 'github.com/your-handle',
      icon: Icons.code_rounded,
      uri: Uri.parse('https://github.com/your-handle'),
    ),
  ],
);
