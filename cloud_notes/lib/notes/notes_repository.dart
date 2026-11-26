import 'package:cloud_firestore/cloud_firestore.dart';

import 'note.dart';

/// Reads and writes one signed-in user's notes in Firestore. Notes live under
/// `users/{uid}/notes`, which is also what the security rules lock to the owner.
class NotesRepository {
  NotesRepository(
    FirebaseFirestore firestore, {
    required String userId,
    this._clock = DateTime.now,
  }) : _notes = firestore.collection('users').doc(userId).collection('notes');

  final CollectionReference<Map<String, dynamic>> _notes;
  final DateTime Function() _clock;

  /// Live list, newest first. Emits again whenever this user's notes change
  /// on any device, which is what makes sync "real time".
  Stream<List<Note>> watchNotes() {
    return _notes
        .orderBy(NoteFields.updatedAt, descending: true)
        .snapshots()
        .map((query) => query.docs.map(Note.fromSnapshot).toList());
  }

  // The write Futures below complete only when the server acknowledges.
  // Firestore applies the change to the local cache (and the watchNotes
  // stream) immediately, so callers need not await them to update the UI.

  Future<void> create(NoteDraft draft) => _notes.add(_toFirestore(draft));

  Future<void> update(String noteId, NoteDraft draft) =>
      _notes.doc(noteId).set(_toFirestore(draft));

  Future<void> delete(String noteId) => _notes.doc(noteId).delete();

  Map<String, dynamic> _toFirestore(NoteDraft draft) {
    final image = draft.imageBytes;
    return {
      NoteFields.title: draft.title.trim(),
      NoteFields.body: draft.body.trim(),
      NoteFields.image: image == null ? null : Blob(image),
      // Client time rather than FieldValue.serverTimestamp(): a server
      // timestamp reads back as null until the write is acknowledged, which
      // would break ordering for notes written offline.
      NoteFields.updatedAt: Timestamp.fromDate(_clock()),
    };
  }
}
