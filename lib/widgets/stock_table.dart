import 'package:flutter/material.dart';
import '../constants/app_theme.dart';

class StockTable extends StatelessWidget {
  final List<Map<String, dynamic>> stocks; // Use raw backend maps
  final List<String> selectedColumns;
  final List<String> allColumns;
  final int stocksPerPage;
  final int currentPage;
  final Function(String)? onSort;
  final String? sortColumn;
  final bool sortAscending;

  const StockTable({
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

  String _formatValue(dynamic value, String key) {
    if (value == null || value.toString().isEmpty) return '-';
    if (key.contains('price') ||
        key.contains('value') ||
        key.contains('market_capitalization') ||
        key.contains('sales') ||
        key.contains('volume') ||
        key.contains('debt')) {
      // Currency/number formatting
      double? num = double.tryParse(value.toString());
      if (num != null) {
        if (num >= 10000000) {
          return '₹${(num / 10000000).toStringAsFixed(1)}Cr';
        } else if (num >= 100000) {
          return '₹${(num / 100000).toStringAsFixed(1)}L';
        } else if (num >= 1000) {
          return '₹${(num / 1000).toStringAsFixed(1)}K';
        }
        return '₹${num.toStringAsFixed(2)}';
      }
    }
    if (key.contains('percentage') ||
        key.contains('yield') ||
        key.contains('ratio') ||
        key.contains('roe') ||
        key.contains('roce') ||
        key.contains('growth')) {
      double? num = double.tryParse(value.toString());
      if (num != null) return '${num.toStringAsFixed(2)}%';
    }
    if (value is double) return value.toStringAsFixed(2);
    return value.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppBorderRadius.md),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: DataTable(
            headingRowColor: MaterialStateColor.resolveWith(
              (states) => AppColors.surfaceColor,
            ),
            columns: selectedColumns.map((col) {
              return DataColumn(
                label: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 8,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        col,
                        style: AppTextStyles.caption.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      if (onSort != null && col != 's_no') ...[
                        const SizedBox(width: 4),
                        Icon(
                          sortColumn == col
                              ? (sortAscending
                                    ? Icons.arrow_upward
                                    : Icons.arrow_downward)
                              : Icons.unfold_more,
                          size: 16,
                          color: sortColumn == col
                              ? AppColors.accent
                              : AppColors.textTertiary,
                        ),
                      ],
                    ],
                  ),
                ),
                onSort: onSort != null && col != 's_no'
                    ? (columnIndex, ascending) => onSort!(col)
                    : null,
              );
            }).toList(),
            rows: List.generate(stocks.length, (rowIdx) {
              final row = stocks[rowIdx];
              return DataRow(
                cells: selectedColumns.map((col) {
                  Widget cellWidget;
                  if (col == 's_no') {
                    final serialNumber =
                        (stocksPerPage * (currentPage - 1)) + rowIdx + 1;
                    cellWidget = Text(
                      '$serialNumber',
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  } else {
                    final value = row[col];
                    cellWidget = Text(
                      _formatValue(value, col),
                      style: AppTextStyles.bodyMedium,
                    );
                  }
                  return DataCell(
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 16,
                      ),
                      child: cellWidget,
                    ),
                  );
                }).toList(),
              );
            }),
          ),
        ),
      ),
    );
  }
}
