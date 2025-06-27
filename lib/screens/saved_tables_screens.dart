import 'package:flutter/material.dart';
import '../models/stock_data.dart';
import '../widgets/stock_table.dart';

class SavedTablesScreen extends StatefulWidget {
  final List<List<StockData>> savedTables;

  const SavedTablesScreen({super.key, required this.savedTables});

  @override
  State<SavedTablesScreen> createState() => _SavedTablesScreenState();
}

class _SavedTablesScreenState extends State<SavedTablesScreen> {
  late List<String> tableNames;

  @override
  void initState() {
    super.initState();
    tableNames = List.generate(
      widget.savedTables.length,
      (i) => 'Table ${i + 1}',
    );
  }

  @override
  void didUpdateWidget(covariant SavedTablesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.savedTables.length != widget.savedTables.length) {
      tableNames = List.generate(
        widget.savedTables.length,
        (i) => 'Table ${i + 1}',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.blueGrey[800],
        title: const Text(
          "📂 Saved Tables",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
      body: widget.savedTables.isEmpty
          ? const Center(
              child: Text(
                "No saved tables yet.",
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            )
          : ListView.builder(
              itemCount: widget.savedTables.length,
              itemBuilder: (context, index) {
                return Card(
                  margin: const EdgeInsets.all(12),
                  elevation: 4,
                  color: Colors.blueGrey[800],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        EditableTableTitle(
                          initialName: tableNames[index],
                          onNameChanged: (newName) {
                            setState(() {
                              tableNames[index] = newName;
                            });
                          },
                        ),
                        const SizedBox(height: 8),
                        StockTable(stocks: widget.savedTables[index]),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class EditableTableTitle extends StatefulWidget {
  final String initialName;
  final ValueChanged<String> onNameChanged;

  const EditableTableTitle({
    super.key,
    required this.initialName,
    required this.onNameChanged,
  });

  @override
  State<EditableTableTitle> createState() => _EditableTableTitleState();
}

class _EditableTableTitleState extends State<EditableTableTitle> {
  late TextEditingController _controller;
  bool isEditing = false;
  late String name;

  @override
  void initState() {
    super.initState();
    name = widget.initialName;
    _controller = TextEditingController(text: name);
  }

  void _applyEdit() {
    setState(() {
      name = _controller.text.trim().isEmpty ? name : _controller.text.trim();
      isEditing = false;
      widget.onNameChanged(name);
    });
  }

  void _cancelEdit() {
    setState(() {
      _controller.text = name;
      isEditing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return isEditing
        ? Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  autofocus: true,
                  style: const TextStyle(color: Colors.white, fontSize: 18),
                  cursorColor: Colors.white,
                  decoration: const InputDecoration(
                    isDense: true,
                    border: UnderlineInputBorder(),
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Colors.white),
                    ),
                  ),
                  onSubmitted: (_) => _applyEdit(),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.check, color: Colors.green),
                onPressed: _applyEdit,
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.red),
                onPressed: _cancelEdit,
              ),
            ],
          )
        : Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.white70),
                onPressed: () => setState(() => isEditing = true),
              ),
            ],
          );
  }
}
