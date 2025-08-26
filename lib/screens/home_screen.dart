// import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/chat_card.dart';
import '../widgets/stock_table_card.dart';
import '../widgets/profile_menu.dart';
import '../models/chat_message.dart';
import '../models/stock_data.dart';
import '../provider/auth_provider.dart';
import '../services/chat_service.dart';
import '../services/screener_service.dart';
import '../constants/app_theme.dart';
import '../config.dart';
import '../screens/google_signin_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  void _sendQuery() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _isLoadingStocks = true;
    });
    try {
      final authProvider = Provider.of<AuthProviderSignIn>(
        context,
        listen: false,
      );
      String? token = authProvider.idToken;
      if (authProvider.isTokenExpired) {
        await authProvider.signOut();
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => GoogleSignInScreen()),
          );
        }
        return;
      }
      final chatService = ChatService(
        llmUrl: '$baseUrl/api/v1/llm/response',
        screenerUrl: '$baseUrl/api/v1/stocks/screen',
        token: token!,
      );
      final Map<String, dynamic> streamResult = await chatService
          .sendPromptStreamed(
            text,
            onStreamUpdate:
                (partialMessage, isNewMessage) async {}, // No chat update
          );
      if (streamResult['action_type'] == 'screen_stock') {
        final String query = streamResult['query'];
        lastScreenQuery = query;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('last_screen_query', query);
        final screenerService = ScreenerService(
          screenerUrl: '$baseUrl/api/v1/stocks/screen',
          token: token,
        );
        final List<Map<String, dynamic>> stockDataList = await screenerService
            .fetchStockData(query: query);
        setState(() {
          currentTable = stockDataList
              .map((e) => StockData.fromJson(e))
              .toList();
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error fetching stock data: $e')));
    } finally {
      setState(() {
        _isLoadingStocks = false;
      });
    }
  }

  Widget _buildSavedTablesTab() {
    return Container();
  }

  final List<ChatMessage> _messages = [];
  final TextEditingController _controller = TextEditingController();
  final ScrollController _chatScrollController = ScrollController();

  List<List<StockData>> savedTables = [];
  List<String> savedTableNames = [];
  List<StockData> currentTable = [];
  String? lastScreenQuery;

  // Default to 6 columns with better spacing
  List<String> selectedColumns = [
    'S.No.',
    'Name',
    'Ticker',
    'Price',
    'Market Cap',
    'PE Ratio',
  ];

  bool _isStreaming = false;
  bool _isLoadingStocks = false;
  bool _isChatMode = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final authProvider = Provider.of<AuthProviderSignIn>(
        context,
        listen: false,
      );
      if (authProvider.isTokenExpired) {
        await authProvider.signOut();
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => GoogleSignInScreen()),
          );
        }
        return;
      }
      // Restore last query from shared_preferences
      final prefs = await SharedPreferences.getInstance();
      final cachedQuery = prefs.getString('last_screen_query');
      setState(() {
        lastScreenQuery = cachedQuery;
        _messages.add(
          ChatMessage(text: "Hello, how can I help you?", isUser: false),
        );
      });
      // If there is a cached query, fetch and show the table
      if (cachedQuery != null && cachedQuery.isNotEmpty) {
        setState(() => _isLoadingStocks = true);
        final token = authProvider.idToken;
        if (token != null && token.isNotEmpty) {
          final screenerService = ScreenerService(
            screenerUrl: '$baseUrl/api/v1/stocks/screen',
            token: token,
          );
          try {
            final List<Map<String, dynamic>> stockDataList =
                await screenerService.fetchStockData(query: cachedQuery);
            setState(() {
              currentTable = stockDataList
                  .map((e) => StockData.fromJson(e))
                  .toList();
            });
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error fetching stock data: $e')),
            );
          } finally {
            setState(() => _isLoadingStocks = false);
          }
        }
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _chatScrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_chatScrollController.hasClients) {
        _chatScrollController.animateTo(
          _chatScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  /// Chat with streaming response, plus screener API integration
  void _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(ChatMessage(text: text, isUser: true));
      _isStreaming = true;
    });
    _scrollToBottom();

    try {
      final authProvider = Provider.of<AuthProviderSignIn>(
        context,
        listen: false,
      );
      String? token = authProvider.idToken;

      // Check if token is expired and try to refresh
      if (authProvider.isTokenExpired) {
        await authProvider.signOut();
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => GoogleSignInScreen()),
          );
        }
        return;
      }

      final chatService = ChatService(
        llmUrl: '$baseUrl/api/v1/llm/response',
        screenerUrl: '$baseUrl/api/v1/stocks/screen',
        token: token!,
      );

      int lastStreamedLength = 0;

      final Map<String, dynamic> streamResult = await chatService
          .sendPromptStreamed(
            text,
            onStreamUpdate: (partialMessage, isNewMessage) async {
              // --- CHAT HANDLING ---
              setState(() {
                final newChunk = partialMessage.substring(lastStreamedLength);
                if (newChunk.isNotEmpty) {
                  _messages.add(ChatMessage(text: newChunk, isUser: false));
                  lastStreamedLength = partialMessage.length;
                }
              });
              _scrollToBottom();
            },
          );

      // After streaming finishes, check if a screen_stock instruction was emitted
      try {
        if (streamResult['action_type'] == 'screen_stock') {
          final String query = streamResult['query'];
          lastScreenQuery = query;
          // Persist lastScreenQuery
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('last_screen_query', query);
          setState(() => _isLoadingStocks = true);

          final screenerService = ScreenerService(
            screenerUrl: '$baseUrl/api/v1/stocks/screen',
            token: token,
          );

          final List<Map<String, dynamic>> stockDataList = await screenerService
              .fetchStockData(query: query);
          setState(() {
            currentTable = stockDataList
                .map((e) => StockData.fromJson(e))
                .toList();
          });
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error fetching stock data: $e')),
        );
      } finally {
        setState(() => _isLoadingStocks = false);
      }
    } catch (e) {
      setState(() {
        _messages.add(ChatMessage(text: "Error: $e", isUser: false));
      });
    } finally {
      setState(() {
        _isStreaming = false;
      });
    }

    _scrollToBottom();
  }

  void _saveTable() {
    if (currentTable.isEmpty || lastScreenQuery == null) return;
    final TextEditingController titleController = TextEditingController();
    final TextEditingController descController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Save Table'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(hintText: 'Enter table name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descController,
                decoration: const InputDecoration(
                  hintText: 'Enter description',
                ),
                maxLines: 2,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final title = titleController.text.trim();
                final desc = descController.text.trim();
                if (title.isEmpty || desc.isEmpty) return;
                Navigator.pop(context);
                final authProvider = Provider.of<AuthProviderSignIn>(
                  context,
                  listen: false,
                );
                final token = authProvider.idToken;
                final uid = authProvider.uid ?? '';
                if (token == null || token.isEmpty || uid.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        "No auth token or UID found. Please log in.",
                      ),
                    ),
                  );
                  return;
                }
                final screenerService = ScreenerService(
                  screenerUrl: baseUrl,
                  token: token,
                );
                final success = await screenerService.saveTable(
                  title: title,
                  description: desc,
                  screenQuery: lastScreenQuery!,
                  columns: selectedColumns,
                  uid: uid,
                );
                if (success) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(const SnackBar(content: Text('Table saved!')));
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Failed to save table.')),
                  );
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _logout() async {
    final authProvider = context.read<AuthProviderSignIn>();

    // Show confirmation dialog
    final bool? shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.logout, color: Colors.red[600]),
            const SizedBox(width: 8),
            const Text('Confirm Logout'),
          ],
        ),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(context, true),
            icon: const Icon(Icons.logout),
            label: const Text('Sign Out'),
            style: FilledButton.styleFrom(backgroundColor: Colors.red[600]),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      try {
        await authProvider.signOut();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Successfully signed out'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error signing out: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _viewProfile() {
    final authProvider = context.read<AuthProviderSignIn>();

    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          width: 400,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Profile Header
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.blueGrey[100],
                  borderRadius: BorderRadius.circular(40),
                  border: Border.all(color: Colors.blueGrey.shade200, width: 2),
                ),
                child: authProvider.photoUrl != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(38),
                        child: Image.network(
                          authProvider.photoUrl!,
                          width: 76,
                          height: 76,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              Icons.person,
                              size: 40,
                              color: Colors.blueGrey[600],
                            );
                          },
                        ),
                      )
                    : Icon(Icons.person, size: 40, color: Colors.blueGrey[600]),
              ),
              const SizedBox(height: 16),

              // User Name
              Text(
                authProvider.displayName ?? 'User',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              // User Email
              if (authProvider.email != null)
                Text(
                  authProvider.email!,
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                ),

              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),

              // Profile Options
              _buildProfileOption(
                icon: Icons.account_circle,
                title: 'Account Settings',
                subtitle: 'Manage your account preferences',
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Account settings coming soon!'),
                    ),
                  );
                },
              ),

              _buildProfileOption(
                icon: Icons.security,
                title: 'Privacy & Security',
                subtitle: 'Control your privacy settings',
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Privacy settings coming soon!'),
                    ),
                  );
                },
              ),

              _buildProfileOption(
                icon: Icons.help_outline,
                title: 'Help & Support',
                subtitle: 'Get help and contact support',
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Help & support coming soon!'),
                    ),
                  );
                },
              ),

              const SizedBox(height: 16),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _logout();
                      },
                      icon: const Icon(Icons.logout),
                      label: const Text('Sign Out'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red[600],
                        side: BorderSide(color: Colors.red.shade300),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Close'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.blueGrey[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: Colors.blueGrey[600]),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.darkBackground,
        appBar: AppBar(
          backgroundColor: AppColors.cardBackground,
          elevation: 0,
          title: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(AppBorderRadius.md),
                ),
                child: const Icon(
                  Icons.show_chart,
                  color: AppColors.darkBackground,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              const Text("Stock Screener", style: AppTextStyles.heading2),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(
                  top: 16.0,
                ), // Move profile menu lower
                child: ProfileMenu(
                  onLogout: _logout,
                  onViewProfile: _viewProfile,
                ),
              ),
            ],
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(80),
            child: Container(
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: AppColors.borderColor, width: 1),
                ),
              ),
              child: TabBar(
                labelColor: AppColors.accent,
                unselectedLabelColor: AppColors.textSecondary,
                indicatorColor: AppColors.accent,
                indicatorWeight: 2,
                labelStyle: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                unselectedLabelStyle: AppTextStyles.bodyMedium,
                tabs: const [
                  Tab(icon: Icon(Icons.search, size: 20), text: "Explore"),
                  Tab(
                    icon: Icon(Icons.folder_outlined, size: 20),
                    text: "Saved Tables",
                  ),
                ],
              ),
            ),
          ),
        ),
        body: TabBarView(
          children: [_buildExploreTab(), _buildSavedTablesTab()],
        ),
      ),
    );
  }

  Widget _buildExploreTab() {
    // Desktop layout
    return Container(
      color: AppColors.darkBackground,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (lastScreenQuery != null && lastScreenQuery!.isNotEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 12,
                    ),
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: Colors.grey[800],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Query: ${lastScreenQuery!}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                Expanded(
                  child: StockTableCard(
                    currentTable: currentTable,
                    selectedColumns: selectedColumns,
                    isLoadingStocks: _isLoadingStocks,
                    onEditColumns: _editColumns,
                    onSaveTable: _saveTable,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            flex: 2,
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _isChatMode ? 'Chat Assistant' : 'Query Execution',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _isChatMode = !_isChatMode;
                            });
                          },
                          child: Text(
                            _isChatMode ? 'Switch to Query' : 'Switch to Chat',
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: _isChatMode
                        ? Column(
                            children: [
                              Expanded(
                                child: ListView.builder(
                                  controller: _chatScrollController,
                                  padding: const EdgeInsets.all(12),
                                  itemCount:
                                      _messages.length + (_isStreaming ? 1 : 0),
                                  itemBuilder: (context, index) {
                                    if (_isStreaming &&
                                        index == _messages.length) {
                                      return const ChatBubble(
                                        message: "Typing...",
                                        isUser: false,
                                      );
                                    }
                                    final msg = _messages[index];
                                    return ChatBubble(
                                      message: msg.text,
                                      isUser: msg.isUser,
                                    );
                                  },
                                ),
                              ),
                              const Divider(height: 1),
                              Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: _controller,
                                        decoration: const InputDecoration(
                                          hintText: 'Type your message...',
                                          border: OutlineInputBorder(),
                                        ),
                                        onSubmitted: (_) {
                                          _sendMessage();
                                          setState(() {
                                            _controller.clear();
                                          });
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    ElevatedButton(
                                      onPressed: _isStreaming
                                          ? null
                                          : () {
                                              _sendMessage();
                                              setState(() {
                                                _controller.clear();
                                              });
                                            },
                                      child: _isStreaming
                                          ? const SizedBox(
                                              width: 18,
                                              height: 18,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : const Text('Send'),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          )
                        : Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _controller,
                                    decoration: const InputDecoration(
                                      hintText: 'Enter your query...',
                                      border: OutlineInputBorder(),
                                    ),
                                    onSubmitted: (_) => _sendQuery(),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: _isLoadingStocks
                                      ? null
                                      : _sendQuery,
                                  child: _isLoadingStocks
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Text('Send'),
                                ),
                              ],
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ...existing code...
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
          title: const Text('Edit Table Columns'),
          content: SizedBox(
            width: 400,
            height: 400,
            child: ListView(
              children: allColumns.map((column) {
                final isSelected = tempSelected.contains(column);
                return CheckboxListTile(
                  title: Text(column),
                  value: isSelected,
                  onChanged: (checked) {
                    if (checked == true) {
                      if (tempSelected.length < allColumns.length) {
                        tempSelected.add(column);
                      }
                    } else {
                      tempSelected.remove(column);
                    }
                    (context as Element).markNeedsBuild();
                  },
                );
              }).toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  selectedColumns = allColumns
                      .where((col) => tempSelected.contains(col))
                      .toList();
                });
                Navigator.pop(context);
              },
              child: const Text('Apply'),
            ),
          ],
        );
      },
    );
  }
}
