import 'package:flutter/material.dart';
import 'dart:typed_data';
import '../../services/trade_service.dart';

class TradeIdeasScreenDetails extends StatelessWidget {
  final Map<String, dynamic> trade;
  const TradeIdeasScreenDetails({Key? key, required this.trade}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final id = trade["_id"]?.toString() ?? "";
  final svc = TradeService();
    final isWide = MediaQuery.of(context).size.width > 700;

    Widget imageWidget = id.isEmpty
        ? _imagePlaceholder()
        : FutureBuilder(
            future: svc.fetchTradeImage(context: context, id: id),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError || snapshot.data == null) {
                return _imagePlaceholder();
              }
              return Image.memory(
                snapshot.data as Uint8List,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                errorBuilder: (_, __, ___) => _imagePlaceholder(),
              );
            },
          );

    Widget detailsColumn = Card(
      color: const Color(0xFF232323),
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _kv('Stock Name', '${trade["stock_name"] ?? "-"}'),
            _kv('Ticker', '${trade["stock_ticker"] ?? "-"}'),
            _kv('Entry Range', '${trade["entry_range"] ?? "-"}'),
            _kv('Exit Range', '${trade["exit_range"] ?? "-"}'),
            _kv('Stop loss', '${trade["stop_loss"] ?? "-"}'),
            _kv('Risk', '${trade["risk"] ?? "-"}'),
            _kv('Conviction', '${trade["conviction_level"] ?? "-"}'),
            _kv('Timeframe', '${trade["timeframe"] ?? "-"}'),
            _kv('Date', '${trade["date"] ?? "-"}'),
            if (trade['profit_made'] != null)
              _kv('Profit made', '${trade["profit_made"]}'),
          ],
        ),
      ),
    );

    Widget theoryCard = Card(
      color: const Color(0xFF232323),
      margin: const EdgeInsets.only(bottom: 12, top: 16),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Theory', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
            const SizedBox(height: 8),
            Text('${trade["theory"] ?? "-"}', style: const TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );

    Widget commentaryCard = Card(
      color: const Color(0xFF232323),
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Live Commentary', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 6),
            Text('${trade["live_commentary"] ?? "-"}', style: const TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text('${trade["stock_name"] ?? "Trade Details"}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: isWide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image and below it Theory/Commentary (left)
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AspectRatio(
                          aspectRatio: 16/9,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: imageWidget,
                          ),
                        ),
                        theoryCard,
                        commentaryCard,
                      ],
                    ),
                  ),
                  const SizedBox(width: 24),
                  // Details on right (card background)
                  Expanded(
                    flex: 2,
                    child: SingleChildScrollView(
                      child: detailsColumn,
                    ),
                  ),
                ],
              )
            : ListView(
                children: [
                  // Details card first
                  
                  // Image below details
                  AspectRatio(
                    aspectRatio: 16/9,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: imageWidget,
                    ),
                  ),
                  const SizedBox(height: 16),
                  detailsColumn,
                  theoryCard,
                  commentaryCard,
                ],
              ),
      ),
    );
  }
  Widget _imagePlaceholder() {
    return Container(
      color: const Color(0xFF2A2A2A),
      child: const Center(
        child: Icon(Icons.image_not_supported, color: Colors.white54, size: 64),
      ),
    );
  }

  Widget _kv(String k, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              k,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              v,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
