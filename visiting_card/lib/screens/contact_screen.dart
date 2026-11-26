import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../profile.dart';
import '../widgets/page_scaffold.dart';

/// One tappable row per contact method; tapping opens the mail app, dialler
/// or browser for that link.
class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key, required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: 'Contact',
      child: Column(
        children: [
          for (final contact in profile.contacts)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _ContactCard(contact: contact),
            ),
        ],
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({required this.contact});

  final ContactLink contact;

  Future<void> _open(BuildContext context) async {
    // launchUrl reports failure either by returning false or by throwing,
    // depending on platform, so both paths end in the same message.
    bool opened;
    try {
      opened = await launchUrl(contact.uri);
    } on PlatformException {
      opened = false;
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No app found to open ${contact.label}.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: colors.primaryContainer,
          foregroundColor: colors.onPrimaryContainer,
          child: Icon(contact.icon),
        ),
        title: Text(contact.label),
        subtitle: Text(contact.displayValue),
        trailing: const Icon(Icons.open_in_new_rounded),
        onTap: () => _open(context),
      ),
    );
  }
}
