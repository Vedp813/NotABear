import 'dart:async';
import 'package:flutter/material.dart';
import 'package:screener/constants/app_theme.dart';
import 'package:screener/models/chat_message.dart';
import 'package:screener/widgets/chat_bubble.dart';

/// Animated streaming status used while the assistant is generating a reply.
/// Cycles through "thinking", "searching", and "summarizing" with a
/// typewriter effect and pulsing dots, matching the desktop experience.
class ChatStreamingStatus extends StatefulWidget {
  final bool active; // whether streaming is in progress
  final Color? backgroundColor;

  const ChatStreamingStatus({
    super.key,
    required this.active,
    this.backgroundColor,
  });

  @override
  State<ChatStreamingStatus> createState() => _ChatStreamingStatusState();
}

class _ChatStreamingStatusState extends State<ChatStreamingStatus> {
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
    _maybeStartTimer(widget.active);
  }

  @override
  void didUpdateWidget(covariant ChatStreamingStatus oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) {
      _maybeStartTimer(widget.active);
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
    return ChatBubble(
      message: ChatMessage(text: _statusText, isUser: false),
      backgroundColor: widget.backgroundColor ?? AppColors.chatBubbleAssistant,
    );
  }
}
