import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart';

import 'order.dart';

/// A position: quantity and weighted-average cost. Live value and P&L are
/// never stored; they are derived from the current quote.
@immutable
class Holding {
  const Holding({
    required this.symbol,
    required this.quantity,
    required this.averageCost,
  });

  final String symbol;
  final int quantity;
  final Decimal averageCost;

  @override
  bool operator ==(Object other) =>
      other is Holding &&
      other.symbol == symbol &&
      other.quantity == quantity &&
      other.averageCost == averageCost;

  @override
  int get hashCode => Object.hash(symbol, quantity, averageCost);

  @override
  String toString() => 'Holding($symbol $quantity @ $averageCost)';
}

/// Wallet, holdings and order history: one aggregate, persisted as one
/// document so a trade updates all three atomically.
@immutable
class PortfolioState {
  PortfolioState({
    required this.walletBalance,
    required Map<String, Holding> holdings,
    required List<Order> orders,
  }) : holdings = Map.unmodifiable(holdings),
       orders = List.unmodifiable(orders);

  static final Decimal initialWalletBalance = Decimal.parse('1000000.00');

  factory PortfolioState.initial() => PortfolioState(
    walletBalance: initialWalletBalance,
    holdings: const {},
    orders: const [],
  );

  final Decimal walletBalance;

  /// Keyed by symbol.
  final Map<String, Holding> holdings;

  /// Newest first.
  final List<Order> orders;

  int heldQuantity(String symbol) => holdings[symbol]?.quantity ?? 0;

  Order? orderById(String id) {
    for (final order in orders) {
      if (order.id == id) return order;
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is PortfolioState &&
      other.walletBalance == walletBalance &&
      mapEquals(other.holdings, holdings) &&
      listEquals(other.orders, orders);

  @override
  int get hashCode => Object.hash(
    walletBalance,
    Object.hashAllUnordered(holdings.values),
    Object.hashAll(orders),
  );
}
