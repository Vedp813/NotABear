import 'dart:math' as math;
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
  /// Whether the underlying table data is being refreshed. When true a
  /// small progress indicator is shown in the panel so the user knows
  /// their filter change is loading results.
  final bool isLoading;

  const FilterPanel({
    super.key,
    required this.availableRanges,
    this.initialFilters = const {},
    required this.onChanged,
    required this.onClear,
    this.isLoading = false,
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
      final min = (rng != null ? (rng['min'] ?? 0.0) : 0.0).toDouble();
      final max = (rng != null ? (rng['max'] ?? min) : min).toDouble();
      // Use stored filter values if present (do not coerce) so users can
      // explicitly set bounds outside the currently available range.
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
        // Show stored values if present; otherwise show available ranges.
        final storedMin = _activeFilters[k]!['min'];
        final storedMax = _activeFilters[k]!['max'];
        final showMin = (storedMin ?? widget.availableRanges[k]?['min'] ?? 0.0).toDouble();
        final showMax = (storedMax ?? widget.availableRanges[k]?['max'] ?? showMin).toDouble();
        _minControllers[k]?.text = showMin.toStringAsFixed(2);
        _maxControllers[k]?.text = showMax.toStringAsFixed(2);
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
    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Note: title is provided by the parent right-panel. Avoid duplicating it here.

              // show a subtle progress indicator when parent is loading the
              // results for the current filters so the user has feedback.
              if (widget.isLoading) const LinearProgressIndicator(minHeight: 3),
              if (widget.isLoading) const SizedBox(height: 8),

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
                        // Use stored values (if present) without coercing to the
                        // currently available range. This preserves user-entered
                        // extremes (e.g. 27.22) even when availableRanges change after
                        // a page fetch. The slider domain will expand to include the
                        // stored values so RangeSlider assertions remain valid.
                        final storedMin = cur['min'];
                        final storedMax = cur['max'];
                        final curMin = (storedMin ?? min).toDouble();
                        final curMax = (storedMax ?? max).toDouble();
                        // Allow the slider domain to include the user's current values
                        // so switching pages does not force the user's chosen min/max
                        // to be clamped away.
                        final sliderMin = math.min(min, curMin);
                        final sliderMax = math.max(max, curMax);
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
                                  min: sliderMin,
                                  max: sliderMax,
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
                                          // Accept user-entered value even if it's outside the
                                          // current availableRanges. The slider domain will
                                          // include it so the user can navigate back.
                                          _activeFilters[k]!['min'] = v;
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
                                          _activeFilters[k]!['max'] = v;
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
                                        // Parse the text fields and commit the values, then
                                        // notify parent so Apply works even if the user
                                        // didn't press Enter in the field. Do NOT coerce the
                                        // parsed values to the current availableRanges here;
                                        // we want to preserve user-entered extremes and widen
                                        // the slider domain instead.
                                        final minText = _minControllers[k]?.text ?? '';
                                        final maxText = _maxControllers[k]?.text ?? '';
                                        final parsedMin = double.tryParse(minText);
                                        final parsedMax = double.tryParse(maxText);
                                        _activeFilters[k]!['min'] = parsedMin;
                                        _activeFilters[k]!['max'] = parsedMax;
                                        _minControllers[k]?.text = (_activeFilters[k]!['min'] ?? sliderMin).toDouble().toStringAsFixed(2);
                                        _maxControllers[k]?.text = (_activeFilters[k]!['max'] ?? sliderMax).toDouble().toStringAsFixed(2);
                                        _notify();
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Filter applied')));
                                        setState(() {});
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
        ),

        if (widget.isLoading)
          // overlay a translucent scrim with a centered spinner so the user
          // clearly sees that results are being refreshed for their filters.
          Positioned.fill(
            child: Container(
              color: Colors.black54,
              alignment: Alignment.center,
              child: const SizedBox(width: 56, height: 56, child: CircularProgressIndicator(strokeWidth: 4.0)),
            ),
          ),
      ],
    );
  }
}
