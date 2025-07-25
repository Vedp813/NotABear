import 'package:flutter/material.dart';
import '../models/stock_data.dart';

class StockTable extends StatelessWidget {
  final List<StockData> stocks;

  const StockTable({super.key, required this.stocks});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: DataTable(
        headingRowColor: MaterialStateColor.resolveWith(
          (states) => Colors.blueGrey.shade800,
        ),
        columns: const [
          DataColumn(
            label: Text('Name', style: TextStyle(color: Colors.white)),
          ),
          DataColumn(
            label: Text('Ticker', style: TextStyle(color: Colors.white)),
          ),
          DataColumn(
            label: Text('Price', style: TextStyle(color: Colors.white)),
          ),
          DataColumn(
            label: Text('Market Cap', style: TextStyle(color: Colors.white)),
          ),
          DataColumn(
            label: Text('PE Ratio', style: TextStyle(color: Colors.white)),
          ),
          DataColumn(
            label: Text('ROE', style: TextStyle(color: Colors.white)),
          ),
        ],
        rows: stocks.map((stock) {
          return DataRow(
            cells: [
              DataCell(
                Text(stock.name, style: const TextStyle(color: Colors.white)),
              ),
              DataCell(
                Text(stock.ticker, style: const TextStyle(color: Colors.white)),
              ),
              DataCell(
                Text(
                  stock.price.toStringAsFixed(2),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              DataCell(
                Text(
                  stock.marketCap.toStringAsFixed(2),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              DataCell(
                Text(
                  stock.peRatio.toStringAsFixed(2),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              DataCell(
                Text(
                  stock.roe.toStringAsFixed(2),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}
