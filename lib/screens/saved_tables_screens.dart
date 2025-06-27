import 'package:flutter/material.dart';
import '../models/stock_data.dart';
import '../widgets/stock_table.dart';

class SavedTablesScreen extends StatelessWidget {
  final List<List<StockData>> savedTables;

  const SavedTablesScreen({super.key, required this.savedTables});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("📂 Saved Tables",style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),),
        backgroundColor: Colors.blueGrey[800],
      ),
      body: savedTables.isEmpty
          ? const Center(child: Text("No saved tables yet."))
          : ListView.builder(
              itemCount: savedTables.length,
              itemBuilder: (context, index) {
                return Card(
                  margin: const EdgeInsets.all(12),
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Table ${index + 1}",
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        StockTable(stocks: savedTables[index]),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
