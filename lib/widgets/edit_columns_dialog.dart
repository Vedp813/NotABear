import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:provider/provider.dart';
import 'package:screener/config.dart';
import '../provider/auth_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/header_meta.dart';

// Top-level constant for all backend columns
const List<String> kAllColumns = [
  'average_return_on_equity_3years',
  // 'average_return_on_equity_5years',
  // 'change_in_promoter_holding',
  'current_price',
  'current_ratio',
  'debt',
  'debt_to_equity',
  'dividend_yield',
  'earnings_yield',
  'enterprise_value',
  'eps',
  'evebitda',
  'industry',
  'industry_pe',
  'interest_coverage_ratio',
  'inventory_turnover_ratio',
  'macd',
  'market_capitalization',
  'name',
  'net_profit',
  'net_profit_latest_quarter',
  'opm',
  'opm_last_year',
  'peg_ratio',
  // 'pledged_percentage',
  'price_to_book_value',
  'price_to_earning',
  'price_to_free_cash_flow',
  'price_to_sales',
  'profit_after_tax',
  'profit_after_tax_last_year',
  'profit_after_tax_latest_quarter',
  'profit_before_tax_last_year',
  'profit_growth',
  'profit_growth_3years',
  // 'profit_growth_5years',
  'promoter_holding',
  'quick_ratio',
  'return_on_assets',
  'return_on_capital_employed',
  'return_on_equity',
  'return_over_1year',
  'return_over_3months',
  'return_over_3years',
  'return_over_5years',
  'return_over_6months',
  'rsi',
  'sales',
  'sales_growth',
  'sales_growth_3years',
  // 'sales_growth_5years',
  'sales_latest_quarter',
  'sales_preceding_year',
  'ticker',
  'volume',
  'working_capital',
  'yoy_quarterly_profit_growth',
  'yoy_quarterly_sales_growth',
];

class EditColumnsDialog extends StatefulWidget {
  final List<String> allColumns;
  final List<String> selectedColumns;
  final void Function(List<String> newSelected) onApply;
  /// When true, the dialog will save the selected columns as preferred
  /// columns on Apply by calling the backend. Set to false when the dialog
  /// is used for temporary selections (for example the Add Filter dialog).
  final bool saveOnApply;
  final String? title;

  const EditColumnsDialog({
    super.key,
    required this.allColumns,
    required this.selectedColumns,
    required this.onApply,
    this.saveOnApply = true,
    this.title,
  });

  @override
  State<EditColumnsDialog> createState() => _EditColumnsDialogState();
}

class _EditColumnsDialogState extends State<EditColumnsDialog> {
  String _searchText = '';
  late TextEditingController _searchController;
  late List<String> selected;
  late Set<String> tempSelected;
  late List<String> dialogColumns;

  @override
  void initState() {
    super.initState();
    selected = List<String>.from(widget.selectedColumns);
    tempSelected = Set<String>.from(widget.selectedColumns);
    dialogColumns = [
      ...selected,
      ...widget.allColumns.where((c) => !selected.contains(c)),
    ];
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onReorder(int oldIndex, int newIndex) {
    setState(() {
      // Reorder needs to map visible filtered indexes back to dialogColumns
      final visible = dialogColumns.where((col) => col.toLowerCase().contains(_searchText.toLowerCase())).toList();
      if (oldIndex < 0 || oldIndex >= visible.length) return;
      if (newIndex < 0) newIndex = 0;
      if (newIndex > visible.length) newIndex = visible.length;
      final moved = visible[oldIndex];
      // compute absolute indexes in dialogColumns
      final oldAbs = dialogColumns.indexOf(moved);
      // adjust newIndex to absolute position
      int newAbs;
      if (newIndex == visible.length) {
        // moving to end of visible list: place after the last visible item
        final lastVisible = visible.isNotEmpty ? visible.last : null;
        newAbs = lastVisible != null ? dialogColumns.indexOf(lastVisible) + 1 : dialogColumns.length;
      } else {
        final target = visible[newIndex];
        newAbs = dialogColumns.indexOf(target);
      }
      if (oldAbs < 0) return;
      // perform movement in dialogColumns
      final item = dialogColumns.removeAt(oldAbs);
      if (newAbs > oldAbs) newAbs--; // account for removal shifting
      dialogColumns.insert(newAbs, item);
      // regenerate selected order from dialogColumns keeping only selected items first
      selected = dialogColumns.where((c) => tempSelected.contains(c)).toList();
      dialogColumns = [
        ...selected,
        ...widget.allColumns.where((c) => !selected.contains(c)),
      ];
    });
  }

  void _onCheck(String column, bool checked) {
    setState(() {
      if (checked) {
        tempSelected.add(column);
        if (!selected.contains(column)) selected.add(column);
      } else {
        tempSelected.remove(column);
        selected.remove(column);
      }
      dialogColumns = [
        ...selected,
        ...widget.allColumns.where((c) => !selected.contains(c)),
      ];
    });
  }

  Future<void> savePreferredColumns(List<String> columns) async {
    columns = withoutRemovedColumns(columns);
    try {
      final authProvider = Provider.of<AuthProviderSignIn>(context, listen: false);
      String? token = authProvider.idToken;
      if (token == null || token.isEmpty) {
        // Anonymous user: persist locally so they can customize columns.
        final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList('preferred_columns_anonymous', columns);
        // Also update provider so other parts of the app can read it immediately.
        authProvider.setPreferredColumns(columns);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: const Text('Columns saved for this device')),
        );
        return;
      }
      final headers = <String, String>{
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };
      final url = Uri.parse('$baseUrl/api/v1/screen/save-preferred-columns');
      final response = await http.put(
        url,
        headers: headers,
        body: jsonEncode({'preferred_columns': columns}),
      );
      if (response.statusCode == 200) {
        // Mirror backend-saved preference locally as well.
        final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList('preferred_columns_anonymous', columns);
        authProvider.setPreferredColumns(columns);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: const Text('Preferred columns saved!')),
        );
      } else {
        throw Exception('Failed to save preferred columns');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving columns: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = _searchText.toLowerCase();
    final filteredColumns = dialogColumns.where((col) {
      final label = headerMeta[col]?['label'] ?? '';
      final hover = headerMeta[col]?['hover'] ?? '';
      return col.toLowerCase().contains(q) || label.toLowerCase().contains(q) || hover.toLowerCase().contains(q);
    }).toList();
    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.view_column, color: Colors.blueGrey),
          const SizedBox(width: 8),
          Text(widget.title ?? 'Edit Table Columns'),
        ],
      ),
      content: SizedBox(
        width: 400,
        height: 400,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  hintText: 'Search columns...',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                onChanged: (val) => setState(() => _searchText = val),
              ),
            ),
            Expanded(
              child: ReorderableListView(
                buildDefaultDragHandles: false,
                onReorder: _onReorder,
                children: List.generate(filteredColumns.length, (i) {
                  final column = filteredColumns[i];
                  final isSelected = tempSelected.contains(column);
                  return Card(
                    key: ValueKey(column),
                    margin: const EdgeInsets.symmetric(
                      vertical: 6,
                      horizontal: 8,
                    ),
                    elevation: isSelected ? 3 : 0,
                    color: isSelected ? const Color(0xFFE0E0E0) : Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        if (isSelected && column != 'name')
                          ReorderableDragStartListener(
                            index: i,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8.0),
                              child: Icon(
                                Icons.drag_handle,
                                color: Colors.grey[700],
                              ),
                            ),
                          ),
                        Expanded(
                          child: CheckboxListTile(
                            title: Text(
                              _displayLabel(column),
                              style: TextStyle(
                                color: isSelected ? Colors.black87 : Colors.grey[400],
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                              ),
                            ),
                            value: isSelected,
                            activeColor: Theme.of(context).colorScheme.primary,
                            checkColor: Colors.white,
                            onChanged: column == 'name' ? null : (checked) => _onCheck(column, checked ?? false),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            // Only persist preferred columns when explicitly requested.
            if (widget.saveOnApply) {
              await savePreferredColumns(List<String>.from(selected));
            }
            widget.onApply(List<String>.from(selected));
          },
          child: const Text('Apply'),
        ),
      ],
    );
  }

  String _displayLabel(String key) {
    final meta = headerMeta[key];
    final label = meta?['label'] ?? key;
    final unit = meta?['unit'] ?? '';
    if (unit.isNotEmpty) return '$label ($unit)';
    return label;
  }
}

