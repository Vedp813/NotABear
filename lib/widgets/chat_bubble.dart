import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:screener/constants/app_theme.dart';
import '../models/chat_message.dart';

typedef RetryCallback = void Function(String query);

class ChatBubble extends StatelessWidget {
  final ChatMessage message;
  final RetryCallback? onRetry;
  final Color? backgroundColor;

  const ChatBubble({
    super.key,
    required this.message,
    this.onRetry,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final Color bubbleColor = backgroundColor ??
      (message.isUser ? AppColors.chatBubbleUser : AppColors.chatBubbleAssistant);
    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: message.isUser
            ? SelectableText(
                message.text,
                style: const TextStyle(color: AppColors.chatBubbleAssistant),
                enableInteractiveSelection: true,
              )
            : message.isError && message.canRetry
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.text,
                    style: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: onRetry != null && message.originalQuery != null
                        ? () => onRetry!(message.originalQuery!)
                        : null,
                    child: const Text('Retry'),
                  ),
                ],
              )
            : MarkdownBody(
                data: message.text,
                selectable: true,
                styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context))
                    .copyWith(
                      p: const TextStyle(color: Colors.black),
                      h1: const TextStyle(color: Colors.black),
                      h2: const TextStyle(color: Colors.black),
                      h3: const TextStyle(color: Colors.black),
                      h4: const TextStyle(color: Colors.black),
                      h5: const TextStyle(color: Colors.black),
                      h6: const TextStyle(color: Colors.black),
                      code: const TextStyle(
                        color: AppColors.blackBackground,
                        backgroundColor: AppColors.chatBubbleAssistant,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'monospace',
                      ),
                      codeblockDecoration: BoxDecoration(
                        color: AppColors.chatBubbleAssistant,
                        borderRadius: BorderRadius.all(Radius.circular(6)),
                      ),
                      blockquote: const TextStyle(color: Colors.black),
                      listBullet: const TextStyle(color: Colors.black),
                      tableBody: const TextStyle(color: Colors.black),
                      tableHead: const TextStyle(color: Colors.black),
                      em: const TextStyle(color: Colors.black),
                      strong: const TextStyle(color: Colors.black),
                      a: const TextStyle(
                        color: Colors.black,
                        decoration: TextDecoration.underline,
                      ),
                    ),
              ),
      ),
    );
  }
}
