import 'dart:convert';

import 'package:decimal/decimal.dart';

import '../domain/order.dart';
import '../domain/portfolio_state.dart';

/// JSON (de)serialisation for [PortfolioState].
///
/// Decimal values are stored as exact decimal strings, timestamps as
/// ISO-8601 (UTC). Any structural or value error throws [FormatException];
/// money data is never silently repaired.
abstract final class PortfolioCodec {
  static const int version = 1;

  static String encode(PortfolioState state) => jsonEncode({
    'version': version,
    'walletBalance': state.walletBalance.toString(),
    'holdings': [
      for (final holding in state.holdings.values)
        {
          'symbol': holding.symbol,
          'quantity': holding.quantity,
          'averageCost': holding.averageCost.toString(),
        },
    ],
    'orders': [
      for (final order in state.orders)
        {
          'id': order.id,
          'symbol': order.symbol,
          'side': order.side.name,
          'quantity': order.quantity,
          'executionPrice': order.executionPrice.toString(),
          'totalValue': order.totalValue.toString(),
          'createdAt': order.createdAt.toUtc().toIso8601String(),
          'walletBalanceAfter': order.walletBalanceAfter.toString(),
          'status': order.status.name,
        },
    ],
  });

  static PortfolioState decode(String raw) {
    final Object? json = jsonDecode(raw);
    if (json is! Map<String, Object?>) {
      throw const FormatException('Portfolio document is not an object');
    }
    final holdings = <String, Holding>{};
    for (final entry in _list(json, 'holdings')) {
      final map = _map(entry);
      final symbol = _string(map, 'symbol');
      final quantity = _positiveInt(map, 'quantity');
      if (holdings.containsKey(symbol)) {
        throw FormatException('Duplicate holding $symbol');
      }
      holdings[symbol] = Holding(
        symbol: symbol,
        quantity: quantity,
        averageCost: _decimal(map, 'averageCost'),
      );
    }
    final orders = <Order>[];
    for (final entry in _list(json, 'orders')) {
      final map = _map(entry);
      final createdAt = DateTime.tryParse(_string(map, 'createdAt'));
      if (createdAt == null) throw const FormatException('Bad createdAt');
      final side = _string(map, 'side');
      if (side != 'buy' && side != 'sell') {
        throw FormatException('Bad order side $side');
      }
      final executionPrice = _decimal(map, 'executionPrice');
      final quantity = _positiveInt(map, 'quantity');
      orders.add(
        Order(
          id: _string(map, 'id'),
          symbol: _string(map, 'symbol'),
          side: OrderSide.fromName(side),
          quantity: quantity,
          executionPrice: executionPrice,
          totalValue: map['totalValue'] == null
              ? executionPrice * Decimal.fromInt(quantity)
              : _decimal(map, 'totalValue'),
          createdAt: createdAt,
          // Older records without this field fall back to zero.
          walletBalanceAfter: map['walletBalanceAfter'] == null
              ? Decimal.zero
              : _decimal(map, 'walletBalanceAfter'),
        ),
      );
    }
    return PortfolioState(
      walletBalance: _decimal(json, 'walletBalance'),
      holdings: holdings,
      orders: orders,
    );
  }

  static List<Object?> _list(Map<String, Object?> map, String key) {
    final value = map[key] ?? const <Object?>[];
    if (value is! List<Object?>) throw FormatException('"$key" is not a list');
    return value;
  }

  static Map<String, Object?> _map(Object? value) {
    if (value is! Map<String, Object?>) {
      throw const FormatException('Entry is not an object');
    }
    return value;
  }

  static String _string(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value is! String || value.isEmpty) {
      throw FormatException('"$key" is missing');
    }
    return value;
  }

  static int _positiveInt(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value is! int || value <= 0) {
      throw FormatException('"$key" must be a positive integer');
    }
    return value;
  }

  static Decimal _decimal(Map<String, Object?> map, String key) {
    final value = map[key];
    final parsed = value is String ? Decimal.tryParse(value) : null;
    if (parsed == null) throw FormatException('"$key" is not a decimal');
    return parsed;
  }
}
