import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/message_input.dart';
import '../widgets/stock_table.dart';
import '../models/chat_message.dart';
import '../models/stock_data.dart';
import 'saved_tables_screens.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<ChatMessage> _messages = [];
  final TextEditingController _controller = TextEditingController();
  final ScrollController _chatScrollController = ScrollController();

  List<List<StockData>> savedTables = [];
  List<String> savedTableNames = [];
  List<StockData> currentTable = [];

  final List<StockData> _dummyStockData = [
    StockData(symbol: "AAPL", rsi: 28.3, marketCap: 2500000000000),
    StockData(symbol: "TSLA", rsi: 25.7, marketCap: 800000000000),
    StockData(symbol: "GOOGL", rsi: 29.1, marketCap: 1800000000000),
    StockData(symbol: "MSFT", rsi: 27.5, marketCap: 2700000000000),
    StockData(symbol: "NVDA", rsi: 22.9, marketCap: 1000000000000),
    StockData(symbol: "AMZN", rsi: 31.2, marketCap: 1600000000000),
    StockData(symbol: "META", rsi: 26.4, marketCap: 900000000000),
  ];

  @override
  void initState() {
    super.initState();
    _messages.add(
      ChatMessage(text: "Hello, how can I help you?", isUser: false),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _chatScrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_chatScrollController.hasClients) {
        _chatScrollController.animateTo(
          _chatScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(ChatMessage(text: text, isUser: true));
      if (text.toLowerCase().contains("stocks") ||
          text.toLowerCase().contains("rsi")) {
        currentTable = List<StockData>.from(_dummyStockData);
        _messages.add(
          ChatMessage(text: "Here are your stocks!", isUser: false),
        );
      } else {
        currentTable = [];
        _messages.add(
          ChatMessage(
            text: "Sorry, I don't understand the query.",
            isUser: false,
          ),
        );
      }
    });

    _controller.clear();
    _scrollToBottom();
  }

  void _saveTable() {
    if (currentTable.isEmpty) return;
    setState(() {
      savedTables.add(List<StockData>.from(currentTable));
      savedTableNames.add('Table ${savedTables.length}');
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Table saved!')));
  }

  void _logout() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Logged out (demo)')));
  }

  void _viewProfile() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("User Profile"),
        content: const Text("This is a placeholder for user profile info."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileMenu() {
    return PopupMenuButton<String>(
      tooltip: "User Menu",
      onSelected: (value) {
        if (value == 'logout')
          _logout();
        else if (value == 'profile')
          _viewProfile();
      },
      itemBuilder: (context) => [
        const PopupMenuItem(value: 'profile', child: Text('View Profile')),
        const PopupMenuItem(value: 'logout', child: Text('Logout')),
      ],
      child: Row(
        children: [
          const CircleAvatar(
            radius: 18,
            backgroundColor: Colors.white24,
            child: Icon(Icons.person, color: Colors.white),
          ),
          const SizedBox(width: 8),
          LayoutBuilder(
            builder: (context, constraints) {
              final screenWidth = MediaQuery.of(context).size.width;
              return screenWidth < 600
                  ? const SizedBox.shrink()
                  : const Text(
                      "Ved Patel",
                      style: TextStyle(color: Colors.white),
                    );
            },
          ),
          const Icon(Icons.arrow_drop_down, color: Colors.white),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.blueGrey[900],
          elevation: 8,
          title: Row(
            children: [
              const Icon(Icons.show_chart, size: 28, color: Colors.white),
              const SizedBox(width: 8),
              const Text(
                "Stock Screener Assistant",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              _buildProfileMenu(),
            ],
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(80),
            child: Column(
              children: [
                Divider(
                  height: 1,
                  thickness: 2,
                  color: Colors.blueGrey.shade700.withOpacity(0.6),
                ),
                TabBar(
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white70,
                  indicatorColor: Colors.white,
                  overlayColor: MaterialStateProperty.resolveWith<Color?>((
                    states,
                  ) {
                    if (states.contains(MaterialState.hovered))
                      return Colors.white30;
                    if (states.contains(MaterialState.pressed))
                      return Colors.white38;
                    return null;
                  }),
                  tabs: const [
                    Tab(
                      icon: Icon(Icons.chat, color: Colors.white),
                      text: "Chat",
                    ),
                    Tab(
                      icon: Icon(Icons.folder, color: Colors.white),
                      text: "Saved Tables",
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        body: TabBarView(
          children: [
            _buildChatTab(),
            Theme(
              data: Theme.of(context).copyWith(
                textTheme: Theme.of(context).textTheme.apply(
                  bodyColor: Colors.white,
                  displayColor: Colors.white,
                ),
                scaffoldBackgroundColor: Colors.blueGrey[900],
              ),
              child: Container(
                color: Colors.blueGrey[900],
                child: SavedTablesScreen(savedTables: savedTables),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatTab() {
    final isMobile = MediaQuery.of(context).size.width < 600;

    if (isMobile) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.all(12.0),
                    child: Text(
                      "Chat",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  SizedBox(
                    height: 300,
                    child: ListView.builder(
                      controller: _chatScrollController,
                      padding: const EdgeInsets.all(12),
                      itemCount: _messages.length,
                      itemBuilder: (context, index) => ChatBubble(
                        message: _messages[index].text,
                        isUser: _messages[index].isUser,
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: RawKeyboardListener(
                      focusNode: FocusNode(),
                      onKey: (event) {
                        if (event.isKeyPressed(LogicalKeyboardKey.enter) &&
                            !event.isShiftPressed &&
                            event.runtimeType.toString() == 'RawKeyDownEvent') {
                          _sendMessage();
                        }
                      },
                      child: MessageInput(
                        controller: _controller,
                        onSend: _sendMessage,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (currentTable.isEmpty)
              Center(
                child: Text(
                  "No stock table to show.\nPlease enter a query in chat.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                ),
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ElevatedButton.icon(
                    onPressed: _saveTable,
                    icon: const Icon(Icons.save),
                    label: const Text("Save Table"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueGrey[700],
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  StockTable(stocks: currentTable),
                ],
              ),
          ],
        ),
      );
    }

    // Desktop / wider screen layout
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: currentTable.isEmpty
                ? Center(
                    child: Text(
                      "No stock table to show.\nPlease enter a query in chat.",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _saveTable,
                        icon: const Icon(Icons.save),
                        label: const Text("Save Table"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueGrey[700],
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(child: StockTable(stocks: currentTable)),
                    ],
                  ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 2,
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.all(12.0),
                    child: Text(
                      "Chat",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: ListView.builder(
                      controller: _chatScrollController,
                      padding: const EdgeInsets.all(12),
                      itemCount: _messages.length,
                      itemBuilder: (context, index) => ChatBubble(
                        message: _messages[index].text,
                        isUser: _messages[index].isUser,
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: RawKeyboardListener(
                      focusNode: FocusNode(),
                      onKey: (event) {
                        if (event.isKeyPressed(LogicalKeyboardKey.enter) &&
                            !event.isShiftPressed &&
                            event.runtimeType.toString() == 'RawKeyDownEvent') {
                          _sendMessage();
                        }
                      },
                      child: MessageInput(
                        controller: _controller,
                        onSend: _sendMessage,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
