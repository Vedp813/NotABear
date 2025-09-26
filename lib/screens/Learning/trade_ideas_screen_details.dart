import 'package:flutter/material.dart';

class TradeIdeasScreenDetails extends StatelessWidget {
  final Map<String, dynamic> trade;
  const TradeIdeasScreenDetails({Key? key, required this.trade}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${trade["stock_name"] ?? "Trade Details"}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            Text('${trade["stock_name"]} (${trade["stock_ticker"]})',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _kv('Entry range', '${trade["entry_range"] ?? "-"}'),
            _kv('Exit range', '${trade["exit_range"] ?? "-"}'),
            _kv('Stop loss', '${trade["stop_loss"] ?? "-"}'),
            _kv('Risk', '${trade["risk"] ?? "-"}'),
            _kv('Conviction', '${trade["conviction_level"] ?? "-"}'),
            _kv('Timeframe', '${trade["timeframe"] ?? "-"}'),
            _kv('Theory', '${trade["theory"] ?? "-"}'),
            _kv('Live commentary', '${trade["live_commentary"] ?? "-"}'),
            _kv('Date', '${trade["date"] ?? "-"}'),
            const SizedBox(height: 12),
            if (trade['profit_made'] != null)
              _kv('Profit made', '${trade["profit_made"]}'),
          ],
        ),
      ),
    );
  }

  Widget _kv(String k, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 130, child: Text(k, style: const TextStyle(color: Colors.black54))),
          const SizedBox(width: 8),
          Expanded(child: Text(v)),
        ],
      ),
    );
  }
}
