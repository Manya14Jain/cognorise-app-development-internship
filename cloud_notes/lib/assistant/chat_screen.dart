import 'package:flutter/material.dart';

import 'chat_controller.dart';

const _maxChatWidth = 720.0;

/// Bubbles stop short of the far edge so who-said-what reads at a glance.
const _maxBubbleWidthFraction = 0.8;

/// Scrollable chat with distinct user/assistant bubbles and an input bar.
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.sendPrompt});

  final PromptSender sendPrompt;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late final _chat = ChatController(sendPrompt: widget.sendPrompt);
  final _inputField = TextEditingController();

  @override
  void dispose() {
    _chat.dispose();
    _inputField.dispose();
    super.dispose();
  }

  void _send() {
    final text = _inputField.text;
    if (text.trim().isEmpty) return;
    _inputField.clear();
    _chat.send(text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          children: [
            Text('Notes Assistant'),
            Text('Powered by Gemini', style: TextStyle(fontSize: 12)),
          ],
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxChatWidth),
            child: ListenableBuilder(
              listenable: _chat,
              builder: (context, _) => Column(
                children: [
                  Expanded(child: _buildConversation()),
                  _buildInputBar(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildConversation() {
    final messages = _chat.messages;
    if (messages.isEmpty && !_chat.isAwaitingReply) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'Ask me to brainstorm ideas, summarise a note, or rewrite '
            'something more clearly.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    final itemCount = messages.length + (_chat.isAwaitingReply ? 1 : 0);
    // reverse: true pins the list to the bottom, so new messages stay in view
    // without manual scrolling; index 0 is therefore the newest item.
    return ListView.builder(
      reverse: true,
      padding: const EdgeInsets.all(16),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        if (_chat.isAwaitingReply && index == 0) return const _TypingBubble();
        final newestFirstIndex = index - (_chat.isAwaitingReply ? 1 : 0);
        return _MessageBubble(
          message: messages[messages.length - 1 - newestFirstIndex],
        );
      },
    );
  }

  Widget _buildInputBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _inputField,
              minLines: 1,
              maxLines: 4,
              textInputAction: TextInputAction.send,
              decoration: const InputDecoration(
                hintText: 'Message the assistant',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => _send(),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            tooltip: 'Send',
            icon: const Icon(Icons.send_rounded),
            onPressed: _chat.isAwaitingReply ? null : _send,
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isUser = message.author == ChatAuthor.user;
    final (background, foreground) = switch (message.author) {
      ChatAuthor.user => (colors.primary, colors.onPrimary),
      ChatAuthor.assistant => (colors.surfaceContainerHigh, colors.onSurface),
      ChatAuthor.error => (colors.errorContainer, colors.onErrorContainer),
    };
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * _maxBubbleWidthFraction,
        ),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(isUser ? 18 : 4),
              bottomRight: Radius.circular(isUser ? 4 : 18),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (message.author == ChatAuthor.error) ...[
                Icon(Icons.error_outline_rounded, size: 18, color: foreground),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: SelectableText(
                  message.text,
                  style: TextStyle(color: foreground),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return const Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 12),
            Text('Thinking…'),
          ],
        ),
      ),
    );
  }
}
