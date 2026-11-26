import 'package:firebase_ai/firebase_ai.dart';

import 'chat_controller.dart';

/// Fast, free-tier-friendly Gemini model (the firebase_ai example's default).
const assistantModelName = 'gemini-3.5-flash-lite';

// Plain text keeps replies readable in a Text widget without a Markdown renderer.
const _assistantInstructions =
    'You are a friendly writing assistant inside a notes app. Help the user '
    'brainstorm, summarise, rewrite and organise their notes. Keep answers '
    'short and practical. Reply in plain text without Markdown formatting.';

/// Opens a new Gemini conversation through Firebase AI Logic and returns a
/// [PromptSender] for it. The SDK's ChatSession resends earlier turns with
/// each prompt, which is what gives the assistant multi-turn context.
/// Requests are authorised by the Firebase project, so no API key ships in the app.
PromptSender startAssistantChat() {
  final model = FirebaseAI.googleAI().generativeModel(
    model: assistantModelName,
    systemInstruction: Content.system(_assistantInstructions),
  );
  final session = model.startChat();
  return (prompt) async {
    try {
      final response = await session.sendMessage(Content.text(prompt));
      return response.text;
    } on QuotaExceeded {
      throw const AssistantException(
        'The free AI quota is used up for now. Please try again later.',
      );
    } on ServiceApiNotEnabled {
      throw const AssistantException(
        'Gemini is not enabled for this Firebase project yet '
        '(Firebase console → AI Logic → Get started).',
      );
    } on FirebaseAIException catch (error) {
      throw AssistantException('The assistant hit a problem: ${error.message}');
    } on Exception {
      // Anything else here is transport-level (no network, DNS, TLS).
      throw const AssistantException(
        "Couldn't reach the assistant. Check your internet connection.",
      );
    }
  };
}
