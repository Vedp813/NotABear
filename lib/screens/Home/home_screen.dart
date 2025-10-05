import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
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
import '../../widgets/right_panel_controller.dart';
import '../../widgets/right_panel_controller.dart' as rpc;
import 'package:flutter/widgets.dart';
import 'widgets/filter_panel.dart';
import 'widgets/add_filter_dialog.dart';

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

class _HomeScreenState extends State<HomeScreen> with RouteAware {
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
  final List<ChatMessage> _messages = [];
  String threadId = '';

  // query state
  final _queryController = TextEditingController();
  String? lastScreenQuery;
  String? _baseQueryWithoutFilters;

  // active filters: column -> { 'min': double?, 'max': double? }
  Map<String, Map<String, double?>> _activeFilters = {};
  int _filtersVersion = 0;

  // ---------- lifecycle ----------
  @override
  void initState() {
    super.initState();
    _genThread();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // subscribe to route changes so we can detect when Home comes back into view
    rpc.routeObserver.subscribe(this, ModalRoute.of(context)!);
  }

  @override
  void dispose() {
    _chatController.dispose();
    _chatScrollController.dispose();
    // unsubscribe route observer
    rpc.routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    // Called when a top route has been popped and this route shows again.
    // Reset right panel to chat by default per UX requirement.
    rightPanelNotifier.value = RightPanelMode.chat;
    super.setState(() {});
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
      // NOTE: Do not auto-populate default filters here. Previously we
      // injected a few sensible defaults when the table first loaded which
      // caused unexpected filters to appear when the user only expected a
      // single filter change. Keep the panel empty unless the user explicitly
      // adds filters or a saved screen provides them.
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

  // parse market cap strings (server may send raw numbers or formatted strings)
  double _parseMarketCap(dynamic v) {
    if (v == null) return 0.0;
    if (v is num) return v.toDouble();
    final s = v.toString();
    // try stripping currency and units
    final cleaned = s.replaceAll(RegExp(r'[^0-9\.]'), '');
    return double.tryParse(cleaned) ?? 0.0;
  }

  // Generic numeric parser for other numeric columns.
  double _parseNumber(dynamic v) {
    if (v == null) return double.nan;
    if (v is num) return v.toDouble();
    final s = v.toString();
    final cleaned = s.replaceAll(RegExp(r'[^0-9\.-]'), '');
    return double.tryParse(cleaned) ?? double.nan;
  }

  bool _isNumericValue(dynamic v) {
    if (v == null) return false;
    if (v is num) return true;
    final s = v.toString();
    // consider as numeric if parsing after removing commas and spaces succeeds
    final cleaned = s.replaceAll(RegExp(r'[ ,]'), '');
    return double.tryParse(cleaned) != null;
  }

  // Turn the active filters map into a short human-readable suffix that can
  // be appended to the query so users can save the filtered state.
  String _filtersToSuffix(Map<String, Map<String, double?>> filters) {
    // Build a logical expression from the filters, e.g.
    // price_to_earning < 15 and return_on_equity > 15 and dividend_yield > 2
    if (filters.isEmpty) return '';
    final parts = <String>[];
    for (final e in filters.entries) {
      final key = e.key;
      final min = e.value['min'];
      final max = e.value['max'];
      if (min != null && max != null) {
        parts.add('($key >= ${_formatNum(min)} and $key <= ${_formatNum(max)})');
      } else if (min != null) {
        parts.add('$key > ${_formatNum(min)}');
      } else if (max != null) {
        parts.add('$key < ${_formatNum(max)}');
      }
    }
    return parts.join(' and ');
  }

  String _formatNum(double v) => (v % 1 == 0) ? v.toInt().toString() : v.toString();

  String _stripFilterSuffix(String s) {
    // previously we used ' | ' as a separator; strip that if present
    if (s.contains(' | ')) return s.split(' | ').first.trim();
    // if there's a ' and ' with comparison operators, attempt to remove
    // everything from the first comparison operator occurrence
    final idx = s.indexOf(RegExp(r'[<>]=')) >= 0 ? s.indexOf(RegExp(r'[<>]=')) : -1;
    if (idx > 0) return s.substring(0, idx).trim();
    // fallback: return original
    return s.trim();
  }

  // (duplicate helper removed)

  List<Map<String, dynamic>> get _displayTable {
    if (currentTable.isEmpty) return currentTable;

    // Build available ranges for any numeric columns discovered in the
    // current table. This dynamically detects numeric fields instead of
    // depending on a hard-coded list.
    final available = <String, Map<String, double>>{};
    if (currentTable.isNotEmpty) {
      // Candidate columns: prefer known kAllColumns order but include any keys
      final candidate = <String>{...kAllColumns, ...currentTable.first.keys.map((e) => e.toString())};
      final keys = candidate.where((k) => currentTable.any((r) => _isNumericValue(r[k]))).toList();
      for (var k in keys) {
        double min = double.infinity;
        double max = -double.infinity;
        for (var r in currentTable) {
          final v = _parseNumber(r[k]);
          if (v.isNaN) continue;
          if (v < min) min = v;
          if (v > max) max = v;
        }
        if (min == double.infinity || max == -double.infinity) continue;
        available[k] = {'min': min, 'max': max};
      }
    }

    // apply all active filters from _activeFilters
    return currentTable.where((row) {
      for (final entry in _activeFilters.entries) {
        final col = entry.key;
        final min = entry.value['min'];
        final max = entry.value['max'];
        // use a specialized parser for market cap (strings like "1.2T")
        // and a generic numeric parser for other numeric columns.
        final double v = (col == 'market_capitalization') ? _parseMarketCap(row[col]) : _parseNumber(row[col]);
        // If we can't parse the value for non-market-cap columns, treat it
        // as not matching the numeric filter.
        if (v.isNaN) return false;
        if (min != null && v < min) return false;
        if (max != null && v > max) return false;
      }
      return true;
    }).toList();
  }

  Map<String, Map<String, double>> get _availableRanges {
    final out = <String, Map<String, double>>{};
    if (currentTable.isEmpty) return out;
    final candidate = <String>{...kAllColumns, ...currentTable.first.keys.map((e) => e.toString())};
    final keys = candidate.where((k) => currentTable.any((r) => _isNumericValue(r[k]))).toList();
    for (var k in keys) {
      double min = double.infinity;
      double max = -double.infinity;
      for (var r in currentTable) {
        final v = _parseNumber(r[k]);
        if (v.isNaN) continue;
        if (v < min) min = v;
        if (v > max) max = v;
      }
      if (min == double.infinity || max == -double.infinity) continue;
      out[k] = {'min': min, 'max': max};
    }
    return out;
  }

  // ---------- edit columns ----------
  void _editColumns() async {
    final editable = kAllColumns.where((c) => !kAlways.contains(c)).toList();
    final result = await showDialog<List<String>>(
      context: context,
      builder: (_) => EditColumnsDialog(
        allColumns: editable,
        selectedColumns: selectedColumns.where((c) => !kAlways.contains(c)).toList(),
        onApply: (newSel) => Navigator.of(context).pop(newSel),
      ),
    );
    if (result != null) setState(() => selectedColumns = [...kAlways, ...result]);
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
                currentTable: _displayTable,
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

                // RIGHT: Chat / Query (card with a separate vertical rail to its right)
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
                              ValueListenableBuilder<RightPanelMode>(
                                valueListenable: rightPanelNotifier,
                                builder: (context, mode, _) {
                                  final title = mode == RightPanelMode.chat
                                      ? 'Chat Assistant'
                                      : (mode == RightPanelMode.query ? 'Query Execution' : 'Filters');
                                  return Expanded(
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                                        if (mode == RightPanelMode.filter)
                                          Row(
                                            children: [
                                              TextButton(
                                                style: TextButton.styleFrom(foregroundColor: Colors.white70, padding: const EdgeInsets.symmetric(horizontal: 12)),
                                                onPressed: () {
                                                  // Reset active filters to sensible defaults and
                                                  // restore the original base query (without any
                                                  // appended filter expression).
                                                  setState(() {
                                                    final defaults = ['market_capitalization', 'price_to_earning', 'return_on_equity'];
                                                    final newFilters = <String, Map<String, double?>>{};
                                                    for (var k in defaults) {
                                                      final r = _availableRanges[k];
                                                      if (r != null) newFilters[k] = {'min': r['min'], 'max': r['max']};
                                                    }
                                                    if (newFilters.isNotEmpty) {
                                                      _activeFilters = newFilters;
                                                    } else {
                                                      _activeFilters.clear();
                                                    }
                                                    _filtersVersion++; // structural change: rebuild panel
                                                    // restore base query if present
                                                    if (_baseQueryWithoutFilters != null) {
                                                      lastScreenQuery = _baseQueryWithoutFilters;
                                                      _baseQueryWithoutFilters = null;
                                                    }
                                                    _queryController.text = lastScreenQuery ?? '';
                                                  });
                                                },
                                                child: const Text('Reset all'),
                                              ),
                                              const SizedBox(width: 8),
                                              ElevatedButton(
                                                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12)),
                                                onPressed: () async {
                                                  // Show AddFilter dialog from the header and merge results
                                                  final items = kAllColumns.where((c) => _availableRanges.containsKey(c)).toList();
                                                  final currentSelected = _activeFilters.keys.toList();
                                                  final result = await showDialog<List<String>>(
                                                    context: context,
                                                    builder: (_) => AddFilterDialog(allColumns: items, currentSelected: currentSelected, title: 'Add Filters'),
                                                  );
                                                  if (result != null && result.isNotEmpty) {
                                                    setState(() {
                                                      // Debug: log the dialog result order
                                                      if (kDebugMode) {
                                                        // ignore: avoid_print
                                                        print('AddFilterDialog result order: $result');
                                                      }
                                                      // Build a new filters map ordered by the dialog result
                                                      final newFilters = <String, Map<String, double?>>{};
                                                      // First, insert keys in the order returned by the dialog
                                                      for (var k in result) {
                                                        if (_activeFilters.containsKey(k)) {
                                                          newFilters[k] = _activeFilters[k]!;
                                                        } else {
                                                          final r = _availableRanges[k];
                                                          newFilters[k] = {'min': r?['min'], 'max': r?['max']};
                                                        }
                                                      }
                                                      // Then append any existing filters that weren't selected in the dialog
                                                      for (var k in _activeFilters.keys) {
                                                        if (!newFilters.containsKey(k)) {
                                                          newFilters[k] = _activeFilters[k]!;
                                                        }
                                                      }
                                                      if (kDebugMode) {
                                                        // ignore: avoid_print
                                                        print('Merged _activeFilters order: ${newFilters.keys.toList()}');
                                                      }
                                                      _activeFilters = newFilters;
                                                      _filtersVersion++; // ensure child rebuilds with new ordering
                                                      // update the visible query expression by appending the
                                                      // filter boolean expression to the base query with
                                                      // an 'and' so the backend receives combined logic.
                                                      _baseQueryWithoutFilters ??= _stripFilterSuffix(lastScreenQuery ?? '');
                                                      final suffix = _filtersToSuffix(_activeFilters);
                                                      if (suffix.isNotEmpty) {
                                                        final base = (_baseQueryWithoutFilters ?? '').trim();
                                                        lastScreenQuery = base.isNotEmpty ? '$base and $suffix' : suffix;
                                                      } else {
                                                        lastScreenQuery = (_baseQueryWithoutFilters ?? '');
                                                      }
                                                      _queryController.text = lastScreenQuery ?? '';
                                                    });
                                                  }
                                                },
                                                child: const Text('+ Add Filter'),
                                              ),
                                            ],
                                          ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        const Divider(height: 1),
                        Expanded(
                          child: ValueListenableBuilder<RightPanelMode>(
                            valueListenable: rightPanelNotifier,
                            builder: (context, mode, _) {
                              switch (mode) {
                                case RightPanelMode.chat:
                                  return _isLoggedIn
                                      ? ChatPanel(
                                          messages: _messages,
                                          isStreaming: _isStreaming,
                                          controller: _chatController,
                                          scrollController: _chatScrollController,
                                          onSend: (_) => _sendMessage(),
                                        )
                                      : _lockedChat();
                                case RightPanelMode.query:
                                  return QueryPanel(
                                    controller: _queryController,
                                    isLoading: _isLoadingStocks,
                                    onRun: () => _isLoggedIn ? _sendQuery() : _showLoginPopup(),
                                  );
                                case RightPanelMode.filter:
                                  return FilterPanel(
                                    key: ValueKey(_filtersVersion),
                                    availableRanges: _availableRanges,
                                    initialFilters: _activeFilters,
                                    onChanged: (filters) {
                                      // Only update the filters map in-place here and
                                      // update the visible query expression so the user
                                      // can save the filtered state. Do not rebuild the
                                      // whole panel (avoid changing _filtersVersion).
                                      setState(() {
                                        _activeFilters = filters;
                                        final suffix = _filtersToSuffix(_activeFilters);
                                        if (_activeFilters.isNotEmpty) {
                                          _baseQueryWithoutFilters ??= _stripFilterSuffix(lastScreenQuery ?? '');
                                          final base = (_baseQueryWithoutFilters ?? '').trim();
                                          lastScreenQuery = base.isNotEmpty ? '$base and $suffix' : suffix;
                                        } else if (_baseQueryWithoutFilters != null) {
                                          lastScreenQuery = _baseQueryWithoutFilters;
                                          _baseQueryWithoutFilters = null;
                                        }
                                        _queryController.text = lastScreenQuery ?? '';
                                      });
                                    },
                                    onClear: () {
                                      setState(() {
                                        _activeFilters.clear();
                                        _filtersVersion++; // structural change: rebuild
                                        if (_baseQueryWithoutFilters != null) {
                                          lastScreenQuery = _baseQueryWithoutFilters;
                                          _baseQueryWithoutFilters = null;
                                          _queryController.text = lastScreenQuery ?? '';
                                        }
                                      });
                                    },
                                  );
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // RIGHT RAIL: fixed-width vertical control outside the card
                Container(
                  width: 56,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: ValueListenableBuilder<RightPanelMode>(
                    valueListenable: rightPanelNotifier,
                    builder: (context, mode, _) => Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.chat_bubble_outline),
                          color: mode == RightPanelMode.chat ? AppColors.accent : Colors.white70,
                          onPressed: () => rightPanelNotifier.value = RightPanelMode.chat,
                        ),
                        const SizedBox(height: 8),
                        IconButton(
                          icon: const Icon(Icons.search),
                          color: mode == RightPanelMode.query ? AppColors.accent : Colors.white70,
                          onPressed: () => rightPanelNotifier.value = RightPanelMode.query,
                        ),
                        const SizedBox(height: 8),
                        IconButton(
                          icon: const Icon(Icons.filter_alt_outlined),
                          color: mode == RightPanelMode.filter ? AppColors.accent : Colors.white70,
                          onPressed: () => rightPanelNotifier.value = RightPanelMode.filter,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          )
              ]
            )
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
