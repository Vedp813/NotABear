import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
// ...existing code...

/// FilterPanel is dynamic: it accepts a set of available numeric ranges and
/// lets the user add/remove filters, each displayed as an expansion panel with
/// a RangeSlider and numeric inputs. It notifies the parent via `onChanged`
/// whenever active filters change. It also supports onClear.
class FilterPanel extends StatefulWidget {
  /// availableRanges: map of columnKey -> { 'min': double, 'max': double }
  final Map<String, Map<String, double>> availableRanges;

  /// initial active filters: map of columnKey -> { 'min': double?, 'max': double? }
  final Map<String, Map<String, double?>> initialFilters;

  /// Called whenever active filters change (real-time).
  final void Function(Map<String, Map<String, double?>>) onChanged;

  /// Called when user presses Clear (resets all filters)
  final VoidCallback onClear;

  const FilterPanel({
    super.key,
    required this.availableRanges,
    this.initialFilters = const {},
    required this.onChanged,
    required this.onClear,
  });

  @override
  State<FilterPanel> createState() => _FilterPanelState();
}

class _FilterPanelState extends State<FilterPanel> {
  late Map<String, Map<String, double?>> _activeFilters;
  late List<String> _availableKeys;
  final Map<String, bool> _expanded = {};
  final Map<String, TextEditingController> _minControllers = {};
  final Map<String, TextEditingController> _maxControllers = {};
  // (no defaults here; parent controls which filters are active initially)

  @override
  void initState() {
    super.initState();
    _activeFilters = Map.fromEntries(widget.initialFilters.entries
        .map((e) => MapEntry(e.key, {'min': e.value['min'], 'max': e.value['max']})));
    _availableKeys = widget.availableRanges.keys.toList();
    for (var k in _availableKeys) {
      _expanded[k] = false;
    }
    // ensure controllers for any initial filters
    _ensureControllersForKeys();
    if (kDebugMode) {
      // ignore: avoid_print
      print('FilterPanel.initState initial order: ${_activeFilters.keys.toList()}');
    }
    // Note: do not insert default filters here. The parent should manage
    // initial active filters so Add Filter / Edit Columns dialog and the
    // panel remain in sync.
  }

  void _ensureControllersForKeys() {
    for (var entry in _activeFilters.entries) {
      final k = entry.key;
      final cur = entry.value;
      final rng = widget.availableRanges[k];
      final min = (rng != null ? (rng['min'] ?? 0.0) : (cur['min'] ?? 0.0)).toDouble();
      final max = (rng != null ? (rng['max'] ?? min) : (cur['max'] ?? min)).toDouble();
      final curMin = (cur['min'] ?? min).toDouble();
      final curMax = (cur['max'] ?? max).toDouble();
      _minControllers.putIfAbsent(k, () => TextEditingController(text: curMin.toStringAsFixed(2)));
      _maxControllers.putIfAbsent(k, () => TextEditingController(text: curMax.toStringAsFixed(2)));
    }
  }

  @override
  void didUpdateWidget(covariant FilterPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    // update available keys if changed
    _availableKeys = widget.availableRanges.keys.toList();
    for (var k in _availableKeys) _expanded.putIfAbsent(k, () => false);
    // If the set of keys changed (structural change like add/remove/reorder),
    // sync local active filters. If only values changed (slider moves), keep
    // local state to avoid collapsing / resetting UI while the user interacts.
    final oldKeys = oldWidget.initialFilters.keys.toList();
    final newKeys = widget.initialFilters.keys.toList();
    if (!listEquals(oldKeys, newKeys)) {
      // dispose controllers for keys that will be removed
      final removed = oldKeys.where((k) => !newKeys.contains(k));
      for (var k in removed) {
        _minControllers.remove(k)?.dispose();
        _maxControllers.remove(k)?.dispose();
        _expanded.remove(k);
      }

      _activeFilters = Map.fromEntries(widget.initialFilters.entries
          .map((e) => MapEntry(e.key, {'min': e.value['min'], 'max': e.value['max']})));
      // ensure controllers exist for new/remaining keys and update texts
      _ensureControllersForKeys();
      for (var k in _activeFilters.keys) {
        _minControllers[k]?.text = (_activeFilters[k]!['min'] ?? widget.availableRanges[k]?['min'] ?? 0.0).toDouble().toStringAsFixed(2);
        _maxControllers[k]?.text = (_activeFilters[k]!['max'] ?? widget.availableRanges[k]?['max'] ?? 0.0).toDouble().toStringAsFixed(2);
      }
      // ensure expansion entries exist for any new keys and default them to
      // collapsed (false).
      for (var k in _activeFilters.keys) _expanded.putIfAbsent(k, () => false);
      if (kDebugMode) {
        // ignore: avoid_print
        print('FilterPanel.didUpdateWidget structural change, new order: ${_activeFilters.keys.toList()}');
      }
    }
  }

  @override
  void dispose() {
    for (var c in _minControllers.values) {
      c.dispose();
    }
    for (var c in _maxControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  double? _coerceToRangeMin(String key, double? v) {
    final r = widget.availableRanges[key];
    if (r == null) return v;
    final min = r['min'] ?? 0.0;
    final max = r['max'] ?? min;
    if (v == null) return min;
    return v.clamp(min, max);
  }

  double? _coerceToRangeMax(String key, double? v) {
    final r = widget.availableRanges[key];
    if (r == null) return v;
    final min = r['min'] ?? 0.0;
    final max = r['max'] ?? min;
    if (v == null) return max;
    return v.clamp(min, max);
  }

  void _notify() {
    widget.onChanged(Map.fromEntries(_activeFilters.entries.map((e) => MapEntry(e.key, {'min': e.value['min'], 'max': e.value['max']}))));
  }

  void _removeFilter(String key) {
    _activeFilters.remove(key);
    _minControllers.remove(key)?.dispose();
    _maxControllers.remove(key)?.dispose();
    _notify();
    setState(() {});
  }

  bool availableToAdd() => _availableKeys.any((k) => !_activeFilters.containsKey(k));

  String _labelFor(String key) {
    // Use the raw column key as the label so the name stays identical to
    // the backend column name (per UX request).
    return key;
  }

  @override
  Widget build(BuildContext context) {
    // Ensure expansion state entries exist for every active filter key.
  for (var k in _activeFilters.keys) _expanded.putIfAbsent(k, () => false);
  // ensure controllers exist for any active keys (in case values changed)
  _ensureControllersForKeys();
    // Only render filters that have available ranges in the current data.
    // Preserve the insertion order coming from the parent `_activeFilters` so
    // that reordering in the Add Filter dialog is reflected here.
    final keys = _activeFilters.keys.where((k) => widget.availableRanges.containsKey(k)).toList();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Note: title is provided by the parent right-panel. Avoid duplicating it here.

          keys.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text('No filters added yet. Use "+ Add Filter" to pick columns.', style: Theme.of(context).textTheme.bodyMedium),
                  ),
                )
              : ExpansionPanelList(
            expansionCallback: (i, open) => setState(() {
              final k = keys[i];
              final prev = _expanded[k] ?? false;
              _expanded[k] = !prev;
              if (kDebugMode) {
                // ignore: avoid_print
                print('Expansion toggle for $k: $prev -> ${_expanded[k]} (index $i)');
              }
            }),
            children: keys.map((k) {
              final rng = widget.availableRanges[k]!;
              final cur = _activeFilters[k]!;
              final min = rng['min'] ?? 0.0;
              final max = rng['max'] ?? min;
              final curMin = (cur['min'] ?? min).toDouble();
              final curMax = (cur['max'] ?? max).toDouble();
              return ExpansionPanel(
                canTapOnHeader: true,
                headerBuilder: (context, isOpen) => ListTile(
                  title: Text(_labelFor(k), style: const TextStyle(fontWeight: FontWeight.w600)),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _removeFilter(k),
                  ),
                ),
                body: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Column(
                    children: [
                      RangeSlider(
                        values: RangeValues(curMin, curMax),
                        min: min,
                        max: max,
                        labels: RangeLabels(curMin.toStringAsFixed(2), curMax.toStringAsFixed(2)),
                        onChanged: (rv) {
                          _activeFilters[k]!['min'] = rv.start;
                          _activeFilters[k]!['max'] = rv.end;
                          // update controllers so textfields reflect slider
                          _minControllers[k]?.text = rv.start.toStringAsFixed(2);
                          _maxControllers[k]?.text = rv.end.toStringAsFixed(2);
                          if (kDebugMode) {
                            // ignore: avoid_print
                            print('RangeSlider.onChanged for $k -> ${rv.start}, ${rv.end}; expanded=${_expanded[k]}');
                          }
                          _notify();
                          setState(() {});
                        },
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _minControllers[k],
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(hintText: 'Min'),
                              onSubmitted: (s) {
                                final v = double.tryParse(s);
                                _activeFilters[k]!['min'] = _coerceToRangeMin(k, v);
                                // normalize text to clamped value
                                final newMin = (_activeFilters[k]!['min'] ?? min).toDouble();
                                _minControllers[k]?.text = newMin.toStringAsFixed(2);
                                _notify();
                                setState(() {});
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: _maxControllers[k],
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(hintText: 'Max'),
                              onSubmitted: (s) {
                                final v = double.tryParse(s);
                                _activeFilters[k]!['max'] = _coerceToRangeMax(k, v);
                                final newMax = (_activeFilters[k]!['max'] ?? max).toDouble();
                                _maxControllers[k]?.text = newMax.toStringAsFixed(2);
                                _notify();
                                setState(() {});
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          ElevatedButton(
                            onPressed: () {
                              // commit current values (already applied via onChanged)
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Filter applied')));
                            },
                            child: const Text('Apply'),
                          ),
                          const SizedBox(width: 12),
                          TextButton(
                            onPressed: () {
                              _activeFilters[k]!['min'] = min;
                              _activeFilters[k]!['max'] = max;
                              _notify();
                              setState(() {});
                            },
                            child: const Text('Reset'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                isExpanded: _expanded[k] ?? false,
              );
            }).toList(),
          ),

          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
