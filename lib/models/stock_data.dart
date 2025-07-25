class StockData {
  final String name;
  final String ticker;
  final double price;
  final double marketCap;
  final double peRatio;
  final double roe;

  StockData({
    required this.name,
    required this.ticker,
    required this.price,
    required this.marketCap,
    required this.peRatio,
    required this.roe,
  });

  factory StockData.fromJson(Map<String, dynamic> json) {
    return StockData(
      name: json['name'] ?? '',
      ticker: json['ticker'] ?? '',
      price: (json['current_price'] ?? 0).toDouble(),
      marketCap: (json['market_capitalization'] ?? 0).toDouble(),
      peRatio: (json['price_to_earning'] ?? 0).toDouble(),
      roe: (json['return_on_equity'] ?? 0).toDouble(),
    );
  }
}
