import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/auth_provider.dart';
import '../config.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'home_screen.dart';

class SavedTableDetailScreen extends StatefulWidget {
  final Map<String, dynamic> table;
  const SavedTableDetailScreen({super.key, required this.table});

  @override
  State<SavedTableDetailScreen> createState() => _SavedTableDetailScreenState();
}

class _SavedTableDetailScreenState extends State<SavedTableDetailScreen> {
  bool _edited = false;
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

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context, _edited ? true : null);
        return false;
      },
      child: HomeScreen(
        initialQuery: widget.table['screen_query'],
        initialColumns: widget.table['columns'] is List
            ? List<String>.from(widget.table['columns'])
            : null,
        title: widget.table['title'],
        onDelete: _deleteTable,
        onBack: () => Navigator.pop(context, _edited ? true : null),
        onEdit: () => editTableDialog(widget.table),
      ),
    );
  }
}
