// lib/models/trade.dart
class Trade {
  final String id;
  final String stockName;
  final String stockTicker;
  final DateTime? date;
  final String entryRange;
  final String exitRange;
  final String stopLoss;
  final String risk;
  final int? convictionLevel;
  final String liveCommentary;
  final String timeframe;
  final String theory;
  final bool isActive;
  final double? profitMade;

  Trade({
    required this.id,
    required this.stockName,
    required this.stockTicker,
    required this.entryRange,
    required this.exitRange,
    required this.stopLoss,
    required this.risk,
    required this.liveCommentary,
    required this.timeframe,
    required this.theory,
    required this.isActive,
    this.date,
    this.convictionLevel,
    this.profitMade,
  });

  factory Trade.fromJson(Map<String, dynamic> j) => Trade(
        id: j['_id']?.toString() ?? '',
        stockName: j['stock_name']?.toString() ?? '-',
        stockTicker: j['stock_ticker']?.toString() ?? '-',
        date: j['date'] != null ? DateTime.tryParse(j['date'].toString()) : null,
        entryRange: j['entry_range']?.toString() ?? '-',
        exitRange: j['exit_range']?.toString() ?? '-',
        stopLoss: j['stop_loss']?.toString() ?? '-',
        risk: j['risk']?.toString() ?? '-',
        convictionLevel: j['conviction_level'] is int
            ? j['conviction_level'] as int
            : int.tryParse(j['conviction_level']?.toString() ?? ''),
        liveCommentary: j['live_commentary']?.toString() ?? '',
        timeframe: j['timeframe']?.toString() ?? '',
        theory: j['theory']?.toString() ?? '',
        isActive: j['is_active'] == true,
        profitMade: j['profit_made'] == null
            ? null
            : (j['profit_made'] is num
                ? (j['profit_made'] as num).toDouble()
                : double.tryParse(j['profit_made'].toString())),
      );
}
