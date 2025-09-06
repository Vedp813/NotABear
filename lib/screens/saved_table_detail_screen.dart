import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/sticky_stock_table.dart';
import '../constants/app_theme.dart';
import '../provider/auth_provider.dart';
import '../services/screener_service.dart';
import '../config.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../widgets/edit_columns_dialog.dart';
import '../services/screener_service.dart';
import 'home_screen.dart';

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
  int _currentPage = 1;
  int _totalPages = 1;
  int _totalStocks = 0;
  final int _stocksPerPage = 14;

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

  List<String> get backendColumns {
    final cols = widget.table['columns'];
    if (cols is List && cols.isNotEmpty) {
      return List<String>.from(cols);
    }
    // If no columns selected, show all available columns
    return kAllColumns;
  }

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.table['title'] ?? '');
    descController = TextEditingController(
      text: widget.table['description'] ?? '',
    );
    selectedColumns = backendColumns;
    fetchTableStocksPaginated(_currentPage);
  }

  Future<void> fetchTableStocksPaginated(int page) async {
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
      final result = await screenerService.fetchStockDataPaginated(
        query: query,
        page: page,
        limit: _stocksPerPage,
      );
      tableStocks = List<Map<String, dynamic>>.from(result['data']);
      _totalStocks = result['total'] ?? tableStocks.length;
      _totalPages = result['total'] != null && _stocksPerPage > 0
          ? ((result['total'] + _stocksPerPage - 1) ~/ _stocksPerPage)
          : 1;
      _currentPage = page;
    } catch (e) {
      print('Error fetching table stocks: $e');
      tableStocks = [];
      _totalStocks = 0;
      _totalPages = 1;
    }
    setState(() => isTableLoading = false);
  }

  void _fetchStocksForPage(int page) {
    if (page != _currentPage) {
      fetchTableStocksPaginated(page);
    }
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

  // Chat functionality: pass columns and last query to backend
  void _sendQuery() async {
    final text = _chatController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _isStreaming = true;
    });
    try {
      final authProvider = Provider.of<AuthProviderSignIn>(
        context,
        listen: false,
      );
      final token = authProvider.idToken ?? '';
      final screenerService = ScreenerService(
        screenerUrl: baseUrl,
        token: token,
      );
      final response = await screenerService.sendChatQuery(
        query: text,
        columns: selectedColumns.isNotEmpty ? selectedColumns : kAllColumns,
        lastQuery: widget.table['screen_query'] ?? '',
      );
      setState(() {
        _messages.add({'text': response, 'isUser': false});
      });
    } catch (e) {
      setState(() {
        _messages.add({'text': 'Error: $e', 'isUser': false});
      });
    } finally {
      setState(() {
        _isStreaming = false;
        _chatController.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return HomeScreen(
      initialQuery: widget.table['screen_query'],
      initialColumns: widget.table['columns'] is List
          ? List<String>.from(widget.table['columns'])
          : null,
      title: widget.table['title'],
      onDelete: _deleteTable,
      onBack: () => Navigator.pop(context),
    );
  }
}
