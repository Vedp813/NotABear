import 'package:flutter/material.dart';
import 'dart:typed_data';
import '../../services/trade_service.dart';

class TradeIdeasScreenDetails extends StatefulWidget {
  final Map<String, dynamic> trade;
  const TradeIdeasScreenDetails({Key? key, required this.trade}) : super(key: key);

  @override
  State<TradeIdeasScreenDetails> createState() => _TradeIdeasScreenDetailsState();
}

class _TradeIdeasScreenDetailsState extends State<TradeIdeasScreenDetails> {
  bool _isFullScreenImage = false;
  late TransformationController _transformController;
  
  @override
  void initState() {
    super.initState();
    _transformController = TransformationController();
  }
  
  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.trade["_id"]?.toString() ?? "";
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
              
              return _isFullScreenImage 
                ? _buildFullScreenImage(snapshot.data as Uint8List)
                : GestureDetector(
                    onTap: () {
                      setState(() => _isFullScreenImage = true);
                    },
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Image.memory(
                          snapshot.data as Uint8List,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                          errorBuilder: (_, __, ___) => _imagePlaceholder(),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            padding: const EdgeInsets.all(6),
                            child: const Icon(
                              Icons.fullscreen,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
            },
          );

    Widget detailsColumn = Card(
      color: const Color(0xFF232323),
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.analytics_outlined, color: Colors.white70, size: 20),
                const SizedBox(width: 8),
                const Text(
                  'Trade Details',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          // Card body
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _kv('Stock Name', '${widget.trade["stock_name"] ?? "-"}'),
                _kv('Ticker', '${widget.trade["stock_ticker"] ?? "-"}'),
                _kv('Entry Range', '${widget.trade["entry_range"] ?? "-"}'),
                _kv('Exit Range', '${widget.trade["exit_range"] ?? "-"}'),
                _kv('Stop loss', '${widget.trade["stop_loss"] ?? "-"}'),
                _kv('Risk', '${widget.trade["risk"] ?? "-"}'),
                _kv('Conviction', '${widget.trade["conviction_level"] ?? "-"}'),
                _kv('Timeframe', '${widget.trade["timeframe"] ?? "-"}'),
                _kv('Date', '${widget.trade["date"] ?? "-"}'),
                if (widget.trade['profit_made'] != null)
                  _kv('Profit made', '${widget.trade["profit_made"]}'),
              ],
            ),
          ),
        ],
      ),
    );

    Widget theoryCard = Card(
      color: const Color(0xFF232323),
      margin: const EdgeInsets.only(bottom: 16, top: 20),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.lightbulb_outline, color: Colors.amber, size: 20),
                const SizedBox(width: 8),
                const Text(
                  'Theory',
                  style: TextStyle(
                    fontWeight: FontWeight.bold, 
                    fontSize: 18, 
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '${widget.trade["theory"] ?? "-"}', 
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                height: 1.5, // Line height for better readability
              ),
            ),
          ],
        ),
      ),
    );

    Widget commentaryCard = Card(
      color: const Color(0xFF232323),
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.comment_outlined, color: Colors.lightBlue, size: 20),
                const SizedBox(width: 8),
                const Text(
                  'Live Commentary',
                  style: TextStyle(
                    fontWeight: FontWeight.bold, 
                    fontSize: 18, 
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '${widget.trade["live_commentary"] ?? "-"}', 
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                height: 1.5, // Line height for better readability
              ),
            ),
          ],
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${widget.trade["stock_name"] ?? "Trade Details"}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (_isFullScreenImage) 
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: 'Exit full screen',
              onPressed: () => setState(() => _isFullScreenImage = false),
            ),
        ],
        automaticallyImplyLeading: !_isFullScreenImage, // Hide back button in full screen mode
        elevation: _isFullScreenImage ? 0 : null,
        backgroundColor: _isFullScreenImage ? Colors.black : null,
      ),
      body: _isFullScreenImage 
          ? imageWidget
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left column: Image, Theory, Commentary
                        Expanded(
                          flex: 3,
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Image with shadow and border
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.3),
                                        blurRadius: 10,
                                        offset: const Offset(0, 5),
                                      ),
                                    ],
                                  ),
                                  child: AspectRatio(
                                    aspectRatio: 16/9,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(16),
                                      child: imageWidget,
                                    ),
                                  ),
                                ),
                                theoryCard,
                                commentaryCard,
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 24),
                        // Details on right with sticky card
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
                        // Image with enhanced styling
                        Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: AspectRatio(
                            aspectRatio: 16/9,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: imageWidget,
                            ),
                          ),
                        ),
                        // Trade details with enhanced visual styling
                        Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          child: detailsColumn,
                        ),
                        theoryCard,
                        commentaryCard,
                      ],
                    ),
            ),
    );
  }
  // Full screen interactive image with zoom and double-tap reset
  Widget _buildFullScreenImage(Uint8List imageData) {
    return Stack(
      children: [
        GestureDetector(
          onDoubleTap: () {
            // Reset the zoom level on double tap
            _transformController.value = Matrix4.identity();
          },
          child: InteractiveViewer(
            transformationController: _transformController,
            minScale: 0.5,
            maxScale: 4.0,
            child: Container(
              color: Colors.black,
              child: Center(
                child: Image.memory(
                  imageData,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => _imagePlaceholder(),
                ),
              ),
            ),
          ),
        ),
        // Hint text overlay
        Positioned(
          bottom: 16,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Pinch to zoom • Double-tap to reset',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ),
      ],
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
      padding: const EdgeInsets.only(bottom: 12), // Increased spacing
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
                fontSize: 15, // Slightly larger text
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
                fontSize: 15, // Slightly larger text
              ),
            ),
          ),
        ],
      ),
    );
  }
}
