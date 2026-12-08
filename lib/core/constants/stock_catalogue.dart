import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart';

/// A tradable instrument supported by the simulation.
///
/// Stocks are always identified by [symbol]; list positions are never used as
/// identity anywhere in the app.
@immutable
class Stock {
  const Stock({
    required this.symbol,
    required this.name,
    required this.sector,
    required this.seedPrice,
    required this.volatilityBps,
  });

  /// Stable unique key (e.g. `RELIANCE`).
  final String symbol;

  /// Human readable company name.
  final String name;

  final String sector;

  /// Mock reference ("previous close") price in INR, as an exact decimal
  /// string. This is a simulation seed, not a real exchange price.
  final String seedPrice;

  /// Maximum move per tick at the normal feed rate, in basis points of the
  /// current price. Lets low- and high-priced shares move proportionally
  /// instead of by identical absolute amounts.
  final int volatilityBps;

  Decimal get seed => Decimal.parse(seedPrice);

  @override
  bool operator ==(Object other) => other is Stock && other.symbol == symbol;

  @override
  int get hashCode => symbol.hashCode;

  @override
  String toString() => 'Stock($symbol)';
}

/// The ten instruments used throughout the app, in display order.
abstract final class StockCatalogue {
  static const List<Stock> all = [
    Stock(
      symbol: 'RELIANCE',
      name: 'Reliance Industries',
      sector: 'Energy',
      seedPrice: '1425.00',
      volatilityBps: 12,
    ),
    Stock(
      symbol: 'TCS',
      name: 'Tata Consultancy Services',
      sector: 'IT Services',
      seedPrice: '3450.00',
      volatilityBps: 10,
    ),
    Stock(
      symbol: 'INFY',
      name: 'Infosys',
      sector: 'IT Services',
      seedPrice: '1580.00',
      volatilityBps: 12,
    ),
    Stock(
      symbol: 'HDFCBANK',
      name: 'HDFC Bank',
      sector: 'Banking',
      seedPrice: '985.50',
      volatilityBps: 10,
    ),
    Stock(
      symbol: 'ICICIBANK',
      name: 'ICICI Bank',
      sector: 'Banking',
      seedPrice: '1385.00',
      volatilityBps: 12,
    ),
    Stock(
      symbol: 'SBIN',
      name: 'State Bank of India',
      sector: 'Banking',
      seedPrice: '815.00',
      volatilityBps: 15,
    ),
    Stock(
      symbol: 'ITC',
      name: 'ITC',
      sector: 'FMCG',
      seedPrice: '425.00',
      volatilityBps: 10,
    ),
    Stock(
      symbol: 'LT',
      name: 'Larsen & Toubro',
      sector: 'Infrastructure',
      seedPrice: '3620.00',
      volatilityBps: 12,
    ),
    Stock(
      symbol: 'BHARTIARTL',
      name: 'Bharti Airtel',
      sector: 'Telecom',
      seedPrice: '1950.00',
      volatilityBps: 12,
    ),
    Stock(
      symbol: 'AXISBANK',
      name: 'Axis Bank',
      sector: 'Banking',
      seedPrice: '1145.00',
      volatilityBps: 14,
    ),
  ];

  static final Map<String, Stock> _bySymbol = {
    for (final stock in all) stock.symbol: stock,
  };

  static final List<String> symbols = List.unmodifiable(
    all.map((stock) => stock.symbol),
  );

  static Stock? find(String symbol) => _bySymbol[symbol];

  static bool isSupported(String symbol) => _bySymbol.containsKey(symbol);
}
