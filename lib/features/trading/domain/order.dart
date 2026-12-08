import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart';

enum OrderSide {
  buy,
  sell;

  /// `BUY` / `SELL`.
  String get label => name.toUpperCase();

  /// `Buy` / `Sell`.
  String get verb => this == OrderSide.buy ? 'Buy' : 'Sell';

  static OrderSide fromName(String? value, {OrderSide fallback = buy}) =>
      OrderSide.values.firstWhere(
        (side) => side.name == value?.toLowerCase(),
        orElse: () => fallback,
      );
}

enum OrderStatus { completed }

/// An executed simulated order. Immutable once recorded.
@immutable
class Order {
  const Order({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.executionPrice,
    required this.totalValue,
    required this.createdAt,
    required this.walletBalanceAfter,
    this.status = OrderStatus.completed,
  });

  final String id;
  final String symbol;
  final OrderSide side;
  final int quantity;

  /// LTP read from the central feed at the moment the order was processed.
  final Decimal executionPrice;

  /// Exactly `executionPrice × quantity`.
  final Decimal totalValue;
  final DateTime createdAt;

  /// Wallet balance immediately after this order.
  final Decimal walletBalanceAfter;
  final OrderStatus status;

  @override
  bool operator ==(Object other) =>
      other is Order &&
      other.id == id &&
      other.symbol == symbol &&
      other.side == side &&
      other.quantity == quantity &&
      other.executionPrice == executionPrice &&
      other.totalValue == totalValue &&
      other.createdAt == createdAt &&
      other.walletBalanceAfter == walletBalanceAfter &&
      other.status == status;

  @override
  int get hashCode => Object.hash(
    id,
    symbol,
    side,
    quantity,
    executionPrice,
    totalValue,
    createdAt,
    walletBalanceAfter,
    status,
  );

  @override
  String toString() =>
      'Order($id ${side.label} $quantity $symbol @ $executionPrice)';
}
