import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/stock_table_card.dart';
import '../models/chat_message.dart';
import '../models/stock_data.dart';
import '../provider/auth_provider.dart';
import '../services/chat_service.dart';
import '../services/screener_service.dart';
import '../constants/app_theme.dart';
import '../config.dart';
import '../screens/google_signin_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/edit_columns_dialog.dart';
import 'home_screen_mobile.dart';
import '../screens/payments_screen.dart';
import '../widgets/main_layout.dart';

class HomeScreen extends StatefulWidget {
  final String? initialQuery;
  final List<String>? initialColumns;
  final String? title;
  final VoidCallback? onDelete;
  final VoidCallback? onBack;
  final VoidCallback? onEdit;
  const HomeScreen({
    super.key,
    this.initialQuery,
    this.initialColumns,
    this.title,
    this.onDelete,
    this.onBack,
    this.onEdit,
  });
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isHandleActive = false;
  // For resizable chatbox
  double _chatPanelFraction = 0.38; // default fraction of width for chat
  // double _minChatFraction = 0.22;
  // double _maxChatFraction = 0.6;
  static const String kStartingMessage =
      'You can try asking queries like:\n'
      '1) "Make a screen that spots multibaggers like warren buffet"\n'
      '2) "Compare tata motors vs reliance"\n'
      '3) "I want a screen that takes pe ratio, sales and operating profits into consideration and lists out the best stocks"';
  // Helper to refresh credits from backend (login API)
  Future<void> refreshCredits() async {
    final authProvider = Provider.of<AuthProviderSignIn>(
      context,
      listen: false,
    );
    await authProvider.fetchUserInfoAndPreferredColumns(baseUrl: baseUrl);
    setState(() {}); // To trigger UI update if needed
  }

  // Callback to change tab in MainLayout
  void _navigateToPaymentsTab() {
    // Find ancestor MainLayout and call its onTabSelected if available
    final mainLayout = context.findAncestorWidgetOfExactType<MainLayout>();
    if (mainLayout != null && mainLayout.onTabSelected != null) {
      mainLayout.onTabSelected!(2); // Payments tab index
      // Listen for when user returns from Payments tab and refresh credits
      Future.delayed(const Duration(milliseconds: 500), () async {
        // Optionally, you can use a more robust navigation observer or callback
        await refreshCredits();
      });
    }
  }

  // Generate a new ThreadID using UUID
  void _generateThreadId() {
    threadId = UniqueKey().toString();
  }

  final int _stocksPerPage = 14;

  // Pagination state
  int _currentPage = 1;
  int _totalPages = 1;
  int _totalStocks = 0;

  // Smart pagination builder
  List<Widget> _buildSmartPagination() {
    List<Widget> widgets = [];
    int total = _totalPages;
    int current = _currentPage;
    void addPage(int page) {
      widgets.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: page == current
                  ? AppColors.accent
                  : AppColors.cardBackground,
              foregroundColor: page == current
                  ? Colors.white
                  : AppColors.textPrimary,
              minimumSize: const Size(36, 36),
            ),
            onPressed: !_isLoadingStocks && page != current
                ? () => _fetchStocksForPage(page)
                : null,
            child: Text('$page'),
          ),
        ),
      );
    }

    if (total <= 7) {
      for (int i = 1; i <= total; i++) addPage(i);
    } else {
      addPage(1);
      if (current > 4) {
        widgets.add(
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Text('...', style: TextStyle(color: Colors.white70)),
          ),
        );
      }
      int start = current - 2;
      int end = current + 2;
      if (start < 2) start = 2;
      if (end > total - 1) end = total - 1;
      for (int i = start; i <= end; i++) addPage(i);
      if (current < total - 3) {
        widgets.add(
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Text('...', style: TextStyle(color: Colors.white70)),
          ),
        );
      }
      addPage(total);
    }
    return widgets;
  }

  // Fetch stocks for a specific page
  // Restore stubs for widget tree
  // Remove static const List<String> ALL_COLUMNS from here

  // Use backend keys for selectedColumns
  // Always present columns
  static const List<String> alwaysColumns = ['s_no', 'name'];
  List<String> selectedColumns = [
    ...alwaysColumns,
    'ticker',
    'current_price',
    'market_capitalization',
    'price_to_earning',
  ];

  // Edit Columns dialog: never repeat columns, always rebuild dialogColumns from selection
  void _editColumns() async {
    // Remove alwaysColumns from edit options
    final editableColumns = kAllColumns
        .where((col) => !alwaysColumns.contains(col))
        .toList();
    await showDialog<void>(
      context: context,
      builder: (context) => EditColumnsDialog(
        allColumns: editableColumns,
        selectedColumns: selectedColumns
            .where((col) => !alwaysColumns.contains(col))
            .toList(),
        onApply: (newSelected) {
          setState(() {
            selectedColumns = [...alwaysColumns, ...newSelected];
          });
        },
      ),
    );
  }

  void _sendQuery() async {
    final text = _queryController.text.trim();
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
      // Credits are now managed by Provider and updated only on login or explicit refresh
      final chatService = ChatService(
        llmUrl: '$baseUrl/api/v1/llm/response',
        screenerUrl: '$baseUrl/api/v1/stocks/screen',
        token: token!,
      );
      final Map<String, dynamic> streamResult = await chatService
          .sendPromptStreamed(
            text,
            onStreamUpdate: (partialMessage, isNewMessage) async {},
          );
      if (streamResult['action_type'] == 'screen_stock') {
        final String llmQuery = streamResult['query'];
        lastScreenQuery = llmQuery;
        _queryController.text = llmQuery;
        // Persist lastScreenQuery
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('last_screen_query', llmQuery);
        final screenerService = ScreenerService(
          screenerUrl: '$baseUrl/api/v1/stocks/screen',
          token: token,
        );
        final response = await screenerService.fetchStockDataPaginated(
          query: llmQuery,
          page: 1,
          limit: _stocksPerPage,
        );
        setState(() {
          currentTable = List<Map<String, dynamic>>.from(response['data']);
          _totalStocks = response['total'] ?? currentTable.length;
          _totalPages = (_totalStocks / _stocksPerPage).ceil();
          _currentPage = 1;
          // Reset sorting after every query
          _sortColumn = null;
          _sortAscending = true;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('LLM did not return a valid screen_stock action.'),
          ),
        );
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

  // Sort table by column
  void _sortTable(String columnKey) {
    setState(() {
      if (_sortColumn == columnKey) {
        _sortAscending = !_sortAscending;
      } else {
        _sortColumn = columnKey;
        _sortAscending = true;
      }

      currentTable.sort((a, b) {
        var aValue = a[columnKey];
        var bValue = b[columnKey];

        // Handle null values
        if (aValue == null && bValue == null) return 0;
        if (aValue == null) return _sortAscending ? -1 : 1;
        if (bValue == null) return _sortAscending ? 1 : -1;

        // Convert to comparable values
        double? aNum = double.tryParse(aValue.toString());
        double? bNum = double.tryParse(bValue.toString());

        int comparison;
        if (aNum != null && bNum != null) {
          // Numeric comparison
          comparison = aNum.compareTo(bNum);
        } else {
          // String comparison
          comparison = aValue.toString().compareTo(bValue.toString());
        }

        return _sortAscending ? comparison : -comparison;
      });
    });
  }

  final List<ChatMessage> _messages = [];
  final TextEditingController _chatController = TextEditingController();
  final TextEditingController _queryController = TextEditingController();
  final ScrollController _chatScrollController = ScrollController();

  List<List<StockData>> savedTables = [];
  List<Map<String, dynamic>> currentTable = [];
  String? lastScreenQuery;

  bool _isStreaming = false;
  bool _isLoadingStocks = false;
  bool _isChatMode = true;

  // Sorting state
  String? _sortColumn;
  bool _sortAscending = true;

  // ThreadID for chat context
  String threadId = '';

  // Fetch stocks for a specific page
  Future<void> _fetchStocksForPage(int page) async {
    // Always use widget.initialQuery for saved table, else use lastScreenQuery
    final queryToUse = widget.initialQuery ?? lastScreenQuery;
    if (queryToUse == null) return;
    setState(() {
      _isLoadingStocks = true;
    });
    try {
      final authProvider = Provider.of<AuthProviderSignIn>(
        context,
        listen: false,
      );
      String? token = authProvider.idToken;
      final screenerService = ScreenerService(
        screenerUrl: '$baseUrl/api/v1/stocks/screen',
        token: token!,
      );
      final response = await screenerService.fetchStockDataPaginated(
        query: queryToUse,
        page: page,
        limit: _stocksPerPage,
      );
      setState(() {
        currentTable = List<Map<String, dynamic>>.from(response['data']);
        _totalStocks = response['total'] ?? currentTable.length;
        _totalPages = (_totalStocks / _stocksPerPage).ceil();
        _currentPage = page;
      });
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

  @override
  void initState() {
    super.initState();
    _generateThreadId();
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
      // Only call login API ONCE on page load
      await authProvider.fetchUserInfoAndPreferredColumns(baseUrl: baseUrl);

      // Set up columns from provider or widget.initialColumns
      List<String>? preferredColumns = authProvider.preferredColumns;
      if (widget.initialColumns != null && widget.initialColumns!.isNotEmpty) {
        final filtered = widget.initialColumns!
            .where((col) => !alwaysColumns.contains(col))
            .toList();
        selectedColumns = [...alwaysColumns, ...filtered];
      } else if (preferredColumns != null && preferredColumns.isNotEmpty) {
        final filtered = preferredColumns
            .where((col) => !alwaysColumns.contains(col))
            .toList();
        selectedColumns = [...alwaysColumns, ...filtered];
      } else {
        selectedColumns = [...alwaysColumns];
      }

      // Set up query from widget.initialQuery or shared preferences
      if (widget.initialQuery != null) {
        lastScreenQuery = widget.initialQuery!;
        _queryController.text = lastScreenQuery ?? '';
      } else {
        final prefs = await SharedPreferences.getInstance();
        final cachedQuery = prefs.getString('last_screen_query');
        lastScreenQuery = cachedQuery;
        _queryController.text = lastScreenQuery ?? '';
        _messages.add(ChatMessage(text: kStartingMessage, isUser: false));
      }

      // Fetch data for table if query is available
      final queryToFetch = widget.initialQuery ?? lastScreenQuery;
      if (queryToFetch != null && queryToFetch.isNotEmpty) {
        setState(() => _isLoadingStocks = true);
        final token = authProvider.idToken;
        if (token != null && token.isNotEmpty) {
          final screenerService = ScreenerService(
            screenerUrl: '$baseUrl/api/v1/stocks/screen',
            token: token,
          );
          try {
            final response = await screenerService.fetchStockDataPaginated(
              query: queryToFetch,
              page: _currentPage,
              limit: _stocksPerPage,
            );
            setState(() {
              currentTable = List<Map<String, dynamic>>.from(response['data']);
              _totalStocks = response['total'] ?? currentTable.length;
              _totalPages = (_totalStocks / _stocksPerPage).ceil();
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
    _chatController.dispose();
    _queryController.dispose();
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
    final userMessage = _chatController.text.trim();
    if (userMessage.isEmpty) return;

    // Prepend context as requested
    String contextPrompt = '';
    if (lastScreenQuery != null && lastScreenQuery!.isNotEmpty) {
      contextPrompt =
          'The current query and corresponding stocks that’s being displayed is: '
          '${lastScreenQuery}\nUser’s message: $userMessage';
    } else {
      contextPrompt = 'User’s message: $userMessage';
    }

    setState(() {
      _messages.add(ChatMessage(text: userMessage, isUser: true));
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
        _generateThreadId();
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
            contextPrompt,
            onStreamUpdate: (partialMessage, isNewMessage) async {
              setState(() {
                final newChunk = partialMessage.substring(lastStreamedLength);
                if (newChunk.isNotEmpty) {
                  _messages.add(ChatMessage(text: newChunk, isUser: false));
                  lastStreamedLength = partialMessage.length;
                }
              });
              _scrollToBottom();
            },
            threadId: threadId,
          );

      // Refresh credits after chat action
      await authProvider.fetchUserInfoAndPreferredColumns(baseUrl: baseUrl);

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

          final response = await screenerService.fetchStockDataPaginated(
            query: query,
            page: 1,
            limit: _stocksPerPage,
          );
          setState(() {
            currentTable = List<Map<String, dynamic>>.from(response['data']);
            _totalStocks = response['total'] ?? currentTable.length;
            _totalPages = (_totalStocks / _stocksPerPage).ceil();
            _currentPage = 1;
            // Reset sorting after every chat
            _sortColumn = null;
            _sortAscending = true;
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
      bool showRechargeDialog = false;
      try {
        final errorStr = e.toString();
        final RegExp jsonRegExp = RegExp(r'\{.*\}');
        final match = jsonRegExp.firstMatch(errorStr);
        if (match != null) {
          final jsonString = match.group(0);
          if (jsonString != null) {
            final Map<String, dynamic> errorJson = jsonDecode(jsonString);
            if (errorJson.containsKey('detail') && errorJson['detail'] is Map) {
              final detail = errorJson['detail'];
              if (detail['action_type'] == 'recharge_credits') {
                showRechargeDialog = true;
              }
            }
          }
        }
        if (!showRechargeDialog &&
            errorStr.contains('action_type') &&
            errorStr.contains('recharge_credits')) {
          showRechargeDialog = true;
        }
      } catch (_) {}
      if (showRechargeDialog && mounted) {
        await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Insufficient Credits'),
            content: const Text(
              'You have insufficient credits and no premium access. Please recharge to continue.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _navigateToPaymentsTab();
                },
                child: const Text('Go to Payments'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
            ],
          ),
        );
        setState(() {
          _isStreaming = false;
        });
        return;
      }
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

  /// Mobile version of send message (doesn't use text controller)
  void _sendMessageMobileWithThread(String text, String threadId) async {
    if (text.isEmpty) return;

    if (text.isEmpty) return;

    setState(() {
      _isStreaming = true;
    });

    try {
      final authProvider = Provider.of<AuthProviderSignIn>(
        context,
        listen: false,
      );
      String? token = authProvider.idToken;

      // Check if token is expired and try to refresh
      if (authProvider.isTokenExpired) {
        await authProvider.signOut();
        setState(() {
          _messages.add(
            ChatMessage(
              text: 'There was a temporary issue: retry',
              isUser: false,
              isError: true,
              canRetry: true,
              originalQuery: text,
            ),
          );
          _isStreaming = false;
        });
        return;
      }

      // If you want to handle a screen_stock action, you need to pass the result from your API call here.
      // Example:
      // final streamResult = await someApiCall();
      // if (streamResult['action_type'] == 'screen_stock') { ... }
      // For now, this block is left intentionally blank as streamResult is undefined in this context.
    } catch (e) {
      bool showRechargeDialog = false;
      // Try to parse error as JSON and check for action_type
      try {
        final errorStr = e.toString();
        // Try to extract JSON from error string
        final RegExp jsonRegExp = RegExp(r'\{.*\}');
        final match = jsonRegExp.firstMatch(errorStr);
        if (match != null) {
          final jsonString = match.group(0);
          if (jsonString != null) {
            final Map<String, dynamic> errorJson = jsonDecode(jsonString);
            if (errorJson.containsKey('detail') && errorJson['detail'] is Map) {
              final detail = errorJson['detail'];
              if (detail['action_type'] == 'recharge_credits') {
                showRechargeDialog = true;
              }
            }
          }
        }
        // Fallback: string search
        if (!showRechargeDialog &&
            errorStr.contains('action_type') &&
            errorStr.contains('recharge_credits')) {
          showRechargeDialog = true;
        }
      } catch (_) {}
      if (showRechargeDialog) {
        if (mounted) {
          print('DEBUG: Showing insufficient credits dialog');
          await showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Insufficient Credits'),
              content: const Text(
                'You have insufficient credits and no premium access. Please recharge to continue.',
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => MainLayout(child: PaymentsScreen()),
                      ),
                    );
                  },
                  child: const Text('Go to Payments'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
              ],
            ),
          );
          setState(() {
            _isStreaming = false;
          });
        }
        return;
      } else {
        if (mounted) {
          setState(() {
            _messages.add(ChatMessage(text: "Error: $e", isUser: false));
          });
        }
      }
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
            ElevatedButton(
              onPressed: () async {
                final title = titleController.text.trim();
                final desc = descController.text.trim();
                if (title.isEmpty || desc.isEmpty) return;
                try {
                  final authProvider = Provider.of<AuthProviderSignIn>(
                    context,
                    listen: false,
                  );
                  final token = authProvider.idToken;
                  final uid = authProvider.uid ?? '';
                  String snackMsg = '';
                  Color snackColor = Colors.green;
                  if (token == null || token.isEmpty || uid.isEmpty) {
                    snackMsg = "No auth token or UID found. Please log in.";
                    snackColor = Colors.red;
                  } else {
                    final screenerService = ScreenerService(
                      screenerUrl: baseUrl,
                      token: token,
                    );
                    final timestamp_curr = DateTime.now().toIso8601String();
                    try {
                      final success = await screenerService.saveTable(
                        title: title,
                        description: desc,
                        screenQuery: lastScreenQuery!,
                        columns: selectedColumns
                            .where((col) => col != 's_no')
                            .toList(),
                        uid: uid,
                        timestamp: timestamp_curr,
                      );
                      if (success) {
                        snackMsg = 'Table saved!';
                        snackColor = Colors.green;
                      } else {
                        snackMsg = 'Failed to save table.';
                        snackColor = Colors.red;
                      }
                    } catch (e) {
                      String errorMsg = e.toString();
                      String reason = '';
                      // Try to extract a user-friendly reason from backend error JSON
                      final jsonRegExp = RegExp(r'\{.*\}');
                      final match = jsonRegExp.firstMatch(errorMsg);
                      if (match != null) {
                        try {
                          final Map<String, dynamic> errorJson = jsonDecode(
                            match.group(0)!,
                          );
                          if (errorJson.containsKey('detail')) {
                            final detail = errorJson['detail'];
                            if (detail is String) {
                              reason = detail;
                            } else if (detail is Map && detail['msg'] != null) {
                              reason = detail['msg'].toString();
                            }
                          } else if (errorJson.containsKey('message')) {
                            reason = errorJson['message'].toString();
                          }
                        } catch (_) {}
                      }
                      if (reason.isNotEmpty) {
                        snackMsg = "Failed to save table: $reason";
                        snackColor = Colors.red;
                      } else if (errorMsg.contains('409')) {
                        snackMsg = "Failed to save table: $errorMsg";
                        snackColor = Colors.red;
                      } else {
                        snackMsg = "Error saving table: $errorMsg";
                        snackColor = Colors.red;
                      }
                    }
                  }
                  Navigator.of(context).pop(); // Close the save dialog
                  // Show confirmation dialog that auto-dismisses
                  bool dialogClosed = false;
                  showDialog(
                    context: context,
                    barrierDismissible: true,
                    builder: (context) {
                      Future.delayed(const Duration(seconds: 4), () {
                        if (!dialogClosed && Navigator.of(context).canPop()) {
                          dialogClosed = true;
                          Navigator.of(context).pop();
                        }
                      });
                      return AlertDialog(
                        backgroundColor: snackColor == Colors.green
                            ? Colors.green[700]
                            : Colors.red[700],
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        content: Row(
                          children: [
                            Icon(
                              snackColor == Colors.green
                                  ? Icons.check_circle
                                  : Icons.error,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                snackMsg,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        actions: [
                          TextButton(
                            onPressed: () {
                              if (!dialogClosed) {
                                dialogClosed = true;
                                Navigator.of(context).pop();
                              }
                            },
                            child: const Text(
                              'OK',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                } catch (e) {
                  Navigator.of(context).pop(); // Close the save dialog
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        "Error saving table: $e",
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      backgroundColor: Colors.red,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      margin: const EdgeInsets.all(16),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
              },
              child: const Text('Save'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    return Consumer<AuthProviderSignIn>(
      builder: (context, authProvider, _) {
        // Regenerate threadId on login
        if ((authProvider.idToken?.isNotEmpty ?? false) && threadId.isEmpty) {
          _generateThreadId();
        }
        // Removed unused variables: credits, premiumText, creditsDisplay, isPremiumActive, premiumExpiry
        if (isMobile) {
          return HomeScreenMobile(
            initialQuery: widget.initialQuery,
            initialColumns: selectedColumns,
            title: widget.title,
            onDelete: widget.onDelete,
            onBack: widget.onBack,
            currentTable: currentTable,
            isLoadingStocks: _isLoadingStocks,
            stocksPerPage: _stocksPerPage,
            currentPage: _currentPage,
            totalStocks: _totalStocks,
            totalPages: _totalPages,
            onPageChange: _fetchStocksForPage,
            onEditColumns: _editColumns,
            onSaveTable: _saveTable,
            onSort: _sortTable,
            sortColumn: _sortColumn,
            sortAscending: _sortAscending,
            messages: _messages,
            isStreaming: _isStreaming,
            onSendMessage: (text, threadId) async {
              // Prepend context for mobile chat as well
              String contextPrompt = '';
              if (lastScreenQuery != null && lastScreenQuery!.isNotEmpty) {
                contextPrompt =
                    'The current query and corresponding stocks that’s being displayed is: '
                    '${lastScreenQuery}\nUser’s message: $text';
              } else {
                contextPrompt = 'User’s message: $text';
              }
              setState(() {
                _messages.add(ChatMessage(text: text, isUser: true));
                _isStreaming = true;
              });
              StringBuffer streamed = StringBuffer();
              bool gotPartial = false;
              try {
                final response =
                    await ChatService(
                      llmUrl: '$baseUrl/api/v1/llm/response',
                      screenerUrl: '$baseUrl/api/v1/stocks/screen',
                      token:
                          Provider.of<AuthProviderSignIn>(
                            context,
                            listen: false,
                          ).idToken ??
                          '',
                    ).sendPromptStreamed(
                      contextPrompt,
                      onStreamUpdate: (partial, isNew) {
                        setState(() {
                          gotPartial = true;
                          streamed.write(partial);
                          _messages.removeWhere(
                            (msg) => msg.text == "Typing..." && !msg.isUser,
                          );
                          if (_messages.isNotEmpty &&
                              !_messages.last.isUser &&
                              !_messages.last.isError) {
                            _messages[_messages.length - 1] = ChatMessage(
                              text: partial,
                              isUser: false,
                            );
                          } else {
                            _messages.add(
                              ChatMessage(text: partial, isUser: false),
                            );
                          }
                        });
                      },
                      threadId: threadId,
                    );
                setState(() {
                  _isStreaming = false;
                  _messages.removeWhere(
                    (msg) => msg.text == "Typing..." && !msg.isUser,
                  );
                  if (!gotPartial) {
                    _messages.add(
                      ChatMessage(
                        text: response["response"] ?? "(No response)",
                        isUser: false,
                      ),
                    );
                  }
                });
                // Handle screen_stock action type for mobile
                if (response['action_type'] == 'screen_stock' &&
                    response['query'] != null) {
                  final String llmQuery = response['query'];
                  setState(() => _isLoadingStocks = true);
                  final screenerService = ScreenerService(
                    screenerUrl: '$baseUrl/api/v1/stocks/screen',
                    token:
                        Provider.of<AuthProviderSignIn>(
                          context,
                          listen: false,
                        ).idToken ??
                        '',
                  );
                  final stockResponse = await screenerService
                      .fetchStockDataPaginated(
                        query: llmQuery,
                        page: 1,
                        limit: _stocksPerPage,
                      );
                  setState(() {
                    currentTable = List<Map<String, dynamic>>.from(
                      stockResponse['data'],
                    );
                    _totalStocks =
                        stockResponse['total'] ?? currentTable.length;
                    _totalPages = (_totalStocks / _stocksPerPage).ceil();
                    _currentPage = 1;
                    lastScreenQuery = llmQuery;
                    _isLoadingStocks = false;
                    _queryController.text = llmQuery;
                    // Reset sorting after every chat/query
                    _sortColumn = null;
                    _sortAscending = true;
                  });
                }
              } catch (e) {
                setState(() {
                  _isStreaming = false;
                  _messages.removeWhere(
                    (msg) => msg.text == "Typing..." && !msg.isUser,
                  );
                  _messages.add(
                    ChatMessage(
                      text: "There was a temporary issue: retry",
                      isUser: false,
                      isError: true,
                      canRetry: true,
                      originalQuery: text,
                    ),
                  );
                });
              }
            },
            lastScreenQuery: lastScreenQuery,
          );
        }
        // ...existing code...
        // Mobile chat handler with threadId

        return Scaffold(
          backgroundColor: AppColors.blackBackground,
          appBar: widget.title != null
              ? AppBar(
                  backgroundColor: AppColors.cardBackground,
                  automaticallyImplyLeading: false,
                  title: Row(
                    children: [
                      if (widget.onBack != null)
                        IconButton(
                          icon: const Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                          ),
                          onPressed: widget.onBack,
                        ),
                      Text(widget.title!, style: AppTextStyles.heading2),
                    ],
                  ),
                  actions: [
                    if (widget.onEdit != null)
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.white70),
                        tooltip: 'Edit Table',
                        onPressed: widget.onEdit,
                      ),
                    if (widget.onDelete != null)
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        tooltip: 'Delete Table',
                        onPressed: widget.onDelete,
                      ),
                  ],
                )
              : null,
          body: _buildExploreTab(),
        );
      },
    );
  }

  Widget _buildExploreTab() {
    // Desktop layout
    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;
        return Container(
          color: AppColors.blackBackground,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: ((1 - _chatPanelFraction) * 1000).toInt(),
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
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: SelectableText(
                          'Query: ${lastScreenQuery!}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    Expanded(
                      child: Column(
                        children: [
                          Expanded(
                            child: StockTableCard(
                              currentTable: currentTable,
                              selectedColumns: selectedColumns,
                              allColumns:
                                  kAllColumns, // Pass all backend columns
                              isLoadingStocks: _isLoadingStocks,
                              onEditColumns: _editColumns,
                              onSaveTable: _saveTable,
                              stocksPerPage: _stocksPerPage,
                              currentPage: _currentPage,
                              onSort: _sortTable,
                              sortColumn: _sortColumn,
                              sortAscending: _sortAscending,
                            ),
                          ),
                          if (_totalPages > 1)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Row(
                                children: [
                                  // Pagination controls (centered)
                                  Expanded(
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.chevron_left),
                                          onPressed:
                                              _currentPage > 1 &&
                                                  !_isLoadingStocks
                                              ? () => _fetchStocksForPage(
                                                  _currentPage - 1,
                                                )
                                              : null,
                                        ),
                                        ..._buildSmartPagination(),
                                        IconButton(
                                          icon: const Icon(Icons.chevron_right),
                                          onPressed:
                                              _currentPage < _totalPages &&
                                                  !_isLoadingStocks
                                              ? () => _fetchStocksForPage(
                                                  _currentPage + 1,
                                                )
                                              : null,
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Total stocks (right aligned)
                                  Text(
                                    'Total stocks: $_totalStocks',
                                    style: const TextStyle(
                                      color: Colors.white38,
                                      fontWeight: FontWeight.w400,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Drag handle
              GestureDetector(
                behavior: HitTestBehavior.translucent,
                onHorizontalDragUpdate: (details) {
                  setState(() {
                    double newFraction =
                        _chatPanelFraction - details.delta.dx / totalWidth;
                    if (newFraction < 0.32) newFraction = 0.32;
                    if (newFraction > 0.6) newFraction = 0.6;
                    _chatPanelFraction = newFraction;
                  });
                },
                onHorizontalDragStart: (_) {
                  setState(() {
                    _isHandleActive = true;
                  });
                },
                onHorizontalDragEnd: (_) {
                  setState(() {
                    _isHandleActive = false;
                  });
                },
                child: MouseRegion(
                  cursor: SystemMouseCursors.resizeLeftRight,
                  child: Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 12,
                    ),
                    width: 4,
                    height: double.infinity,
                    decoration: BoxDecoration(
                      color: _isHandleActive
                          ? AppColors.accent
                          : Colors.grey[700],
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.12),
                          blurRadius: 2,
                          offset: const Offset(0, 0),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: (_chatPanelFraction * 1000).toInt(),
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
                              _isChatMode
                                  ? 'Chat Assistant'
                                  : 'Query Execution',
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
                                _isChatMode
                                    ? 'Switch to Query'
                                    : 'Switch to Chat',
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
                                  // Starting message for chat
                                  if (_messages.isEmpty && !_isStreaming)
                                    Padding(
                                      padding: const EdgeInsets.all(16.0),
                                      child: Card(
                                        color: AppColors.chatBubbleBackground,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.all(16.0),
                                          child: Text(
                                            kStartingMessage,
                                            style: const TextStyle(
                                              color: Colors.black,
                                              fontSize: 15,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  Expanded(
                                    child: ListView.builder(
                                      controller: _chatScrollController,
                                      padding: const EdgeInsets.all(12),
                                      itemCount:
                                          _messages.length +
                                          (_isStreaming ? 1 : 0),
                                      itemBuilder: (context, index) {
                                        if (_isStreaming &&
                                            index == _messages.length) {
                                          return ChatBubble(
                                            message: ChatMessage(
                                              text: "Typing...",
                                              isUser: false,
                                            ),
                                          );
                                        }
                                        final msg = _messages[index];
                                        return ChatBubble(
                                          message: msg,
                                          onRetry: (query) {
                                            _chatController.text = query;
                                            _sendMessage();
                                          },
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
                                          child: KeyboardListener(
                                            focusNode: FocusNode(),
                                            onKeyEvent: (KeyEvent event) {
                                              if (event is KeyDownEvent &&
                                                  event.logicalKey ==
                                                      LogicalKeyboardKey
                                                          .enter &&
                                                  !HardwareKeyboard
                                                      .instance
                                                      .isShiftPressed) {
                                                _sendMessage();
                                                setState(() {
                                                  _chatController.clear();
                                                });
                                              }
                                            },
                                            child: TextField(
                                              controller: _chatController,
                                              maxLines: null,
                                              minLines: 1,
                                              keyboardType:
                                                  TextInputType.multiline,
                                              textInputAction:
                                                  TextInputAction.newline,
                                              decoration: const InputDecoration(
                                                hintText:
                                                    'Type your message...',
                                                border: OutlineInputBorder(),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        ElevatedButton(
                                          onPressed: _isStreaming
                                              ? null
                                              : () {
                                                  _sendMessage();
                                                  setState(() {
                                                    _chatController.clear();
                                                  });
                                                },
                                          child: _isStreaming
                                              ? const SizedBox(
                                                  width: 18,
                                                  height: 18,
                                                  child:
                                                      CircularProgressIndicator(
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
                                      child: KeyboardListener(
                                        focusNode: FocusNode(),
                                        onKeyEvent: (KeyEvent event) {
                                          if (event is KeyDownEvent &&
                                              event.logicalKey ==
                                                  LogicalKeyboardKey.enter &&
                                              !HardwareKeyboard
                                                  .instance
                                                  .isShiftPressed) {
                                            _sendQuery();
                                          }
                                        },
                                        child: TextField(
                                          controller: _queryController,
                                          maxLines: null,
                                          minLines: 1,
                                          keyboardType: TextInputType.multiline,
                                          textInputAction:
                                              TextInputAction.newline,
                                          decoration: const InputDecoration(
                                            hintText: 'Enter your query...',
                                            border: OutlineInputBorder(),
                                          ),
                                        ),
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
      },
    );
  }
}
