class StockData {
  final String name;
  final String ticker;
  // Numeric fields can be null for smaller companies.
  final double? price;
  final double? marketCap;
  final double? peRatio;
  final double? roe;

  StockData({
    required this.name,
    required this.ticker,
    this.price,
    this.marketCap,
    this.peRatio,
    this.roe,
  });

  static double? _parseDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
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
