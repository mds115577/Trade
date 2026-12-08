import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart';

import '../../../core/constants/stock_catalogue.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/errors/result.dart';
import '../../../core/money/decimal_helpers.dart';
import '../../../core/money/quantity_parser.dart';
import 'order.dart';
import 'portfolio_state.dart';
import 'trading_failures.dart';

@immutable
class TradeExecution {
  const TradeExecution({required this.portfolio, required this.order});

  /// The complete next state: wallet, holdings and order history together.
  final PortfolioState portfolio;
  final Order order;
}

/// Pure trading rules. Never mutates its input; failures leave nothing
/// changed because no new state is produced.
abstract final class TradingEngine {
  /// Validates a prospective order. Shared by the ticket's live validation
  /// and by [execute], so both apply identical rules.
  static AppFailure? validate({
    required PortfolioState portfolio,
    required String symbol,
    required OrderSide side,
    required QuantityParseResult quantity,
    required Decimal? price,
  }) {
    if (!StockCatalogue.isSupported(symbol)) return UnknownStockFailure(symbol);
    final int qty;
    switch (quantity) {
      case InvalidQuantity(:final error):
        return InvalidQuantityFailure(error);
      case ValidQuantity(:final value):
        qty = value;
    }
    if (price == null || price <= Decimal.zero) {
      return const QuoteUnavailableFailure();
    }
    switch (side) {
      case OrderSide.buy:
        final cost = price * Decimal.fromInt(qty);
        if (cost > portfolio.walletBalance) {
          return InsufficientFundsFailure(
            available: portfolio.walletBalance,
            required: cost,
          );
        }
      case OrderSide.sell:
        final held = portfolio.heldQuantity(symbol);
        if (qty > held) {
          return InsufficientHoldingsFailure(symbol: symbol, held: held);
        }
    }
    return null;
  }

  /// Executes an order at [executionPrice] (the LTP read at submit time).
  static Result<TradeExecution> execute({
    required PortfolioState portfolio,
    required String symbol,
    required OrderSide side,
    required int quantity,
    required Decimal? executionPrice,
    required String orderId,
    required DateTime now,
  }) {
    final failure = validate(
      portfolio: portfolio,
      symbol: symbol,
      side: side,
      quantity: quantity > 0 && quantity <= QuantityParser.maxQuantity
          ? ValidQuantity(quantity)
          : InvalidQuantity(
              quantity > 0 ? QuantityError.tooLarge : QuantityError.zero,
            ),
      price: executionPrice,
    );
    if (failure != null) return Failure(failure);

    final price = executionPrice!;
    final value = price * Decimal.fromInt(quantity);
    final holdings = Map<String, Holding>.of(portfolio.holdings);
    final Decimal wallet;

    switch (side) {
      case OrderSide.buy:
        wallet = portfolio.walletBalance - value;
        final existing = holdings[symbol];
        holdings[symbol] = existing == null
            ? Holding(symbol: symbol, quantity: quantity, averageCost: price)
            : Holding(
                symbol: symbol,
                quantity: existing.quantity + quantity,
                averageCost: weightedAverageCost(
                  existingQuantity: existing.quantity,
                  existingAverage: existing.averageCost,
                  buyQuantity: quantity,
                  buyPrice: price,
                ),
              );
      case OrderSide.sell:
        wallet = portfolio.walletBalance + value;
        final existing = holdings[symbol]!;
        final remaining = existing.quantity - quantity;
        if (remaining == 0) {
          holdings.remove(symbol);
        } else {
          // Selling never changes the average cost of the remaining shares.
          holdings[symbol] = Holding(
            symbol: symbol,
            quantity: remaining,
            averageCost: existing.averageCost,
          );
        }
    }

    final order = Order(
      id: orderId,
      symbol: symbol,
      side: side,
      quantity: quantity,
      executionPrice: price,
      totalValue: value,
      createdAt: now,
      walletBalanceAfter: wallet,
    );
    return Success(
      TradeExecution(
        order: order,
        portfolio: PortfolioState(
          walletBalance: wallet,
          holdings: holdings,
          orders: [order, ...portfolio.orders],
        ),
      ),
    );
  }

  /// `((q0 × a0) + (q × p)) / (q0 + q)`, rounded half-up to
  /// [Decimals.averageCostScale] (4) decimal places.
  static Decimal weightedAverageCost({
    required int existingQuantity,
    required Decimal existingAverage,
    required int buyQuantity,
    required Decimal buyPrice,
  }) {
    final totalCost =
        Decimal.fromInt(existingQuantity) * existingAverage +
        Decimal.fromInt(buyQuantity) * buyPrice;
    final totalQuantity = Decimal.fromInt(existingQuantity + buyQuantity);
    return Decimals.divide(
      totalCost,
      totalQuantity,
    ).round(scale: Decimals.averageCostScale);
  }
}
