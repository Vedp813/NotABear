import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

class ChatBubble extends StatelessWidget {
  final String message;
  final bool isUser;

  const ChatBubble({super.key, required this.message, required this.isUser});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isUser ? Color(0xFF00D4AA) : Colors.grey[300],
          borderRadius: BorderRadius.circular(12),
        ),
        child: isUser
            ? SelectableText(
                message,
                style: const TextStyle(color: Colors.white),
                enableInteractiveSelection: true,
              )
            : MarkdownBody(
                data: message,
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
                      code: const TextStyle(color: Colors.black),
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
