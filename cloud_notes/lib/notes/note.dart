import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

/// What the user typed in the editor: everything a note has except the
/// fields Firestore and the clock assign (id, updatedAt).
class NoteDraft {
  const NoteDraft({required this.title, required this.body, this.imageBytes});

  final String title;
  final String body;

  /// Compressed JPEG/PNG bytes, stored inline in the note document.
  final Uint8List? imageBytes;

  bool get isEmpty =>
      title.trim().isEmpty && body.trim().isEmpty && imageBytes == null;
}

/// A saved note, read from `users/{uid}/notes/{id}`.
class Note {
  const Note({
    required this.id,
    required this.title,
    required this.body,
    required this.updatedAt,
    this.imageBytes,
  });

  factory Note.fromSnapshot(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data()!;
    final image = data[NoteFields.image] as Blob?;
    return Note(
      id: snapshot.id,
      title: data[NoteFields.title] as String,
      body: data[NoteFields.body] as String,
      updatedAt: (data[NoteFields.updatedAt] as Timestamp).toDate(),
      imageBytes: image?.bytes,
    );
  }

  final String id;
  final String title;
  final String body;
  final DateTime updatedAt;
  final Uint8List? imageBytes;
}

/// Firestore field names, shared by reads and writes so they can't drift.
abstract final class NoteFields {
  static const title = 'title';
  static const body = 'body';
  static const image = 'image';
  static const updatedAt = 'updatedAt';
}
