import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../provider/auth_provider.dart';
import '../../config.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../Home/home_screen.dart';
import '../SignIn/google_signin_screen.dart';

class SavedTableDetailScreen extends StatefulWidget {
  // Removed unused final table variable
  final String slug;
  const SavedTableDetailScreen({super.key, required this.slug});

  @override
  State<SavedTableDetailScreen> createState() => _SavedTableDetailScreenState();
}

class _SavedTableDetailScreenState extends State<SavedTableDetailScreen> {
  bool _edited = false;
  Map<String, dynamic>? table;
  bool isOwner = false;
  bool isLoggedIn = false;
  Future<void> editTableDialog(Map<String, dynamic> table) async {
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
                          // Update the table map with new values for real-time UI update
                          setState(() {
                            table['title'] = titleController.text.trim();
                            table['description'] = descController.text.trim();
                          });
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
      setState(() {}); // Refresh the UI with updated table data
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Table updated.')));
      _edited = true;
    }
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
        final query = table?['screen_query'] as String? ?? '';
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

  @override
  void initState() {
    super.initState();
    _fetchTable();
  }

  Future<void> _fetchTable() async {
    final url = Uri.parse('$baseUrl/api/v1/screen/${widget.slug}');
    try {
      final authProvider = Provider.of<AuthProviderSignIn>(context, listen: false);
      final token = authProvider.idToken ?? '';
      isLoggedIn = token.isNotEmpty;
      print('[DEBUG] Fetching table for slug: ${widget.slug}');
      print('[DEBUG] Token: $token');
      print('[DEBUG] Request URL: $url');
    final headers = token.isNotEmpty
      ? <String, String>{'Authorization': 'Bearer $token'}
      : <String, String>{};
      print('[DEBUG] Request headers: $headers');
      final res = await http.get(url, headers: headers);
      print('[DEBUG] Response status: ${res.statusCode}');
      print('[DEBUG] Response body: ${res.body}');
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        print('[DEBUG] Decoded response: $decoded');
        table = decoded['data'] ?? decoded;
        final uid = authProvider.uid;
        isOwner = isLoggedIn && uid != null && table?['uid'] == uid;
        print('[DEBUG] isOwner: $isOwner, isLoggedIn: $isLoggedIn');
      } else {
        print('[DEBUG] Failed to fetch table, status: ${res.statusCode}');
        table = null;
      }
    } catch (e) {
      print('[DEBUG] Exception in _fetchTable: $e');
      table = null;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (table == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Show login dialog if not logged in and chat is used
    void showLoginDialog() {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Login Required'),
          content: const Text('Please login to use the chat feature.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.of(context).push(
  MaterialPageRoute(builder: (_) => GoogleSignInScreen()),
);
              },
              child: const Text('Go to Login'),
            ),
          ],
        ),
      );
    }

    // Fallback columns if API returns empty or null
    List<String> fallbackColumns = [
      's_no', 'name', 'ticker', 'current_price', 'market_capitalization', 'price_to_earning'
    ];
    List<String>? columns;
    if (table?['columns'] is List && (table?['columns'] as List).isNotEmpty) {
      columns = List<String>.from(table?['columns']);
    } else {
      columns = fallbackColumns;
    }
    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context, _edited ? true : null);
        return false;
      },
      child: HomeScreen(
        initialQuery: table?['screen_query'],
        initialColumns: columns,
        title: table?['title'],
        onDelete: isOwner ? _deleteTable : null,
        onBack: isOwner ? () => Navigator.pop(context, _edited ? true : null) : null,
        onEdit: isOwner ? () => editTableDialog(table!) : null,
        onRequireLogin: showLoginDialog,
      ),
    );
  }
}
