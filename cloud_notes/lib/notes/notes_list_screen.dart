import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../assistant/chat_screen.dart';
import '../assistant/gemini_chat.dart';
import 'note.dart';
import 'note_editor_screen.dart';
import 'notes_repository.dart';
import 'widgets/note_card.dart';

const _maxListWidth = 720.0;

/// The signed-in home screen: a live list of the user's notes.
class NotesListScreen extends StatefulWidget {
  const NotesListScreen({super.key});

  @override
  State<NotesListScreen> createState() => _NotesListScreenState();
}

class _NotesListScreenState extends State<NotesListScreen> {
  // Created once: calling watchNotes() inside build would open a new
  // Firestore listener on every rebuild.
  late final Stream<List<Note>> _notes = context
      .read<NotesRepository>()
      .watchNotes();

  // Routes pushed from here sit above this screen's Provider in the tree, so
  // the repository is handed to the editor explicitly.
  void _openEditor({Note? note}) {
    final repository = context.read<NotesRepository>();
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) =>
            NoteEditorScreen(repository: repository, existingNote: note),
      ),
    );
  }

  void _openAssistant() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ChatScreen(sendPrompt: startAssistantChat()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<User?>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Notes'),
        actions: [
          IconButton(
            tooltip: 'Ask the AI assistant',
            icon: const Icon(Icons.auto_awesome_rounded),
            onPressed: _openAssistant,
          ),
          IconButton(
            tooltip: 'Sign out ${user?.email ?? ''}',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => context.read<FirebaseAuth>().signOut(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openEditor,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New note'),
      ),
      body: StreamBuilder<List<Note>>(
        stream: _notes,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _CenteredMessage(
              icon: Icons.sync_problem_rounded,
              text: "Couldn't load your notes.\n${snapshot.error}",
            );
          }
          final notes = snapshot.data;
          if (notes == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (notes.isEmpty) {
            return const _CenteredMessage(
              icon: Icons.note_add_outlined,
              text: 'No notes yet.\nTap "New note" to write your first one.',
            );
          }
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxListWidth),
              child: ListView.separated(
                // Bottom padding keeps the last card clear of the FAB.
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                itemCount: notes.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) => NoteCard(
                  note: notes[index],
                  onTap: () => _openEditor(note: notes[index]),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: theme.colorScheme.outline),
            const SizedBox(height: 12),
            Text(
              text,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}
