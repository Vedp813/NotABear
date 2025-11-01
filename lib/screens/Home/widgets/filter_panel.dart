import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../constants/header_meta.dart';

class FilterPanel extends StatefulWidget {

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
  // Persisted slider domains per filter key so bounds don't shrink when
  // new results arrive. Initialized from availableRanges on first use and
  // only expanded if the user enters values outside the initial domain.
  final Map<String, Map<String, double>> _domains = {};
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
      // Initialize persisted domain for this key if missing. Once set, it
      // remains stable (except for expansion) regardless of subsequent
      // availableRanges updates.
      _domains.putIfAbsent(k, () => {'min': min, 'max': max});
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
      // Avoid overwriting local user-applied filters with an empty
      // `widget.initialFilters` which some parents send when they don't
      // intend to reset filters (for example when switching tabs). Only
      // replace local state when the parent actually provides a non-empty
      // set of initial filters. Otherwise preserve _activeFilters so the
      // user's applied min/max values remain visible.
      if (widget.initialFilters.isEmpty) {
        if (kDebugMode) {
          // ignore: avoid_print
          print('FilterPanel.didUpdateWidget: parent provided empty initialFilters; keeping local applied filters');
        }
        return;
      }
      // dispose controllers for keys that will be removed
      final removed = oldKeys.where((k) => !newKeys.contains(k));
      for (var k in removed) {
        _minControllers.remove(k)?.dispose();
        _maxControllers.remove(k)?.dispose();
        _expanded.remove(k);
        _domains.remove(k);
      }

      _activeFilters = Map.fromEntries(widget.initialFilters.entries
          .map((e) => MapEntry(e.key, {'min': e.value['min'], 'max': e.value['max']})));
      // ensure controllers exist for new/remaining keys and update texts
      _ensureControllersForKeys();
      for (var k in _activeFilters.keys) {
        // Show stored values if present; otherwise show available ranges.
        final storedMin = _activeFilters[k]!['min'];
        final storedMax = _activeFilters[k]!['max'];
        final domainMin = (_domains[k]?['min'] ?? widget.availableRanges[k]?['min'] ?? 0.0).toDouble();
        final domainMax = (_domains[k]?['max'] ?? widget.availableRanges[k]?['max'] ?? domainMin).toDouble();
        final showMin = (storedMin ?? domainMin).toDouble();
        final showMax = (storedMax ?? domainMax).toDouble();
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
    // Use centralized header metadata if available so the user sees the
    // human friendly short label and unit (e.g. "Mar Cap (₹.Cr.)").
    final meta = headerMeta[key];
    final label = (meta != null && (meta['label']?.isNotEmpty ?? false)) ? meta['label']! : key;
    final unit = (meta != null && (meta['unit']?.isNotEmpty ?? false)) ? meta['unit']! : '';
    if (unit.isNotEmpty) return '$label ($unit)';
    return label;
  }

  @override
  Widget build(BuildContext context) {
    // Ensure expansion state entries exist for every active filter key.
  for (var k in _activeFilters.keys) _expanded.putIfAbsent(k, () => false);
  // ensure controllers exist for any active keys (in case values changed)
  _ensureControllersForKeys();
  // Render filters that are currently active. Even when `availableRanges`
  // is empty (for example when the backend returns no stocks) we still
  // want to show the user's applied filters on the right so they can
  // inspect or clear them. Preserve the insertion order coming from
  // `_activeFilters` so reordering in the Add Filter dialog is reflected.
  final keys = _activeFilters.keys.toList();
    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 84),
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
                          final rng = widget.availableRanges[k];
                          final cur = _activeFilters[k]!;
                            // Use persisted domain if available; otherwise fall
                            // back to the availableRanges values. If both are
                            // missing (no data) use sensible numeric defaults so
                            // the RangeSlider remains functional.
                            final baseMin = (_domains[k]?['min'] ?? rng?['min'] ?? 0.0).toDouble();
                            var baseMax = (_domains[k]?['max'] ?? rng?['max'] ?? baseMin + 1.0).toDouble();
                            if (baseMax == baseMin) baseMax = baseMin + 1.0;
                            final min = baseMin;
                            final max = baseMax;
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
                        // Use persisted domain and expand if user values are outside.
                        final sliderMin = math.min(min, curMin);
                        var sliderMax = math.max(max, curMax);
                        // Ensure slider domain is valid (min < max)
                        if (sliderMax == sliderMin) sliderMax = sliderMin + 1.0;
                        // Persist potential expansion so subsequent rebuilds
                        // keep the enlarged domain and never shrink.
                        _domains[k] = {'min': sliderMin, 'max': sliderMax};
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
                                          setState(() {});
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                const SizedBox(height: 4),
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

        // Bottom pinned action bar with divider
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.transparent,
              border: Border(top: BorderSide(color: Colors.grey.shade800, width: 1)),
            ),
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Row(
              children: [
                ElevatedButton(
                  onPressed: () {
                    // Apply the values into the local activeFilters and notify
                    // parent. Use setState so the text fields and sliders update
                    // immediately.
                    setState(() {
                      for (final k in _activeFilters.keys) {
                        final minText = _minControllers[k]?.text ?? '';
                        final maxText = _maxControllers[k]?.text ?? '';
                        final parsedMin = double.tryParse(minText);
                        final parsedMax = double.tryParse(maxText);
                        _activeFilters[k]!['min'] = parsedMin;
                        _activeFilters[k]!['max'] = parsedMax;
                        final rng = widget.availableRanges[k];
                        final baseMin = (rng?['min'] ?? 0.0).toDouble();
                        final baseMax = (rng?['max'] ?? baseMin).toDouble();
                        final d = _domains[k] ?? {'min': baseMin, 'max': baseMax};
                        final newDomMin = math.min(d['min'] ?? baseMin, (parsedMin ?? baseMin).toDouble());
                        final newDomMax = math.max(d['max'] ?? baseMax, (parsedMax ?? baseMax).toDouble());
                        _domains[k] = {'min': newDomMin, 'max': newDomMax};
                      }
                    });
                    _notify();
                  },
                  child: const Text('Apply Filters'),
                ),
              ],
            ),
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
