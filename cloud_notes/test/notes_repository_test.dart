import 'dart:typed_data';

import 'package:cloud_notes/notes/note.dart';
import 'package:cloud_notes/notes/notes_repository.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

/// A clock that moves forward one minute per reading, so write order is
/// deterministic without depending on real time.
DateTime Function() tickingClock() {
  var now = DateTime(2026, 11, 26, 9);
  return () => now = now.add(const Duration(minutes: 1));
}

void main() {
  late FakeFirebaseFirestore firestore;
  late NotesRepository repository;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repository = NotesRepository(
      firestore,
      userId: 'manya',
      clock: tickingClock(),
    );
  });

  test('a created note appears in the live list with trimmed text', () async {
    await repository.create(
      const NoteDraft(title: '  Groceries ', body: 'Milk, eggs\n'),
    );

    final notes = await repository.watchNotes().first;
    expect(notes.single.title, 'Groceries');
    expect(notes.single.body, 'Milk, eggs');
  });

  test('lists the most recently saved note first', () async {
    await repository.create(const NoteDraft(title: 'Older', body: ''));
    await repository.create(const NoteDraft(title: 'Newer', body: ''));

    final notes = await repository.watchNotes().first;
    expect(notes.map((note) => note.title), ['Newer', 'Older']);
  });

  test(
    'updating a note replaces its content and moves it to the top',
    () async {
      await repository.create(const NoteDraft(title: 'First', body: ''));
      await repository.create(const NoteDraft(title: 'Second', body: ''));
      final first = (await repository.watchNotes().first).last;

      await repository.update(
        first.id,
        const NoteDraft(title: 'First, edited', body: 'More'),
      );

      final notes = await repository.watchNotes().first;
      expect(notes.first.title, 'First, edited');
      expect(notes.first.body, 'More');
    },
  );

  test('a deleted note disappears from the live list', () async {
    await repository.create(const NoteDraft(title: 'Temporary', body: ''));
    final note = (await repository.watchNotes().first).single;

    await repository.delete(note.id);

    expect(await repository.watchNotes().first, isEmpty);
  });

  test('attached image bytes are stored and read back unchanged', () async {
    final imageBytes = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3]);

    await repository.create(
      NoteDraft(title: 'Photo', body: '', imageBytes: imageBytes),
    );

    final note = (await repository.watchNotes().first).single;
    expect(note.imageBytes, imageBytes);
  });

  test("one user's notes are not listed for another user", () async {
    await repository.create(const NoteDraft(title: 'Private', body: ''));

    final otherUser = NotesRepository(firestore, userId: 'someone-else');

    expect(await otherUser.watchNotes().first, isEmpty);
  });
}
