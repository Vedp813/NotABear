import 'package:flutter/material.dart';
import '../constants/app_theme.dart';
import '../widgets/stock_table_card.dart';
import '../widgets/chat_bubble.dart';

class HomeScreenMobile extends StatelessWidget {
  final String? initialQuery;
  final List<String>? initialColumns;
  final String? title;
  final VoidCallback? onDelete;
  final VoidCallback? onBack;
  final List<Map<String, dynamic>> currentTable;
  final bool isLoadingStocks;
  final int stocksPerPage;
  final int currentPage;
  final int totalStocks;
  final int totalPages;
  final Function(int) onPageChange;
  final Function() onEditColumns;
  final Function() onSaveTable;
  final Function(String)? onSort;
  final String? sortColumn;
  final bool sortAscending;

  const HomeScreenMobile({
    Key? key,
    this.initialQuery,
    this.initialColumns,
    this.title,
    this.onDelete,
    this.onBack,
    required this.currentTable,
    required this.isLoadingStocks,
    required this.stocksPerPage,
    required this.currentPage,
    required this.totalStocks,
    required this.totalPages,
    required this.onPageChange,
    required this.onEditColumns,
    required this.onSaveTable,
    this.onSort,
    this.sortColumn,
    this.sortAscending = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        backgroundColor: AppColors.cardBackground,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            if (onBack != null)
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: onBack,
              ),
            Text(title ?? 'Home', style: AppTextStyles.heading2),
          ],
        ),
        actions: onDelete != null
            ? [
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  tooltip: 'Delete Table',
                  onPressed: onDelete,
                ),
              ]
            : null,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (initialQuery != null && initialQuery!.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 12,
                  ),
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: Colors.grey[800],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Query: $initialQuery',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              StockTableCard(
                currentTable: currentTable,
                selectedColumns: initialColumns ?? [],
                allColumns: initialColumns ?? [],
                isLoadingStocks: isLoadingStocks,
                onEditColumns: onEditColumns,
                onSaveTable: onSaveTable,
                stocksPerPage: stocksPerPage,
                currentPage: currentPage,
                onSort: onSort,
                sortColumn: sortColumn,
                sortAscending: sortAscending,
              ),
              if (totalPages > 1)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        onPressed: currentPage > 1 && !isLoadingStocks
                            ? () => onPageChange(currentPage - 1)
                            : null,
                      ),
                      Text(
                        '$currentPage / $totalPages',
                        style: const TextStyle(color: Colors.white),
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
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Total stocks: $totalStocks',
                  style: const TextStyle(
                    color: Colors.white38,
                    fontWeight: FontWeight.w400,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
