import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../constants/app_theme.dart';
import '../../../models/chat_message.dart';
import '../../../widgets/chat_bubble.dart';

class ChatPanel extends StatelessWidget {
  final List<ChatMessage> messages;
  final bool isStreaming;
  final TextEditingController controller;
  final ScrollController scrollController;
  final ValueChanged<String> onSend;

  const ChatPanel({
    super.key,
    required this.messages,
    required this.isStreaming,
    required this.controller,
    required this.scrollController,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (messages.isEmpty && !isStreaming)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              color: AppColors.chatBubbleAssistant,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'You can try asking queries like:\n'
                  '1) "Make a screen that spots multibaggers like warren buffet"\n'
                  '2) "Compare tata motors vs reliance"\n'
                  '3) "I want a screen that takes pe ratio, sales and operating profits into consideration and lists out the best stocks"',
                  style: TextStyle(color: Colors.black87, height: 1.35)
                  ),
              ),
            ),
          ),
        Expanded(
          child: RepaintBoundary(
            child: ListView.builder(
              key: const PageStorageKey('chat-list'),
              controller: scrollController,
              padding: const EdgeInsets.all(12),
              itemCount: messages.length + (isStreaming ? 1 : 0),
              itemBuilder: (context, index) {
                if (isStreaming && index == messages.length) {
                  return ChatBubble(
                    message: ChatMessage(text: "Typing...", isUser: false),
                    backgroundColor: AppColors.chatBubbleAssistant,
                  );
                }
                final msg = messages[index];
                return ChatBubble(
                  key: ValueKey('msg_$index'),
                  message: msg,
                  backgroundColor: msg.isUser ? AppColors.chatBubbleUser : AppColors.chatBubbleAssistant,
                );
              },
            ),
          ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              Expanded(
                child: RawKeyboardListener(
                  focusNode: FocusNode(),
                  onKey: (event) {
                    if (event.isKeyPressed(LogicalKeyboardKey.enter) && !event.isShiftPressed && event.runtimeType.toString() == 'RawKeyDownEvent') {
                      final t = controller.text.trim();
                      if (t.isNotEmpty && !isStreaming) onSend(t);
                    }
                  },
                  child: TextField(
                    controller: controller,
                    enabled: !isStreaming,
                    minLines: 1,
                    maxLines: 6,
                    keyboardType: TextInputType.multiline,
                    textInputAction: TextInputAction.newline,
                    decoration: const InputDecoration(hintText: 'Type your message...'),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: isStreaming
                    ? null
                    : () {
                        final t = controller.text.trim();
                        if (t.isNotEmpty) onSend(t);
                      },
                child: const Text('Send'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
