import 'package:flutter/material.dart';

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
            child: TextField(
              controller: controller,
              enabled: !isLoading,
              decoration: const InputDecoration(hintText: 'Type your query...'),
              onSubmitted: (_) => onRun(),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(onPressed: isLoading ? null : onRun, child: const Text('Run Query')),
        ],
      ),
    );
  }
}
