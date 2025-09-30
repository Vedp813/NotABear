import 'package:flutter/material.dart';
import '../../../constants/app_theme.dart';

class SplitterHandle extends StatefulWidget {
  final ValueChanged<double> onDragDelta;

  const SplitterHandle({super.key, required this.onDragDelta});

  @override
  State<SplitterHandle> createState() => _SplitterHandleState();
}

class _SplitterHandleState extends State<SplitterHandle> {
  bool _active = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragStart: (_) => setState(() => _active = true),
      onHorizontalDragEnd: (_) => setState(() => _active = false),
      onHorizontalDragUpdate: (d) => widget.onDragDelta(d.delta.dx),
      child: MouseRegion(
        cursor: SystemMouseCursors.resizeLeftRight,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          width: 4,
          height: double.infinity,
          decoration: BoxDecoration(
            color: _active ? AppColors.accent : Colors.grey[700],
            borderRadius: BorderRadius.circular(8),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 2)],
          ),
        ),
      ),
    );
  }
}
