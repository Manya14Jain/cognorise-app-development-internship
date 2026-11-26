import 'package:cloud_notes/assistant/chat_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('sending a message shows it and then the reply', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ChatScreen(sendPrompt: (prompt) async => 'You said: $prompt'),
      ),
    );

    await tester.enterText(find.byType(TextField), 'Summarise my day');
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();

    expect(find.text('Summarise my day'), findsOneWidget);
    expect(find.text('You said: Summarise my day'), findsOneWidget);
  });
}
