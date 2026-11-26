import 'package:flutter/material.dart';

import '../app.dart';
import '../profile.dart';
import '../widgets/page_scaffold.dart';

/// Below this width the navigation tiles stack vertically (phones); above it
/// they sit side by side (tablets, landscape, web).
const _sideBySideTilesMinWidth = 600.0;
const _avatarRadius = 56.0;

/// The card's front: who the owner is, plus a tile for each detail screen.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      child: Column(
        children: [
          const SizedBox(height: 24),
          _ProfileHeader(profile: profile),
          const SizedBox(height: 40),
          const _NavigationTiles(),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(
      children: [
        CircleAvatar(
          radius: _avatarRadius,
          backgroundColor: colors.primaryContainer,
          child: Text(
            profile.initials,
            style: theme.textTheme.displaySmall?.copyWith(
              color: colors.onPrimaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          profile.fullName,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          profile.headline,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium?.copyWith(color: colors.primary),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.place_outlined, size: 18, color: colors.outline),
            const SizedBox(width: 4),
            Text(profile.location, style: theme.textTheme.bodyMedium),
          ],
        ),
      ],
    );
  }
}

class _NavigationTiles extends StatelessWidget {
  const _NavigationTiles();

  static const _tiles = [
    _NavigationTile(
      icon: Icons.person_outline_rounded,
      label: 'About',
      description: 'My story so far',
      route: AppRoutes.about,
    ),
    _NavigationTile(
      icon: Icons.auto_awesome_outlined,
      label: 'Skills',
      description: 'What I work with',
      route: AppRoutes.skills,
    ),
    _NavigationTile(
      icon: Icons.mail_outline_rounded,
      label: 'Contact',
      description: 'Get in touch',
      route: AppRoutes.contact,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < _sideBySideTilesMinWidth) {
          return Column(
            children: [
              for (final tile in _tiles)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: tile,
                ),
            ],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, tile) in _tiles.indexed) ...[
                if (index > 0) const SizedBox(width: 12),
                Expanded(child: tile),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _NavigationTile extends StatelessWidget {
  const _NavigationTile({
    required this.icon,
    required this.label,
    required this.description,
    required this.route,
  });

  final IconData icon;
  final String label;
  final String description;
  final String route;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, route),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Icon(icon, size: 28, color: theme.colorScheme.primary),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: theme.textTheme.titleMedium),
                    Text(description, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
