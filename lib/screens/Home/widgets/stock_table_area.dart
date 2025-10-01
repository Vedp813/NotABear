import 'package:flutter/material.dart';
import '../../../constants/app_theme.dart';
import '../../../widgets/stock_table_card.dart';

class StockTableArea extends StatelessWidget {
  final List<Map<String, dynamic>> currentTable;
  final List<String> selectedColumns;
  final List<String> allColumns;

  final bool isLoadingStocks;
  final bool isLoggedIn;

  final int stocksPerPage;
  final int currentPage;
  final int totalPages;
  final int totalStocks;

  final ValueChanged<int> onPageChange;
  final VoidCallback onEditColumns;
  final VoidCallback onSaveTable;

  final ValueChanged<String> onSort;
  final String? sortColumn;
  final bool sortAscending;

  const StockTableArea({
    super.key,
    required this.currentTable,
    required this.selectedColumns,
    required this.allColumns,
    required this.isLoadingStocks,
    required this.isLoggedIn,
    required this.stocksPerPage,
    required this.currentPage,
    required this.totalPages,
    required this.totalStocks,
    required this.onPageChange,
    required this.onEditColumns,
    required this.onSaveTable,
    required this.onSort,
    required this.sortColumn,
    required this.sortAscending,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: RepaintBoundary(
            child: StockTableCard(
              currentTable: currentTable,
              selectedColumns: selectedColumns,
              allColumns: allColumns,
              isLoadingStocks: isLoadingStocks,
              isLoggedIn: isLoggedIn,
              onEditColumns: onEditColumns,
              onSaveTable: onSaveTable,
              stocksPerPage: stocksPerPage,
              currentPage: currentPage,
              onSort: onSort,
              sortColumn: sortColumn,
              sortAscending: sortAscending,
            ),
          ),
        ),
        if (totalPages > 1)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        onPressed: currentPage > 1 && !isLoadingStocks
                            ? () => onPageChange(currentPage - 1)
                            : null,
                      ),
                      ..._smartPagination(
                        totalPages: totalPages,
                        currentPage: currentPage,
                        isBusy: isLoadingStocks,
                        onTap: onPageChange,
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        onPressed: currentPage < totalPages && !isLoadingStocks
                            ? () => onPageChange(currentPage + 1)
                            : null,
                      ),
                    ],
                  ),
                ),
                Text(
                  'Total stocks: $totalStocks',
                  style: const TextStyle(color: Colors.white38, fontSize: 14, fontWeight: FontWeight.w400),
                ),
              ],
            ),
          ),
      ],
    );
  }

  List<Widget> _smartPagination({
    required int totalPages,
    required int currentPage,
    required bool isBusy,
    required ValueChanged<int> onTap,
  }) {
    final widgets = <Widget>[];

    void add(int p) {
      final isCur = p == currentPage;
      widgets.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isCur ? AppColors.accent : AppColors.cardBackground,
              foregroundColor: isCur ? Colors.white : AppColors.textPrimary,
              minimumSize: const Size(36, 36),
              padding: EdgeInsets.zero,
            ),
            onPressed: (!isBusy && p != currentPage) ? () => onTap(p) : null,
            child: Text('$p'),
          ),
        ),
      );
    }

    if (totalPages <= 7) {
      for (var i = 1; i <= totalPages; i++) add(i);
    } else {
      add(1);
      if (currentPage > 4) widgets.add(const _Ellipsis());
      final start = (currentPage - 2).clamp(2, totalPages - 1);
      final end = (currentPage + 2).clamp(2, totalPages - 1);
      for (var i = start; i <= end; i++) add(i);
      if (currentPage < totalPages - 3) widgets.add(const _Ellipsis());
      add(totalPages);
    }
    return widgets;
  }
}

class _Ellipsis extends StatelessWidget {
  const _Ellipsis();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 4),
      child: Text('...', style: TextStyle(color: Colors.white70)),
    );
  }
}
