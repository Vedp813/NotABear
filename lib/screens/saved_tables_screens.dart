import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/stock_data.dart';
import '../widgets/stock_table.dart';
import '../constants/app_theme.dart';
import '../widgets/top_nav_bar.dart';
import '../provider/auth_provider.dart';
import '../services/screener_service.dart';
import '../config.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'saved_table_detail_screen.dart';

class SavedTablesScreen extends StatefulWidget {
  const SavedTablesScreen({super.key});

  @override
  State<SavedTablesScreen> createState() => _SavedTablesScreenState();
}

class _SavedTablesScreenState extends State<SavedTablesScreen> {
  void openTableDetail(Map<String, dynamic> table) async {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SavedTableDetailScreen(table: table),
      ),
    );
  }

  List<Map<String, dynamic>> savedTables = [];
  bool isLoading = true;
  int? openedTableIndex;
  List<StockData>? openedTableStocks;
  bool isTableLoading = false;

  @override
  void initState() {
    super.initState();
    fetchSavedTables();
  }

  Future<void> fetchSavedTables() async {
    setState(() => isLoading = true);
    try {
      final url = Uri.parse('$baseUrl/api/v1/screen/get-all');
      final authProvider = Provider.of<AuthProviderSignIn>(
        context,
        listen: false,
      );
      final token = authProvider.idToken ?? '';
      await Future.delayed(
        const Duration(milliseconds: 300),
      ); // Optional: simulate network delay
      final res = await http.get(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );
      if (res.statusCode == 200) {
        final data = res.body;
        final List<dynamic> jsonList = jsonDecode(data);
        savedTables = List<Map<String, dynamic>>.from(jsonList);
      } else {
        print('Failed to fetch tables: ${res.statusCode} ${res.body}');
      }
    } catch (e) {
      print('Error fetching saved tables: $e');
      savedTables = [];
    }
    setState(() => isLoading = false);
  }

  Future<void> openTable(int index) async {
    setState(() {
      openedTableIndex = index;
      isTableLoading = true;
      openedTableStocks = null;
    });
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
      final query = savedTables[index]['screen_query'] as String;
      final List<Map<String, dynamic>> stockDataList = await screenerService
          .fetchStockData(query: query);
      openedTableStocks = stockDataList
          .map((e) => StockData.fromJson(e))
          .toList();
    } catch (e) {
      print('Error fetching table stocks: $e');
      openedTableStocks = [];
    }
    setState(() => isTableLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : savedTables.isEmpty
          ? Center(
              child: Text(
                "No saved tables yet.",
                style: AppTextStyles.bodyLarge,
              ),
            )
          : ListView.builder(
              itemCount: savedTables.length,
              itemBuilder: (context, index) {
                final table = savedTables[index];
                return Card(
                  margin: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.md,
                    0,
                  ),
                  elevation: 0,
                  color: AppColors.cardBackground,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppBorderRadius.lg),
                    side: const BorderSide(
                      color: AppColors.borderColor,
                      width: 1,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                table['title'] ?? '',
                                style: AppTextStyles.heading2,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                table['description'] ?? '',
                                style: AppTextStyles.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: () => openTableDetail(table),
                          icon: const Icon(Icons.table_chart),
                          label: const Text('Open Table'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accent,
                            foregroundColor: AppColors.darkBackground,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class EditableTableTitle extends StatefulWidget {
  final String initialName;
  final ValueChanged<String> onNameChanged;

  const EditableTableTitle({
    super.key,
    required this.initialName,
    required this.onNameChanged,
  });

  @override
  State<EditableTableTitle> createState() => _EditableTableTitleState();
}

class _EditableTableTitleState extends State<EditableTableTitle> {
  late TextEditingController _controller;
  bool isEditing = false;
  late String name;

  @override
  void initState() {
    super.initState();
    name = widget.initialName;
    _controller = TextEditingController(text: name);
  }

  void _applyEdit() {
    setState(() {
      name = _controller.text.trim().isEmpty ? name : _controller.text.trim();
      isEditing = false;
      widget.onNameChanged(name);
    });
  }

  void _cancelEdit() {
    setState(() {
      _controller.text = name;
      isEditing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return isEditing
        ? Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  autofocus: true,
                  style: const TextStyle(color: Colors.white, fontSize: 18),
                  cursorColor: Colors.white,
                  decoration: const InputDecoration(
                    isDense: true,
                    border: UnderlineInputBorder(),
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Colors.white),
                    ),
                  ),
                  onSubmitted: (_) => _applyEdit(),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.check, color: Colors.green),
                onPressed: _applyEdit,
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.red),
                onPressed: _cancelEdit,
              ),
            ],
          )
        : Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.white70),
                onPressed: () => setState(() => isEditing = true),
              ),
            ],
          );
  }
}
