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

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }
    return 0.0;
  }

  factory StockData.fromJson(Map<String, dynamic> json) {
    return StockData(
      name: json['name'] ?? '',
      ticker: json['ticker'] ?? '',
      price: _parseDouble(json['current_price']),
      marketCap: _parseDouble(json['market_capitalization']),
      peRatio: _parseDouble(json['price_to_earning']),
      roe: _parseDouble(json['return_on_equity']),
    );
  }
}
