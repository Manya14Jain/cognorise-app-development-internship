import 'package:flutter/foundation.dart';

/// Sends one user prompt and returns the model's reply text (null if the
/// model returned none). The real one keeps conversation history between
/// calls; see `startAssistantChat`.
typedef PromptSender = Future<String?> Function(String prompt);

/// A failure reaching the assistant, already phrased for the user.
class AssistantException implements Exception {
  const AssistantException(this.userMessage);

  final String userMessage;

  @override
  String toString() => 'AssistantException: $userMessage';
}

enum ChatAuthor { user, assistant, error }

class ChatMessage {
  const ChatMessage(this.author, this.text);

  final ChatAuthor author;
  final String text;
}

const emptyReplyMessage =
    "The assistant didn't return an answer. Try rephrasing your question.";

/// Holds the conversation shown on screen and whether a reply is pending.
/// Errors become messages in the conversation rather than separate state,
/// so the user sees what failed right where they asked.
class ChatController extends ChangeNotifier {
  ChatController({required this._sendPrompt});

  final PromptSender _sendPrompt;
  final List<ChatMessage> _messages = [];
  bool _isAwaitingReply = false;

  List<ChatMessage> get messages => List.unmodifiable(_messages);

  bool get isAwaitingReply => _isAwaitingReply;

  /// Ignores blank input and new prompts while a reply is still pending, so
  /// the model's history can never get two user turns in a row.
  Future<void> send(String text) async {
    final prompt = text.trim();
    if (prompt.isEmpty || _isAwaitingReply) return;

    _messages.add(ChatMessage(ChatAuthor.user, prompt));
    _isAwaitingReply = true;
    notifyListeners();

    try {
      final reply = (await _sendPrompt(prompt))?.trim() ?? '';
      _messages.add(
        reply.isEmpty
            ? const ChatMessage(ChatAuthor.error, emptyReplyMessage)
            : ChatMessage(ChatAuthor.assistant, reply),
      );
    } on AssistantException catch (error) {
      _messages.add(ChatMessage(ChatAuthor.error, error.userMessage));
    } finally {
      _isAwaitingReply = false;
      notifyListeners();
    }
  }
}
