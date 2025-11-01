import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../constants/app_theme.dart';
import '../constants/header_meta.dart';
import '../utils/open_link.dart';
import '../screens/company/company_detail_screen.dart';

class StickyStockTable extends StatefulWidget {
  final List<Map<String, dynamic>> stocks;

  /// must include "s_no" and "name" in the order you want them displayed
  final List<String> selectedColumns;
  final List<String> allColumns;
  final int stocksPerPage;
  final int currentPage;
  final Function(String)? onSort;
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
  // Track hovered cell for selective SelectableText
  int? _hoveredRowIdx;
  int? _hoveredColIdx;
  final TransformationController _tc = TransformationController();

  // Clamp pan so table can't be dragged down past y=0
  void _clampPan() {
    final m = _tc.value.clone();
    final t = m.getTranslation();
    // Clamp y >= 0 (no dragging down)
    double clampedY = t.y > 0 ? 0 : t.y;
    // Optionally clamp x as well (no dragging right)
    double clampedX = t.x > 0 ? 0 : t.x;
    if (clampedY != t.y || clampedX != t.x) {
      m.setTranslationRaw(clampedX, clampedY, t.z);
      _tc.value = m;
    }
  }

  String? _sortColumn;
  bool _sortAscending = true;

  @override
  void initState() {
    super.initState();
    _sortColumn = widget.sortColumn;
    _sortAscending = widget.sortAscending;
    _tc.addListener(() {
      _clampPan();
      setState(() {}); // refresh overlays when panned
    });
  }

  @override
  void dispose() {
    _tc.dispose();
    super.dispose();
  }

  void _handleSort(String columnKey) {
    setState(() {
      if (_sortColumn == columnKey) {
        _sortAscending = !_sortAscending;
      } else {
        _sortColumn = columnKey;
        _sortAscending = true;
      }
    });
    widget.onSort?.call(columnKey);
  }

  void _panBy(Offset delta) {
    final m = _tc.value.clone()..translate(delta.dx, delta.dy);
    _tc.value = m;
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
    const double minColWidth = 140.0;
    const double srnoWidth = 64.0; // narrow Sr.No

    // ---- sorted view ----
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

    // ---- measure widths ----
    final colWidths = List<double>.filled(colCount, minColWidth);
    for (int c = 0; c < colCount; c++) {
      final col = columns[c];
      if (hasSrno && c == srnoIdx) {
        colWidths[c] = srnoWidth;
        continue;
      }
      double maxW = minColWidth;

      final h = TextPainter(
        text: TextSpan(text: col, style: AppTextStyles.caption),
        maxLines: 1,
        textDirection: TextDirection.ltr,
      )..layout();
      maxW = math.max(maxW, h.width + 40);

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

    // ---- positions / sizes ----
    final cumLeft = List<double>.filled(colCount, 0.0);
    double running = 0.0;
    for (int c = 0; c < colCount; c++) {
      cumLeft[c] = running;
      running += colWidths[c];
    }
    final totalWidth = running;
    final contentHeight = headerHeight + rows.length * rowHeight;

    // current pan -> scroll offsets
    final t = _tc.value.getTranslation();
    final double hOffset = -t.x;
    final double vOffset = -t.y;

    bool nameShouldStick = false;
    if (hasSrno && hasName) {
      nameShouldStick = hOffset >= (cumLeft[nameIdx] - colWidths[srnoIdx]);
    }

    // ---- builders ----
    // helper: humanize a key like "market_capitalization" -> "Market Capitalization"
    String humanize(String s) {
      if (s.isEmpty) return s;
      if (s.contains('_')) {
        return s
            .split('_')
            .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
            .join(' ');
      }
      return s;
    }

    // helper: produce a short label for constrained header space
    String shortLabel(String s, [int max = 10]) {
      final base = s.trim();
      if (base.length <= max) return base;
      return base.substring(0, math.max(0, max - 1)) + '…';
    }

    // helper: determine a small unit/format label for a given key
    String unitForKey(String key) {
      final k = key.toLowerCase();
      if (k.contains('market_capitalization') || k.contains('sales') || k.contains('value') || k.contains('debt')) return 'Rs.Cr.';
      if (k.contains('price') || k.contains('cmp') || k.contains('amount') || k.contains('cost')) return '₹';
      if (k.contains('percentage') || k.contains('yield') || k.contains('ratio') || k.contains('roe') || k.contains('roce') || k.contains('growth') || k.contains('var')) return '%';
      if (k == 's_no' || k == 's.no' || k == 'sno') return 'No.';
      return '';
    }

    // headerMeta is imported from ../constants/header_meta.dart so it can be edited centrally.

  Widget headerCell(String title, double width, String key, {bool enableTooltip = true}) {
      final isSorted = _sortColumn == key;
      final icon = isSorted
          ? (_sortAscending
                ? Icons.arrow_upward_rounded
                : Icons.arrow_downward_rounded)
          : null;

      // Prefer metadata if available (only affects header visuals)
      final meta = headerMeta[key];
      final fullTitle = meta != null ? (meta['hover'] ?? humanize(key)) : ((title.trim().isEmpty) ? humanize(key) : (title.contains('_') ? humanize(title) : title));
      final short = meta != null
          ? (meta['label'] ?? shortLabel(fullTitle.replaceAll(RegExp(r"\s+Rs\.Cr\.|\s+Rs\.|\s+%"), ''), 10))
          : shortLabel(fullTitle.replaceAll(RegExp(r"\s+Rs\.Cr\.|\s+Rs\.|\s+%"), ''), 10);
      final unit = meta != null ? (meta['unit'] ?? unitForKey(key.isNotEmpty ? key : title)) : unitForKey(key.isNotEmpty ? key : title);

      // Build the header content (keeps InkWell and visual layout the same)
      final Widget headerContent = InkWell(
        onTap: () => _handleSort(key),
        child: Container(
          width: width,
          height: headerHeight,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          color: AppColors.surfaceColor,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      short,
                      style: AppTextStyles.caption.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (unit.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2.0),
                        child: Text(
                          unit,
                          style: AppTextStyles.caption.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.accent, // unit/type shown with accent color to distinguish
                            fontSize: AppTextStyles.caption.fontSize! - 2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              ),
              if (icon != null) Icon(icon, size: 14, color: AppColors.textSecondary),
            ],
          ),
        ),
      );

      // Only show a tooltip when the centralized header metadata provides a
      // hover/full description. This prevents duplicate tooltips coming from
      // both the underlying column and the central mapping — user requested
      // preference is to show only the header_meta tooltip.
      if (enableTooltip && meta != null && (meta['hover']?.isNotEmpty ?? false)) {
        return Tooltip(
          message: meta['hover']!,
          preferBelow: false,
          child: headerContent,
        );
      }

      return headerContent;
    }

    Widget dataCell(String text, double width, int rowIdx, int colIdx) {
      final isHovered = _hoveredRowIdx == rowIdx && _hoveredColIdx == colIdx;
      return MouseRegion(
        onEnter: (_) {
          setState(() {
            _hoveredRowIdx = rowIdx;
            _hoveredColIdx = colIdx;
          });
        },
        onExit: (_) {
          setState(() {
            _hoveredRowIdx = null;
            _hoveredColIdx = null;
          });
        },
        child: Container(
          width: width,
          height: rowHeight,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Builder(builder: (ctx) {
            // Style link-like appearance for the Name column
            TextStyle baseStyle = AppTextStyles.bodyMedium;
            if (colIdx == nameIdx) baseStyle = baseStyle.copyWith(color: AppColors.accent);
            final hoverStyle = baseStyle.copyWith(color: colIdx == nameIdx ? AppColors.accentHover : baseStyle.color);


            Widget display;
            if (colIdx == nameIdx) {
              // For the name column, never use SelectableText so clicks work
              display = Text(
                text,
                style: isHovered ? hoverStyle : baseStyle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              );
            } else {
              display = isHovered
                  ? SelectableText(
                      text,
                      style: hoverStyle,
                      maxLines: 1,
                      enableInteractiveSelection: true,
                    )
                  : Text(
                      text,
                      style: baseStyle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    );
            }

            // If this is the name column, make it clickable to open company page
            if (colIdx == nameIdx) {
              final ticker = (rows[rowIdx]['ticker'] ?? rows[rowIdx]['scrip'] ?? '').toString();
              return InkWell(
                mouseCursor: SystemMouseCursors.click,
                onTap: () {
                  final rawTicker = ticker;
                  final t = rawTicker.trim();
                  if (t.isEmpty || t == '-' || t == '.') {
                    // Show a small popup on the same page indicating no data
                    showDialog(
                      context: ctx,
                      builder: (dctx) => AlertDialog(
                        title: const Text('No data'),
                        content: const Text('No data available currently to be shown.'),
                        actions: [
                          TextButton(onPressed: () => Navigator.of(dctx).pop(), child: const Text('OK')),
                        ],
                      ),
                    );
                    return;
                  }

                  final path = '/company/${Uri.encodeComponent(t)}';
                  final opened = openCompany(path);
                  if (!opened) {
                    // Not web or popup failed — fallback to in-app navigation
                    Navigator.of(ctx).push(MaterialPageRoute(builder: (_) => CompanyDetailScreen(ticker: t)));
                  }
                },
                child: display,
              );
            }

            return display;
          }),
        ),
      );
    }

    // Big canvas inside InteractiveViewer
    Widget _buildPannableCanvas() {
      return SizedBox(
        width: totalWidth,
        height: contentHeight,
        child: Column(
          children: [
            Row(
              children: List.generate(colCount, (c) {
                // Disable tooltip on the main (non-sticky) header row to avoid duplicate tooltips
                return headerCell(columns[c], colWidths[c], columns[c], enableTooltip: false);
              }),
            ),
            ...List.generate(rows.length, (r) {
              return Row(
                children: List.generate(colCount, (c) {
                  final col = columns[c];
                  final v = (col == srnoKey)
                      ? ((widget.stocksPerPage * (widget.currentPage - 1)) +
                                r +
                                1)
                            .toString()
                      : rows[r][col];
                  return dataCell(_formatValue(v, col), colWidths[c], r, c);
                }),
              );
            }),
          ],
        ),
      );
    }

    // Sticky header overlay — NOW wrapped in OverflowBox to avoid top-right overflow warnings
    Widget _buildStickyHeaderOverlay() {
      return Positioned(
        top: 0,
        left: 0,
        right: 0,
        height: headerHeight,
        child: ClipRect(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onPanUpdate: (d) => _panBy(d.delta),
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                // wide sliding strip allowed to exceed viewport width
                Positioned.fill(
                  child: OverflowBox(
                    alignment: Alignment.topLeft,
                    minWidth: 0,
                    maxWidth: double.infinity,
                    child: Transform.translate(
                      offset: Offset(-hOffset, 0),
                      child: SizedBox(
                        width: totalWidth,
                        height: headerHeight,
                        child: Row(
                          children: List.generate(colCount, (c) {
                            final block =
                                (hasSrno && c == srnoIdx) ||
                                (hasName && c == nameIdx && nameShouldStick);
                            if (block) {
                              return SizedBox(
                                width: colWidths[c],
                                height: headerHeight,
                              );
                            }
                            return headerCell(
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
                if (hasSrno)
                  Positioned(
                    left: 0,
                    child: headerCell(
                      columns[srnoIdx],
                      colWidths[srnoIdx],
                      columns[srnoIdx],
                    ),
                  ),
                if (hasSrno && hasName && nameShouldStick)
                  Positioned(
                    left: colWidths[srnoIdx],
                    child: headerCell(
                      columns[nameIdx],
                      colWidths[nameIdx],
                      columns[nameIdx],
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    // Sticky Sr.No overlay (OverflowBox to suppress bottom overflow)
    Widget _buildStickySrnoOverlay(double viewportH) {
      if (!hasSrno) return const SizedBox.shrink();
      final bodyH = math.max(0.0, viewportH - headerHeight);
      final rowsHeight = rows.length * rowHeight;

      return Positioned(
        top: headerHeight,
        left: 0,
        height: bodyH,
        child: ClipRect(
          child: IgnorePointer(
            ignoring: true,
            child: SizedBox(
              width: colWidths[srnoIdx],
              height: bodyH,
              child: OverflowBox(
                alignment: Alignment.topLeft,
                minWidth: colWidths[srnoIdx],
                maxWidth: colWidths[srnoIdx],
                minHeight: 0,
                maxHeight: double.infinity,
                child: Transform.translate(
                  offset: Offset(0, -vOffset),
                  child: SizedBox(
                    width: colWidths[srnoIdx],
                    height: rowsHeight,
                    child: Column(
                      children: List.generate(rows.length, (r) {
                        final v =
                            ((widget.stocksPerPage * (widget.currentPage - 1)) +
                                    r +
                                    1)
                                .toString();
                        return Container(
                          color: AppColors.cardBackground,
                          child: dataCell(v, colWidths[srnoIdx], r, srnoIdx),
                        );
                      }),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    // Sticky Name overlay (OverflowBox to suppress bottom overflow)
    Widget _buildStickyNameOverlay(double viewportH) {
      if (!(hasSrno && hasName && nameShouldStick))
        return const SizedBox.shrink();
      final bodyH = math.max(0.0, viewportH - headerHeight);
      final rowsHeight = rows.length * rowHeight;

      return Positioned(
        top: headerHeight,
        left: colWidths[srnoIdx],
        height: bodyH,
        child: ClipRect(
          child: IgnorePointer(
            ignoring: true,
            child: SizedBox(
              width: colWidths[nameIdx],
              height: bodyH,
              child: OverflowBox(
                alignment: Alignment.topLeft,
                minWidth: colWidths[nameIdx],
                maxWidth: colWidths[nameIdx],
                minHeight: 0,
                maxHeight: double.infinity,
                child: Transform.translate(
                  offset: Offset(0, -vOffset),
                  child: SizedBox(
                    width: colWidths[nameIdx],
                    height: rowsHeight,
                    child: Column(
                      children: List.generate(rows.length, (r) {
                        final v = rows[r][nameKey];
                        return Container(
                          color: AppColors.cardBackground,
                          child: dataCell(
                            _formatValue(v, nameKey),
                            colWidths[nameIdx],
                            r,
                            nameIdx,
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    // Compose
    final desiredHeight = contentHeight;

    return LayoutBuilder(
      builder: (context, cons) {
        final bounded = cons.hasBoundedHeight && cons.maxHeight.isFinite;
        final viewportH = bounded ? cons.maxHeight : desiredHeight;
        final borderRadius = BorderRadius.circular(AppBorderRadius.md);

        return ClipRRect(
          borderRadius: borderRadius,
          child: Container(
            color: AppColors.cardBackground,
            child: SizedBox(
              height: bounded ? cons.maxHeight : desiredHeight,
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  ScrollConfiguration(
                    behavior: _noGlowNoBars,
                    child: InteractiveViewer(
                      transformationController: _tc,
                      panEnabled: true,
                      scaleEnabled: false,
                      minScale: 1.0,
                      maxScale: 1.0,
                      constrained: false, // keep child’s big natural size
                      boundaryMargin: EdgeInsets.zero,
                      child: SizedBox(
                        width: totalWidth,
                        height: contentHeight,
                        child: _buildPannableCanvas(),
                      ),
                    ),
                  ),
                  _buildStickyHeaderOverlay(), // <-- OverflowBox added here
                  _buildStickySrnoOverlay(viewportH),
                  _buildStickyNameOverlay(viewportH),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
