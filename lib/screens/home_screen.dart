import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/chat_card.dart';
import '../widgets/stock_table_card.dart';
import '../widgets/profile_menu.dart';
import '../widgets/message_input.dart';
import '../widgets/stock_table.dart';
import '../models/chat_message.dart';
import '../models/stock_data.dart';
import 'saved_tables_screens.dart';
import '../provider/auth_provider.dart';
import '../services/chat_service.dart';
import '../services/screener_service.dart';
import '../constants/app_theme.dart';
import '../config.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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

  @override
  void initState() {
    super.initState();
    _messages.add(
      ChatMessage(text: "Hello, how can I help you?", isUser: false),
    );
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
    _controller.clear();
    _scrollToBottom();

    try {
      final authProvider = Provider.of<AuthProviderSignIn>(
        context,
        listen: false,
      );
      final token = authProvider.idToken;

      if (token == null || token.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No auth token found. Please log in.")),
        );
        setState(() => _isStreaming = false);
        return;
      }

      final chatService = ChatService(
        llmUrl: '$baseUrl/api/v1/llm/response',
        screenerUrl: '$baseUrl/api/v1/stocks/screen',
        token: token,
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
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Save Table'),
          content: TextField(
            controller: titleController,
            decoration: const InputDecoration(hintText: 'Enter table title'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final title = titleController.text.trim();
                if (title.isEmpty) return;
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
                  description: 'Saved table: $title',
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
    final isMobile = MediaQuery.of(context).size.width < 600;

    if (isMobile) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            ChatCard(
              messages: _messages,
              controller: _controller,
              chatScrollController: _chatScrollController,
              isStreaming: _isStreaming,
              onSend: _sendMessage,
            ),
            const SizedBox(height: AppSpacing.md),
            StockTableCard(
              currentTable: currentTable,
              selectedColumns: selectedColumns,
              isLoadingStocks: _isLoadingStocks,
              onEditColumns: _editColumns,
              onSaveTable: _saveTable,
            ),
          ],
        ),
      );
    }

    // Desktop layout with chat on right and stock table on left
    return Container(
      color: AppColors.darkBackground,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Column(
              children: [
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
            child: ChatCard(
              messages: _messages,
              controller: _controller,
              chatScrollController: _chatScrollController,
              isStreaming: _isStreaming,
              onSend: _sendMessage,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSavedTablesTab() {
    return Container(
      color: AppColors.darkBackground,
      child: SavedTablesScreen(),
    );
  }

  Widget _buildChatTab() {
    final isMobile = MediaQuery.of(context).size.width < 600;

    final chatList = ListView.builder(
      controller: _chatScrollController,
      padding: const EdgeInsets.all(12),
      itemCount: _messages.length + (_isStreaming ? 1 : 0),
      itemBuilder: (context, index) {
        if (_isStreaming && index == _messages.length) {
          return const ChatBubble(message: "Typing...", isUser: false);
        }
        final msg = _messages[index];
        return ChatBubble(message: msg.text, isUser: msg.isUser);
      },
    );

    if (isMobile) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.all(12.0),
                    child: Text(
                      "Chat",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  SizedBox(height: 300, child: chatList),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: RawKeyboardListener(
                      focusNode: FocusNode(),
                      onKey: (event) {
                        if (event.isKeyPressed(LogicalKeyboardKey.enter) &&
                            !event.isShiftPressed &&
                            event.runtimeType.toString() == 'RawKeyDownEvent') {
                          _sendMessage();
                        }
                      },
                      child: MessageInput(
                        controller: _controller,
                        onSend: _sendMessage,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildStockSection(),
          ],
        ),
      );
    }

    // Desktop / wide screen layout
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 3, child: _buildStockSection()),
          const SizedBox(width: 16),
          Expanded(
            flex: 2,
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.all(12.0),
                    child: Text(
                      "Chat",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(child: chatList),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: RawKeyboardListener(
                      focusNode: FocusNode(),
                      onKey: (event) {
                        if (event.isKeyPressed(LogicalKeyboardKey.enter) &&
                            !event.isShiftPressed &&
                            event.runtimeType.toString() == 'RawKeyDownEvent') {
                          _sendMessage();
                        }
                      },
                      child: MessageInput(
                        controller: _controller,
                        onSend: _sendMessage,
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

  Widget _buildQueryBuilderCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppBorderRadius.lg),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.borderColor)),
            ),
            child: const Row(
              children: [Text('Query Builder', style: AppTextStyles.heading3)],
            ),
          ),

          // Content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceColor,
                      borderRadius: BorderRadius.circular(AppBorderRadius.md),
                    ),
                    child: const Text(
                      'Market_Capitalization >500 AND\nPrice_to_Earning < Industry_PE AND\nChange_in_promoter_holding >= 0 AND\nChange_in_FII_holding +\nChange_in_DII_holding >= 0 AND\nPledged_percentage <= 5 AND\nPrice_to_Earning <= 25',
                      style: AppTextStyles.bodySmall,
                    ),
                  ),

                  const Spacer(),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        // Simulate query execution
                        _sendMessage();
                      },
                      child: const Text('Run Query'),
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

  Widget _buildChatPanel() {
    return Column(
      children: [
        // Header
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.borderColor)),
          ),
          child: Row(
            children: [
              const Text('Chat', style: AppTextStyles.heading3),
              const Spacer(),
            ],
          ),
        ),

        // Chat messages
        Expanded(
          child: ListView.builder(
            controller: _chatScrollController,
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: _messages.length + (_isStreaming ? 1 : 0),
            itemBuilder: (context, index) {
              if (_isStreaming && index == _messages.length) {
                return const ChatBubble(message: "Typing...", isUser: false);
              }
              final msg = _messages[index];
              return ChatBubble(message: msg.text, isUser: msg.isUser);
            },
          ),
        ),

        // Input area
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.borderColor)),
          ),
          child: MessageInput(controller: _controller, onSend: _sendMessage),
        ),
      ],
    );
  }

  /// Stock Table Section
  Widget _buildStockSection() {
    if (_isLoadingStocks) {
      return const Center(child: CircularProgressIndicator());
    }

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header with title and controls
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blueGrey[50],
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.table_chart, color: Colors.blueGrey[700]),
                const SizedBox(width: 8),
                Text(
                  'Stock Screener Results',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blueGrey[800],
                  ),
                ),
                const Spacer(),
                if (currentTable.isNotEmpty) ...[
                  Text(
                    '${currentTable.length} stocks • ${selectedColumns.length} columns',
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                  const SizedBox(width: 16),
                  OutlinedButton.icon(
                    onPressed: _editColumns,
                    icon: const Icon(Icons.view_column, size: 18),
                    label: const Text('Edit Columns'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.blueGrey[700],
                      side: BorderSide(color: Colors.blueGrey.shade300),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                ElevatedButton.icon(
                  onPressed: currentTable.isEmpty ? null : _saveTable,
                  icon: const Icon(Icons.save, size: 18),
                  label: const Text("Save"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueGrey[700],
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          // Content area
          Expanded(
            child: currentTable.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.analytics_outlined,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          "No stock data to display",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Ask a question in the chat to screen stocks",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  )
                : Container(
                    padding: const EdgeInsets.all(8),
                    child: StockTable(
                      stocks: currentTable,
                      selectedColumns: selectedColumns,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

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
                // Maintain order based on allColumns list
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
}
