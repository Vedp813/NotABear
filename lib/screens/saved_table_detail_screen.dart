import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/stock_data.dart';
import '../widgets/stock_table.dart';
import '../constants/app_theme.dart';
import '../provider/auth_provider.dart';
import '../services/screener_service.dart';
import '../config.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class SavedTableDetailScreen extends StatefulWidget {
  final Map<String, dynamic> table;
  const SavedTableDetailScreen({super.key, required this.table});

  @override
  State<SavedTableDetailScreen> createState() => _SavedTableDetailScreenState();
}

class _SavedTableDetailScreenState extends State<SavedTableDetailScreen> {
  List<String> selectedColumns = [
    'S.No.',
    'Name',
    'Ticker',
    'Price',
    'Market Cap',
    'PE Ratio',
  ];

  void _editColumns() async {
    final allColumns = <String>[
      'S.No.',
      'Name',
      'Ticker',
      'Price',
      'Market Cap',
      'PE Ratio',
      'ROE',
      'Div Yld %',
      'NP Qtr Rs.Cr.',
      'Qtr Profit Var %',
      'Sales Qtr Rs.Cr.',
      'Qtr Sales Var %',
      'ROCE %',
      'Avg PAT 10Yrs Rs.Cr.',
      'Avg Div Payout 3Yrs %',
    ];
    final Set<String> tempSelected = Set<String>.from(selectedColumns);
    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.view_column, color: Colors.blueGrey[700]),
              const SizedBox(width: 8),
              const Text('Edit Table Columns'),
            ],
          ),
          content: StatefulBuilder(
            builder: (context, setStateDialog) {
              return SizedBox(
                width: 450,
                height: 400,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: Colors.blue.shade700,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Select up to 8 columns to display',
                            style: TextStyle(
                              color: Colors.blue.shade700,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${tempSelected.length}/8',
                            style: TextStyle(
                              color: Colors.blue.shade700,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: ListView(
                        children: allColumns.map((column) {
                          final isSelected = tempSelected.contains(column);
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 2),
                            elevation: isSelected ? 2 : 0,
                            color: isSelected ? Colors.blueGrey.shade50 : null,
                            child: CheckboxListTile(
                              title: Text(
                                column,
                                style: TextStyle(
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                              value: isSelected,
                              onChanged: (checked) {
                                setStateDialog(() {
                                  if (checked == true) {
                                    if (tempSelected.length < 8) {
                                      tempSelected.add(column);
                                    }
                                  } else {
                                    tempSelected.remove(column);
                                  }
                                });
                              },
                              activeColor: Colors.blueGrey[700],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton.icon(
              onPressed: () {
                final List<String> newColumns = tempSelected.toList();
                newColumns.sort(
                  (a, b) =>
                      allColumns.indexOf(a).compareTo(allColumns.indexOf(b)),
                );
                setState(() {
                  selectedColumns = newColumns;
                });
                Navigator.pop(context);
              },
              icon: const Icon(Icons.check),
              label: const Text('Apply'),
            ),
          ],
        );
      },
    );
  }

  void _deleteTable() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Table'),
        content: const Text(
          'Are you sure you want to delete this table? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
          ),
        ],
      ),
    );
    if (confirm == true) {
      try {
        final authProvider = Provider.of<AuthProviderSignIn>(
          context,
          listen: false,
        );
        final token = authProvider.idToken ?? '';
        final query = widget.table['screen_query'] as String;
        final url = Uri.parse('$baseUrl/api/v1/screen/delete');
        final request = http.Request('DELETE', url)
          ..headers.addAll({
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          })
          ..body = jsonEncode({'screen_query': query});
        final streamedResponse = await request.send();
        final response = await http.Response.fromStream(streamedResponse);
        if (response.statusCode == 200) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Table deleted successfully!')),
          );
          Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to delete table: ${response.body}')),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error deleting table: $e')));
      }
    }
  }

  late TextEditingController titleController;
  late TextEditingController descController;
  bool isEditing = false;
  bool isTableLoading = true;
  List<StockData> tableStocks = [];

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.table['title'] ?? '');
    descController = TextEditingController(
      text: widget.table['description'] ?? '',
    );
    fetchTableStocks();
  }

  Future<void> fetchTableStocks() async {
    setState(() => isTableLoading = true);
    try {
      final authProvider = Provider.of<AuthProviderSignIn>(
        context,
        listen: false,
      );
      final token = authProvider.idToken ?? '';
      final screenerService = ScreenerService(
        screenerUrl: '$baseUrl/api/v1/stocks/screen',
        token: token,
      );
      final query = widget.table['screen_query'] as String;
      final List<Map<String, dynamic>> stockDataList = await screenerService
          .fetchStockData(query: query);
      tableStocks = stockDataList.map((e) => StockData.fromJson(e)).toList();
    } catch (e) {
      print('Error fetching table stocks: $e');
      tableStocks = [];
    }
    setState(() => isTableLoading = false);
  }

  void saveEdits() async {
    // TODO: Implement API call to update table title/description if needed
    setState(() {
      isEditing = false;
      widget.table['title'] = titleController.text.trim();
      widget.table['description'] = descController.text.trim();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Table info updated (local only)!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        backgroundColor: AppColors.cardBackground,
        title: const Text('Saved Table Details', style: AppTextStyles.heading2),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            tooltip: 'Delete Table',
            onPressed: _deleteTable,
          ),
          isEditing
              ? IconButton(
                  icon: const Icon(Icons.check, color: AppColors.accent),
                  onPressed: saveEdits,
                )
              : IconButton(
                  icon: const Icon(Icons.edit, color: AppColors.textPrimary),
                  onPressed: () => setState(() => isEditing = true),
                ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            isEditing
                ? TextField(
                    controller: titleController,
                    style: AppTextStyles.heading2,
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      border: OutlineInputBorder(),
                    ),
                  )
                : Text(
                    widget.table['title'] ?? '',
                    style: AppTextStyles.heading2,
                  ),
            const SizedBox(height: AppSpacing.sm),
            isEditing
                ? TextField(
                    controller: descController,
                    style: AppTextStyles.bodyMedium,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      border: OutlineInputBorder(),
                    ),
                  )
                : Text(
                    widget.table['description'] ?? '',
                    style: AppTextStyles.bodyMedium,
                  ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: _editColumns,
                  icon: const Icon(Icons.view_column),
                  label: const Text('Edit Columns'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: AppColors.darkBackground,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: isTableLoading
                  ? const Center(child: CircularProgressIndicator())
                  : tableStocks.isEmpty
                  ? Center(
                      child: Text(
                        'No stock data found for this table.',
                        style: AppTextStyles.bodyMedium,
                      ),
                    )
                  : Container(
                      padding: const EdgeInsets.all(8),
                      child: StockTable(
                        stocks: tableStocks,
                        selectedColumns: selectedColumns,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
