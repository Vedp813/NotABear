import 'package:flutter/material.dart';
import '../models/stock_data.dart';

class StockTable extends StatelessWidget {
  final List<StockData> stocks;

  const StockTable({super.key, required this.stocks});

  @override
  Widget build(BuildContext context) {
    if (stocks.isEmpty) return const Text("No data");

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: const [
          DataColumn(
            label: Text(
              "Symbol",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
          DataColumn(
            label: Text(
              "RSI",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
          DataColumn(
            label: Text(
              "Market Cap",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
        ],
        rows: stocks.map((stock) {
          return DataRow(
            cells: [
              DataCell(Text(stock.symbol)),
              DataCell(Text(stock.rsi.toStringAsFixed(2))),
              DataCell(Text(_formatMarketCap(stock.marketCap))),
            ],
          );
        }).toList(),
      ),
    );
  }

  String _formatMarketCap(double value) {
    if (value >= 1e12) return '${(value / 1e12).toStringAsFixed(2)}T';
    if (value >= 1e9) return '${(value / 1e9).toStringAsFixed(2)}B';
    if (value >= 1e6) return '${(value / 1e6).toStringAsFixed(2)}M';
    return value.toStringAsFixed(0);
  }
}
