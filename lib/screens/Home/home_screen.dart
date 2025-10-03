import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../constants/app_theme.dart';
import '../../config.dart';
import '../../models/chat_message.dart';
import '../../provider/auth_provider.dart';
import '../../services/chat_service.dart';
import '../../services/screener_service.dart';
import '../SignIn/google_signin_screen.dart';
import '../../widgets/main_layout.dart';
import '../../widgets/edit_columns_dialog.dart';
import '../../widgets/share_dialog.dart';
import 'home_screen_mobile.dart';
import 'widgets/chat_panel.dart';
import 'widgets/query_panel.dart';
import 'widgets/stock_table_area.dart';
import 'widgets/splitter_handler.dart';

class HomeScreen extends StatefulWidget {
  final String? initialQuery;
  final List<String>? initialColumns;
  final String? title;
  final String? description;
  final VoidCallback? onDelete;
  final VoidCallback? onBack;
  final VoidCallback? onEdit;
  final VoidCallback? onRequireLogin;
  final VoidCallback? onShare;

  const HomeScreen({
    super.key,
    this.initialQuery,
    this.initialColumns,
    this.title,
    this.description,
    this.onDelete,
    this.onBack,
    this.onEdit,
    this.onRequireLogin,
    this.onShare,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // --- constants / base state ---
  static const int _stocksPerPage = 14;
  static const kAlways = ['s_no', 'name'];
  static const String kStartingMessage =
      'You can try asking queries like:\n'
      '1) "Make a screen that spots multibaggers like warren buffet"\n'
      '2) "Compare tata motors vs reliance"\n'
      '3) "I want a screen that takes pe ratio, sales and operating profits into consideration and lists out the best stocks"';

  // desktop split
  double _chatPanelFraction = 0.38;

  // table state
  int _currentPage = 1;
  int _totalPages = 1;
  int _totalStocks = 0;
  bool _isLoadingStocks = false;
  List<Map<String, dynamic>> currentTable = [];

  // columns state
  List<String> selectedColumns = [...kAlways, 'ticker', 'current_price', 'market_capitalization', 'price_to_earning'];

  // sorting
  String? _sortColumn;
  bool _sortAscending = true;

  // chat state
  final _chatController = TextEditingController();
  final _chatScrollController = ScrollController();
  bool _isStreaming = false;
  bool _isChatMode = true;
  final List<ChatMessage> _messages = [];
  String threadId = '';

  // query state
  final _queryController = TextEditingController();
  String? lastScreenQuery;

  // ---------- lifecycle ----------
  @override
  void initState() {
    super.initState();
    _genThread();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  @override
  void dispose() {
    _chatController.dispose();
    _chatScrollController.dispose();
    super.dispose();
  }

  // ---------- bootstrap ----------
  Future<void> _bootstrap() async {
    final auth = context.read<AuthProviderSignIn>();
    if ((auth.idToken ?? '').isNotEmpty) {
      await auth.fetchUserInfoAndPreferredColumns(baseUrl: baseUrl);
    }

    // columns: initial > preferred > minimal
    if (widget.initialColumns?.isNotEmpty ?? false) {
      final filtered = widget.initialColumns!.where((c) => !kAlways.contains(c)).toList();
      selectedColumns = [...kAlways, ...filtered];
    } else if ((auth.preferredColumns ?? []).isNotEmpty) {
      final filtered = auth.preferredColumns!.where((c) => !kAlways.contains(c)).toList();
      selectedColumns = [...kAlways, ...filtered];
    } else {
      selectedColumns = [...kAlways];
    }

    // query: initial > cached
    if ((widget.initialQuery ?? '').isNotEmpty) {
      lastScreenQuery = widget.initialQuery!;
      _queryController.text = lastScreenQuery!;
    } else {
      final prefs = await SharedPreferences.getInstance();
      lastScreenQuery = prefs.getString('last_screen_query');
      _queryController.text = lastScreenQuery ?? '';
      _messages.add(ChatMessage(text: kStartingMessage, isUser: false));
    }

    // fetch first page if query
    final q = widget.initialQuery ?? lastScreenQuery;
    if ((q ?? '').isNotEmpty) {
      await _loadPage(1, q!);
    } else {
      setState(() {}); // render empty state
    }
  }

  // ---------- small helpers ----------
  void _genThread() => threadId = UniqueKey().toString();
  bool get _isLoggedIn => (context.read<AuthProviderSignIn>().idToken ?? '').isNotEmpty;

  void _showLoginPopup() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Login Required'),
        content: const Text('Please login to use this feature.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              if (widget.onRequireLogin != null) {
                widget.onRequireLogin!();
              } else {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => GoogleSignInScreen()));
              }
            },
            child: const Text('Go to Login'),
          ),
        ],
      ),
    );
  }

  void _snack(String msg, {Color? color}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color, behavior: SnackBarBehavior.floating),
    );
  }

  void _showShareDialog() {
    final slug = widget.title ?? '';
    final url = slug.isNotEmpty
        ? 'http://localhost:9000/#/screens/$slug'
        : 'http://localhost:9000/';
    showDialog(
      context: context,
      builder: (context) => ShareDialog(
        shareUrl: url,
        title: 'Share Screen',
      ),
    );
  }

  Future<void> _refreshCredits() async {
    await context.read<AuthProviderSignIn>().fetchUserInfoAndPreferredColumns(baseUrl: baseUrl);
    if (mounted) setState(() {});
  }

  void _goPaymentsTab() {
    final mainLayout = context.findAncestorWidgetOfExactType<MainLayout>();
    if (mainLayout?.onTabSelected != null) {
      mainLayout!.onTabSelected!(3);
      Future.delayed(const Duration(milliseconds: 500), _refreshCredits);
    }
  }

  // ---------- data ----------
  Future<void> _loadPage(int page, String query) async {
    setState(() => _isLoadingStocks = true);
    try {
      final svc = ScreenerService(
        screenerUrl: '$baseUrl/api/v1/stocks/screen',
        token: context.read<AuthProviderSignIn>().idToken ?? '',
      );
      final resp = await svc.fetchStockDataPaginated(query: query, page: page, limit: _stocksPerPage);
      final data = List<Map<String, dynamic>>.from(resp['data']);
      final total = resp['total'] ?? data.length;

      setState(() {
        currentTable = data;
        _totalStocks = total;
        _totalPages = (total / _stocksPerPage).ceil().clamp(1, 1 << 20);
        _currentPage = page;
      });
    } catch (e) {
      _snack('Error fetching stock data: $e', color: Colors.red);
    } finally {
      if (mounted) setState(() => _isLoadingStocks = false);
    }
  }

  Future<void> _fetchStocksForPage(int page) async {
    final q = widget.initialQuery ?? lastScreenQuery;
    if (q == null) return;
    await _loadPage(page, q);
  }

  // ---------- edit columns ----------
  void _editColumns() async {
    final editable = kAllColumns.where((c) => !kAlways.contains(c)).toList();
    await showDialog<void>(
      context: context,
      builder: (_) => EditColumnsDialog(
        allColumns: editable,
        selectedColumns: selectedColumns.where((c) => !kAlways.contains(c)).toList(),
        onApply: (newSel) => setState(() => selectedColumns = [...kAlways, ...newSel]),
      ),
    );
  }

  // ---------- sorting ----------
  void _sortTable(String key) {
    setState(() {
      if (_sortColumn == key) {
        _sortAscending = !_sortAscending;
      } else {
        _sortColumn = key;
        _sortAscending = true;
      }
      currentTable.sort((a, b) {
        final av = a[key], bv = b[key];
        if (av == null && bv == null) return 0;
        if (av == null) return _sortAscending ? -1 : 1;
        if (bv == null) return _sortAscending ? 1 : -1;
        final an = double.tryParse(av.toString());
        final bn = double.tryParse(bv.toString());
        final cmp = (an != null && bn != null)
            ? an.compareTo(bn)
            : av.toString().compareTo(bv.toString());
        return _sortAscending ? cmp : -cmp;
      });
    });
  }

  // ---------- save table ----------
  Future<void> _saveTable() async {
    if (currentTable.isEmpty || lastScreenQuery == null) return;

    final title = TextEditingController();
    final desc = TextEditingController();

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Save Table'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: title, decoration: const InputDecoration(hintText: 'Enter table name')),
            const SizedBox(height: 12),
            TextField(controller: desc, maxLines: 2, decoration: const InputDecoration(hintText: 'Enter description')),
          ],
        ),
        actions: [
          ElevatedButton(
            child: const Text('Save'),
            onPressed: () async {
              final t = title.text.trim();
              final d = desc.text.trim();
              if (t.isEmpty || d.isEmpty) return;

              Navigator.pop(context); // close input
              String msg;
              Color color;

              try {
                final auth = context.read<AuthProviderSignIn>();
                final token = auth.idToken;
                final uid = auth.uid ?? '';
                if ((token ?? '').isEmpty || uid.isEmpty) {
                  msg = 'No auth token or UID found. Please log in.';
                  color = Colors.red;
                } else {
                  final svc = ScreenerService(screenerUrl: baseUrl, token: token!);
                  final ok = await svc.saveTable(
                    title: t,
                    description: d,
                    screenQuery: lastScreenQuery!,
                    columns: selectedColumns.where((c) => c != 's_no').toList(),
                    uid: uid,
                    timestamp: DateTime.now().toIso8601String(),
                  );
                  msg = ok ? 'Table saved!' : 'Failed to save table.';
                  color = ok ? Colors.green : Colors.red;
                }
              } catch (e) {
                msg = 'Error saving table: $e';
                color = Colors.red;
              }

              if (!mounted) return;
              showDialog(
                context: context,
                barrierDismissible: true,
                builder: (_) {
                  Future.delayed(const Duration(seconds: 4), () {
                    if (Navigator.of(context).canPop()) Navigator.of(context).pop();
                  });
                  return AlertDialog(
                    backgroundColor: color == Colors.green ? Colors.green[700] : Colors.red[700],
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    content: Row(
                      children: [
                        Icon(color == Colors.green ? Icons.check_circle : Icons.error, color: Colors.white),
                        const SizedBox(width: 12),
                        Expanded(child: Text(msg, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                      ],
                    ),
                    actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK', style: TextStyle(color: Colors.white)))],
                  );
                },
              );
            },
          ),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ],
      ),
    );
  }

  // ---------- chat / llm ----------
  Future<Map<String, dynamic>> _sendToLLM(String prompt) async {
    final auth = context.read<AuthProviderSignIn>();

    if (auth.isTokenExpired) {
      await auth.signOut();
      _genThread();
      if (!mounted) return {};
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => GoogleSignInScreen()));
      return {};
    }

    final chat = ChatService(
      llmUrl: '$baseUrl/api/v1/llm/response',
      screenerUrl: '$baseUrl/api/v1/stocks/screen',
      token: auth.idToken ?? '',
    );

    int streamedLen = 0;
    final result = await chat.sendPromptStreamed(
      prompt,
      threadId: threadId,
      onStreamUpdate: (partial, _) {
        final add = partial.substring(streamedLen);
        if (add.isNotEmpty) {
          setState(() => _messages.add(ChatMessage(text: add, isUser: false)));
          streamedLen = partial.length;
          _scrollChatBottomSoon();
        }
      },
    );

    await _refreshCredits();
    return result;
  }

  Future<void> _handleScreenStockIfAny(Map<String, dynamic> res) async {
    try {
      if (res['action_type'] == 'screen_stock' && res['query'] != null) {
        final q = res['query'] as String;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('last_screen_query', q);
        setState(() {
          lastScreenQuery = q;
          _sortColumn = null;
          _sortAscending = true;
        });
        await _loadPage(1, q);
        if (mounted) _queryController.text = q;
      }
    } catch (e) {
      _snack('Error fetching stock data: $e', color: Colors.red);
    }
  }

  void _scrollChatBottomSoon() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_chatScrollController.hasClients) {
        _chatScrollController.animateTo(
          _chatScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    final userMsg = _chatController.text.trim();
    if (userMsg.isEmpty) return;

    final ctx = (lastScreenQuery?.isNotEmpty ?? false)
        ? 'The current query and corresponding stocks that’s being displayed is: $lastScreenQuery\nUser’s message: $userMsg'
        : 'User’s message: $userMsg';

    setState(() {
      _messages.add(ChatMessage(text: userMsg, isUser: true));
      _isStreaming = true;
      _chatController.clear();
    });
    _scrollChatBottomSoon();

    try {
      final res = await _sendToLLM(ctx);
      await _handleScreenStockIfAny(res);
    } catch (e) {
      if (_needsRecharge(e)) {
        if (!mounted) return;
        await showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Insufficient Credits'),
            content: const Text('You have insufficient credits and no premium access. Please recharge to continue.'),
            actions: [
              TextButton(onPressed: () { Navigator.pop(context); _goPaymentsTab(); }, child: const Text('Go to Payments')),
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ],
          ),
        );
      } else {
        setState(() => _messages.add(ChatMessage(text: 'Error: $e', isUser: false)));
      }
    } finally {
      if (mounted) setState(() => _isStreaming = false);
    }
  }

  bool _needsRecharge(Object e) {
    try {
      final s = e.toString();
      final m = RegExp(r'\{.*\}').firstMatch(s);
      if (m != null) {
        final j = jsonDecode(m.group(0)!);
        final d = j['detail'];
        if (d is Map && d['action_type'] == 'recharge_credits') return true;
      }
      return s.contains('action_type') && s.contains('recharge_credits');
    } catch (_) {
      return false;
    }
  }

  Future<void> _sendQuery() async {
    final text = _queryController.text.trim();
    if (text.isEmpty) return;

    setState(() => _isLoadingStocks = true);
    try {
      final res = await ChatService(
        llmUrl: '$baseUrl/api/v1/llm/response',
        screenerUrl: '$baseUrl/api/v1/stocks/screen',
        token: context.read<AuthProviderSignIn>().idToken ?? '',
      ).sendPromptStreamed(text, onStreamUpdate: (_, __) {});
      if (res['action_type'] == 'screen_stock') {
        await _handleScreenStockIfAny(res);
      } else {
        _snack('LLM did not return a valid screen_stock action.');
      }
    } catch (e) {
      _snack('Error fetching stock data: $e', color: Colors.red);
    } finally {
      if (mounted) setState(() => _isLoadingStocks = false);
    }
  }

  // ---------- UI ----------
  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    // regen thread when logging in
    final auth = context.watch<AuthProviderSignIn>();
    final isLoggedIn = (auth.idToken?.isNotEmpty ?? false);
  final isOwner = isLoggedIn && (auth.uid == widget.title);
    if ((auth.idToken?.isNotEmpty ?? false) && threadId.isEmpty) {
      _genThread();
    }

    if (isMobile) {
      return HomeScreenMobile(
        isLoggedIn: isLoggedIn,
    isOwner: isOwner,
        initialQuery: widget.initialQuery,
        initialColumns: selectedColumns,
        title: widget.title,
        description: widget.description,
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
          if (!_isLoggedIn) { _showLoginPopup(); return; }
          setState(() { _messages.add(ChatMessage(text: text, isUser: true)); _isStreaming = true; });
          try {
            final ctx = (lastScreenQuery?.isNotEmpty ?? false)
                ? 'The current query and corresponding stocks that’s being displayed is: $lastScreenQuery\nUser’s message: $text'
                : 'User’s message: $text';
            final res = await _sendToLLM(ctx);
            await _handleScreenStockIfAny(res);
          } finally {
            if (mounted) setState(() => _isStreaming = false);
          }
        },
        lastScreenQuery: lastScreenQuery,
      );
    }

    // desktop
     return Scaffold(
      backgroundColor: AppColors.blackBackground,
    appBar: (widget.title != null && widget.title!.isNotEmpty)
      ? AppBar(
              backgroundColor: AppColors.cardBackground,
              automaticallyImplyLeading: false,
              title: Row(
                children: [
                  if (!_isLoggedIn) ...[
                    // Notabear logo and name on the left
                    Image.asset(
                      'assets/Logo.png',
                      width: isMobile ? 44 : 56,
                      height: isMobile ? 44 : 56,
                    ),
                    SizedBox(width: isMobile ? 8 : AppSpacing.sm),
                    Text(
                      'Notabear',
                      style: isMobile
                          ? AppTextStyles.heading3.copyWith(
                              fontSize: 16,
                              color: AppColors.accent,
                            )
                          : AppTextStyles.heading2.copyWith(color: AppColors.accent),
                    ),
                    Expanded(
                      child: Text(
                        widget.title!,
                        style: AppTextStyles.heading2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ] else ...[
                    if (widget.onBack != null)
                      IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: widget.onBack),
                    Text(widget.title!, style: AppTextStyles.heading2),
                  ],
                ],
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.share, color: Colors.white),
                  tooltip: 'Share',
                  onPressed: widget.onShare ?? _showShareDialog,
                ),
                if (_isLoggedIn && widget.onEdit != null)
                  IconButton(icon: const Icon(Icons.edit, color: Colors.white70), tooltip: 'Edit Table', onPressed: widget.onEdit),
                if (_isLoggedIn && widget.onDelete != null)
                  IconButton(icon: const Icon(Icons.delete, color: Colors.red), tooltip: 'Delete Table', onPressed: widget.onDelete),
              ],
            )
          : null,
      body: LayoutBuilder(
        builder: (context, cons) {
          final totalW = cons.maxWidth;
          final leftFlex = ((1 - _chatPanelFraction) * 1000).toInt();
          final rightFlex = (_chatPanelFraction * 1000).toInt();

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // LEFT: Table + pagination
                Expanded(
                  flex: leftFlex,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if ((lastScreenQuery ?? '').isNotEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(color: AppColors.cardBackground, borderRadius: BorderRadius.circular(8)),
                          child: SelectableText('Query: $lastScreenQuery',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      Expanded(
                        child: StockTableArea(
                          currentTable: currentTable,
                          selectedColumns: selectedColumns,
                          allColumns: kAllColumns,
                          isLoadingStocks: _isLoadingStocks,
                          isLoggedIn: _isLoggedIn,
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
                        ),
                      ),
                    ],
                  ),
                ),

                // Splitter
                SplitterHandle(
                  onDragDelta: (dx) {
                    setState(() {
                      double f = _chatPanelFraction - dx / totalW;
                      _chatPanelFraction = f.clamp(0.32, 0.6);
                    });
                  },
                ),

                // RIGHT: Chat / Query
                Expanded(
                  flex: rightFlex,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Description card (if available)
                      if (widget.description != null && widget.description!.isNotEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: SelectableText(
                            'Description: ${widget.description}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      // Chat/Query panel
                      Expanded(
                        child: Card(
                          elevation: 4,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(_isChatMode ? 'Chat Assistant' : 'Query Execution',
                                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                                    if (_isLoggedIn)
                                      TextButton(
                                        onPressed: () => setState(() => _isChatMode = !_isChatMode),
                                        style: TextButton.styleFrom(foregroundColor: AppColors.accent),
                                        child: Text(_isChatMode ? 'Switch to Query' : 'Switch to Chat'),
                                      ),
                                  ],
                                ),
                              ),
                              const Divider(height: 1),
                              Expanded(
                                child: _isChatMode
                                    ? (_isLoggedIn
                                        ? ChatPanel(
                                            messages: _messages,
                                            isStreaming: _isStreaming,
                                            controller: _chatController,
                                            scrollController: _chatScrollController,
                                            onSend: (_) => _sendMessage(),
                                          )
                                        : _lockedChat())
                                    : QueryPanel(
                                        controller: _queryController,
                                        isLoading: _isLoadingStocks,
                                        onRun: () => _isLoggedIn ? _sendQuery() : _showLoginPopup(),
                                      ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _lockedChat() => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 32),
          const Icon(Icons.lock_outline, size: 48, color: Colors.grey),
          const SizedBox(height: 16),
          const Text('Login required to use AI.', style: TextStyle(fontSize: 18, color: Colors.white70)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              if (widget.onRequireLogin != null) {
                widget.onRequireLogin!();
              } else {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => GoogleSignInScreen()));
              }
            },
            child: const Text('Login to Continue'),
          ),
        ],
      );
}
