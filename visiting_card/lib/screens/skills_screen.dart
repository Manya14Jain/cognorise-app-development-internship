import 'package:flutter/material.dart';

import '../profile.dart';
import '../widgets/page_scaffold.dart';

const _twoColumnMinWidth = 560.0;
const _threeColumnMinWidth = 860.0;
const _gridSpacing = 12.0;

/// How many skill cards fit side by side at a given content width.
int skillColumnsForWidth(double width) {
  if (width >= _threeColumnMinWidth) return 3;
  if (width >= _twoColumnMinWidth) return 2;
  return 1;
}

/// Skill groups laid out as a grid whose column count follows screen width.
class SkillsScreen extends StatelessWidget {
  const SkillsScreen({super.key, required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: 'Skills',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = skillColumnsForWidth(constraints.maxWidth);
          final cardWidth =
              (constraints.maxWidth - _gridSpacing * (columns - 1)) / columns;
          // Wrap rather than GridView: cards differ in height, and a grid
          // would force every cell to the tallest card's size.
          return Wrap(
            spacing: _gridSpacing,
            runSpacing: _gridSpacing,
            children: [
              for (final group in profile.skillGroups)
                SizedBox(
                  width: cardWidth,
                  child: _SkillGroupCard(group: group),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _SkillGroupCard extends StatelessWidget {
  const _SkillGroupCard({required this.group});

  final SkillGroup group;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(group.icon, color: theme.colorScheme.primary),
                const SizedBox(width: 12),
                Text(group.title, style: theme.textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final skill in group.skills) Chip(label: Text(skill)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
