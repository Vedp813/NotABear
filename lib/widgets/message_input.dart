import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MessageInput extends StatefulWidget {
  final TextEditingController controller;
  final VoidCallback onSend;

  const MessageInput({
    super.key,
    required this.controller,
    required this.onSend,
  });

  @override
  State<MessageInput> createState() => _MessageInputState();
}

class _MessageInputState extends State<MessageInput> {
  late FocusNode focusNode;

  @override
  void initState() {
    super.initState();
    focusNode = FocusNode();
  }

  @override
  void dispose() {
    focusNode.dispose();
    super.dispose();
  }

  void sendAndClear() {
    widget.onSend();
    widget.controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        children: [
          Expanded(
            child: Shortcuts(
              shortcuts: <LogicalKeySet, Intent>{
                LogicalKeySet(
                  LogicalKeyboardKey.shift,
                  LogicalKeyboardKey.enter,
                ): const InsertNewlineIntent(),
              },
              child: Actions(
                actions: <Type, Action<Intent>>{
                  InsertNewlineIntent: CallbackAction<InsertNewlineIntent>(
                    onInvoke: (intent) {
                      final text = widget.controller.text;
                      final selection = widget.controller.selection;
                      final newText = text.replaceRange(
                        selection.start,
                        selection.end,
                        '\n',
                      );
                      widget.controller.text = newText;
                      widget.controller.selection = TextSelection.collapsed(
                        offset: selection.start + 1,
                      );
                      return null;
                    },
                  ),
                },
                child: TextField(
                  controller: widget.controller,
                  minLines: 1,
                  maxLines: null, // Expands vertically
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => sendAndClear(), // Submit on Enter
                  decoration: const InputDecoration(
                    hintText: "Type your query...",
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                  ),
                  keyboardType: TextInputType.multiline,
                ),
              ),
            ),
          ),
          IconButton(icon: const Icon(Icons.send), onPressed: sendAndClear),
        ],
      ),
    );
  }
}

class InsertNewlineIntent extends Intent {
  const InsertNewlineIntent();
}
