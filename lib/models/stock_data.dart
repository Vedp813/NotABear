class StockData {
  final String symbol;
  final double rsi;
  final double marketCap;

  StockData({
    required this.symbol,
    required this.rsi,
    required this.marketCap,
  });

  factory StockData.fromJson(Map<String, dynamic> json) => StockData(
        symbol: json['symbol'],
        rsi: json['rsi'].toDouble(),
        marketCap: json['market_cap'].toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'symbol': symbol,
        'rsi': rsi,
        'market_cap': marketCap,
      };
}
