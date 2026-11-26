import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import 'note.dart';
import 'notes_repository.dart';

// Firestore caps a document at 1 MiB. Images are downscaled and recompressed
// on pick, then rejected above this size so title, body and metadata always fit.
const maxImageBytes = 700 * 1024;
const _pickedImageMaxWidthPx = 1280.0;
const _pickedImageJpegQuality = 70;
const _maxEditorWidth = 720.0;

/// Create a new note ([existingNote] null) or edit/delete an existing one.
class NoteEditorScreen extends StatefulWidget {
  const NoteEditorScreen({
    super.key,
    required this.repository,
    this.existingNote,
  });

  final NotesRepository repository;
  final Note? existingNote;

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late final _titleField = TextEditingController(
    text: widget.existingNote?.title,
  );
  late final _bodyField = TextEditingController(
    text: widget.existingNote?.body,
  );
  late Uint8List? _imageBytes = widget.existingNote?.imageBytes;

  bool get _isNewNote => widget.existingNote == null;

  @override
  void dispose() {
    _titleField.dispose();
    _bodyField.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickImage() async {
    final XFile? picked;
    try {
      picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: _pickedImageMaxWidthPx,
        imageQuality: _pickedImageJpegQuality,
      );
    } on PlatformException catch (error) {
      if (!mounted) return;
      _showMessage("Couldn't open your photos: ${error.message ?? error.code}");
      return;
    }
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    if (!mounted) return;
    if (bytes.lengthInBytes > maxImageBytes) {
      _showMessage(
        'That image is too large even after compression. Try a smaller one.',
      );
      return;
    }
    setState(() => _imageBytes = bytes);
  }

  void _save() {
    final draft = NoteDraft(
      title: _titleField.text,
      body: _bodyField.text,
      imageBytes: _imageBytes,
    );
    if (draft.isEmpty) {
      _showMessage('Add a title, some text or an image before saving.');
      return;
    }
    final existing = widget.existingNote;
    _syncInBackground(
      existing == null
          ? widget.repository.create(draft)
          : widget.repository.update(existing.id, draft),
    );
    Navigator.pop(context);
  }

  Future<void> _confirmAndDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this note?'),
        content: const Text('It will be removed from all your devices.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    _syncInBackground(widget.repository.delete(widget.existingNote!.id));
    Navigator.pop(context);
  }

  /// Firestore has already applied the write locally; its Future completes
  /// only on server acknowledgement, which offline may be much later. So the
  /// editor closes immediately and a rejected write surfaces as a snackbar.
  void _syncInBackground(Future<void> write) {
    final messenger = ScaffoldMessenger.of(context);
    write.catchError((Object error) {
      final reason = error is FirebaseException ? error.message : '$error';
      messenger.showSnackBar(
        SnackBar(content: Text('Your change could not be synced: $reason')),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final image = _imageBytes;
    return Scaffold(
      appBar: AppBar(
        title: Text(_isNewNote ? 'New note' : 'Edit note'),
        actions: [
          IconButton(
            tooltip: 'Attach image',
            icon: const Icon(Icons.add_photo_alternate_outlined),
            onPressed: _pickImage,
          ),
          if (!_isNewNote)
            IconButton(
              tooltip: 'Delete note',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: _confirmAndDelete,
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _save,
        icon: const Icon(Icons.check_rounded),
        label: const Text('Save'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxEditorWidth),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
              children: [
                if (image != null)
                  _AttachedImage(
                    bytes: image,
                    onRemove: () => setState(() => _imageBytes = null),
                  ),
                TextField(
                  controller: _titleField,
                  textCapitalization: TextCapitalization.sentences,
                  style: theme.textTheme.headlineSmall,
                  decoration: const InputDecoration(
                    hintText: 'Title',
                    border: InputBorder.none,
                  ),
                ),
                TextField(
                  controller: _bodyField,
                  textCapitalization: TextCapitalization.sentences,
                  keyboardType: TextInputType.multiline,
                  maxLines: null,
                  minLines: 8,
                  decoration: const InputDecoration(
                    hintText: 'Start writing…',
                    border: InputBorder.none,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AttachedImage extends StatelessWidget {
  const _AttachedImage({required this.bytes, required this.onRemove});

  final Uint8List bytes;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.memory(
              bytes,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: IconButton.filledTonal(
              tooltip: 'Remove image',
              icon: const Icon(Icons.close_rounded),
              onPressed: onRemove,
            ),
          ),
        ],
      ),
    );
  }
}
