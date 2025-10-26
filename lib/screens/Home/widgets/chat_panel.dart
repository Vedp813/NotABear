import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../constants/app_theme.dart';
import '../../../models/chat_message.dart';
import '../../../widgets/chat_bubble.dart';

class ChatPanel extends StatefulWidget {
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
  State<ChatPanel> createState() => _ChatPanelState();
}

class _ChatPanelState extends State<ChatPanel> {
  static const List<String> _statuses = [
    'thinking',
    'searching',
    'summarizing',
  ];
  int _statusIndex = 0;
  int _dotCount = 0;
  int _charIndex = 0;
  int _holdTicks = 0;
  Timer? _statusTimer;

  @override
  void initState() {
    super.initState();
    _maybeStartTimer(widget.isStreaming);
  }

  @override
  void didUpdateWidget(covariant ChatPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isStreaming != widget.isStreaming) {
      _maybeStartTimer(widget.isStreaming);
    }
  }

  void _maybeStartTimer(bool streaming) {
    if (streaming) {
      _statusTimer ??= Timer.periodic(const Duration(milliseconds: 140), (_) {
        final word = _statuses[_statusIndex];
        setState(() {
          if (_charIndex < word.length) {
            _charIndex++; // typing effect
            if (_charIndex == word.length) {
              _dotCount = 0; // reset dots when word just finished
            }
          } else {
            // word complete: pulse dots and hold before moving to next status
            _dotCount = (_dotCount + 1) % 4; // 0..3 dots
            _holdTicks++;
            if (_holdTicks >= 8) { // ~1.1s hold at 140ms per tick
              _statusIndex = (_statusIndex + 1) % _statuses.length;
              _charIndex = 0;
              _holdTicks = 0;
              _dotCount = 0;
            }
          }
        });
      });
    } else {
      _statusTimer?.cancel();
      _statusTimer = null;
      _statusIndex = 0;
      _dotCount = 0;
      _charIndex = 0;
      _holdTicks = 0;
    }
  }

  String get _statusText {
    final word = _statuses[_statusIndex];
    final visible = _charIndex.clamp(0, word.length);
    final typed = word.substring(0, visible);
    return '$typed${'.' * _dotCount}'.trim();
  }

  @override
  void dispose() {
    _statusTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (widget.messages.isEmpty && !widget.isStreaming)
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
              controller: widget.scrollController,
              padding: const EdgeInsets.all(12),
              itemCount: widget.messages.length + (widget.isStreaming ? 1 : 0),
              itemBuilder: (context, index) {
                if (widget.isStreaming && index == widget.messages.length) {
                  return ChatBubble(
                    message: ChatMessage(text: _statusText, isUser: false),
                    backgroundColor: AppColors.chatBubbleAssistant,
                  );
                }
                final msg = widget.messages[index];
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
                      final t = widget.controller.text.trim();
                      if (t.isNotEmpty && !widget.isStreaming) widget.onSend(t);
                    }
                  },
                  child: TextField(
                    controller: widget.controller,
                    enabled: !widget.isStreaming,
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
                onPressed: widget.isStreaming
                    ? null
                    : () {
                        final t = widget.controller.text.trim();
                        if (t.isNotEmpty) widget.onSend(t);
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
