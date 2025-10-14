import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/stock_data.dart';
import '../../widgets/share_dialog.dart';
import '../../constants/app_theme.dart';
import '../../provider/auth_provider.dart';
import '../../services/screener_service.dart';
import '../../config.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'saved_table_detail_screen.dart';
import '../../main.dart';

class SavedTablesScreen extends StatefulWidget {
  const SavedTablesScreen({super.key});

  @override
  State<SavedTablesScreen> createState() => _SavedTablesScreenState();
}

class _SavedTablesScreenState extends State<SavedTablesScreen> {
  void _showShareDialog(Map<String, dynamic> table) {
    final slug = (table['slug'] ?? table['title'] ?? '').toString();
    if (slug.isEmpty) return;
    final origin = Uri.base.origin;
    final url = '$origin/screens/$slug';
    showDialog(
      context: context,
      builder: (context) => ShareDialog(shareUrl: url),
    );
  }
  Future<void> deleteTable(int index) async {
    final table = savedTables[index];
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Table'),
        content: Text('Are you sure you want to delete "${table['title']}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      // TODO: Call your delete API here if needed
      setState(() {
        savedTables.removeAt(index);
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Table deleted.')));
    }
  }

  Future<void> editTableDialog(int index) async {
    final table = savedTables[index];
    final titleController = TextEditingController(text: table['title'] ?? '');
    final descController = TextEditingController(
      text: table['description'] ?? '',
    );
    bool isLoading = false;
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            title: const Text('Edit Table'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: descController,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: isLoading
                    ? null
                    : () async {
                        setState(() => isLoading = true);
                        final authProvider = Provider.of<AuthProviderSignIn>(
                          context,
                          listen: false,
                        );
                        final token = authProvider.idToken ?? '';
                        final url = Uri.parse('$baseUrl/api/v1/screen/edit');
                        final res = await http.put(
                          url,
                          headers: {
                            'Content-Type': 'application/json',
                            'Authorization': 'Bearer $token',
                          },
                          body: jsonEncode({
                            'old_title': table['title'],
                            'new_title': titleController.text.trim(),
                            'description': descController.text.trim(),
                          }),
                        );
                        setState(() => isLoading = false);
                        if (res.statusCode == 200) {
                          Navigator.pop(context, true);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Failed to update: ${res.body}'),
                            ),
                          );
                        }
                      },
                child: isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save'),
              ),
            ],
          ),
        );
      },
    );
    if (result == true) {
      await fetchSavedTables();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Table updated.')));
    }
  }

 void openTableDetail(Map<String, dynamic> table) {
  final slug = (table['slug'] ?? table['title'] ?? '').toString();
  if (slug.isEmpty) return;

  final delegate = Router.of(context).routerDelegate;
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => SavedTableDetailScreen(slug: slug)),
  );

  if (delegate is RootRouterDelegate) {
    try {
      delegate.goToSaved(slug);
    } catch (_) {
      // ignore delegate issues; view is already pushed
    }
  }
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
      final res = await http.post(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );
      if (!mounted) return;
      if (res.statusCode == 200) {
        final data = res.body;
        final decoded = jsonDecode(data);
        final List<dynamic> jsonList = decoded['data'] ?? [];
        savedTables = List<Map<String, dynamic>>.from(jsonList);
        // Sort saved tables by title for deterministic ordering
        savedTables.sort((a, b) {
          final sa = (a['title'] ?? '').toString().toLowerCase();
          final sb = (b['title'] ?? '').toString().toLowerCase();
          return sa.compareTo(sb);
        });
      } else {
        print('Failed to fetch tables: ${res.statusCode} ${res.body}');
      }
    } catch (e) {
      print('Error fetching saved tables: $e');
      savedTables = [];
    }
    if (!mounted) return;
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
      if (!mounted) return;
      openedTableStocks = stockDataList
          .map((e) => StockData.fromJson(e))
          .toList();
    } catch (e) {
      print('Error fetching table stocks: $e');
      openedTableStocks = [];
    }
    if (!mounted) return;
    setState(() => isTableLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.blackBackground,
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
                return Dismissible(
                  key: ValueKey(table['title'] ?? index),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    color: Colors.red,
                    child: const Icon(
                      Icons.delete,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  confirmDismiss: (_) async {
                    await deleteTable(index);
                    return false; // Don't auto-dismiss, we handle removal
                  },
                  child: Card(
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
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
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
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(
                                            Icons.edit,
                                            color: Colors.white70,
                                          ),
                                          tooltip: 'Edit',
                                          onPressed: () => editTableDialog(index),
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.share,
                                            color: Colors.white70,
                                          ),
                                          tooltip: 'Share',
                                          onPressed: () => _showShareDialog(table),
                                        ),
                                        const SizedBox(width: 8),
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
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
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
