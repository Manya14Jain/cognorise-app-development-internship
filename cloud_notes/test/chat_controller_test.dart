import 'dart:async';

import 'package:cloud_notes/assistant/chat_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    "the user's prompt and the assistant's reply are added in order",
    () async {
      final chat = ChatController(sendPrompt: (_) async => '  Hi there!  ');

      await chat.send('Hello');

      expect(chat.messages.map((m) => (m.author, m.text)), [
        (ChatAuthor.user, 'Hello'),
        (ChatAuthor.assistant, 'Hi there!'),
      ]);
    },
  );

  test('an empty reply becomes an error message, not a blank bubble', () async {
    final chat = ChatController(sendPrompt: (_) async => '   ');

    await chat.send('Hello');

    expect(chat.messages.last.author, ChatAuthor.error);
    expect(chat.messages.last.text, emptyReplyMessage);
  });

  test('a failed request shows its message in the conversation', () async {
    final chat = ChatController(
      sendPrompt: (_) async => throw const AssistantException('Quota used up'),
    );

    await chat.send('Hello');

    expect(chat.messages.last.author, ChatAuthor.error);
    expect(chat.messages.last.text, 'Quota used up');
    expect(chat.isAwaitingReply, isFalse);
  });

  test('blank input is not sent', () async {
    var sendCount = 0;
    final chat = ChatController(
      sendPrompt: (_) async {
        sendCount++;
        return 'reply';
      },
    );

    await chat.send('   ');

    expect(sendCount, 0);
    expect(chat.messages, isEmpty);
  });

  test('a second prompt is ignored while a reply is pending', () async {
    final pendingReply = Completer<String?>();
    final prompts = <String>[];
    final chat = ChatController(
      sendPrompt: (prompt) {
        prompts.add(prompt);
        return pendingReply.future;
      },
    );

    final firstSend = chat.send('First');
    await chat.send('Second');
    pendingReply.complete('Answer');
    await firstSend;

    expect(prompts, ['First']);
  });
}
