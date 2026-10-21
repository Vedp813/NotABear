import 'package:flutter/material.dart';

import '../../constants/app_theme.dart';
import '../../constants/header_meta.dart';
import '../../services/company_service.dart';
import '../../widgets/main_layout.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../main.dart' show RootRouterDelegate;

class CompanyDetailScreen extends StatelessWidget {
  final String ticker;
  const CompanyDetailScreen({Key? key, required this.ticker}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Render the company details inside the MainLayout so the top nav is shown.
    // Use -1 for selectedIndex so the company page is not visually grouped
    // with the 'Home' tab (no tab appears selected).
    return MainLayout(
      selectedIndex: -1,
      onTabSelected: (int idx) {
        final rd = Router.of(context).routerDelegate;
        if (rd is RootRouterDelegate) {
          switch (idx) {
            case 0:
              rd.goHome();
              break;
            case 1:
              // clear any stacked routes and go to screens
              rd.goToScreensAndClearStack();
              break;
            // Removed: Signals discontinued (trade-idea service storage gone)
            // case 2:
              // rd.goSignals();
              // break;
            // Removed: payments discontinued (Razorpay gone)
            // case 3:
              // rd.goPayments();
              // break;
            default:
              rd.goHome();
          }
        } else {
          // Fallback navigation for non-router environments
          switch (idx) {
            case 0:
              Navigator.of(context).pushNamed('/');
              break;
            case 1:
              Navigator.of(context).pushNamed('/screens');
              break;
            // Removed: Signals discontinued (trade-idea service storage gone)
            // case 2:
              // Navigator.of(context).pushNamed('/signals');
              // break;
            // Removed: payments discontinued (Razorpay gone)
            // case 3:
              // Navigator.of(context).pushNamed('/payments');
              // break;
            default:
              Navigator.of(context).pushNamed('/');
          }
        }
      },
      child: CompanyDetailContent(ticker: ticker),
    );
  }
}

class CompanyDetailContent extends StatefulWidget {
  final String ticker;
  const CompanyDetailContent({Key? key, required this.ticker}) : super(key: key);

  @override
  State<CompanyDetailContent> createState() => _CompanyDetailContentState();
}

class _CompanyDetailContentState extends State<CompanyDetailContent> {
  Map<String, dynamic>? _data;
  bool _loading = true;
  String? _error;
  final List<String> _addedRatios = [];
  List<String> _preferredRatios = [];
  final TextEditingController _ratioSearchCtrl = TextEditingController();
  List<String> _ratioSuggestions = [];
  bool _showRatioSuggestions = false;
  

  @override
  void initState() {
    super.initState();
    _fetch();
    _fetchPreferredRatios();
  }

  String _formatNumber(dynamic value) {
    if (value == null) return '—';
    final s = value.toString();
    final n = double.tryParse(s);
    if (n == null) return s;
    // Represent large numbers in human-friendly units (Cr / L / K)
    if (n.abs() >= 10000000) return (n / 10000000).toStringAsFixed(2);
    if (n.abs() >= 100000) return (n / 100000).toStringAsFixed(2);
    if (n % 1 == 0) return n.toStringAsFixed(0);
    return n.toStringAsFixed(2);
  }

  @override
  void dispose() {
    _ratioSearchCtrl.dispose();
    super.dispose();
  }

  void _updateRatioSuggestions(String q) {
    if (q.trim().isEmpty || _data == null) {
      setState(() {
        _ratioSuggestions = [];
        _showRatioSuggestions = false;
      });
      return;
    }
    final visibleBase = _preferredRatios.isNotEmpty
        ? Set<String>.from(_preferredRatios)
        : <String>{
            'current_price',
            'market_capitalization',
            'price_to_earning',
            'price_to_book_value',
            'dividend_yield',
            'return_on_equity',
            'profit_after_tax',
            'sales',
            'return_on_capital_employed',
            'debt_to_equity',
          };
    final alreadyShown = <String>{...visibleBase, ..._addedRatios};
    final allKeys = _data!.keys.map((e) => e.toString()).toList();
    final qn = q.toLowerCase();
    final suggestions = allKeys
        .where((k) => !alreadyShown.contains(k))
        .where((k) => k.replaceAll('_', ' ').toLowerCase().contains(qn))
        .toList()
      ..sort((a, b) => a.compareTo(b));
    setState(() {
      _ratioSuggestions = suggestions;
      _showRatioSuggestions = suggestions.isNotEmpty;
    });
  }

  void _addRatioToScreen(String key) {
    if (key.isEmpty) return;
    if (_preferredRatios.contains(key) || _addedRatios.contains(key)) return;
    setState(() {
      _addedRatios.add(key);
      _ratioSearchCtrl.clear();
      _ratioSuggestions = [];
      _showRatioSuggestions = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${_labelForKey(key)} added', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w700)),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _fetchPreferredRatios() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      final token = await user?.getIdToken();
      if (token == null || token.isEmpty) return;
      final list = await fetchUserPreferredRatios(token: token);
      setState(() {
        _preferredRatios = list;
      });
    } catch (e) {
      // Soft-fail: just don't apply preferences if the API fails
    }
  }

  String _labelForKey(String key) {
    // Prefer the centralized header metadata. Fall back to a readable key.
    final meta = headerMeta[key];
    if (meta != null && (meta['label']?.isNotEmpty ?? false)) return meta['label']!;
    return key.replaceAll('_', ' ');
  }

  String _formatValueForKey(String key, dynamic value) {
    if (value == null) return '—';
    final meta = headerMeta[key];
    final unit = meta?['unit'] ?? '';
    // Try numeric parse for nicer formatting when appropriate
    final n = double.tryParse(value.toString());

    if (unit.contains('%')) {
      // show as percentage
      return '${value.toString()} %';
    }

    if (unit.contains('₹')) {
      // currency formatting. If unit references Crores show Cr. suffix.
      final inCr = unit.contains('Cr');
      final formatted = n != null ? _formatNumber(n) : value.toString();
      return inCr ? '₹ $formatted Cr.' : '₹ $formatted';
    }

    // Fallbacks for some legacy keys where unit wasn't present in headerMeta
    if (key.endsWith('growth_3years') || key == 'promoter_holding' || key == 'return_over_1year') {
      return '${value.toString()} %';
    }

    if (n != null) return _formatNumber(n);
    return value.toString();
  }

  

  Widget _smallStat(String title, dynamic value) {
    final txt = value == null ? '—' : value.toString();
    return Container(
      constraints: const BoxConstraints(minWidth: 160, maxWidth: 260),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.darkBackground,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 6),
          Text(txt, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
        ],
      ),
    );
  }

  void _openEditRatios(BuildContext context) {
    final map = Map<String, dynamic>.from(_data ?? {});
    final keys = map.keys.toList();
    showDialog<void>(
      context: context,
      barrierColor: Colors.transparent, // remove dark scrim behind dialog
      builder: (dctx) {
        String query = '';
        // preselect currently shown keys (preferred or default) and any added
        final baseKeys = _preferredRatios.isNotEmpty
            ? List<String>.from(_preferredRatios)
            : <String>[
                'current_price',
                'market_capitalization',
                'price_to_earning',
                'price_to_book_value',
                'dividend_yield',
                'return_on_equity',
                'profit_after_tax',
                'sales',
                'return_on_capital_employed',
                'debt_to_equity',
              ];
        final selected = <String>{...baseKeys, ..._addedRatios};
        return StatefulBuilder(builder: (ctx, setStateDialog) {
          final filtered = keys
              .where((k) => k.replaceAll('_', ' ').toLowerCase().contains(query.toLowerCase()))
              .toList()
            ..sort((a, b) {
              final sa = selected.contains(a);
              final sb = selected.contains(b);
              if (sa != sb) return sa ? -1 : 1; // selected first
              return a.compareTo(b);
            });
          return AlertDialog(
            backgroundColor: AppColors.cardBackground,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            clipBehavior: Clip.hardEdge,
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Edit Ratios', style: TextStyle(color: Colors.white)),
                IconButton(
                  onPressed: () => Navigator.of(dctx).pop(),
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
              ],
            ),
            content: SizedBox(
              width: 720,
              height: 420,
              child: Column(
                children: [
                  TextField(
                    decoration: InputDecoration(
                      hintText: 'Search ratios...',
                      filled: true,
                      fillColor: AppColors.surfaceColor,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: AppColors.borderColor)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                    onChanged: (v) => setStateDialog(() => query = v),
                  ),
                  const SizedBox(height: 8),
                  const Divider(height: 1, color: AppColors.borderColor),
                  Expanded(
                    child: filtered.isEmpty
                        ? Center(child: Text('No matches', style: TextStyle(color: Colors.white70)))
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              color: AppColors.surfaceColor,
                              child: ScrollConfiguration(
                                behavior: const ScrollBehavior().copyWith(overscroll: false),
                                child: ListView.builder(
                                  padding: EdgeInsets.zero,
                                  physics: const ClampingScrollPhysics(),
                                  itemCount: filtered.length,
                                  itemBuilder: (i, idx) {
                                    final key = filtered[idx];
                                    final label = key.replaceAll('_', ' ');
                                    final val = map[key];
                                    final isSelected = selected.contains(key);
                                    return ListTile(
                                      // Remove dark background for selected items so it doesn't read as spilling beyond the list area
                                      selected: isSelected,
                                      title: Text(label, style: const TextStyle(color: Colors.white)),
                                      subtitle: Text(val?.toString() ?? '—', style: const TextStyle(color: Colors.white70)),
                                      trailing: IconButton(
                                        icon: Icon(isSelected ? Icons.check_box : Icons.check_box_outline_blank, color: AppColors.accent),
                                        onPressed: () => setStateDialog(() {
                                          if (isSelected)
                                            selected.remove(key);
                                          else
                                            selected.add(key);
                                        }),
                                      ),
                                      onTap: () => setStateDialog(() {
                                        if (isSelected)
                                          selected.remove(key);
                                        else
                                          selected.add(key);
                                      }),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dctx).pop(),
                child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent),
                onPressed: () async {
                  // Persist the entire selected set as user's preferences
                  final newList = selected.toList();
                  try {
                    final user = FirebaseAuth.instance.currentUser;
                    final token = await user?.getIdToken();
                    if (token != null && token.isNotEmpty) {
                      await saveUserPreferredRatios(token: token, ratios: newList);
                    }
                    setState(() {
                      _preferredRatios = newList;
                      _addedRatios.clear();
                    });
                    if (context.mounted) {
                      Navigator.of(dctx).pop();
                      // If token was present we assume user is logged in and preferences were persisted server-side
                      final msg = (token != null && token.isNotEmpty) ? 'Ratio Preferences Saved' : 'Ratio Preferences Changed';
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(msg, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w700)),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to save: $e'), backgroundColor: Colors.redAccent),
                      );
                    }
                  }
                },
                child: const Text('Save'),
              ),
            ],
          );
        });
      },
    );
  }

  Future<void> _fetch() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final map = await fetchCompanyDetails(widget.ticker);
      setState(() {
        _data = map;
        _loading = false;
      });
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('404')) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          showDialog<void>(
            context: context,
            builder: (dctx) => AlertDialog(
              title: const Text('No data'),
              content: const Text('No data available currently to be shown.'),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(dctx).pop();
                    if (mounted && Navigator.of(context).canPop()) Navigator.of(context).pop();
                  },
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        });
        setState(() {
          _loading = false;
          _error = null;
        });
        return;
      }

      setState(() {
        _error = '$e';
        _loading = false;
      });
    }
  }

  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // keep internal AppBar empty because MainLayout provides top nav;
      appBar: AppBar(
        // hide the local app bar title so the company name starts directly below the top navbar
        title: null,
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 0,
      ),
      backgroundColor: AppColors.blackBackground,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!, style: const TextStyle(color: Colors.red)))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header: large name + price row
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: InkWell(
                          onTap: () {
                            final rd = Router.of(context).routerDelegate;
                            if (rd is RootRouterDelegate) {
                              rd.goHome();
                            } else {
                              Navigator.of(context).pushNamed('/');
                            }
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _data?['name'] ?? widget.ticker,
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Text(_data?['current_price'] == null ? '—' : '₹ ${_formatNumber(_data?['current_price'])}', style: const TextStyle(color: AppColors.accent, fontSize: 20, fontWeight: FontWeight.bold)),
                                  const SizedBox(width: 12),
                                  if (_data?['return_over_1year'] != null)
                                    Text('${_data!['return_over_1year'].toString()} %', style: const TextStyle(color: AppColors.positive)),
                                  const SizedBox(width: 12),
                                  if (_data?['industry'] != null) Text(_data!['industry'], style: const TextStyle(color: Colors.white70)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Summary card with key metrics
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.borderColor),
                        ),
                        child: Column(
                          children: [
                            // unified responsive grid for all metrics
                            LayoutBuilder(builder: (ctx, constraints) {
                              // Build from user preferred ratios if available; otherwise fallback to default set
                              final keys = _preferredRatios.isNotEmpty
                                  ? _preferredRatios
                                  : <String>[
                                      'current_price',
                                      'market_capitalization',
                                      'price_to_earning',
                                      'price_to_book_value',
                                      'dividend_yield',
                                      'return_on_equity',
                                      'profit_after_tax',
                                      'sales',
                                      'return_on_capital_employed',
                                      'debt_to_equity',
                                    ];

                              final items = <Widget>[
                                // Always include High/Low if present
                                ...keys.map((k) => _smallStat(_labelForKey(k), _formatValueForKey(k, _data?[k]))),
                                if (_data?['high'] != null || _data?['low'] != null)
                                  _smallStat('High / Low', '₹ ${_data?['high'] ?? '—'} / ${_data?['low'] ?? '—'}'),
                                // include any added ratios appended to the end
                                ..._addedRatios.map((r) => _smallStat(_labelForKey(r), _formatValueForKey(r, _data?[r]))),
                              ];

                              // decide columns based on available width: wide -> 5, medium -> 4/3, small -> 1
                              final w = constraints.maxWidth;
                              int columns;
                              if (w >= 1200) columns = 5;
                              else if (w >= 1000) columns = 4;
                              else if (w >= 700) columns = 3;
                              else columns = 1;

                              const spacing = 12.0;
                              final itemWidth = (w - spacing * (columns - 1)) / columns;

                              return Wrap(
                                spacing: spacing,
                                runSpacing: spacing,
                                children: items.map((child) => SizedBox(width: itemWidth.clamp(160, w), child: child)).toList(),
                              );
                            }),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Add ratio input + Edit Ratios button
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _ratioSearchCtrl,
                              decoration: InputDecoration(
                                hintText: 'eg. Price to Earnings',
                                filled: true,
                                fillColor: AppColors.surfaceColor,
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: AppColors.borderColor)),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              ),
                              onChanged: _updateRatioSuggestions,
                              onSubmitted: (v) {
                                if (_ratioSuggestions.isNotEmpty) {
                                  _addRatioToScreen(_ratioSuggestions.first);
                                } else {
                                  // try exact match by normalized label
                                  final norm = v.trim().toLowerCase();
                                  final key = (_data?.keys.map((e) => e.toString()) ?? const Iterable<String>.empty())
                                      .firstWhere(
                                        (k) => k == norm || k.replaceAll('_', ' ').toLowerCase() == norm,
                                        orElse: () => '',
                                      );
                                  if (key.isNotEmpty) _addRatioToScreen(key);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          TextButton.icon(
                            onPressed: () => _openEditRatios(context),
                            icon: const Icon(Icons.edit, color: AppColors.accent),
                            label: const Text('EDIT RATIOS', style: TextStyle(color: AppColors.accent)),
                            style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14)),
                          ),
                        ],
                      ),

                      // inline suggestions dropdown under the search field
                      if (_showRatioSuggestions)
                        Container(
                          margin: const EdgeInsets.only(top: 8),
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.borderColor),
                          ),
                          constraints: const BoxConstraints(maxHeight: 260),
                          child: ScrollConfiguration(
                            behavior: const ScrollBehavior().copyWith(overscroll: false),
                            child: ListView.builder(
                              padding: EdgeInsets.zero,
                              shrinkWrap: true,
                              itemCount: _ratioSuggestions.length,
                              itemBuilder: (context, index) {
                                final key = _ratioSuggestions[index];
                                final label = _labelForKey(key);
                                final value = _formatValueForKey(key, _data?[key]);
                                return ListTile(
                                  dense: true,
                                  title: Text(label, style: const TextStyle(color: Colors.white)),
                                  subtitle: Text(value, style: const TextStyle(color: Colors.white70)),
                                  trailing: const Icon(Icons.add, color: AppColors.accent),
                                  onTap: () => _addRatioToScreen(key),
                                );
                              },
                            ),
                          ),
                        ),

                      const SizedBox(height: 6),
                    ],
                  ),
                ),
    );
  }

  
}
