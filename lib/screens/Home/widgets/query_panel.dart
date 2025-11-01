import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;
import '../../../../constants/app_theme.dart';
import '../../../../widgets/edit_columns_dialog.dart' show kAllColumns;

class QueryPanel extends StatefulWidget {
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
  State<QueryPanel> createState() => _QueryPanelState();
}

class _QueryPanelState extends State<QueryPanel> {
  final FocusNode _focusNode = FocusNode();
  final LayerLink _link = LayerLink();
  final ScrollController _suggestionsScroll = ScrollController();
  final GlobalKey _fieldKey = GlobalKey();
  final GlobalKey _panelKey = GlobalKey();
  List<String> _suggestions = [];
  int _highlightIndex = -1;
  bool _suppressNextSuggestions = false;

  static const List<String> _operators = ['>=', '<=', '>', '<'];
  static const List<String> _logicalOps = ['and', 'or'];

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
    _focusNode.addListener(_onFocus);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    _focusNode.removeListener(_onFocus);
    _focusNode.dispose();
    _suggestionsScroll.dispose();
    super.dispose();
  }

  void _onFocus() {
    if (!_focusNode.hasFocus) {
      // Delay closing slightly so taps on the overlay can complete first
      Future.delayed(const Duration(milliseconds: 120), () {
        if (!mounted) return;
        if (!_focusNode.hasFocus) {
          setState(() {}); // rebuild to hide dropdown
        }
      });
    } else {
      _maybeShowSuggestions();
    }
  }

  void _onTextChanged() {
    if (_suppressNextSuggestions) {
      _suppressNextSuggestions = false;
      // Do not show suggestions for this programmatic edit
      return;
    }
    _maybeShowSuggestions();
  }

  String _currentToken() {
    final text = widget.controller.text;
    final sel = widget.controller.selection;
    final cursor = sel.baseOffset.clamp(0, text.length);
    // Token is the word segment right before the cursor
    int start = cursor;
    while (start > 0 && RegExp(r'[A-Za-z0-9_]').hasMatch(text[start - 1])) {
      start--;
    }
    final token = text.substring(start, cursor);
    return token.trim();
  }

  void _maybeShowSuggestions() {
    if (!mounted || !_focusNode.hasFocus) return;
    final token = _currentToken();
    final lower = token.toLowerCase();
    List<String> items = [];
    if (lower.isNotEmpty) {
      // Suggest columns matching token
      items.addAll(kAllColumns.where((c) => c.toLowerCase().contains(lower)));
      // Suggest operators when token is a bare comparator or number context
      if (_operators.any((op) => op.startsWith(lower))) {
        items.insertAll(0, _operators.where((op) => op.startsWith(lower)));
      }
      // Suggest logical operators (and/or) when typing letters
      if (_logicalOps.any((op) => op.startsWith(lower))) {
        items.insertAll(0, _logicalOps.where((op) => op.startsWith(lower)));
      }
    } else {
      // No token: suggest a few helpful starters
      items = ['rsi', 'price_to_earning', 'dividend_yield', 'return_on_equity', ..._logicalOps, ..._operators];
    }
    _suggestions = items.take(12).toList();
    _highlightIndex = _suggestions.isEmpty ? -1 : 0;
    setState(() {});
  }

  void _insertSuggestion(String value) {
    final text = widget.controller.text;
    final sel = widget.controller.selection;
    final cursor = sel.baseOffset.clamp(0, text.length);
    int start = cursor;
    while (start > 0 && RegExp(r'[A-Za-z0-9_]').hasMatch(text[start - 1])) {
      start--;
    }
    final newText = text.replaceRange(start, cursor, value);
    final newCursor = start + value.length;
    _suppressNextSuggestions = true; // avoid reopening dropdown immediately
    widget.controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newCursor),
    );
    // Close dropdown until the user types again
    setState(() {
      _suggestions = [];
      _highlightIndex = -1;
    });
  }

  bool _handleKeyEvent(KeyEvent event) {
    // Only handle key downs to avoid repeats from key up
    if (event is! KeyDownEvent) return false;

    // When dropdown is not visible: allow Enter to run query (unless Shift)
    final bool dropdownVisible = _focusNode.hasFocus && _suggestions.isNotEmpty;
    if (!dropdownVisible) {
      if (event.logicalKey == LogicalKeyboardKey.enter &&
          !HardwareKeyboard.instance.isShiftPressed &&
          !widget.isLoading) {
        widget.onRun();
        return true;
      }
      return false;
    }

    bool handled = false;
    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      setState(() {
        _highlightIndex = (_highlightIndex + 1).clamp(0, _suggestions.length - 1);
      });
      _scrollToHighlighted();
      handled = true;
    } else if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      setState(() {
        _highlightIndex = (_highlightIndex - 1).clamp(0, _suggestions.length - 1);
      });
      _scrollToHighlighted();
      handled = true;
    } else if (event.logicalKey == LogicalKeyboardKey.pageDown) {
      setState(() {
        _highlightIndex = (_highlightIndex + 5).clamp(0, _suggestions.length - 1);
      });
      _scrollToHighlighted();
      handled = true;
    } else if (event.logicalKey == LogicalKeyboardKey.pageUp) {
      setState(() {
        _highlightIndex = (_highlightIndex - 5).clamp(0, _suggestions.length - 1);
      });
      _scrollToHighlighted();
      handled = true;
    } else if (event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.tab) {
      if (_highlightIndex >= 0 && _highlightIndex < _suggestions.length) {
        _insertSuggestion(_suggestions[_highlightIndex]);
        handled = true;
      } else if (event.logicalKey == LogicalKeyboardKey.enter && !widget.isLoading) {
        widget.onRun();
        handled = true;
      }
    } else if (event.logicalKey == LogicalKeyboardKey.escape) {
      // Hide suggestions on escape
      setState(() => _suggestions = []);
      handled = true;
    }
    return handled;
  }

  void _scrollToHighlighted() {
    if (_highlightIndex < 0) return;
    if (_suggestionsScroll.hasClients) {
      _suggestionsScroll.animateTo(
        _highlightIndex * 40.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
      );
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToHighlighted());
    }
  }

  // No separate overlay: suggestions are drawn in-tree inside a clipped Stack

  @override
  Widget build(BuildContext context) {
    final bool dropdownVisible = _focusNode.hasFocus && _suggestions.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        clipBehavior: Clip.hardEdge,
        child: Stack(
          key: _panelKey,
          children: [
            Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Capture keyboard events from the focused TextField using a Focus wrapper.
          Focus(
            onKeyEvent: (node, event) {
              final handled = _handleKeyEvent(event);
              return handled ? KeyEventResult.handled : KeyEventResult.ignored;
            },
            child: CompositedTransformTarget(
              link: _link,
              child: TextField(
                key: _fieldKey,
                controller: widget.controller,
                focusNode: _focusNode,
                enabled: !widget.isLoading,
                minLines: 4,
                maxLines: 10,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                decoration: const InputDecoration(
                  hintText: 'Type your query... (e.g., rsi > 50 and price_to_earning < 20)',
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ElevatedButton.icon(
                onPressed: widget.isLoading ? null : widget.onRun,
                icon: const Icon(Icons.play_arrow),
                label: const Text('Run Query'),
              ),
            ],
          ),
        ],
            ),
            if (dropdownVisible)
              _InPanelDropdown(
                link: _link,
                fieldKey: _fieldKey,
                panelKey: _panelKey,
                suggestions: _suggestions,
                highlightedIndex: _highlightIndex,
                onHoverIndex: (i) => setState(() => _highlightIndex = i),
                onTapItem: (s) => _insertSuggestion(s),
                scrollController: _suggestionsScroll,
              ),
          ],
        ),
      ),
    );
  }
}

class _InPanelDropdown extends StatelessWidget {
  const _InPanelDropdown({
    required this.link,
    required this.fieldKey,
    required this.panelKey,
    required this.suggestions,
    required this.highlightedIndex,
    required this.onHoverIndex,
    required this.onTapItem,
    required this.scrollController,
  });

  final LayerLink link;
  final GlobalKey fieldKey;
  final GlobalKey panelKey;
  final List<String> suggestions;
  final int highlightedIndex;
  final void Function(int) onHoverIndex;
  final void Function(String) onTapItem;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    // Measure the TextField size
    double fieldWidth = 420;
    double fieldHeight = 44;
    final fieldCtx = fieldKey.currentContext;
    if (fieldCtx != null) {
      final rb = fieldCtx.findRenderObject();
      if (rb is RenderBox) {
        fieldWidth = rb.size.width;
        fieldHeight = rb.size.height;
      }
    }

    // Compute available height within the panel (Stack) below the field
    double maxHeight = 320; // fallback
    final panelCtx = panelKey.currentContext;
    if (fieldCtx != null && panelCtx != null) {
      final fieldBox = fieldCtx.findRenderObject();
      final panelBox = panelCtx.findRenderObject();
      if (fieldBox is RenderBox && panelBox is RenderBox) {
        final fieldTopInPanel =
            panelBox.globalToLocal(fieldBox.localToGlobal(Offset.zero)).dy;
        final fieldBottomInPanel = fieldTopInPanel + fieldBox.size.height;
        maxHeight = (panelBox.size.height - fieldBottomInPanel - 8)
            .clamp(0, double.infinity);
      }
    }

    const double itemHeight = 40.0;
    final int visibleCount = math.min(suggestions.length, 8);
    final double desired = visibleCount * itemHeight;
    final double height = math.min(desired, maxHeight);

    return CompositedTransformFollower(
      link: link,
      offset: Offset(0, fieldHeight + 8),
      showWhenUnlinked: true,
      child: ConstrainedBox(
        constraints: BoxConstraints.tightFor(width: fieldWidth, height: height),
        child: Material(
          elevation: 10,
          color: Colors.transparent,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.surfaceColor, // more contrast vs card
                border: const Border.fromBorderSide(
                  BorderSide(color: AppColors.borderColor),
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 12,
                    offset: Offset(0, 8),
                  )
                ],
              ),
              child: ListView.builder(
                controller: scrollController,
                padding: EdgeInsets.zero,
                primary: false,
                physics: const ClampingScrollPhysics(),
                itemCount: suggestions.length,
                itemBuilder: (context, i) {
                  final s = suggestions[i];
                  final highlighted = i == highlightedIndex;
                  return MouseRegion(
                    onEnter: (_) => onHoverIndex(i),
                    child: InkWell(
                      onTap: () => onTapItem(s),
                      child: Container(
                        height: itemHeight,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
            color:
              highlighted ? AppColors.borderColor : Colors.transparent,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          s,
                          style: const TextStyle(
                              color: AppColors.textPrimary, fontSize: 13.5),
                          softWrap: true,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
