import 'package:cloud_notes/notes/note_editor_screen.dart';
import 'package:cloud_notes/notes/notes_repository.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late NotesRepository repository;

  Future<void> pumpEditor(WidgetTester tester) async {
    repository = NotesRepository(FakeFirebaseFirestore(), userId: 'manya');
    await tester.pumpWidget(
      MaterialApp(home: NoteEditorScreen(repository: repository)),
    );
  }

  testWidgets('saving an empty note is refused with a message', (tester) async {
    await pumpEditor(tester);

    await tester.tap(find.text('Save'));
    await tester.pump();

    expect(
      find.text('Add a title, some text or an image before saving.'),
      findsOneWidget,
    );
    expect(await repository.watchNotes().first, isEmpty);
  });

  testWidgets('saving a titled note stores it in Firestore', (tester) async {
    await pumpEditor(tester);

    await tester.enterText(find.widgetWithText(TextField, 'Title'), 'Ideas');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final notes = await repository.watchNotes().first;
    expect(notes.single.title, 'Ideas');
  });
}
