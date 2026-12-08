import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/errors/result.dart';
import 'package:trading_app/core/money/quantity_parser.dart';
import 'package:trading_app/features/trading/data/portfolio_codec.dart';
import 'package:trading_app/features/trading/domain/order.dart';
import 'package:trading_app/features/trading/domain/portfolio_state.dart';
import 'package:trading_app/features/trading/domain/trading_engine.dart';
import 'package:trading_app/features/trading/domain/trading_failures.dart';

import '../helpers/test_helpers.dart';

void main() {
  final now = DateTime.utc(2026, 12, 8, 10);
  var nextId = 0;

  Result<TradeExecution> trade(
    PortfolioState portfolio,
    OrderSide side,
    int quantity,
    String price, {
    String symbol = 'TCS',
  }) => TradingEngine.execute(
    portfolio: portfolio,
    symbol: symbol,
    side: side,
    quantity: quantity,
    executionPrice: d(price),
    orderId: 'ORD-${nextId++}',
    now: now,
  );

  TradeExecution ok(Result<TradeExecution> result) {
    expect(
      result,
      isA<Success<TradeExecution>>(),
      reason: '${result.failureOrNull}',
    );
    return result.valueOrNull!;
  }

  final start = PortfolioState.initial();

  group('Buy', () {
    test('computes exact quantity × price and debits the wallet', () {
      final exec = ok(trade(start, OrderSide.buy, 7, '3450.05'));
      expect(exec.order.totalValue, d('24150.35'));
      expect(exec.order.executionPrice, d('3450.05'));
      expect(exec.portfolio.walletBalance, d('975849.65'));
      expect(exec.order.walletBalanceAfter, d('975849.65'));
      expect(exec.portfolio.holdings['TCS'], isNotNull);
      expect(exec.portfolio.holdings['TCS']!.quantity, 7);
      expect(exec.portfolio.holdings['TCS']!.averageCost, d('3450.05'));
      expect(exec.portfolio.orders.single, exec.order);
    });

    test('insufficient balance fails without producing a new state', () {
      final result = trade(start, OrderSide.buy, 300, '3450.00');
      final failure = result.failureOrNull;
      expect(failure, isA<InsufficientFundsFailure>());
      expect(
        failure!.message,
        'Insufficient balance. Available: ₹10,00,000.00',
      );
      expect(start.walletBalance, d('1000000.00'));
      expect(start.holdings, isEmpty);
      expect(start.orders, isEmpty);
    });

    test('exactly the whole wallet is allowed', () {
      final exec = ok(trade(start, OrderSide.buy, 1000, '1000.00'));
      expect(exec.portfolio.walletBalance, Decimal.zero);
    });

    test('buying more updates the weighted average cost', () {
      final first = ok(trade(start, OrderSide.buy, 10, '100.00'));
      final second = ok(trade(first.portfolio, OrderSide.buy, 30, '120.00'));
      // (10×100 + 30×120) / 40 = 115
      expect(second.portfolio.holdings['TCS']!.averageCost, d('115'));
      expect(second.portfolio.holdings['TCS']!.quantity, 40);
    });

    test('non-terminating averages are rounded half-up to 4 dp', () {
      final first = ok(trade(start, OrderSide.buy, 1, '100.00'));
      final second = ok(trade(first.portfolio, OrderSide.buy, 2, '100.05'));
      // (100 + 200.10) / 3 = 100.0333…
      expect(second.portfolio.holdings['TCS']!.averageCost, d('100.0333'));
      expect(
        TradingEngine.weightedAverageCost(
          existingQuantity: 2,
          existingAverage: d('10.00'),
          buyQuantity: 1,
          buyPrice: d('10.05'),
        ),
        d('10.0167'),
      );
    });
  });

  group('Sell', () {
    late PortfolioState holding40;
    setUp(() {
      final a = ok(trade(start, OrderSide.buy, 10, '100.00'));
      holding40 = ok(trade(a.portfolio, OrderSide.buy, 30, '120.00')).portfolio;
    });

    test('credits the wallet and keeps the average cost', () {
      final before = holding40.walletBalance;
      final exec = ok(trade(holding40, OrderSide.sell, 15, '130.50'));
      expect(exec.order.totalValue, d('1957.50'));
      expect(exec.portfolio.walletBalance, before + d('1957.50'));
      expect(exec.portfolio.holdings['TCS']!.quantity, 25);
      expect(exec.portfolio.holdings['TCS']!.averageCost, d('115'));
    });

    test('selling everything removes the holding', () {
      final exec = ok(trade(holding40, OrderSide.sell, 40, '90.00'));
      expect(exec.portfolio.holdings.containsKey('TCS'), isFalse);
      expect(exec.portfolio.orders.first.side, OrderSide.sell);
    });

    test('more than held fails without mutation', () {
      final result = trade(holding40, OrderSide.sell, 41, '90.00');
      expect(result.failureOrNull, isA<InsufficientHoldingsFailure>());
      expect(result.failureOrNull!.message, 'You hold only 40 shares of TCS.');
      expect(holding40.holdings['TCS']!.quantity, 40);
    });

    test('selling without a holding is rejected (no short selling)', () {
      final result = trade(start, OrderSide.sell, 1, '90.00', symbol: 'ITC');
      expect(result.failureOrNull, isA<InsufficientHoldingsFailure>());
      expect(result.failureOrNull!.message, 'You hold only 0 shares of ITC.');
    });
  });

  group('validation', () {
    test('zero, negative, fractional, malformed and overflow are rejected', () {
      for (final input in [
        '',
        '0',
        '-1',
        '1.5',
        'ten',
        '9999999999999999999',
      ]) {
        final failure = TradingEngine.validate(
          portfolio: start,
          symbol: 'TCS',
          side: OrderSide.buy,
          quantity: QuantityParser.parse(input),
          price: d('100'),
        );
        expect(failure, isA<InvalidQuantityFailure>(), reason: input);
      }
      expect(
        trade(start, OrderSide.buy, 0, '100').failureOrNull,
        isA<InvalidQuantityFailure>(),
      );
      expect(
        trade(start, OrderSide.buy, -3, '100').failureOrNull,
        isA<InvalidQuantityFailure>(),
      );
    });

    test('a missing quote blocks execution', () {
      final result = TradingEngine.execute(
        portfolio: start,
        symbol: 'TCS',
        side: OrderSide.buy,
        quantity: 1,
        executionPrice: null,
        orderId: 'X',
        now: now,
      );
      expect(result.failureOrNull, isA<QuoteUnavailableFailure>());
    });

    test('unknown symbols are rejected', () {
      expect(
        trade(start, OrderSide.buy, 1, '10', symbol: 'AAPL').failureOrNull,
        isA<UnknownStockFailure>(),
      );
    });
  });

  group('PortfolioCodec', () {
    test('round-trips exact decimals, holdings and newest-first orders', () {
      final a = ok(trade(start, OrderSide.buy, 3, '1425.05'));
      final b = ok(trade(a.portfolio, OrderSide.buy, 2, '1430.10'));
      final c = ok(trade(b.portfolio, OrderSide.sell, 1, '1431.00'));
      final decoded = PortfolioCodec.decode(PortfolioCodec.encode(c.portfolio));
      expect(decoded, c.portfolio);
      expect(decoded.orders.map((o) => o.side), [
        OrderSide.sell,
        OrderSide.buy,
        OrderSide.buy,
      ]);
    });

    test('stores money as strings, never as JSON numbers', () {
      final a = ok(trade(start, OrderSide.buy, 3, '0.10'));
      final json = PortfolioCodec.encode(a.portfolio);
      expect(json, contains('"walletBalance":"999999.7"'));
      expect(json, contains('"executionPrice":"0.1"'));
    });

    test('rejects corrupt money data', () {
      for (final raw in [
        '{"walletBalance":12.5}',
        '{"walletBalance":"abc"}',
        '{"walletBalance":"1","holdings":[{"symbol":"TCS","quantity":0,"averageCost":"1"}]}',
        '{"walletBalance":"1","orders":[{"id":"x"}]}',
      ]) {
        expect(
          () => PortfolioCodec.decode(raw),
          throwsFormatException,
          reason: raw,
        );
      }
    });
  });
}
