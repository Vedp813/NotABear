import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/message_input.dart';
import '../constants/app_theme.dart';

class ChatCard extends StatelessWidget {
  final List<ChatMessage> messages;
  final TextEditingController controller;
  final ScrollController chatScrollController;
  final bool isStreaming;
  final VoidCallback onSend;

  const ChatCard({
    super.key,
    required this.messages,
    required this.controller,
    required this.chatScrollController,
    required this.isStreaming,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    final chatList = ListView.builder(
      controller: chatScrollController,
      padding: const EdgeInsets.all(AppSpacing.sm),
      itemCount: messages.length + (isStreaming ? 1 : 0),
      itemBuilder: (context, index) {
        if (isStreaming && index == messages.length) {
          return ChatBubble(
            message: ChatMessage(text: "Typing...", isUser: false),
          );
        }
        final msg = messages[index];
        return ChatBubble(
          message: msg,
          onRetry: (query) {
            // Set the controller and call onSend
            controller.text = query;
            onSend();
          },
        );
      },
    );

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppBorderRadius.lg),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.borderColor)),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.chat_bubble_outline,
                  color: AppColors.accent,
                  size: 20,
                ),
                SizedBox(width: AppSpacing.sm),
                Text("Chat Assistant", style: AppTextStyles.heading3),
              ],
            ),
          ),
          Expanded(child: chatList),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.borderColor)),
            ),
            child: MessageInput(controller: controller, onSend: onSend),
          ),
        ],
      ),
    );
  }
}
