import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../constants/app_theme.dart';
import '../../widgets/stock_table_card.dart';
import '../../widgets/chat_bubble.dart';
import '../../widgets/message_input.dart';
import '../../widgets/chat_streaming_status.dart';
import '../../widgets/right_panel_controller.dart';
import 'widgets/filter_panel.dart';
import 'widgets/query_panel.dart';
import '../../models/chat_message.dart';
import '../SignIn/google_signin_screen.dart';
import '../../main.dart' show RootRouterDelegate;

class HomeScreenMobile extends StatefulWidget {
  final bool isLoggedIn;
  final bool isOwner;
  final String? initialQuery;
  final List<String>? initialColumns;
  final String? title;
  final String? description;
  final VoidCallback? onDelete;
  final VoidCallback? onBack;
  final List<Map<String, dynamic>> currentTable;
  final bool isLoadingStocks;
  final int stocksPerPage;
  final int currentPage;
  final int totalStocks;
  final int totalPages;
  final Function(int) onPageChange;
  final Function() onEditColumns;
  final Function() onSaveTable;
  // New: direct Query execution handler (hits Screener API only)
  final Future<void> Function(String) onExecuteQuery;
  // Filters support
  final Map<String, Map<String, double>> availableRanges;
  final Map<String, Map<String, double?>> activeFilters;
  final int filtersVersion;
  final void Function(Map<String, Map<String, double?>>)? onFiltersChanged;
  final VoidCallback? onFiltersClear;
  final VoidCallback? onAddFilter;
  final VoidCallback? onResetAll;
  final VoidCallback? onRequireLogin;
  final Function(String)? onSort;
  final String? sortColumn;
  final bool sortAscending;
  final List<ChatMessage> messages;
  final bool isStreaming;
  final Function(String, String) onSendMessage;
  final String? lastScreenQuery;
  // Notify parent when user switches between Query/Filters context so the
  // table can execute the appropriate screen.
  final void Function(RightPanelMode mode)? onMobilePanelSwitch;

  const HomeScreenMobile({
    Key? key,
    required this.isLoggedIn,
    required this.isOwner,
    this.initialQuery,
    this.initialColumns,
    this.title,
    this.description,
    this.onDelete,
    this.onBack,
    required this.currentTable,
    required this.isLoadingStocks,
    required this.stocksPerPage,
    required this.currentPage,
    required this.totalStocks,
    required this.totalPages,
    required this.onPageChange,
    required this.onEditColumns,
    required this.onSaveTable,
  required this.onExecuteQuery,
    this.onSort,
    this.sortColumn,
    this.sortAscending = true,
    required this.messages,
    required this.isStreaming,
    required this.onSendMessage,
    this.lastScreenQuery,
  this.onMobilePanelSwitch,
    this.availableRanges = const {},
    this.activeFilters = const {},
    this.filtersVersion = 0,
    this.onFiltersChanged,
    this.onFiltersClear,
    this.onAddFilter,
    this.onRequireLogin,
    this.onResetAll,
  }) : super(key: key);

  @override
  State<HomeScreenMobile> createState() => _HomeScreenMobileState();
}

// File-private: which context to show in the compact bar
enum _MobileContextMode { filters, query }

class _HomeScreenMobileState extends State<HomeScreenMobile>
    with SingleTickerProviderStateMixin {
  static const String kStartingMessage =
      'You can try asking queries like:\n'
      '1) "Make a screen that spots multibaggers like warren buffet"\n'
      '2) "Compare tata motors vs reliance"\n'
      '3) "I want a screen that takes pe ratio, sales and operating profits into consideration and lists out the best stocks"';
  // ThreadID for chat context
  String threadId = '';
  late TabController _tabController;
  late TextEditingController _chatController;
  late TextEditingController _queryController;
  _MobileContextMode _contextMode = _MobileContextMode.query;

  void _navigateToLogin() {
    final rd = Router.of(context).routerDelegate;
    if (rd is RootRouterDelegate) {
      rd.goLogin();
    } else {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => GoogleSignInScreen()));
    }
  }

  Widget _lockedWidget({required String text}) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.lock_outline, size: 48, color: Colors.grey),
        const SizedBox(height: 16),
        Text(text, style: const TextStyle(fontSize: 18, color: Colors.white70)),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () {
            if (widget.onRequireLogin != null) {
              widget.onRequireLogin!();
            } else {
              _navigateToLogin();
            }
          },
          child: const Text('Login'),
        ),
      ],
    ),
  );

  @override
  void initState() {
    super.initState();
  _tabController = TabController(length: 4, vsync: this);
    _chatController = TextEditingController();
    _queryController = TextEditingController();
    // Prefer Filters context if any filters are active; else Query
    _contextMode = (widget.activeFilters.isNotEmpty)
        ? _MobileContextMode.filters
        : _MobileContextMode.query;
    if (widget.lastScreenQuery != null && widget.lastScreenQuery!.isNotEmpty) {
      _queryController.text = widget.lastScreenQuery!;
    }
    _generateThreadId();

    // When switching tabs, trigger appropriate screen execution.
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) return;
      if (_tabController.index == 2) {
        // Query tab
        widget.onMobilePanelSwitch?.call(RightPanelMode.query);
      } else if (_tabController.index == 3) {
        // Filters tab
        widget.onMobilePanelSwitch?.call(RightPanelMode.filter);
      }
    });
  }

  @override
  void didUpdateWidget(covariant HomeScreenMobile oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Sync the Query input with the currently shown screen query so users see
    // and can edit/copy the active query (whether from Query or Filters).
    if ((widget.lastScreenQuery ?? '') != (oldWidget.lastScreenQuery ?? '')) {
      final s = widget.lastScreenQuery ?? '';
      if (s.isNotEmpty) {
        _queryController.text = s;
      }
    }
    // Flip to Filters context the first time filters become active
    if (oldWidget.activeFilters.isEmpty && widget.activeFilters.isNotEmpty) {
      _contextMode = _MobileContextMode.filters;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _chatController.dispose();
    _queryController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _chatController.text.trim();
    if (text.isNotEmpty) {
      widget.onSendMessage(text, threadId);
      _chatController.clear();
    }
  }

  void _executeQuery() {
    final text = _queryController.text.trim();
    if (text.isNotEmpty) {
      // Call parent handler to hit Screener API only
      widget.onExecuteQuery(text);
    }
  }

  void _copyToClipboard(String text) async {
    if (text.trim().isEmpty) return;
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Query copied to clipboard'),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  // Generate a new ThreadID using UUID
  void _generateThreadId() {
    threadId = UniqueKey().toString();
  }

  @override
  Widget build(BuildContext context) {
    // Check if we need to show the AppBar (for saved tables)
    final showAppBar =
        widget.title != null ||
        widget.onBack != null ||
        widget.onDelete != null;

   return Scaffold(
      backgroundColor: AppColors.blackBackground,
      appBar: showAppBar
          ? AppBar(
              backgroundColor: AppColors.cardBackground,
              automaticallyImplyLeading: false,
              title: Row(
                children: [
                  if (!widget.isLoggedIn) ...[                    
                    // Left side: Notabear logo and name
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          'assets/Logo.png',
                          width: 44,
                          height: 44,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Notabear',
                          style: AppTextStyles.heading3.copyWith(
                            fontSize: 16,
                            color: AppColors.accent,
                          ),
                        ),
                      ],
                    ),
                    // Center: Title with proper spacing
                    if (widget.title != null)
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            widget.title!,
                            style: AppTextStyles.heading2.copyWith(fontSize: 18),
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    // Right side: placeholder for balance
                    const SizedBox(width: 52), // roughly same width as logo + text
                  ] else ...[
                    if (widget.onBack != null)
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: widget.onBack,
                      ),
                    if (widget.title != null)
                      Text(widget.title!, style: AppTextStyles.heading2),
                  ],
                ],
              ),
              actions: [
                if ((widget.description ?? '').isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.info_outline, color: Colors.white70),
                    tooltip: 'Description',
                    onPressed: _showDescriptionSheet,
                  ),
                if (widget.isOwner && widget.onDelete != null)
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    tooltip: 'Delete Table',
                    onPressed: widget.onDelete,
                  ),
                // You can add edit button here if you have onEdit callback
                // if (widget.isOwner && widget.onEdit != null)
                //   IconButton(
                //     icon: const Icon(Icons.edit, color: Colors.white70),
                //     tooltip: 'Edit Table',
                //     onPressed: widget.onEdit,
                //   ),
              ],
            )
          : null,
      body: TabBarView(
        controller: _tabController,
        physics: NeverScrollableScrollPhysics(),
        children: [
          _buildStocksTab(),
          widget.isLoggedIn
              ? _buildChatTab()
              : _lockedWidget(text: 'Login required to use chat.'),
          // Query is available without login
          _buildQueryTab(),
          // Filters are available without login
          _buildFiltersTab(),
        ],
      ),
      bottomNavigationBar: Container(
        color: AppColors.cardBackground,
        child: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Stocks', icon: Icon(Icons.table_chart)),
            Tab(text: 'Chat', icon: Icon(Icons.chat)),
            Tab(text: 'Query', icon: Icon(Icons.search)),
            Tab(text: 'Filters', icon: Icon(Icons.filter_alt_outlined)),
          ],
          labelColor: AppColors.accent,
          unselectedLabelColor: Colors.white70,
          indicatorColor: AppColors.accent,
        ),
      ),
    );
  }

  Widget _buildStocksTab() {
    return Column(
      children: [
        // Compact context bar (no page scroll impact)
        _buildContextBar(),

        // Stock table content
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: widget.currentTable.isNotEmpty
                ? Column(
                    children: [
                      // Stock table
                      Expanded(
                        child: StockTableCard(
                          currentTable: widget.currentTable,
                          selectedColumns: widget.initialColumns ?? [],
                          allColumns: widget.initialColumns ?? [],
                          isLoadingStocks: widget.isLoadingStocks,
                          isLoggedIn: widget.isLoggedIn,
                          onEditColumns: widget.onEditColumns,
                          onSaveTable: widget.onSaveTable,
                          stocksPerPage: widget.stocksPerPage,
                          currentPage: widget.currentPage,
                          onSort: widget.onSort,
                          sortColumn: widget.sortColumn,
                          sortAscending: widget.sortAscending,
                        ),
                      ),

                      // Pagination and stats
                      if (widget.totalPages > 1 || widget.totalStocks > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Column(
                            children: [
                              // Pagination
                              if (widget.totalPages > 1 ||
                                  widget.totalStocks > 0)
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    if (widget.totalPages > 1)
                                      Row(
                                        children: [
                                          IconButton(
                                            icon: const Icon(
                                              Icons.chevron_left,
                                              color: Colors.white,
                                            ),
                                            onPressed:
                                                widget.currentPage > 1 &&
                                                    !widget.isLoadingStocks
                                                ? () => widget.onPageChange(
                                                    widget.currentPage - 1,
                                                  )
                                                : null,
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.cardBackground,
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                            ),
                                            child: Text(
                                              '${widget.currentPage} / ${widget.totalPages}',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.chevron_right,
                                              color: Colors.white,
                                            ),
                                            onPressed:
                                                widget.currentPage <
                                                        widget.totalPages &&
                                                    !widget.isLoadingStocks
                                                ? () => widget.onPageChange(
                                                    widget.currentPage + 1,
                                                  )
                                                : null,
                                          ),
                                        ],
                                      ),
                                    if (widget.totalStocks > 0)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          right: 8.0,
                                        ),
                                        child: Text(
                                          'Total stocks: ${widget.totalStocks}',
                                          style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                    ],
                  )
                : Center(
                    child: Container(
                      padding: const EdgeInsets.all(32),
                      margin: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.table_chart,
                            size: 64,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No stock data available',
                            style: TextStyle(
                              color: Colors.grey[300],
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Use the Query tab to search for stocks\nor Chat tab to get recommendations',
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  // --- Compact context bar & details sheet ---
  Widget _buildContextBar() {
    final hasQuery = (widget.lastScreenQuery ?? '').isNotEmpty;
    final filtersCount = widget.activeFilters.length;
    if (!hasQuery && filtersCount == 0) return const SizedBox.shrink();

    Widget summary;
    if (_contextMode == _MobileContextMode.filters) {
      summary = Row(
        children: [
          const Icon(Icons.filter_alt_outlined, size: 16, color: Colors.white54),
          const SizedBox(width: 6),
          Text(
            filtersCount == 0 ? 'No filters' : 'Filters applied • $filtersCount',
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      );
    } else {
      final q = widget.lastScreenQuery ?? '';
      summary = Row(
        children: [
          const Icon(Icons.article_outlined, size: 16, color: Colors.white54),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              q,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ),
        ],
      );
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          // Simple segmented toggle
          Container(
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                _segButton(
                  icon: Icons.filter_alt_outlined,
                  label: 'Filters',
                  selected: _contextMode == _MobileContextMode.filters,
                  onTap: () {
                    setState(() => _contextMode = _MobileContextMode.filters);
                    widget.onMobilePanelSwitch?.call(RightPanelMode.filter);
                  },
                ),
                _segButton(
                  icon: Icons.search,
                  label: 'Query',
                  selected: _contextMode == _MobileContextMode.query,
                  onTap: () {
                    setState(() => _contextMode = _MobileContextMode.query);
                    widget.onMobilePanelSwitch?.call(RightPanelMode.query);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: summary),
          IconButton(
            icon: const Icon(Icons.expand_more, color: Colors.white70),
            tooltip: 'Details',
            onPressed: _showContextDetails,
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 36, height: 36),
          ),
        ],
      ),
    );
  }

  Widget _segButton({required IconData icon, required String label, required bool selected, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.accent.withOpacity(0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: selected ? AppColors.accent : Colors.white70),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(color: selected ? AppColors.accent : Colors.white70, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  void _showContextDetails() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        if (_contextMode == _MobileContextMode.filters) {
          final chips = _buildFilterChips();
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Filters applied', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                if (chips.isEmpty)
                  const Text('No filters', style: TextStyle(color: Colors.white70))
                else
                  Wrap(spacing: 6, runSpacing: 6, children: chips),
              ],
            ),
          );
        } else {
          final q = widget.lastScreenQuery ?? '';
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text('Screen query', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                    ),
                    IconButton(
                      icon: const Icon(Icons.copy, color: Colors.white70),
                      tooltip: 'Copy',
                      onPressed: q.isEmpty ? null : () => _copyToClipboard(q),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SelectableText(
                  q.isEmpty ? '—' : q,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          );
        }
      },
    );
  }

  void _showDescriptionSheet() {
    final text = widget.description ?? '';
    if (text.isEmpty) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                Icon(Icons.info_outline, color: Colors.white70),
                SizedBox(width: 8),
                Expanded(
                  child: Text('Description', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 320),
              child: SingleChildScrollView(
                child: SelectableText(
                  text,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildFilterChips() {
    final chips = <Widget>[];
    widget.activeFilters.forEach((key, range) {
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
    return chips;
  }

  String _formatNum(double v) => (v % 1 == 0) ? v.toInt().toString() : v.toString();

  Widget _buildQueryTab() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Stock Query', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Expanded(
              child: QueryPanel(
                controller: _queryController,
                isLoading: widget.isLoadingStocks || widget.isStreaming,
                onRun: _executeQuery,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatTab() {
    return Column(
      children: [
        // Description is now accessible via the AppBar info icon on mobile
        Expanded(
          child: widget.messages.isEmpty && !widget.isStreaming
              ? SingleChildScrollView(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    margin: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 64,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Start a conversation',
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Ask questions about stocks or request data analysis',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        Card(
                          color: AppColors.cardBackground,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: SelectionArea(
                              selectionControls: null,
                              child: Theme(
                                data: Theme.of(context).copyWith(
                                  textSelectionTheme:
                                      const TextSelectionThemeData(
                                        selectionHandleColor: Colors.teal,
                                      ),
                                ),
                                child: Text(
                                  kStartingMessage,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount:
                      widget.messages.length + (widget.isStreaming ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (widget.isStreaming && index == widget.messages.length) {
                      return const ChatStreamingStatus(active: true);
                    }
                    final msg = widget.messages[index];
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
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            border: Border(top: BorderSide(color: Colors.grey[800]!)),
          ),
          child: MessageInput(
            controller: _chatController,
            onSend: _sendMessage,
          ),
        ),
      ],
    );
  }

  Widget _buildFiltersTab() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Filters', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600)),
                Row(
                  children: [
                    TextButton(
                      onPressed: widget.onResetAll,
                      child: const Text('Reset all', style: TextStyle(color: Colors.white70)),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: widget.onAddFilter,
                      child: const Text('+ Add Filter'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: FilterPanel(
                key: ValueKey(widget.filtersVersion),
                availableRanges: widget.availableRanges,
                initialFilters: widget.activeFilters,
                isLoading: widget.isLoadingStocks,
                onChanged: (f) => widget.onFiltersChanged?.call(f),
                onClear: widget.onFiltersClear ?? () {},
              ),
            ),
          ],
        ),
      ),
    );
  }
}
