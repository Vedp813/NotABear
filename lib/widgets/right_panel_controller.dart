import 'package:flutter/material.dart';

enum RightPanelMode { chat, query, filter }

/// Simple global notifier for which panel (chat/query/filter) should be shown on the
/// right side. Using a top-level ValueNotifier keeps the change lightweight
/// and easy to consume from any widget.
final ValueNotifier<RightPanelMode> rightPanelNotifier = ValueNotifier(RightPanelMode.chat);

// Global route observer for route-aware widgets to subscribe to.
final RouteObserver<ModalRoute<void>> routeObserver = RouteObserver<ModalRoute<void>>();
