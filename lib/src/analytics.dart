import 'package:firebase_analytics/firebase_analytics.dart';

class AppAnalytics {
  static FirebaseAnalytics get _analytics => FirebaseAnalytics.instance;

  static Future<void> logEvent(String name, {Map<String, Object?>? params}) async {
    try {
      await _analytics.logEvent(name: name, parameters: params);
    } catch (_) {}
  }

  static Future<void> logQueryRun(String query, {int? resultCount, bool success = true}) async {
    await logEvent('run_query', params: {
      'query': query,
      'result_count': resultCount ?? 0,
      'success': success ? '1' : '0',
    });
  }

  static Future<void> logFiltersApplied(int filtersCount) async {
    await logEvent('filters_applied', params: {'filters_count': filtersCount});
  }

  static Future<void> logChatApplied(String? trigger, {String? query}) async {
    await logEvent('chat_applied', params: {'trigger': trigger ?? 'chat', 'query': query});
  }

  static Future<void> logTableSaved(String title, int rows) async {
    await logEvent('table_saved', params: {'title': title, 'rows': rows});
  }

  static Future<void> logSignalsPageVisited() async {
    await logEvent('signals_page_visited');
  }

  static Future<void> logSignalViewed(String id, {String? ticker, String? name}) async {
    await logEvent('signal_viewed', params: {'signal_id': id, 'ticker': ticker, 'name': name});
  }
}
