import 'package:flutter/material.dart';

import '../profile.dart';
import '../widgets/page_scaffold.dart';

/// Bio paragraphs followed by a simple timeline of milestones.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key, required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return PageScaffold(
      title: 'About',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Hello!', style: textTheme.headlineSmall),
          const SizedBox(height: 12),
          for (final paragraph in profile.aboutParagraphs)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(paragraph, style: textTheme.bodyLarge),
            ),
          const SizedBox(height: 16),
          Text('Journey', style: textTheme.titleLarge),
          const SizedBox(height: 12),
          for (final milestone in profile.milestones)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _MilestoneCard(milestone: milestone),
            ),
        ],
      ),
    );
  }
}

class _MilestoneCard extends StatelessWidget {
  const _MilestoneCard({required this.milestone});

  final Milestone milestone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Icon(Icons.flag_outlined, color: theme.colorScheme.primary),
        title: Text(milestone.title),
        subtitle: Text(milestone.subtitle),
        trailing: Text(milestone.period, style: theme.textTheme.labelLarge),
      ),
    );
  }
}
