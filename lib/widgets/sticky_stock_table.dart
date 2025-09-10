import 'package:flutter/gestures.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../constants/app_theme.dart';

class StickyStockTable extends StatefulWidget {
  final List<Map<String, dynamic>> stocks;
  final List<String>
  selectedColumns; // must contain 's_no' and 'name' in desired order
  final List<String> allColumns;
  final int stocksPerPage;
  final int currentPage;
  final Function(String)? onSort; // optional external hook
  final String? sortColumn;
  final bool sortAscending;

  const StickyStockTable({
    super.key,
    required this.stocks,
    required this.selectedColumns,
    required this.allColumns,
    required this.stocksPerPage,
    required this.currentPage,
    this.onSort,
    this.sortColumn,
    this.sortAscending = true,
  });

  @override
  State<StickyStockTable> createState() => _StickyStockTableState();
}

class _StickyStockTableState extends State<StickyStockTable> {
  // Axis lock state
  bool _isVerticalScrolling = false;
  bool _isHorizontalScrolling = false;
  // For web: prevent two-finger swipe from triggering browser navigation
  Widget _wrapPreventSwipe({required Widget child}) {
    // NOTE: Flutter web cannot fully block browser navigation gestures (e.g., two-finger swipe for back/forward) from Dart code.
    // This is a browser-level limitation and cannot be solved in-app.
    return child;
  }

  // Main scrollers (only these actually scroll content)
  final ScrollController _vertical = ScrollController();
  final ScrollController _horizontal = ScrollController();

  // Read-only mirrors for sticky columns (no glow, no scrollbars)
  final ScrollController _srnoMirror = ScrollController();
  final ScrollController _nameMirror = ScrollController();

  double _hOffset = 0.0; // current horizontal offset for header translation

  // local sort state
  String? _sortColumn;
  bool _sortAscending = true;

  @override
  void initState() {
    super.initState();
    _sortColumn = widget.sortColumn;
    _sortAscending = widget.sortAscending;

    _horizontal.addListener(
      () => setState(() => _hOffset = _horizontal.offset),
    );

    // Keep mirrors synced with the master vertical controller
    _vertical.addListener(() {
      final o = _vertical.offset;
      if (_srnoMirror.hasClients) {
        _srnoMirror.jumpTo(o.clamp(0.0, _srnoMirror.position.maxScrollExtent));
      }
      if (_nameMirror.hasClients) {
        _nameMirror.jumpTo(o.clamp(0.0, _nameMirror.position.maxScrollExtent));
      }
    });
  }

  @override
  void dispose() {
    _vertical.dispose();
    _horizontal.dispose();
    _srnoMirror.dispose();
    _nameMirror.dispose();
    super.dispose();
  }

  void _handleSort(String column) {
    setState(() {
      if (_sortColumn == column) {
        _sortAscending = !_sortAscending;
      } else {
        _sortColumn = column;
        _sortAscending = true;
      }
    });
    widget.onSort?.call(column);
  }

  // Let sticky header also drag-scroll the main views
  void _forwardHorizontalDrag(double dx) {
    if (!_horizontal.hasClients) return;
    final next = (_horizontal.offset - dx).clamp(
      0.0,
      _horizontal.position.maxScrollExtent,
    );
    if (next != _horizontal.offset) _horizontal.jumpTo(next);
  }

  void _forwardVerticalDrag(double dy) {
    if (!_vertical.hasClients) return;
    final next = (_vertical.offset - dy).clamp(
      0.0,
      _vertical.position.maxScrollExtent,
    );
    if (next != _vertical.offset) _vertical.jumpTo(next);
  }

  String _formatValue(dynamic value, String key) {
    if (value == null || value.toString().isEmpty) return '-';

    if (key.contains('price') ||
        key.contains('value') ||
        key.contains('market_capitalization') ||
        key.contains('sales') ||
        key.contains('volume') ||
        key.contains('debt')) {
      final n = double.tryParse(value.toString());
      if (n != null) {
        if (n >= 10000000) return '₹${(n / 10000000).toStringAsFixed(1)}Cr';
        if (n >= 100000) return '₹${(n / 100000).toStringAsFixed(1)}L';
        if (n >= 1000) return '₹${(n / 1000).toStringAsFixed(1)}K';
        return '₹${n.toStringAsFixed(2)}';
      }
    }

    if (key.contains('percentage') ||
        key.contains('yield') ||
        key.contains('ratio') ||
        key.contains('roe') ||
        key.contains('roce') ||
        key.contains('growth')) {
      final n = double.tryParse(value.toString());
      if (n != null) return '${n.toStringAsFixed(2)}%';
    }

    if (value is double) return value.toStringAsFixed(2);
    return value.toString();
  }

  // remove glow + hide scrollbars for specific subtrees
  ScrollBehavior get _noGlowNoBars =>
      const ScrollBehavior().copyWith(overscroll: false, scrollbars: false);

  @override
  Widget build(BuildContext context) {
    const srnoKey = 's_no';
    const nameKey = 'name';

    final columns = widget.selectedColumns;
    final colCount = columns.length;

    final srnoIdx = columns.indexOf(srnoKey);
    final nameIdx = columns.indexOf(nameKey);

    final hasSrno = srnoIdx != -1;
    final hasName = nameIdx != -1;

    const double rowHeight = 48.0;
    const double headerHeight = 48.0;
    const double minColWidth = 140.0; // space for label + sort icon
    const double srnoWidth = 64.0; // <<< small Sr.No width

    // -------- sort view (local) --------
    final rows = List<Map<String, dynamic>>.of(widget.stocks);
    if (_sortColumn != null) {
      final col = _sortColumn!;
      rows.sort((a, b) {
        dynamic va = (col == srnoKey) ? null : a[col];
        dynamic vb = (col == srnoKey) ? null : b[col];
        final na = double.tryParse(va?.toString() ?? '');
        final nb = double.tryParse(vb?.toString() ?? '');
        int res;
        if (na != null && nb != null) {
          res = na.compareTo(nb);
        } else {
          res = (va?.toString() ?? '').toLowerCase().compareTo(
            (vb?.toString() ?? '').toLowerCase(),
          );
        }
        return _sortAscending ? res : -res;
      });
    }

    // -------- measure widths --------
    final colWidths = List<double>.filled(colCount, minColWidth);
    for (int c = 0; c < colCount; c++) {
      final col = columns[c];

      // Force Sr.No width small and skip measuring it further
      if (hasSrno && c == srnoIdx) {
        colWidths[c] = srnoWidth;
        continue;
      }

      double maxW = minColWidth;

      // header
      final h = TextPainter(
        text: TextSpan(text: col, style: AppTextStyles.caption),
        maxLines: 1,
        textDirection: TextDirection.ltr,
      )..layout();
      maxW = math.max(maxW, h.width + 40); // padding + sort icon

      // cells
      for (int r = 0; r < rows.length; r++) {
        final v = (col == srnoKey)
            ? ((widget.stocksPerPage * (widget.currentPage - 1)) + r + 1)
                  .toString()
            : rows[r][col];
        final tx = _formatValue(v, col);
        final p = TextPainter(
          text: TextSpan(text: tx, style: AppTextStyles.bodyMedium),
          maxLines: 1,
          textDirection: TextDirection.ltr,
        )..layout();
        maxW = math.max(maxW, p.width + 32);
      }
      colWidths[c] = maxW;
    }

    // cumulative lefts + total width
    final cumLeft = List<double>.filled(colCount, 0.0);
    double running = 0.0;
    for (int c = 0; c < colCount; c++) {
      cumLeft[c] = running;
      running += colWidths[c];
    }
    final totalWidth = running;

    // Name "freeze-in"
    bool nameShouldStick = false;
    if (hasSrno && hasName) {
      nameShouldStick = _hOffset >= (cumLeft[nameIdx] - colWidths[srnoIdx]);
    }

    // -------- cell builders --------
    Widget _headerCell(String title, double width, String key) {
      final isSorted = _sortColumn == key;
      final icon = isSorted
          ? (_sortAscending
                ? Icons.arrow_upward_rounded
                : Icons.arrow_downward_rounded)
          : null;

      return InkWell(
        onTap: () => _handleSort(key),
        child: Tooltip(
          message: title,
          preferBelow: false,
          child: Container(
            width: width,
            height: headerHeight,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            // Match header color to navbar
            color: AppColors.surfaceColor,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                if (icon != null)
                  Icon(icon, size: 14, color: AppColors.textSecondary),
              ],
            ),
          ),
        ),
      );
    }

    Widget _dataCell(String text, double width) {
      return Container(
        width: width,
        height: rowHeight,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Text(
          text,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.bodyMedium,
        ),
      );
    }

    // -------- base grid (only vertical scrollable) — NO glow/bars --------
    Widget _buildBaseGrid() {
      return _wrapPreventSwipe(
        child: NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification is ScrollStartNotification) {
              if (notification.metrics.axis == Axis.vertical) {
                setState(() {
                  _isVerticalScrolling = true;
                  _isHorizontalScrolling = false;
                });
              } else if (notification.metrics.axis == Axis.horizontal) {
                setState(() {
                  _isHorizontalScrolling = true;
                  _isVerticalScrolling = false;
                });
              }
            } else if (notification is ScrollEndNotification) {
              setState(() {
                _isVerticalScrolling = false;
                _isHorizontalScrolling = false;
              });
            }
            return false;
          },
          child: ScrollConfiguration(
            behavior: _noGlowNoBars,
            child: SingleChildScrollView(
              controller: _horizontal,
              scrollDirection: Axis.horizontal,
              physics: _isVerticalScrolling
                  ? const NeverScrollableScrollPhysics()
                  : const ClampingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: totalWidth),
                child: SingleChildScrollView(
                  controller: _vertical,
                  scrollDirection: Axis.vertical,
                  physics: _isHorizontalScrolling
                      ? const NeverScrollableScrollPhysics()
                      : const ClampingScrollPhysics(),
                  child: Column(
                    children: [
                      // header row in the base grid (hidden for sticky columns)
                      Row(
                        children: List.generate(colCount, (c) {
                          final hide =
                              (hasSrno && c == srnoIdx) ||
                              (hasName && c == nameIdx && nameShouldStick);
                          return Opacity(
                            opacity: hide ? 0.0 : 1.0,
                            child: _headerCell(
                              columns[c],
                              colWidths[c],
                              columns[c],
                            ),
                          );
                        }),
                      ),
                      // data rows
                      ...List.generate(rows.length, (r) {
                        return Row(
                          children: List.generate(colCount, (c) {
                            final col = columns[c];
                            final v = (col == srnoKey)
                                ? ((widget.stocksPerPage *
                                              (widget.currentPage - 1)) +
                                          r +
                                          1)
                                      .toString()
                                : rows[r][col];
                            final hide =
                                (hasSrno && c == srnoIdx) ||
                                (hasName && c == nameIdx && nameShouldStick);
                            return Opacity(
                              opacity: hide ? 0.0 : 1.0,
                              child: _dataCell(
                                _formatValue(v, col),
                                colWidths[c],
                              ),
                            );
                          }),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    // -------- sticky header (keeps Transform.translate, no overflow via OverflowBox) --------
    Widget _buildStickyHeader() {
      return Positioned(
        top: 0,
        left: 0,
        right: 0,
        child: LayoutBuilder(
          builder: (context, cons) {
            final viewportW = cons.maxWidth; // visible width to clip
            return ClipRect(
              child: ScrollConfiguration(
                behavior: _noGlowNoBars,
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onHorizontalDragUpdate: (d) =>
                      _forwardHorizontalDrag(d.delta.dx),
                  onVerticalDragUpdate: (d) => _forwardVerticalDrag(d.delta.dy),
                  child: SizedBox(
                    width: viewportW,
                    height: headerHeight,
                    child: Stack(
                      clipBehavior: Clip.hardEdge,
                      children: [
                        // Allow the wide header row to exceed the viewport constraints
                        // without triggering a RenderFlex overflow (layout-time).
                        Positioned.fill(
                          child: OverflowBox(
                            alignment: Alignment.topLeft,
                            minWidth: 0,
                            maxWidth: double.infinity,
                            child: Transform.translate(
                              offset: Offset(-_hOffset, 0),
                              child: SizedBox(
                                width: totalWidth,
                                height: headerHeight,
                                child: Row(
                                  children: List.generate(colCount, (c) {
                                    final block =
                                        (hasSrno && c == srnoIdx) ||
                                        (hasName &&
                                            c == nameIdx &&
                                            nameShouldStick);
                                    if (block) {
                                      return SizedBox(
                                        width: colWidths[c],
                                        height: headerHeight,
                                      );
                                    }
                                    return _headerCell(
                                      columns[c],
                                      colWidths[c],
                                      columns[c],
                                    );
                                  }),
                                ),
                              ),
                            ),
                          ),
                        ),

                        // Frozen Sr.No header
                        if (hasSrno)
                          Positioned(
                            left: 0,
                            child: _headerCell(
                              columns[srnoIdx],
                              colWidths[srnoIdx],
                              columns[srnoIdx],
                            ),
                          ),

                        // Freeze-in Name header
                        if (hasSrno && hasName && nameShouldStick)
                          Positioned(
                            left: colWidths[srnoIdx],
                            child: _headerCell(
                              columns[nameIdx],
                              colWidths[nameIdx],
                              columns[nameIdx],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      );
    }

    // -------- sticky Name column (mirror) — non-interactive so drags fall through --------
    Widget _buildStickyNameColumn() {
      if (!(hasSrno && hasName && nameShouldStick))
        return const SizedBox.shrink();
      return Positioned(
        top: headerHeight,
        left: colWidths[srnoIdx],
        bottom: 0,
        child: ClipRect(
          child: SizedBox(
            width: colWidths[nameIdx],
            child: ScrollConfiguration(
              behavior: _noGlowNoBars,
              child: IgnorePointer(
                ignoring: true,
                child: ListView.builder(
                  controller: _nameMirror,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  itemExtent: rowHeight,
                  itemCount: rows.length,
                  itemBuilder: (_, r) {
                    final v = rows[r][nameKey];
                    return Container(
                      color: AppColors.cardBackground,
                      child: _dataCell(
                        _formatValue(v, nameKey),
                        colWidths[nameIdx],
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

    // -------- compose & hard-clip the whole card --------
    final desiredHeight = headerHeight + rows.length * rowHeight;

    return LayoutBuilder(
      builder: (context, constraints) {
        final bounded =
            constraints.hasBoundedHeight && constraints.maxHeight.isFinite;
        final height = bounded
            ? math.min(desiredHeight, constraints.maxHeight)
            : desiredHeight;

        final borderRadius = BorderRadius.circular(AppBorderRadius.md);

        return ClipRRect(
          borderRadius:
              borderRadius, // clip the entire widget to the card radius
          child: Container(
            color: AppColors.cardBackground,
            child: SizedBox(
              height: height,
              child: Stack(
                clipBehavior:
                    Clip.hardEdge, // also clip overlays inside the stack
                children: [
                  Positioned.fill(child: _buildBaseGrid()),
                  _buildStickyHeader(),
                  // Inline sticky Sr.No column
                  if (hasSrno)
                    Positioned(
                      top: headerHeight,
                      left: 0,
                      bottom: 0,
                      child: ClipRect(
                        child: SizedBox(
                          width: colWidths[srnoIdx],
                          child: ScrollConfiguration(
                            behavior: _noGlowNoBars,
                            child: IgnorePointer(
                              ignoring: true,
                              child: ListView.builder(
                                controller: _srnoMirror,
                                physics: const NeverScrollableScrollPhysics(),
                                padding: EdgeInsets.zero,
                                itemExtent: rowHeight,
                                itemCount: rows.length,
                                itemBuilder: (_, r) {
                                  final v =
                                      ((widget.stocksPerPage *
                                                  (widget.currentPage - 1)) +
                                              r +
                                              1)
                                          .toString();
                                  return Container(
                                    color: AppColors.cardBackground,
                                    child: _dataCell(v, colWidths[srnoIdx]),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  _buildStickyNameColumn(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
