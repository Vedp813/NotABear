import 'package:flutter/material.dart';
import '../../constants/app_theme.dart'; // if you have one; otherwise remove
import '../../services/trade_service.dart';
import 'trade_ideas_screen_details.dart';
import 'dart:typed_data';

class TradeIdeasScreen extends StatefulWidget {
  const TradeIdeasScreen({super.key});

  @override
  State<TradeIdeasScreen> createState() => _TradeIdeasScreenState();
}

class _TradeIdeasScreenState extends State<TradeIdeasScreen>
    with SingleTickerProviderStateMixin {
  final _svc = TradeService();

  late TabController _tab;
  final _pageController = PageController();
  int _page = 1;
  final int _limit = 10;
  int _totalPages = 1;
  int _totalTrades = 0;

  bool _loading = false;
  String? _error;
  List<Map<String, dynamic>> _active = [];

  List<Map<String, dynamic>> _inactive = [];
  bool _inactiveLoading = false;
  String? _inactiveError;
  int _inactivePage = 1;
  int _inactiveTotalPages = 1;
  int _inactiveTotalTrades = 0;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    _fetchActive();
    _fetchInactive();
  }

  Future<void> _fetchActive() async {
    setState(() { _loading = true; _error = null; });
    try {
      final rows = await _svc.fetchTrades(
        context: context,
        active: true,
        page: _page,
        limit: _limit,
      );
      setState(() {
        _active = rows;
        // If your API returns total count, set _totalTrades and _totalPages accordingly
        // For now, estimate total pages by checking if we got a full page
        if (rows.length < _limit && _page == 1) {
          _totalTrades = rows.length;
          _totalPages = 1;
        } else {
          // If you have total count, use it here
          _totalTrades = (_page - 1) * _limit + rows.length;
          _totalPages = rows.length < _limit ? _page : _page + 1;
        }
      });
    } catch (e) {
      setState(() => _error = e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error fetching trades: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _fetchInactive() async {
    setState(() { _inactiveLoading = true; _inactiveError = null; });
    try {
      final rows = await _svc.fetchTrades(
        context: context,
        active: false,
        page: _inactivePage,
        limit: _limit,
      );
      setState(() {
        _inactive = rows;
        // Calculate total trades and pages for inactive just like active
        if (rows.length < _limit && _inactivePage == 1) {
          _inactiveTotalTrades = rows.length;
          _inactiveTotalPages = 1;
        } else {
          _inactiveTotalTrades = (_inactivePage - 1) * _limit + rows.length;
          _inactiveTotalPages = rows.length < _limit ? _inactivePage : _inactivePage + 1;
        }
      });
    } catch (e) {
      setState(() => _inactiveError = e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error fetching inactive trades: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _inactiveLoading = false);
    }
  }

  void _nextPage() {
    setState(() => _page = _page + 1);
    _fetchActive();
    _pageController.jumpToPage(0);
  }

  void _prevPage() {
    if (_page == 1) return;
    setState(() => _page = _page - 1);
    _fetchActive();
    _pageController.jumpToPage(0);
  }

  void _inactiveNextPage() {
    setState(() => _inactivePage = _inactivePage + 1);
    _fetchInactive();
    _pageController.jumpToPage(0);
  }

  void _inactivePrevPage() {
    if (_inactivePage == 1) return;
    setState(() => _inactivePage = _inactivePage - 1);
    _fetchInactive();
    _pageController.jumpToPage(0);
  }

  @override
  void dispose() {
    _tab.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bg = AppColors.cardBackground;
    return Scaffold(
      backgroundColor: AppColors.blackBackground,
      body: Column(
        children: [
          TabBar(
            controller: _tab,
            tabs: const [
              Tab(text: 'Active'),
              Tab(text: 'Inactive'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tab,
              children: [
                _buildActive(),
                _buildInactive(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActive() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Could not load trades:\n$_error',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.redAccent),
          ),
        ),
      );
    }
    if (_active.isEmpty) {
      return const Center(
        child: Text('No active trades right now.', style: TextStyle(color: Colors.white70)),
      );
    }

    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Use 1 column for mobile, 2 for tablet, 3+ for desktop
              int crossAxisCount = 3;
              double aspectRatio = 0.8;
              if (constraints.maxWidth < 600) {
                crossAxisCount = 1;
                aspectRatio = 1.2;
              } else if (constraints.maxWidth < 900) {
                crossAxisCount = 2;
                aspectRatio = 1.0;
              }
              return GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  childAspectRatio: aspectRatio,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: _active.length,
                itemBuilder: (context, i) {
                  final t = _active[i];
                  return _TradeCard(
                    trade: t,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => TradeIdeasScreenDetails(trade: t),
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    tooltip: 'Previous list page',
                    onPressed: _page > 1 && !_loading ? _prevPage : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  ..._smartPagination(
                    totalPages: _totalPages,
                    currentPage: _page,
                    isBusy: _loading,
                    onTap: (p) {
                      setState(() => _page = p);
                      _fetchActive();
                    },
                  ),
                  IconButton(
                    tooltip: 'Next list page',
                    onPressed: _page < _totalPages && !_loading ? _nextPage : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
            ),
            Text('Total trades: $_totalTrades', style: const TextStyle(color: Colors.white38, fontSize: 14)),
            const SizedBox(width: 16),
          ],
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildInactive() {
    if (_inactiveLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_inactiveError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Could not load trades:\n$_inactiveError',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.redAccent),
          ),
        ),
      );
    }
    if (_inactive.isEmpty) {
      return const Center(
        child: Text('No inactive trades right now.', style: TextStyle(color: Colors.white70)),
      );
    }
    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              int crossAxisCount = 3;
              double aspectRatio = 0.8;
              if (constraints.maxWidth < 600) {
                crossAxisCount = 1;
                aspectRatio = 1.2;
              } else if (constraints.maxWidth < 900) {
                crossAxisCount = 2;
                aspectRatio = 1.0;
              }
              return GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  childAspectRatio: aspectRatio,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: _inactive.length,
                itemBuilder: (context, i) {
                  final t = _inactive[i];
                  return _TradeCard(
                    trade: t,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => TradeIdeasScreenDetails(trade: t),
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    tooltip: 'Previous list page',
                    onPressed: _inactivePage > 1 && !_inactiveLoading ? _inactivePrevPage : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  ..._smartPagination(
                    totalPages: _inactiveTotalPages,
                    currentPage: _inactivePage,
                    isBusy: _inactiveLoading,
                    onTap: (p) {
                      setState(() => _inactivePage = p);
                      _fetchInactive();
                    },
                  ),
                  IconButton(
                    tooltip: 'Next list page',
                    onPressed: _inactivePage < _inactiveTotalPages && !_inactiveLoading ? _inactiveNextPage : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
            ),
            Text('Total trades: $_inactiveTotalTrades', style: const TextStyle(color: Colors.white38, fontSize: 14)),
            const SizedBox(width: 16),
          ],
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  List<Widget> _smartPagination({
    required int totalPages,
    required int currentPage,
    required bool isBusy,
    required ValueChanged<int> onTap,
  }) {
    final widgets = <Widget>[];
    void add(int p) {
      final isCur = p == currentPage;
      widgets.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isCur ? AppColors.accent : AppColors.cardBackground,
              foregroundColor: isCur ? Colors.white : AppColors.textPrimary,
              minimumSize: const Size(36, 36),
              padding: EdgeInsets.zero,
            ),
            onPressed: (!isBusy && p != currentPage) ? () => onTap(p) : null,
            child: Text('$p'),
          ),
        ),
      );
    }
    if (totalPages <= 7) {
      for (var i = 1; i <= totalPages; i++) add(i);
    } else {
      add(1);
      if (currentPage > 4) widgets.add(const _Ellipsis());
      final start = (currentPage - 2).clamp(2, totalPages - 1);
      final end = (currentPage + 2).clamp(2, totalPages - 1);
      for (var i = start; i <= end; i++) add(i);
      if (currentPage < totalPages - 3) widgets.add(const _Ellipsis());
      add(totalPages);
    }
    return widgets;
  }
}

class _Ellipsis extends StatelessWidget {
  const _Ellipsis();
  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 4),
      child: Text('...', style: TextStyle(color: Colors.white70)),
    );
  }
}

// Move _TradeCard to top-level
class _TradeCard extends StatelessWidget {
  final Map<String, dynamic> trade;
  final VoidCallback onTap;

  const _TradeCard({
    required this.trade,
    required this.onTap,
  });

  Widget _imagePlaceholder() {
    return Container(
      color: const Color(0xFF2A2A2A),
      child: const Center(
        child: Icon(Icons.image_not_supported, color: Colors.white54, size: 48),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = '${trade["stock_name"] ?? ""}';
    final ticker = '${trade["stock_ticker"] ?? ""}';
    final entry = '${trade["entry_range"] ?? "-"}';
    final exit = '${trade["exit_range"] ?? "-"}';
    final id = trade["_id"]?.toString() ?? "";
    final svc = TradeService();

    final isMobile = MediaQuery.of(context).size.width < 600;
    return Padding(
      padding: const EdgeInsets.all(8),
      child: InkWell(
        onTap: onTap,
        child: Card(
          color: const Color(0xFF1E1E1E),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: isMobile
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                      child: SizedBox(
                        height: 180,
                        child: id.isEmpty
                            ? _imagePlaceholder()
                            : FutureBuilder<Uint8List?>(
                                future: svc.fetchTradeImage(context: context, id: id),
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState == ConnectionState.waiting) {
                                    return const Center(child: CircularProgressIndicator());
                                  }
                                  if (snapshot.hasError || snapshot.data == null) {
                                    return _imagePlaceholder();
                                  }
                                  return Image.memory(
                                    snapshot.data!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => _imagePlaceholder(),
                                  );
                                },
                              ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Center(
                            child: Text('$name ($ticker)',
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(child: _pill('Entry', entry)),
                              const SizedBox(width: 4),
                              Expanded(child: _pill('Exit', exit)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 3,
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                        child: id.isEmpty
                            ? _imagePlaceholder()
                            : FutureBuilder<Uint8List?>(
                                future: svc.fetchTradeImage(context: context, id: id),
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState == ConnectionState.waiting) {
                                    return const Center(child: CircularProgressIndicator());
                                  }
                                  if (snapshot.hasError || snapshot.data == null) {
                                    return _imagePlaceholder();
                                  }
                                  return Image.memory(
                                    snapshot.data!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => _imagePlaceholder(),
                                  );
                                },
                              ),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Center(
                              child: Text('$name ($ticker)',
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(child: _pill('Entry', entry)),
                                const SizedBox(width: 4),
                                Expanded(child: _pill('Exit', exit)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _pill(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Text('$label: ',
              style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
          Expanded(
            child: Text(value, style: const TextStyle(color: Colors.white), overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}