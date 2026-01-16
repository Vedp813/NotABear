// lib/screens/SavedTable/saved_table_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../provider/auth_provider.dart';
import '../Home/home_screen.dart';
import '../SignIn/google_signin_screen.dart';
import '../../main.dart' show RootRouterDelegate;
import '../../widgets/share_dialog.dart';
import '../../services/screen_service.dart';


class SavedTableDetailScreen extends StatefulWidget {
  final String slug;
  const SavedTableDetailScreen({super.key, required this.slug});

  @override
  State<SavedTableDetailScreen> createState() => _SavedTableDetailScreenState();
}

class _SavedTableDetailScreenState extends State<SavedTableDetailScreen> {
  void _showShareDialog() {
    final slug = widget.slug;
    final origin = Uri.base.origin;
    final url = '$origin/screens/$slug';
    showDialog(
      context: context,
      builder: (context) => ShareDialog(
        shareUrl: url,
      ),
    );
  }
  bool _edited = false;
  Map<String, dynamic>? table;
  bool isOwner = false;
  bool isLoggedIn = false;

  Future<void> editTableDialog(Map<String, dynamic> table) async {
    final titleController = TextEditingController(text: table['title'] ?? '');
    final descController = TextEditingController(text: table['description'] ?? '');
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
                TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Title')),
                const SizedBox(height: 24),
                TextField(controller: descController, decoration: const InputDecoration(labelText: 'Description')),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
              ElevatedButton(
                onPressed: isLoading
                    ? null
                    : () async {
                        setState(() => isLoading = true);
                        try {
                          final ok = await const ScreenService().editScreen(
                            context: context,
                            title: titleController.text.trim(),
                            description: descController.text.trim(),
                            screenQuery: (table['screen_query'] ?? '').toString(),
                          );
                          setState(() => isLoading = false);
                          if (ok) {
                            setState(() {
                              table['title'] = titleController.text.trim();
                              table['description'] = descController.text.trim();
                            });
                            // ignore: use_build_context_synchronously
                            Navigator.pop(context, true);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Failed to update table.')),
                            );
                          }
                        } catch (e) {
                          setState(() => isLoading = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Failed to update: $e')),
                          );
                        }
                      },
                child: isLoading
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Save'),
              ),
            ],
          ),
        );
      },
    );

    if (result == true) {
      setState(() {});
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Table updated.')));
      _edited = true;
    }
  }

  void _deleteTable() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Table'),
        content: const Text('Are you sure you want to delete this table? This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        final query = table?['screen_query'] as String? ?? '';
        final ok = await const ScreenService().deleteScreen(
          context: context,
          screenQuery: query,
        );
        if (ok) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Table deleted successfully!')));
          _goHome();
        }
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error deleting table: $e')));
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchTable();
  }

  Future<void> _fetchTable() async {
    try {
      final auth = context.read<AuthProviderSignIn>();
      final token = auth.idToken ?? '';
      isLoggedIn = token.isNotEmpty;

      final data = await const ScreenService().getScreenBySlug(context, widget.slug);
      table = data;
      final uid = auth.uid;
      isOwner = isLoggedIn && uid != null && table?['uid'] == uid;
    } catch (_) {
      table = null;
    }
    if (mounted) setState(() {});
  }

void _goHome() {
  final delegate = Router.of(context).routerDelegate;
  if (delegate is RootRouterDelegate) {
    // Use the clear-stack variant to avoid leftover pushed pages which
    // cause the UI to require two clicks to navigate back and forth.
    delegate.goToScreensAndClearStack();
  } else {
    Navigator.of(context).pushNamedAndRemoveUntil('/screens', (r) => false);
  }
}

  // unified back action for the AppBar
  void _handleBack() {
    if (Navigator.of(context).canPop()) {
      Navigator.pop(context, _edited ? true : null);
    } else {
      _goHome();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (table == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // ...existing code...
      void _showLoginDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Login Required'),
        content: const Text('Please login to use the AI feature.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              final delegate = Router.of(context).routerDelegate;
              if (delegate is RootRouterDelegate) {
                // Go to /login and come back to this slug after login
                delegate.goLogin(returnSlug: widget.slug);
              } else {
                // Fallback if not under the custom router
                Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const GoogleSignInScreen()));
              }
            },
            child: const Text('Go to Login'),
          ),
        ],
      ),
    );
  }

    // fallback columns if API didn’t return any
    final fallbackColumns = <String>[
      's_no', 'name', 'ticker', 'current_price', 'market_capitalization', 'price_to_earning'
    ];
    final columns = (table?['columns'] is List && (table!['columns'] as List).isNotEmpty)
        ? List<String>.from(table!['columns'])
        : fallbackColumns;

    return WillPopScope(
      onWillPop: () async {
        _handleBack();
        return false;
      },
      child: HomeScreen(
        initialQuery: table?['screen_query'],
        initialColumns: columns,
        title: table?['title'],
        description: table?['description'],
        showDescriptionBlock: false,
        onDelete: isOwner ? _deleteTable : null,
        onBack: isOwner || isLoggedIn ? _handleBack : null,
        onEdit: isOwner ? () => editTableDialog(table!) : null,
        onRequireLogin: _showLoginDialog,
        onShare: _showShareDialog,
      ),
    );
  }
}
