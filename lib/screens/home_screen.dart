import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/message_input.dart';
import '../widgets/stock_table.dart';
import '../models/chat_message.dart';
import '../models/stock_data.dart';
import 'saved_tables_screens.dart';
import '../provider/auth_provider.dart';
import '../services/chat_service.dart';
import '../services/screener_service.dart';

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

  bool _isStreaming = false;
  bool _isLoadingStocks = false;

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

  /// Chat with streaming response, plus screener API integration
  void _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(ChatMessage(text: text, isUser: true));
      _isStreaming = true;
    });
    _controller.clear();
    _scrollToBottom();

    try {
      final authProvider = Provider.of<AuthProviderSignIn>(
        context,
        listen: false,
      );
      final token = authProvider.idToken;

      if (token == null || token.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No auth token found. Please log in.")),
        );
        setState(() => _isStreaming = false);
        return;
      }

      final chatService = ChatService(
        llmUrl: 'http://127.0.0.1:8000/api/v1/llm/response',
        screenerUrl: 'http://127.0.0.1:8000/api/v1/stocks/screen',
        token: token,
      );

      int lastStreamedLength = 0;

      await chatService.sendPromptStreamed(
        text,
        onStreamUpdate: (partialMessage, isNewMessage) async {
          setState(() {
            final newChunk = partialMessage.substring(lastStreamedLength);
            if (newChunk.isNotEmpty) {
              _messages.add(ChatMessage(text: newChunk, isUser: false));
              lastStreamedLength = partialMessage.length;
            }
          });
          _scrollToBottom();

          // Attempt to parse JSON for stock screen action
          try {
            final Map<String, dynamic> decoded = jsonDecode(partialMessage);
            if (decoded['action_type'] == 'screen_stock') {
              final String query = decoded['query'];

              setState(() => _isLoadingStocks = true);

              final screenerService = ScreenerService(
                screenerUrl: 'http://127.0.0.1:8000/api/v1/stocks/screen',
                token: token,
              );

              try {
                final List<Map<String, dynamic>> stockDataList =
                    await screenerService.fetchStockData(query: query);

                setState(() {
                  currentTable = stockDataList
                      .map((e) => StockData.fromJson(e))
                      .toList();
                });
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error fetching stock data: $e')),
                );
              } finally {
                setState(() => _isLoadingStocks = false);
              }
            }
          } catch (_) {
            // Ignore partial non-JSON chunks
          }
        },
      );
    } catch (e) {
      setState(() {
        _messages.add(ChatMessage(text: "Error: $e", isUser: false));
      });
    } finally {
      setState(() {
        _isStreaming = false;
      });
    }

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
    final authProvider = context.read<AuthProviderSignIn>();
    authProvider.clear();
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

    final chatList = ListView.builder(
      controller: _chatScrollController,
      padding: const EdgeInsets.all(12),
      itemCount: _messages.length + (_isStreaming ? 1 : 0),
      itemBuilder: (context, index) {
        if (_isStreaming && index == _messages.length) {
          return const ChatBubble(message: "Typing...", isUser: false);
        }
        final msg = _messages[index];
        return ChatBubble(message: msg.text, isUser: msg.isUser);
      },
    );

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
                  SizedBox(height: 300, child: chatList),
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
            _buildStockSection(),
          ],
        ),
      );
    }

    // Desktop / wide screen layout
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 3, child: _buildStockSection()),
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
                  Expanded(child: chatList),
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

  /// Stock Table Section
  Widget _buildStockSection() {
    if (_isLoadingStocks) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            ElevatedButton.icon(
              onPressed: _saveTable,
              icon: const Icon(Icons.save),
              label: const Text("Save Table"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueGrey[700],
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Expanded(
          child: currentTable.isEmpty
              ? Center(
                  child: Text(
                    "No stock table to show.\nAsk something in chat to load stock data.",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                )
              : StockTable(stocks: currentTable),
        ),
      ],
    );
  }
}
