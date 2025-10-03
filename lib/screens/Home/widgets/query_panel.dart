import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class QueryPanel extends StatelessWidget {
  final TextEditingController controller;
  final bool isLoading;
  final VoidCallback onRun;

  const QueryPanel({
    super.key,
    required this.controller,
    required this.isLoading,
    required this.onRun,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Row(
        children: [
          Expanded(
            child: RawKeyboardListener(
              focusNode: FocusNode(),
              onKey: (event) {
                if (event.isKeyPressed(LogicalKeyboardKey.enter) && !event.isShiftPressed && event.runtimeType.toString() == 'RawKeyDownEvent') {
                  if (!isLoading) onRun();
                }
              },
              child: TextField(
                controller: controller,
                enabled: !isLoading,
                minLines: 1,
                maxLines: 6,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                decoration: const InputDecoration(hintText: 'Type your query...'),
              ),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(onPressed: isLoading ? null : onRun, child: const Text('Run Query')),
        ],
      ),
    );
  }
}
