import 'dart:async';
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
import '../../services/filter_service.dart';
import '../SignIn/google_signin_screen.dart';
import '../../main.dart' show RootRouterDelegate;
import '../../src/analytics.dart';
// Unused since payments tab removed
// import '../../widgets/main_layout.dart';
import '../../widgets/edit_columns_dialog.dart';
import '../../constants/header_meta.dart' show withoutRemovedColumns;
import '../../widgets/share_dialog.dart';
import 'home_screen_mobile.dart';
import 'widgets/chat_panel.dart';
import 'widgets/query_panel.dart';
import 'widgets/stock_table_area.dart';
import 'widgets/splitter_handler.dart';
import '../../widgets/right_panel_controller.dart';
import '../../widgets/right_panel_controller.dart' as rpc;
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'widgets/filter_panel.dart';
import 'widgets/add_filter_dialog.dart';

class HomeScreen extends StatefulWidget {
  final String? initialQuery;
  final List<String>? initialColumns;
  final String? title;
  final String? description;
  final bool showDescriptionBlock;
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
    this.showDescriptionBlock = true,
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

  // Default columns for anonymous users when no preference is saved
  static const List<String> kDefaultAnonColumns = [
    'average_return_on_equity_3years',
    // Removed: column dropped by backend (API returns 400 if sent)
    // 'average_return_on_equity_5years',
    'current_price',
    // Removed: column dropped by backend (API returns 400 if sent)
    // 'change_in_promoter_holding',
    'debt',
    'current_ratio',
    'debt_to_equity',
    'dividend_yield',
    'earnings_yield',
    'enterprise_value',
  ];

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
  // When a user runs a query that fails validation, we temporarily
  // preserve the banner (top "Screen: ...") to show the last
  // successful query instead of immediately reflecting the typed
  // (invalid) query. _queryRunFailedAttempt is true between the
  // run attempt and the user's next edit of the input.
  bool _queryRunFailedAttempt = false;
  String _queryBannerBackup = '';
  // Per-panel queries (persisted individually). Defaults to _kBaseQueryDefault.
  String _chatPanelQuery = _kBaseQueryDefault;
  String _queryPanelQuery = _kBaseQueryDefault;
  String _filterPanelQuery = _kBaseQueryDefault;
  // Deprecated: base query caching is no longer needed after decoupling filters.

  // Independent bases and persistence keys
  static const String _kBaseQueryDefault = 'market_capitalization > 0';
  static const String _kPrefQueryLastQuery = 'query_last_query';
  static const String _kPrefChatQueryKey = 'panel_query_chat';
  static const String _kPrefQueryPanelKey = 'panel_query_query';
  static const String _kPrefFilterQueryKey = 'panel_query_filter';
  static const String _kPrefFiltersLastState = 'filters_last_state';
  String _filterBaseQuery = _kBaseQueryDefault;

  // active filters: column -> { 'min': double?, 'max': double? }
  Map<String, Map<String, double?>> _activeFilters = {};
  int _filtersVersion = 0;
  Timer? _filterDebounceTimer;

  Map<String, Map<String, double>> _baselineRanges = {};
  String? _baselineQueryKey;
  // Prefer API-provided ranges when available so slider bounds remain stable across reloads.
  Map<String, Map<String, double>> _apiRanges = {};

 
  Map<String, Map<String, double>> _computeRanges(List<Map<String, dynamic>> rows) {
    final out = <String, Map<String, double>>{};
    if (rows.isEmpty) return out;
    final candidate = <String>{...kAllColumns, ...rows.first.keys.map((e) => e.toString())};
    final keys = candidate.where((k) => rows.any((r) {
      final v = r[k];
      if (v == null) return false;
      if (v is num) return true;
      final s = v.toString();
      final cleaned = s.replaceAll(RegExp(r'[ ,]'), '');
      return double.tryParse(cleaned) != null;
    })).toList();
    for (var k in keys) {
      double min = double.infinity;
      double max = -double.infinity;
      for (var r in rows) {
        final v = r[k];
        double? d;
        if (k == 'market_capitalization') {
          // reuse existing parser semantics via helper below
          d = _parseMarketCap(v);
        } else {
          d = _parseNumber(v);
        }
        if (d.isNaN) continue;
        if (d < min) min = d;
        if (d > max) max = d;
      }
      if (min == double.infinity || max == -double.infinity) continue;
      out[k] = {'min': min, 'max': max};
    }
    return out;
  }

  // Prefer baseline ranges when available; otherwise fall back to ranges
  // computed from the current (possibly filtered) page data.
  Map<String, Map<String, double>> get _effectiveAvailableRanges =>
    _apiRanges.isNotEmpty
      ? _apiRanges
      : (_baselineRanges.isNotEmpty ? _baselineRanges : _availableRanges);

  // ---------- lifecycle ----------
  @override
  void initState() {
    super.initState();
    _genThread();
    _queryController.addListener(_onQueryTextChanged);
    // Listen for right-panel mode changes so we can auto-apply/run when the
    // user switches between Query and Filter panels.
    rightPanelNotifier.addListener(_onRightPanelChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
    // Panels are independent; do not auto-clear filters when switching panels.
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // subscribe to route changes so we can detect when Home comes back into view
    rpc.routeObserver.subscribe(this, ModalRoute.of(context)!);
  }

  @override
  void dispose() {
    _queryController.removeListener(_onQueryTextChanged);
    _queryController.dispose();
    _chatController.dispose();
    _chatScrollController.dispose();
    _filterDebounceTimer?.cancel();
    // unsubscribe route observer
    rpc.routeObserver.unsubscribe(this);
    rightPanelNotifier.removeListener(_onRightPanelChanged);
    super.dispose();
  }

  void _onQueryTextChanged() {
    // If the user edits the query after a failed run, clear the suppressed
    // banner so the live input is reflected again.
    if (_queryRunFailedAttempt) {
      setState(() {
        _queryRunFailedAttempt = false;
      });
    }
  }

  void _onRightPanelChanged() {
    // Called whenever the right-hand panel switches between chat/query/filter.
    // If the user switches to Filter or Query and the query that should be
    // applied is different from what's currently shown in the table, auto-run
    // the appropriate fetch so the table reflects the panel's query.
    if (!mounted) return;
    final mode = rightPanelNotifier.value;
    try {
      if (mode == RightPanelMode.filter) {
        // Trigger fetching of fixed filter ranges when the Filters tab opens.
        unawaited(_fetchFilterRangesOnce());
        // Compose the filter-based query and run it if it differs from the
        // currently shown query.
        final filterQuery = _effectiveQueryForFetch();
        final normalized = filterQuery.toLowerCase().trim().replaceAll(RegExp(r'\s+'), ' ');
        final current = (lastScreenQuery ?? '').toLowerCase().trim();
        if (normalized.isNotEmpty && normalized != current) {
          // Update the visible query and fetch the first page for filters.
          lastScreenQuery = normalized;
          _filterPanelQuery = normalized;
          _loadPage(1, normalized);
        }
      } else if (mode == RightPanelMode.query) {
        // Use the visible query text in the Query panel and run it if it
        // differs from what's currently in the table. Reuse _sendQuery for
        // validation and persistence.
        final q = _queryController.text.trim();
        final normalized = q.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
        final current = (lastScreenQuery ?? '').toLowerCase().trim();
        if (normalized.isNotEmpty && normalized != current) {
          // Run the query (this will set lastScreenQuery when successful).
          _sendQuery();
        }
      } else if (mode == RightPanelMode.chat) {
        // When switching to chat, show/run the chat panel query if it differs.
        final normalized = _chatPanelQuery.toLowerCase().trim().replaceAll(RegExp(r'\s+'), ' ');
        final current = (lastScreenQuery ?? '').toLowerCase().trim();
        if (normalized.isNotEmpty && normalized != current) {
          lastScreenQuery = normalized;
          _loadPage(1, normalized);
        }
      }
    } catch (_) {
      // Do not crash the listener on unexpected errors.
    }
  }

  // Removed: panel switch listener no longer needed

  void _scheduleFilterLoad() {
    // Debounce frequent updates from slider moves to avoid spamming the
    // backend. If the user keeps changing values, we'll wait 350ms after
    // the last change to fetch the new results.
    _filterDebounceTimer?.cancel();
    _filterDebounceTimer = Timer(const Duration(milliseconds: 350), () async {
      final combined = _effectiveQueryForFetch();
      if (combined.isNotEmpty) {
        // Update filter panel query and persist it
        _filterPanelQuery = combined;
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_kPrefFilterQueryKey, combined);
        } catch (_) {}

        _loadPage(1, combined);
        // Persist filters after a change triggers a load
        _persistFiltersSafely();
      }
    });
  }

  Future<void> _persistFiltersSafely() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final serializable = _activeFilters.map((k, v) => MapEntry(k, {
            'min': v['min'],
            'max': v['max'],
          }));
      await prefs.setString(_kPrefFiltersLastState, jsonEncode(serializable));
    } catch (_) {}
  }

  // Compose the effective query string to send to backend without mutating
  // the visible/base query. When filters are active, use the Filters base
  // (market_capitalization > 0) to keep panels independent.
  String _effectiveQueryForFetch() {
    final suffix = _filtersToSuffix(_activeFilters);
    if (suffix.isEmpty) {
      // No filters => paginate/query using last successful query or default base
      final baseRaw = (lastScreenQuery ?? _kBaseQueryDefault)
          .toLowerCase()
          .trim()
          .replaceAll(RegExp(r'\s+'), ' ');
      return baseRaw;
    }
    // Filters active => compose with Filters base only
    final baseRaw = (_filterBaseQuery)
        .toLowerCase()
        .trim()
        .replaceAll(RegExp(r'\s+'), ' ');
    final base = _stripNumericComparisonsForColumns(baseRaw, _activeFilters.keys);
    return base.isNotEmpty ? '$base and $suffix' : suffix;
  }

  // Remove numeric comparisons for specific columns from a base query string
  // while composing the effective backend query. This keeps the visible query
  // intact but lets filters override base constraints. Supported forms:
  //   col >= N, col <= N, col > N, col < N, (col >= A and col <= B)
  String _stripNumericComparisonsForColumns(String s, Iterable<String> columns) {
    if (s.trim().isEmpty) return s.trim();
    final cols = columns.map((c) => c.toLowerCase()).toSet();
    // Split by logical ANDs to safely remove matching clauses.
    final rawClauses = s.split(RegExp(r'\band\b', caseSensitive: false));
    final kept = <String>[];
    for (var clause in rawClauses) {
      final c = clause.trim();
      if (c.isEmpty) continue;
      final lowered = c.toLowerCase();
      bool matchesAny() {
        for (final col in cols) {
          final between = RegExp('^\\(\\s*' + RegExp.escape(col) + r'\s*(?:>=|<=)\s*[0-9\.,]+\s*and\s*' + RegExp.escape(col) + r'\s*(?:>=|<=)\s*[0-9\.,]+\s*\)$', caseSensitive: false);
          if (between.hasMatch(lowered)) return true;
          final simple = RegExp('^' + RegExp.escape(col) + r'\s*(?:>=|<=|>|<)\s*[0-9\.,]+$', caseSensitive: false);
          if (simple.hasMatch(lowered)) return true;
        }
        return false;
      }
      if (!matchesAny()) kept.add(c);
    }
    return kept.join(' and ').trim();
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
      // Try anonymous preference from local storage; else seed with defaults
      final prefs = await SharedPreferences.getInstance();
      final anon = prefs.getStringList('preferred_columns_anonymous') ?? [];
      final filtered = anon.where((c) => !kAlways.contains(c)).toList();
      if (filtered.isNotEmpty) {
        selectedColumns = [...kAlways, ...filtered];
      } else {
        selectedColumns = [...kAlways, ...kDefaultAnonColumns];
      }
    }
    // Old saved screens/prefs may still list columns the backend dropped.
    selectedColumns = withoutRemovedColumns(selectedColumns);

    // Restore per-panel state: Query, Chat, Filters
    final prefs = await SharedPreferences.getInstance();

    // Query: initial > saved > base
    // Load per-panel saved queries; fall back to default base.
    _chatPanelQuery = prefs.getString(_kPrefChatQueryKey) ?? _kBaseQueryDefault;
    _queryPanelQuery = prefs.getString(_kPrefQueryPanelKey) ?? prefs.getString(_kPrefQueryLastQuery) ?? _kBaseQueryDefault;
    _filterPanelQuery = prefs.getString(_kPrefFilterQueryKey) ?? _kBaseQueryDefault;

    if ((widget.initialQuery ?? '').isNotEmpty) {
      lastScreenQuery = widget.initialQuery!;
    } else {
      lastScreenQuery = _queryPanelQuery; // show the query panel query by default in banner
    }
    _queryController.text = lastScreenQuery ?? _kBaseQueryDefault;

    // Chat: start with an empty input (do not restore or persist typed messages)
    _chatController.text = '';

    // Filters: restore last applied filters if any
    final filtStr = prefs.getString(_kPrefFiltersLastState);
    if ((filtStr ?? '').isNotEmpty) {
      try {
        final decoded = jsonDecode(filtStr!);
        if (decoded is Map) {
          final m = <String, Map<String, double?>>{};
          decoded.forEach((k, v) {
            if (v is Map) {
              final minV = (v['min'] is num) ? (v['min'] as num).toDouble() : null;
              final maxV = (v['max'] is num) ? (v['max'] as num).toDouble() : null;
              m[k.toString()] = {'min': minV, 'max': maxV};
            }
          });
          if (m.isNotEmpty) {
            _activeFilters = m;
            _filtersVersion++;
          }
        }
      } catch (_) {}
    }
    // If still empty, prepopulate with default base filter
    if (_activeFilters.isEmpty) {
      _activeFilters = {
        'market_capitalization': {'min': 0.0, 'max': null},
      };
      _filtersVersion++;
      await _persistFiltersSafely();
    }

    // Seed a friendly starting message in Chat
    _messages.add(ChatMessage(text: kStartingMessage, isUser: false));

  // fetch first page if we have any query
    final q = widget.initialQuery ?? lastScreenQuery;
    if ((q ?? '').isNotEmpty) {
      await _loadPage(1, _effectiveQueryForFetch());
    } else {
      setState(() {}); // render empty state
    }
  }

  // ---------- small helpers ----------
  void _genThread() => threadId = UniqueKey().toString();
  
  // Ensure there is always at least one visible/default filter when filters are
  // cleared, so the user understands why results are shown. Uses API min if
  // available, otherwise falls back to 0.0.
  void _ensureDefaultFilterIfEmpty({bool bumpVersion = true}) {
    if (_activeFilters.isEmpty) {
      final apiMin = _effectiveAvailableRanges['market_capitalization']?['min'];
      _activeFilters = {
        'market_capitalization': {
          'min': (apiMin ?? 0.0),
          'max': null,
        },
      };
      if (bumpVersion) _filtersVersion++;
    }
  }
  
  // Router-aware navigation to the login screen. If the custom router is
  // present we call its goLogin() helper so the browser URL becomes '/'.
  // Otherwise we fall back to Navigator pushes.
  void _navigateToLogin({bool replace = false}) {
    final rd = Router.of(context).routerDelegate;
    if (rd is RootRouterDelegate) {
      rd.goLogin();
    } else {
      if (replace) {
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => GoogleSignInScreen()));
      } else {
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => GoogleSignInScreen()));
      }
    }
  }
  
  void _goHome() {
    final rd = Router.of(context).routerDelegate;
    if (rd is RootRouterDelegate) {
      rd.goHome();
    } else {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }
  bool get _isLoggedIn => (context.read<AuthProviderSignIn>().idToken ?? '').isNotEmpty;

  void _showLoginPopup() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) {
        final w = MediaQuery.of(context).size.width;
        final isNarrow = w < 520;
        return Dialog(
          backgroundColor: Colors.black.withOpacity(0.6),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: isNarrow ? w * 0.9 : 480),
            child: Container(
              padding: EdgeInsets.fromLTRB(24, isNarrow ? 24 : 28, 24, isNarrow ? 20 : 24),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.55),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white24, width: 1),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 28)],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Icon(Icons.lock_outline, size: 48, color: Colors.white),
                  const SizedBox(height: 16),
                  const Text(
                    'Login to unlock smart screening',
                    style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: isNarrow ? 16 : 20),
                  if (isNarrow) ...[
                    // Vertical layout for narrow/mobile screens to avoid overflow
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                          if (widget.onRequireLogin != null) {
                            widget.onRequireLogin!();
                          } else {
                            _navigateToLogin();
                          }
                        },
                        icon: const Icon(Icons.login),
                        label: const Text('Login to Continue'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Maybe Later'),
                    ),
                  ] else ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Maybe Later'),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accent,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                            if (widget.onRequireLogin != null) {
                              widget.onRequireLogin!();
                            } else {
                              _navigateToLogin();
                            }
                          },
                          icon: const Icon(Icons.login),
                          label: const Text('Login to Continue'),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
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

  void _showDescriptionDialog() {
    final text = widget.description ?? '';
    if (text.isEmpty) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Row(
          children: const [
            Icon(Icons.info_outline, color: Colors.white70),
            SizedBox(width: 8),
            Expanded(child: Text('Description', style: TextStyle(color: Colors.white))),
          ],
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 420, minWidth: 360),
          child: SingleChildScrollView(
            child: SelectableText(text, style: const TextStyle(color: Colors.white70)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  Future<void> _refreshCredits() async {
    await context.read<AuthProviderSignIn>().fetchUserInfoAndPreferredColumns(baseUrl: baseUrl);
    if (mounted) setState(() {});
  }

  // Removed: payments discontinued (Razorpay gone)
  // void _goPaymentsTab() {
    // final mainLayout = context.findAncestorWidgetOfExactType<MainLayout>();
    // if (mainLayout?.onTabSelected != null) {
      // mainLayout!.onTabSelected!(4);
      // Future.delayed(const Duration(milliseconds: 500), _refreshCredits);
    // }
  // }

  // ---------- data ----------
  Future<void> _loadPage(int page, String query) async {
    setState(() => _isLoadingStocks = true);
    try {
      // Normalize query for backend (case-insensitive semantics)
      final normalizedQuery = query.toLowerCase().trim().replaceAll(RegExp(r'\s+'), ' ');
      final svc = ScreenerService(
        screenerUrl: '$baseUrl/api/v1/stocks/screen',
        token: context.read<AuthProviderSignIn>().idToken ?? '',
      );
      final resp = await svc.fetchStockDataPaginated(query: normalizedQuery, page: page, limit: _stocksPerPage);
      final data = List<Map<String, dynamic>>.from(resp['data']);
      final total = resp['total'] ?? data.length;
      // If the server reports a total that makes the requested page
      // out-of-range, fetch the last available page so the table doesn't
      // become empty (unless total is less than one page size).
      final computedTotalPages = (total / _stocksPerPage).ceil().clamp(1, 1 << 20);
      if (page > computedTotalPages && total > 0) {
        final lastPage = computedTotalPages;
  final resp2 = await svc.fetchStockDataPaginated(query: normalizedQuery, page: lastPage, limit: _stocksPerPage);
        final data2 = List<Map<String, dynamic>>.from(resp2['data']);
        setState(() {
          currentTable = data2;
          _totalStocks = total;
          _totalPages = computedTotalPages;
          _currentPage = lastPage;
        });
        // Update baseline ranges for this base query if needed.
        final baseKey = _stripFilterSuffix(normalizedQuery);
        if (_baselineQueryKey != baseKey || _baselineRanges.isEmpty) {
          _baselineRanges = _computeRanges(data2);
          _baselineQueryKey = baseKey;
        }
      } else {
        setState(() {
          currentTable = data;
          _totalStocks = total;
          _totalPages = computedTotalPages;
          _currentPage = page;
        });
        // Update baseline ranges for this base query if needed.
        final baseKey = _stripFilterSuffix(normalizedQuery);
        if (_baselineQueryKey != baseKey || _baselineRanges.isEmpty) {
          _baselineRanges = _computeRanges(data);
          _baselineQueryKey = baseKey;
        }
      }

      // Do not derive filters from the query anymore; panels are independent.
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

  // Fetch fixed min/max ranges for all filter fields from the backend once.
  Future<void> _fetchFilterRangesOnce() async {
    if (_apiRanges.isNotEmpty) return;
    try {
      final svc = FilterService(baseUrl: baseUrl);
      final ranges = await svc.fetchFilterRanges();
      if (!mounted) return;
      if (ranges.isNotEmpty) {
        setState(() {
          _apiRanges = ranges;
        });
      }
    } catch (_) {
      // Soft-fail: if API is unavailable, fall back to baseline/computed ranges
    }
  }

  Future<void> _fetchStocksForPage(int page) async {
    final q = _effectiveQueryForFetch();
    if (q.isEmpty) return;
    await _loadPage(page, q);
  }

  // parse market cap strings (server may send raw numbers or formatted strings)
  // Returns NaN for null/unparseable so callers skip it (like _parseNumber).
  double _parseMarketCap(dynamic v) {
    if (v == null) return double.nan;
    if (v is num) return v.toDouble();
    final s = v.toString();
    // try stripping currency and units
    final cleaned = s.replaceAll(RegExp(r'[^0-9\.]'), '');
    return double.tryParse(cleaned) ?? double.nan;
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

  // (removed) parsing filters from query strings to keep panels independent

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
    // If the user saved queries used ' | ' as a separator (legacy), keep that
    // behavior for backwards compatibility.
    if (s.contains(' | ')) return s.split(' | ').first.trim();
    // Robustly strip only a trailing "filters" suffix that we append in the UI,
    // without touching valid numeric conditions in the user's base query.
    // The suffix we append is a sequence like:
    //   " and (col >= X and col <= Y) and other_col > Z ..." at the END.
    // We detect and remove just that trailing sequence.
    final trimmed = s.trim();
    if (trimmed.isEmpty) return trimmed;

    // One filter clause: either (col >= x and col <= y) or simple comparisons.
    const clause = r"(?:\(\s*\w+\s*(?:>=|<=)\s*[0-9\.,]+\s*and\s*\w+\s*(?:>=|<=)\s*[0-9\.,]+\s*\)|\w+\s*(?:>=|<=|>|<)\s*[0-9\.,]+)";
    final trailing = RegExp("(?:\\s*and\\s*$clause)+\\s*", caseSensitive: false);
    final m = trailing.firstMatch(trimmed);
    if (m != null && m.start >= 0 && m.end == trimmed.length) {
      // Found a trailing filters sequence – strip it.
      return trimmed.substring(0, m.start).trim();
    }

    // No trailing filters sequence; return as-is.
    return trimmed;
  }

  // Build compact chips for the active filters so users can see what's applied
  // without modifying the base query string in the banner.
  List<Widget> _buildFilterChips() {
    final chips = <Widget>[];
    _activeFilters.forEach((key, range) {
      final min = range['min'];
      final max = range['max'];
      String label;
      if (min != null && max != null) {
        label = '$key: ${_formatNum(min)}–${_formatNum(max)}';
      } else if (min != null) {
        label = '$key ≥ ${_formatNum(min)}';
      } else if (max != null) {
        label = '$key ≤ ${_formatNum(max)}';
      } else {
        label = key;
      }
      chips.add(Chip(
        label: Text(label, style: const TextStyle(color: Colors.white)),
        backgroundColor: AppColors.cardBackground.withOpacity(0.7),
        side: BorderSide(color: Colors.white.withOpacity(0.12)),
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
      ));
    });
    if (chips.isEmpty) return chips;
    // Prepend a tiny indicator chip
    chips.insert(0, Chip(
      label: const Text('Filters applied', style: TextStyle(color: Colors.white70)),
      backgroundColor: Colors.transparent,
      side: BorderSide(color: Colors.white.withOpacity(0.12)),
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
    ));
    return chips;
  }

  // (Removed) stripping comparisons helper no longer needed after decoupling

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

    return currentTable.where((row) {
      for (final entry in _activeFilters.entries) {
        final col = entry.key;
        final min = entry.value['min'];
        final max = entry.value['max'];
        final double v = (col == 'market_capitalization') ? _parseMarketCap(row[col]) : _parseNumber(row[col]);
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
                                        // fetch fresh results for the new filters (debounced)
                                        _scheduleFilterLoad();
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
                      if (ok) {
                        // Analytics: table saved
                        try {
                          AppAnalytics.logTableSaved(t, currentTable.length);
                        } catch (_) {}
                      }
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
      final rd = Router.of(context).routerDelegate;
      if (rd is RootRouterDelegate) {
        rd.goLogin();
      } else {
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => GoogleSignInScreen()));
      }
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
  // Persist only as chat-panel query so panels remain independent
  await prefs.setString(_kPrefChatQueryKey, q);
  _chatPanelQuery = q;
        // Update table results for the chat-originated query, but do NOT
        // mutate the Query panel state (lastScreenQuery / _queryController).
        setState(() {
          _sortColumn = null;
          _sortAscending = true;
        });
        await _loadPage(1, q);
        // Analytics: user applied a chat-driven screen
        try {
          AppAnalytics.logChatApplied('screen_stock', query: q);
        } catch (_) {}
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

    // Desktop gating: show popup instead of immediate navigation
    if (!_isLoggedIn) {
      _showLoginPopup();
      return;
    }

  // Chat is fully decoupled from query/filters per UX: send only the user's message.
  final ctx = userMsg;

    // Do NOT persist chat input. We intentionally do not save typed chat prompts.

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
        // Removed: payments discontinued (Razorpay gone)
        // await showDialog(
          // context: context,
          // builder: (_) => AlertDialog(
            // title: const Text('Insufficient Credits'),
            // content: const Text('You have insufficient credits and no premium access. Please recharge to continue.'),
            // actions: [
              // TextButton(onPressed: () { Navigator.pop(context); _goPaymentsTab(); }, child: const Text('Go to Payments')),
              // TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            // ],
          // ),
        // );
        setState(() => _messages.add(ChatMessage(text: 'Chat access has expired.', isUser: false)));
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
    // Preserve the currently displayed banner so we can restore it if
    // the new query fails validation. Set the 'failed attempt' flag so the
    // banner shows the backup until the user edits the input again.
  _queryBannerBackup = lastScreenQuery ?? _queryPanelQuery;
    _queryRunFailedAttempt = true;
    setState(() => _isLoadingStocks = true);
    try {
      // Directly hit the Screener API instead of LLM
      final svc = ScreenerService(
        screenerUrl: '$baseUrl/api/v1/stocks/screen',
        token: context.read<AuthProviderSignIn>().idToken ?? '',
      );
  final normalized = text.toLowerCase().trim().replaceAll(RegExp(r'\s+'), ' ');
      // Try fetching first page; if backend rejects invalid query, we'll catch error below
      final resp = await svc.fetchStockDataPaginated(
        query: normalized,
        page: 1,
        limit: _stocksPerPage,
      );
      final data = List<Map<String, dynamic>>.from(resp['data'] ?? []);
      if (data.isEmpty) {
        // Valid query but no results: reflect the query, clear table, and show a friendly message.
        setState(() {
          currentTable = const [];
          _totalStocks = 0;
          _totalPages = 1;
          _currentPage = 1;
          lastScreenQuery = normalized;
          _queryRunFailedAttempt = false; // success (no results) -> show live input/banners
          _sortColumn = null;
          _sortAscending = true;
        });
        // Persist last query for the Query panel
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_kPrefQueryLastQuery, normalized);
        } catch (_) {}
        if (mounted) {
          await showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('No Results'),
              content: const Text('No stocks currently match this query. Try adjusting your query or filters.'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
              ],
            ),
          );
        }
      } else {
        // Apply results and update query banner for Stocks tab
        setState(() {
          currentTable = data;
          _totalStocks = resp['total'] ?? data.length;
          _totalPages = ( (_totalStocks) / _stocksPerPage ).ceil().clamp(1, 1 << 20);
          _currentPage = 1;
          lastScreenQuery = normalized;
          _queryRunFailedAttempt = false; // successful run -> show live/persisted banner
          _sortColumn = null;
          _sortAscending = true;
        });
        // Persist last query for the Query panel
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_kPrefQueryLastQuery, normalized);
          await prefs.setString(_kPrefQueryPanelKey, normalized);
          _queryPanelQuery = normalized;
        } catch (_) {}
        // Analytics: successful query run
        try {
          AppAnalytics.logQueryRun(normalized, resultCount: currentTable.length, success: true);
        } catch (_) {}
      }
    } catch (e) {
      // On any error, prompt user to enter correct query
      if (mounted) {
        await showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Invalid Query'),
            content: const Text('Please enter a correct query.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
            ],
          ),
        );
        // Leave _queryRunFailedAttempt true so the banner keeps showing the
        // previous successful query until the user edits the input.
      }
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
        onExecuteQuery: (q) async {
          _queryController.text = q;
          await _sendQuery();
        },
        onSort: _sortTable,
        sortColumn: _sortColumn,
        sortAscending: _sortAscending,
        messages: _messages,
        isStreaming: _isStreaming,
        onSendMessage: (text, threadId) async {
          if (!_isLoggedIn) { _showLoginPopup(); return; }
          // Do NOT persist chat input on mobile send either.
          setState(() { _messages.add(ChatMessage(text: text, isUser: true)); _isStreaming = true; });
          try {
            // Include the currently shown screen query as context for the AI
            // so responses can reference the visible screen.
            final shown = (lastScreenQuery ?? '').trim();
            final prompt = shown.isNotEmpty
                ? 'Screen query context:\n$shown\n\nUser: $text'
                : text;
            await _sendToLLM(prompt);
          } finally {
            if (mounted) setState(() => _isStreaming = false);
          }
        },
        lastScreenQuery: lastScreenQuery,
        onMobilePanelSwitch: (mode) async {
          try {
            if (mode == RightPanelMode.filter) {
              // Ensure ranges are fetched and apply filter-based query
              unawaited(_fetchFilterRangesOnce());
              final filterQuery = _effectiveQueryForFetch();
              final normalized = filterQuery.toLowerCase().trim().replaceAll(RegExp(r'\s+'), ' ');
              final current = (lastScreenQuery ?? '').toLowerCase().trim();
              if (normalized.isNotEmpty && normalized != current) {
                lastScreenQuery = normalized;
                _filterPanelQuery = normalized;
                await _loadPage(1, normalized);
              }
            } else if (mode == RightPanelMode.query) {
              // Use the saved/visible Query panel string and run if changed
              final q = _queryController.text.trim().isNotEmpty
                  ? _queryController.text
                  : _queryPanelQuery;
              final normalized = q.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
              final current = (lastScreenQuery ?? '').toLowerCase().trim();
              if (normalized.isNotEmpty && normalized != current) {
                _queryController.text = q; // prefill for user
                await _sendQuery();
              }
            }
          } catch (_) {}
        },
  onRequireLogin: widget.onRequireLogin,
  // mobile filter props
  availableRanges: _effectiveAvailableRanges,
        activeFilters: _activeFilters,
        filtersVersion: _filtersVersion,
        onFiltersChanged: (filters) {
          setState(() {
            _activeFilters = filters;
            // If user removed all filters via chip delete, add default one.
            _ensureDefaultFilterIfEmpty(bumpVersion: true);
          });
          _scheduleFilterLoad();
          // Analytics: filters applied (best-effort)
          try {
            AppAnalytics.logFiltersApplied(filters.length);
          } catch (_) {}
          _persistFiltersSafely();
        },
        onFiltersClear: () async {
          setState(() {
            _activeFilters.clear();
            _ensureDefaultFilterIfEmpty(bumpVersion: true);
          });
          await _loadPage(1, _effectiveQueryForFetch());
          await _persistFiltersSafely();
        },
        onAddFilter: () async {
          final items = kAllColumns.where((c) => _effectiveAvailableRanges.containsKey(c)).toList();
          final currentSelected = _activeFilters.keys.toList();
          final result = await showDialog<List<String>>(
            context: context,
            builder: (_) => AddFilterDialog(allColumns: items, currentSelected: currentSelected, title: 'Add Filters'),
          );
          if (result != null && result.isNotEmpty) {
            setState(() {
              final newFilters = <String, Map<String, double?>>{};
              for (var k in result) {
                if (_activeFilters.containsKey(k)) {
                  newFilters[k] = _activeFilters[k]!;
                } else {
                  final r = _effectiveAvailableRanges[k];
                  newFilters[k] = {'min': r?['min'], 'max': r?['max']};
                }
              }
              for (var k in _activeFilters.keys) {
                if (!newFilters.containsKey(k)) newFilters[k] = _activeFilters[k]!;
              }
              _activeFilters = newFilters;
              _filtersVersion++;
            });
            await _loadPage(1, _effectiveQueryForFetch());
            await _persistFiltersSafely();
          }
        },
        onResetAll: () async {
          setState(() {
            _activeFilters.clear();
            _ensureDefaultFilterIfEmpty(bumpVersion: true);
          });
          await _loadPage(1, _effectiveQueryForFetch());
          await _persistFiltersSafely();
        },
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
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: _goHome,
                        behavior: HitTestBehavior.opaque,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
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
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: AppSpacing.sm),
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
                if ((widget.description ?? '').isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.info_outline, color: Colors.white70),
                    tooltip: 'Description',
                    onPressed: _showDescriptionDialog,
                  ),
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
                      ValueListenableBuilder<RightPanelMode>(
                        valueListenable: rightPanelNotifier,
                        builder: (context, mode, _) {
                          if (mode == RightPanelMode.filter) {
                            if (_activeFilters.isEmpty) return const SizedBox.shrink();
                            return Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: BoxDecoration(color: AppColors.cardBackground, borderRadius: BorderRadius.circular(8)),
                              child: Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: _buildFilterChips(),
                              ),
                            );
                          } else {
                            // Show the active panel's query in the banner. For Query panel prefer the live text the user typed;
                            // otherwise show the stored panel query or lastScreenQuery as fallback.
                            String displayQuery = '';
                            if (mode == RightPanelMode.query) {
                              if (_queryRunFailedAttempt) {
                                displayQuery = _queryBannerBackup.isNotEmpty ? _queryBannerBackup : _queryPanelQuery;
                              } else {
                                displayQuery = _queryPanelQuery.isNotEmpty ? _queryPanelQuery : (lastScreenQuery ?? '');
                              }
                            } else if (mode == RightPanelMode.chat) {
                              displayQuery = _chatPanelQuery;
                            } else {
                              displayQuery = _filterPanelQuery.isNotEmpty ? _filterPanelQuery : (lastScreenQuery ?? '');
                            }
                            if (displayQuery.isEmpty) return const SizedBox.shrink();
                            return Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: BoxDecoration(color: AppColors.cardBackground, borderRadius: BorderRadius.circular(8)),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: SelectableText(
                                      'Screen: $displayQuery',
                                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Copy query',
                                    icon: const Icon(Icons.copy, color: Colors.white70),
                                    onPressed: () async {
                                      await Clipboard.setData(ClipboardData(text: displayQuery));
                                      if (!mounted) return;
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: const Text('Query copied to clipboard'), behavior: SnackBarBehavior.floating),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            );
                          }
                        },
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

                // RIGHT: group the chat/query card and the small rail so they
                // always sit side-by-side. This prevents the rail from dropping
                // below the card when layout constraints change.
                Expanded(
                  flex: rightFlex,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // main card area (description + card)
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Description card (if available and enabled)
                            if (widget.showDescriptionBlock && widget.description != null && widget.description!.isNotEmpty)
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
                                                              onPressed: () async {
                                                                // Reset each active filter to the original
                                                                // baseline range (if available) or to the
                                                                // currently available range. Do NOT remove
                                                                // the filter keys — this preserves the right
                                                                // panel UI while restoring the sliders/text
                                                                // to their original extents.
                                                                setState(() {
                                                                  final baseline = _baselineRanges.isNotEmpty ? _baselineRanges : _availableRanges;
                                                                  final newMap = <String, Map<String, double?>>{};
                                                                  for (final k in _activeFilters.keys) {
                                                                    final b = baseline[k];
                                                                    if (b != null) {
                                                                      newMap[k] = {'min': b['min'], 'max': b['max']};
                                                                    } else {
                                                                      // if no baseline, preserve existing values
                                                                      newMap[k] = _activeFilters[k]!;
                                                                    }
                                                                  }
                                                                  _activeFilters = newMap;
                                                                  _filtersVersion++; // structural change: rebuild panel
                                                                });
                                                                // Re-run using the reset filters so the table
                                                                // reflects the baseline ranges.
                                                                await _loadPage(1, _effectiveQueryForFetch());
                                                                await _persistFiltersSafely();
                                                              },
                                                              child: const Text('Reset all'),
                                                            ),
                                                            const SizedBox(width: 8),
                                                            ElevatedButton(
                                                              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12)),
                                                              onPressed: () async {
                                                                // Show AddFilter dialog from the header and merge results
                                                                final items = kAllColumns.where((c) => _effectiveAvailableRanges.containsKey(c)).toList();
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
                                                                        final r = _effectiveAvailableRanges[k];
                                                                        newFilters[k] = {'min': r?['min'], 'max': r?['max']};
                                                                      }
                                                                    }
                                                                    // Then append any existing filters that weren't selected in the dialog
                                                                    for (var k in _activeFilters.keys) {
                                                                      if (!newFilters.containsKey(k)) {
                                                                        newFilters[k] = _activeFilters[k]!;
                                                                      }
                                                                    }
                                                                    _activeFilters = newFilters;
                                                                    _filtersVersion++; // ensure child rebuilds with new ordering
                                                                    // update the visible query expression by appending the
                                                                    // DO NOT mutate the visible query; fetch using combined query only.
                                                                    // load page 1 with the new filters
                                                                    _loadPage(1, _effectiveQueryForFetch());
                                                                    _persistFiltersSafely();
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
                                              // Always show full chat UI; login gating is handled on send.
                                              return ChatPanel(
                                                messages: _messages,
                                                isStreaming: _isStreaming,
                                                controller: _chatController,
                                                scrollController: _chatScrollController,
                                                onSend: (_) => _sendMessage(),
                                              );
                                            case RightPanelMode.query:
                                              // Query is available without login
                                              return QueryPanel(
                                                controller: _queryController,
                                                isLoading: _isLoadingStocks,
                                                onRun: _sendQuery,
                                              );
                                            case RightPanelMode.filter:
                                              // Filters are available without login
                                              return FilterPanel(
                                                key: ValueKey(_filtersVersion),
                                                availableRanges: _effectiveAvailableRanges,
                                                isLoading: _isLoadingStocks,
                                                initialFilters: _activeFilters,
                                                onChanged: (filters) {
                                                  setState(() {
                                                    _activeFilters = filters;
                                                    _ensureDefaultFilterIfEmpty(bumpVersion: true);
                                                  });
                                                  _scheduleFilterLoad();
                                                  _persistFiltersSafely();
                                                },
                                                onClear: () async {
                                                  setState(() {
                                                    _activeFilters.clear();
                                                    _ensureDefaultFilterIfEmpty(bumpVersion: true);
                                                  });
                                                  await _loadPage(1, _effectiveQueryForFetch());
                                                  await _persistFiltersSafely();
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

                            // Bottom tabs: Chat | Query | Filters (with labels)
                            const SizedBox(height: 8),
                            ValueListenableBuilder<RightPanelMode>(
                              valueListenable: rightPanelNotifier,
                              builder: (context, mode, _) {
                                Color colorFor(RightPanelMode m) =>
                                    m == mode ? AppColors.accent : Colors.white70;

                                Widget navItem({
                                  required IconData icon,
                                  required String label,
                                  required RightPanelMode target,
                                }) {
                                  return InkWell(
                                    onTap: () => rightPanelNotifier.value = target,
                                    borderRadius: BorderRadius.circular(8),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(icon, size: 20, color: colorFor(target)),
                                          const SizedBox(height: 4),
                                          Text(
                                            label,
                                            style: TextStyle(color: colorFor(target)),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }

                                return Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(vertical: 4),
                                  color: Colors.transparent,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                    children: [
                                      navItem(icon: Icons.chat_bubble_outline, label: 'Chat', target: RightPanelMode.chat),
                                      navItem(icon: Icons.search, label: 'Query', target: RightPanelMode.query),
                                      navItem(icon: Icons.filter_alt_outlined, label: 'Filters', target: RightPanelMode.filter),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      // Removed right-side vertical rail; buttons are now below the card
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

  // _lockedChat removed: chat UI always visible; send action shows login popup if needed.

  // Removed lockedQuery/lockedFilter: Query and Filters are accessible without login
}
