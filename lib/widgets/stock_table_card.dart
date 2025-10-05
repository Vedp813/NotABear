import 'package:flutter/material.dart';
import '../widgets/sticky_stock_table.dart';
import '../constants/app_theme.dart';

class StockTableCard extends StatelessWidget {
  final List<Map<String, dynamic>> currentTable; // Change type
  final List<String> selectedColumns;
  final List<String> allColumns;
  final bool isLoadingStocks;
  final bool isLoggedIn;
  final VoidCallback onEditColumns;
  final VoidCallback onSaveTable;
  final int stocksPerPage;
  final int currentPage;
  final Function(String)? onSort;
  final String? sortColumn;
  final bool sortAscending;

  const StockTableCard({
    super.key,
    required this.currentTable,
    required this.selectedColumns,
    required this.allColumns,
    required this.isLoadingStocks,
    required this.isLoggedIn,
    required this.onEditColumns,
    required this.onSaveTable,
    required this.stocksPerPage,
    required this.currentPage,
    this.onSort,
    this.sortColumn,
    this.sortAscending = true,
  });

  @override
  Widget build(BuildContext context) {
    // Ensure 's_no' is always present and first
    final columns = selectedColumns.contains('s_no')
        ? selectedColumns
        : ['s_no', ...selectedColumns];

    if (isLoadingStocks) {
      return Container(
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(AppBorderRadius.lg),
          border: Border.all(color: AppColors.borderColor),
        ),
        child: const Center(
          child: CircularProgressIndicator(color: AppColors.accent),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppBorderRadius.lg),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.borderColor)),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isMobile = constraints.maxWidth < 600;

                if (isMobile && currentTable.isNotEmpty) {
                  // Mobile layout: stack title and buttons vertically
                  return Column(
                    children: [
                      // Title row
                      Row(
                        children: [
                          const Icon(
                            Icons.table_chart,
                            color: AppColors.accent,
                            size: 20,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          const Expanded(
                            child: Text(
                              'Stock Screener Results',
                              style: AppTextStyles.heading3,
                            ),
                          ),
                          Text(
                            '${currentTable.length} stocks',
                            style: AppTextStyles.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      // Action buttons row
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: onEditColumns,
                              icon: const Icon(Icons.tune, size: 16),
                              label: const Text('Edit Columns'),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.xs,
                                  vertical: AppSpacing.xs,
                                ),
                              ),
                            ),
                          ),
                          if (isLoggedIn) ...[
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: onSaveTable,
                                icon: const Icon(Icons.save, size: 16),
                                label: const Text('Save'),
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.xs,
                                    vertical: AppSpacing.xs,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  );
                } else {
                  // Desktop layout: horizontal row
                  return Row(
                    children: [
                      const Icon(
                        Icons.table_chart,
                        color: AppColors.accent,
                        size: 20,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      const Text(
                        'Stock Screener Results',
                        style: AppTextStyles.heading3,
                      ),
                      const Spacer(),
                      if (currentTable.isNotEmpty) ...[
                        Text(
                          '${currentTable.length} stocks',
                          style: AppTextStyles.bodySmall,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        OutlinedButton.icon(
                          onPressed: onEditColumns,
                          icon: const Icon(Icons.tune, size: 16),
                          label: const Text('Edit Columns'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: AppSpacing.xs,
                            ),
                          ),
                        ),
                        if (isLoggedIn) ...[
                          const SizedBox(width: AppSpacing.sm),
                          ElevatedButton.icon(
                            onPressed: onSaveTable,
                            icon: const Icon(Icons.save, size: 16),
                            label: const Text('Save'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: AppSpacing.xs,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ],
                  );
                }
              },
            ),
          ),

          // Content
          Expanded(
            child: currentTable.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.analytics_outlined,
                          size: 64,
                          color: AppColors.textTertiary,
                        ),
                        SizedBox(height: AppSpacing.md),
                        Text(
                          'No stock data to display',
                          style: AppTextStyles.heading3,
                        ),
                        SizedBox(height: AppSpacing.sm),
                        Text(
                          'Ask a question in the chat to screen stocks',
                          style: AppTextStyles.bodyMedium,
                        ),
                      ],
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: StickyStockTable(
                      stocks: currentTable,
                      selectedColumns: columns,
                      allColumns: allColumns,
                      stocksPerPage: stocksPerPage,
                      currentPage: currentPage,
                      onSort: onSort,
                      sortColumn: sortColumn,
                      sortAscending: sortAscending,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
