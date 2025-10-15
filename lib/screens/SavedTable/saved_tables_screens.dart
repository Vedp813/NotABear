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
import '../../main.dart';

class SavedTablesScreen extends StatefulWidget {
  const SavedTablesScreen({super.key});

  @override
  State<SavedTablesScreen> createState() => _SavedTablesScreenState();
}

class _SavedTablesScreenState extends State<SavedTablesScreen> {
  List<Map<String, dynamic>> popularScreens = [];
  bool isPopularLoading = true;
  
  // Search functionality
  final TextEditingController _searchController = TextEditingController();
  bool isSearching = false;
  List<Map<String, dynamic>> searchResults = [];
  bool isSearchLoading = false;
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
    fetchPopularScreens();
    
    // Add listener for search field
    _searchController.addListener(_onSearchChanged);
  }
  
  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }
  
  // Debounce search to avoid too many API calls
  Future<void> _onSearchChanged() async {
    final query = _searchController.text.trim();
    if (query.length >= 2) {
      // Only search if at least 2 characters are entered
      searchScreens(query);
    } else if (query.isEmpty) {
      setState(() {
        isSearching = false;
        searchResults = [];
      });
    }
  }
  
  // Search API call
  Future<void> searchScreens(String title) async {
    setState(() {
      isSearching = true;
      isSearchLoading = true;
    });
    
    try {
      final url = Uri.parse('https://screener-backend-production-c7e2.up.railway.app/api/v1/screen/search?title=$title');
      final res = await http.get(url);
      
      if (!mounted) return;
      
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        final List<dynamic> jsonList = decoded['data'] ?? [];
        setState(() {
          searchResults = List<Map<String, dynamic>>.from(jsonList);
          isSearchLoading = false;
        });
      } else {
        print('Failed to search screens: ${res.statusCode} ${res.body}');
        setState(() {
          searchResults = [];
          isSearchLoading = false;
        });
      }
    } catch (e) {
      print('Error searching screens: $e');
      if (mounted) {
        setState(() {
          searchResults = [];
          isSearchLoading = false;
        });
      }
    }
  }

  Future<void> fetchPopularScreens() async {
    setState(() => isPopularLoading = true);
    try {
      final url = Uri.parse('https://screener-backend-production-c7e2.up.railway.app/api/v1/screen/get-all-theme-based-screens');
      // API expects JSON body
      final res = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'page': 1, 'limit': 20}),
      );
      if (!mounted) return;
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        final List<dynamic> jsonList = decoded['data'] ?? [];
        popularScreens = List<Map<String, dynamic>>.from(jsonList);
      } else {
        print('Failed to fetch popular screens: ${res.statusCode} ${res.body}');
        popularScreens = [];
      }
    } catch (e) {
      print('Error fetching popular screens: $e');
      popularScreens = [];
    }
    if (!mounted) return;
    setState(() => isPopularLoading = false);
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
    Widget buildCard(Map<String, dynamic> table, {int? savedIndex, bool isPopular = false}) {
      final title = table['title'] ?? '';
      final desc = table['description'] ?? '';
      return Container(
        width: 300,
        margin: const EdgeInsets.only(right: AppSpacing.md),
        child: Card(
          elevation: 0,
          color: AppColors.cardBackground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppBorderRadius.lg),
            side: const BorderSide(
              color: AppColors.borderColor,
              width: 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Card content - takes most of the space
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, 0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title, 
                        style: AppTextStyles.heading2.copyWith(fontSize: 18), 
                        maxLines: 1, 
                        overflow: TextOverflow.ellipsis
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: Text(
                          desc, 
                          style: AppTextStyles.bodyMedium.copyWith(fontSize: 13), 
                          maxLines: 3, 
                          overflow: TextOverflow.ellipsis
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Button row - fixed height at the bottom
              Container(
                padding: const EdgeInsets.all(8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    IconButton(
                      constraints: const BoxConstraints(minWidth: 36, maxWidth: 36),
                      iconSize: 20,
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.share, color: Colors.white70),
                      tooltip: 'Share',
                      onPressed: () => _showShareDialog(table),
                    ),
                    const SizedBox(width: 4),
                    ElevatedButton.icon(
                      onPressed: () => openTableDetail(table),
                      icon: const Icon(Icons.table_chart, size: 16),
                      label: const Text('Open', style: TextStyle(fontSize: 13)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: AppColors.darkBackground,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        minimumSize: const Size(70, 32),
                      ),
                    ),
                    if (!isPopular) ...[
                      const SizedBox(width: 4),
                      IconButton(
                        constraints: const BoxConstraints(minWidth: 36, maxWidth: 36),
                        iconSize: 20,
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.edit, color: Colors.white70),
                        tooltip: 'Edit',
                        onPressed: savedIndex != null ? () => editTableDialog(savedIndex) : null,
                      ),
                    ]
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.blackBackground,
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            // Search bar
            Container(
              margin: const EdgeInsets.only(bottom: AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(AppBorderRadius.md),
                border: Border.all(color: AppColors.borderColor),
              ),
              child: TextField(
                controller: _searchController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Search for screens...',
                  hintStyle: const TextStyle(color: Colors.white54),
                  prefixIcon: const Icon(Icons.search, color: Colors.white54),
                  suffixIcon: _searchController.text.isNotEmpty 
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.white54),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            isSearching = false;
                            searchResults = [];
                          });
                        },
                      ) 
                    : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                ),
              ),
            ),
            
            // Search results
            if (isSearching) ...[
              const SizedBox(height: AppSpacing.md),
              Text('Search Results', style: AppTextStyles.heading2),
              const SizedBox(height: AppSpacing.sm),
              isSearchLoading
                ? const SizedBox(
                    height: 100, 
                    child: Center(child: CircularProgressIndicator())
                  )
                : searchResults.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Center(
                        child: Text(
                          'No matching screens found',
                          style: TextStyle(color: Colors.white70)
                        ),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: searchResults.length,
                      itemBuilder: (context, idx) {
                        final result = searchResults[idx];
                        return ListTile(
                          title: Text(
                            result['title'] ?? 'Unnamed Screen',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            result['description'] ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white70),
                          ),
                          trailing: ElevatedButton(
                            onPressed: () => openTableDetail(result),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.accent,
                              foregroundColor: AppColors.darkBackground,
                            ),
                            child: const Text('Open'),
                          ),
                          onTap: () => openTableDetail(result),
                        );
                      },
                    ),
              const Divider(color: AppColors.borderColor),
            ],
                
            // Popular screens (collapsible)
            ExpansionTile(
              initiallyExpanded: !isSearching,
              title: Text('Popular Screens', style: AppTextStyles.heading1),
              childrenPadding: const EdgeInsets.only(left: 8, right: 8, bottom: 8),
              children: [
                // Use a Wrap so items naturally flow to new rows and the ExpansionTile grows to fit content
                isPopularLoading
                    ? const SizedBox(height: 80, child: Center(child: CircularProgressIndicator()))
                    : popularScreens.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                            child: Center(child: Text('No popular screens', style: AppTextStyles.bodyLarge)),
                          )
                        : SizedBox(
                            height: 220, // Optimal height for the card content
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: popularScreens.length,
                              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                              itemBuilder: (context, idx) {
                                final table = popularScreens[idx];
                                return buildCard(table, isPopular: true);
                              },
                            ),
                          ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            // My Saved screens header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('My Saved Screens', style: AppTextStyles.heading1),
                TextButton(
                  onPressed: fetchSavedTables,
                  child: const Text('Refresh'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),

            // Saved screens grid (now shrink-wrapped so the whole page scrolls)
            isLoading
                ? const Center(child: CircularProgressIndicator())
                : savedTables.isEmpty
                    ? Center(child: Text('You have no saved screens', style: AppTextStyles.bodyLarge))
                    : LayoutBuilder(builder: (context, constraints) {
                        final width = constraints.maxWidth;
                        final crossCount = (width / 320).floor().clamp(1, 6);
                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: crossCount,
                            mainAxisSpacing: AppSpacing.md,
                            crossAxisSpacing: AppSpacing.md,
                            childAspectRatio: 300 / 170,
                          ),
                          itemCount: savedTables.length,
                          itemBuilder: (context, idx) {
                            final table = savedTables[idx];
                            return buildCard(table, savedIndex: idx);
                          },
                        );
                      }),
          ],
          ),
        ),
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
