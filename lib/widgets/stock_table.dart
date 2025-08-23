import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/stock_data.dart';
import '../constants/app_theme.dart';

/// A flexible stock table that renders only the user-selected columns.
/// Supported columns: 'S.No.', 'Name', 'Price', 'Market Cap', 'PE Ratio', 'ROE', 'Ticker'
class StockTable extends StatelessWidget {
  final List<StockData> stocks;
  final List<String> selectedColumns;

  const StockTable({
    super.key,
    required this.stocks,
    List<String>? selectedColumns,
  }) : selectedColumns =
           selectedColumns ??
           const ['S.No.', 'Name', 'Price', 'Market Cap', 'PE Ratio'];

  String _formatNumber(double number) {
    if (number >= 10000000) {
      return '${(number / 10000000).toStringAsFixed(1)}Cr';
    } else if (number >= 100000) {
      return '${(number / 100000).toStringAsFixed(1)}L';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    final List<String> columns = List<String>.from(selectedColumns);

    Widget buildHeader(String name) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Text(
          name,
          style: AppTextStyles.caption.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    DataCell buildCellFor(String column, StockData stock, int index) {
      TextStyle cellStyle = AppTextStyles.bodyMedium.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w500,
      );

      TextStyle numberStyle = AppTextStyles.bodyMedium.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

      switch (column) {
        case 'S.No.':
          return DataCell(
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              child: Text('${index + 1}', style: numberStyle),
            ),
          );
        case 'Name':
          return DataCell(
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              child: Text(
                stock.name,
                style: cellStyle.copyWith(fontWeight: FontWeight.w600),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          );
        case 'Ticker':
          return DataCell(
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.accent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                stock.ticker,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.accent,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          );
        case 'Exchange':
          return DataCell(
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              child: Text(
                'NSE', // Placeholder - add to stock model
                style: cellStyle,
              ),
            ),
          );
        case 'Change':
          final change = 1.5; // Placeholder - add to stock model
          final isPositive = change >= 0;
          return DataCell(
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              child: Row(
                children: [
                  Icon(
                    isPositive ? Icons.arrow_upward : Icons.arrow_downward,
                    size: 12,
                    color: isPositive ? AppColors.positive : AppColors.negative,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${isPositive ? '+' : ''}${change.toStringAsFixed(2)}',
                    style: numberStyle.copyWith(
                      color: isPositive
                          ? AppColors.positive
                          : AppColors.negative,
                    ),
                  ),
                ],
              ),
            ),
          );
        case 'Open':
          return DataCell(
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              child: Text(
                '₹${stock.price.toStringAsFixed(2)}', // Placeholder
                style: numberStyle,
              ),
            ),
          );
        case 'High':
          return DataCell(
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              child: Text(
                '₹${(stock.price * 1.05).toStringAsFixed(2)}', // Placeholder
                style: numberStyle,
              ),
            ),
          );
        case 'Price':
          return DataCell(
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              child: Text(
                '₹${stock.price.toStringAsFixed(2)}',
                style: numberStyle,
              ),
            ),
          );
        case 'Market Cap':
          return DataCell(
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              child: Text(
                '₹${_formatNumber(stock.marketCap)}',
                style: numberStyle,
              ),
            ),
          );
        case 'PE Ratio':
          return DataCell(
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              child: Text(stock.peRatio.toStringAsFixed(2), style: numberStyle),
            ),
          );
        case 'ROE':
          return DataCell(
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              child: Text(
                '${stock.roe.toStringAsFixed(2)}%',
                style: numberStyle,
              ),
            ),
          );
        // Add placeholder cases for additional columns
        case 'Div Yld %':
        case 'NP Qtr Rs.Cr.':
        case 'Qtr Profit Var %':
        case 'Sales Qtr Rs.Cr.':
        case 'Qtr Sales Var %':
        case 'ROCE %':
        case 'Avg PAT 10Yrs Rs.Cr.':
        case 'Avg Div Payout 3Yrs %':
          return DataCell(
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              child: Text(
                '-',
                style: TextStyle(color: Colors.grey[500], fontSize: 14),
              ),
            ),
          );
        default:
          return DataCell(
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              child: Text(
                '-',
                style: TextStyle(color: Colors.grey[500], fontSize: 14),
              ),
            ),
          );
      }
    }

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
            dataRowColor: MaterialStateColor.resolveWith((states) {
              if (states.contains(MaterialState.hovered)) {
                return AppColors.surfaceColor.withOpacity(0.5);
              }
              return Colors.transparent;
            }),
            headingTextStyle: AppTextStyles.caption.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
            dataTextStyle: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textPrimary,
            ),
            horizontalMargin: 16,
            columnSpacing: 32,
            dividerThickness: 1,
            border: TableBorder.all(color: AppColors.borderColor, width: 0.5),
            columns: columns
                .map((c) => DataColumn(label: buildHeader(c), tooltip: c))
                .toList(),
            rows: stocks.asMap().entries.map((entry) {
              final index = entry.key;
              final stock = entry.value;
              return DataRow(
                cells: columns
                    .map((c) => buildCellFor(c, stock, index))
                    .toList(),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
