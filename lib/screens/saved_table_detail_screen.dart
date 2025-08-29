import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/stock_table.dart';
import '../constants/app_theme.dart';
import '../provider/auth_provider.dart';
import '../services/screener_service.dart';
import '../config.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../widgets/edit_columns_dialog.dart';

class SavedTableDetailScreen extends StatefulWidget {
  final Map<String, dynamic> table;
  const SavedTableDetailScreen({super.key, required this.table});

  @override
  State<SavedTableDetailScreen> createState() => _SavedTableDetailScreenState();
}

class _SavedTableDetailScreenState extends State<SavedTableDetailScreen> {
  // Chat and query state
  final List<Map<String, dynamic>> _messages = [];
  final TextEditingController _chatController = TextEditingController();
  bool _isChatMode = true;
  bool _isStreaming = false;

  void _sendMessage() async {
    final text = _chatController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add({'text': text, 'isUser': true});
      _isStreaming = true;
    });
    // Simulate chat response
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      _messages.add({
        'text': 'Simulated response for "$text"',
        'isUser': false,
      });
      _isStreaming = false;
      _chatController.clear();
    });
  }

  void _sendQuery() async {
    final text = _chatController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _isStreaming = true;
    });
    // Simulate query response
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      _isStreaming = false;
      _chatController.clear();
    });
    // TODO: Integrate with backend query and update tableStocks if needed
  }

  void _saveTable() async {
    final authProvider = Provider.of<AuthProviderSignIn>(
      context,
      listen: false,
    );
    final token = authProvider.idToken ?? '';
    final uid = authProvider.uid ?? '';
    final screenerService = ScreenerService(screenerUrl: baseUrl, token: token);
    final timestamp_curr = DateTime.now().toIso8601String();
    final success = await screenerService.saveTable(
      title: titleController.text.trim(),
      description: descController.text.trim(),
      screenQuery: widget.table['screen_query'] ?? '',
      columns: selectedColumns,
      uid: uid,
      timestamp: timestamp_curr,
    );
    if (success) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Table saved!')));
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Failed to save table.')));
    }
  }

  List<String> selectedColumns = [
    'S.No.',
    'Name',
    'Ticker',
    'Price',
    'Market Cap',
    'PE Ratio',
  ];

  void _editColumns() async {
    await showDialog<void>(
      context: context,
      builder: (context) => EditColumnsDialog(
        allColumns: kAllColumns,
        selectedColumns: selectedColumns,
        onApply: (newSelected) {
          setState(() {
            selectedColumns = newSelected;
          });
        },
      ),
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
  List<Map<String, dynamic>> tableStocks = [];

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
      tableStocks = stockDataList;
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
    // Ensure 's_no' is always present and first in selectedColumns
    final columns = selectedColumns.contains('s_no')
        ? selectedColumns
        : ['s_no', ...selectedColumns];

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
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: _saveTable,
                  icon: const Icon(Icons.save),
                  label: const Text('Save Table'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: AppColors.darkBackground,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: Column(
                children: [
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
                              selectedColumns: columns,
                              allColumns: kAllColumns,
                              stocksPerPage: 14,
                              currentPage: 1,
                            ),
                          ),
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _chatController,
                            decoration: InputDecoration(
                              hintText: _isChatMode
                                  ? 'Type your message...'
                                  : 'Enter your query...',
                              border: const OutlineInputBorder(),
                            ),
                            onSubmitted: (_) {
                              if (_isChatMode) {
                                _sendMessage();
                              } else {
                                _sendQuery();
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: _isStreaming
                              ? null
                              : () {
                                  if (_isChatMode) {
                                    _sendMessage();
                                  } else {
                                    _sendQuery();
                                  }
                                },
                          child: _isStreaming
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(_isChatMode ? 'Send' : 'Query'),
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _isChatMode = !_isChatMode;
                            });
                          },
                          child: Text(
                            _isChatMode ? 'Switch to Query' : 'Switch to Chat',
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 120,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(8),
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        final msg = _messages[index];
                        return Align(
                          alignment: msg['isUser']
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 2),
                            padding: const EdgeInsets.symmetric(
                              vertical: 8,
                              horizontal: 12,
                            ),
                            decoration: BoxDecoration(
                              color: msg['isUser']
                                  ? AppColors.accent.withOpacity(0.2)
                                  : AppColors.cardBackground,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(msg['text']),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
