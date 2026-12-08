import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trading_app/core/market/market_feed.dart';
import 'package:trading_app/features/holdings/domain/holding_valuation.dart';
import 'package:trading_app/features/holdings/presentation/holdings_providers.dart';
import 'package:trading_app/features/trading/domain/order.dart';
import 'package:trading_app/features/trading/domain/portfolio_state.dart';
import 'package:trading_app/features/trading/presentation/providers/portfolio_controller.dart';

import '../helpers/test_helpers.dart';

Holding h(String symbol, int qty, String avg) =>
    Holding(symbol: symbol, quantity: qty, averageCost: d(avg));

void main() {
  group('HoldingValuation', () {
    test('invested, current value, P&L and P&L%', () {
      final v = HoldingValuation.compute(h('TCS', 10, '3400.00'), d('3450.50'));
      expect(v.invested, d('34000.00'));
      expect(v.currentValue, d('34505.00'));
      expect(v.pnl, d('505.00'));
      expect(v.pnlPercent.round(scale: 4), d('1.4853'));
      expect(v.pnlSign, 1);
    });

    test('losses are negative', () {
      final v = HoldingValuation.compute(h('ITC', 3, '430.00'), d('425.00'));
      expect(v.pnl, d('-15.00'));
      expect(v.pnlSign, -1);
    });

    test('invested is rounded to the paisa when average has 4 dp', () {
      final v = HoldingValuation.compute(h('LT', 3, '100.0333'), d('100.00'));
      expect(v.invested, d('300.10')); // 300.0999 → 300.10
      expect(v.pnl, d('-0.10'));
    });

    test('zero investment gives 0 % instead of dividing by zero', () {
      final v = HoldingValuation.compute(h('SBIN', 5, '0'), d('10'));
      expect(v.pnlPercent, Decimal.zero);
      final empty = PortfolioSummary.fromValuations(const [], cash: d('5'));
      expect(empty.pnlPercent, Decimal.zero);
      expect(empty.invested, Decimal.zero);
    });

    test('missing quote values the position at cost', () {
      final v = HoldingValuation.compute(h('TCS', 2, '100'), null);
      expect(v.hasQuote, isFalse);
      expect(v.currentValue, v.invested);
      expect(v.pnl, Decimal.zero);
    });

    test('aggregates equal the sum of rows', () {
      final rows = [
        HoldingValuation.compute(h('TCS', 10, '3400.00'), d('3450.50')),
        HoldingValuation.compute(h('ITC', 3, '430.0067'), d('425.00')),
        HoldingValuation.compute(h('LT', 1, '3620.00'), d('3600.05')),
      ];
      final summary = PortfolioSummary.fromValuations(rows, cash: d('100'));
      expect(
        summary.invested,
        rows.fold(Decimal.zero, (s, r) => s + r.invested),
      );
      expect(
        summary.currentValue,
        rows.fold(Decimal.zero, (s, r) => s + r.currentValue),
      );
      expect(summary.pnl, rows.fold(Decimal.zero, (s, r) => s + r.pnl));
      expect(summary.holdingCount, 3);
    });
  });

  group('HoldingsSort', () {
    final rows = [
      HoldingValuation.compute(h('TCS', 1, '100'), d('150')), // +50, 150
      HoldingValuation.compute(h('AXISBANK', 10, '100'), d('90')), // -100, 900
      HoldingValuation.compute(h('ITC', 2, '100'), d('110')), // +20, 220
    ];

    test('P&L descending (default)', () {
      expect(HoldingsSort.pnlDesc.apply(rows), ['TCS', 'ITC', 'AXISBANK']);
    });

    test('symbol ascending', () {
      expect(HoldingsSort.symbol.apply(rows), ['AXISBANK', 'ITC', 'TCS']);
    });

    test('current value descending', () {
      expect(HoldingsSort.currentValueDesc.apply(rows), [
        'AXISBANK',
        'ITC',
        'TCS',
      ]);
    });
  });

  group('providers', () {
    Future<ProviderContainer> withHoldings() async {
      final container = createContainer();
      await container.read(portfolioControllerProvider.future);
      final feed = container.read(marketFeedProvider.notifier);
      final controller = container.read(portfolioControllerProvider.notifier);
      for (final (symbol, price, qty) in [
        ('TCS', '3450.00', 2),
        ('ITC', '425.00', 20),
        ('SBIN', '815.00', 10),
      ]) {
        feed.setPrice(symbol, d(price));
        final result = await controller.placeOrder(
          symbol: symbol,
          side: OrderSide.buy,
          quantity: qty,
        );
        expect(result.isSuccess, isTrue);
      }
      return container;
    }

    test('sorting by P&L follows price changes', () async {
      final container = await withHoldings();
      addTearDown(container.dispose);
      final feed = container.read(marketFeedProvider.notifier);
      final orders = <List<String>>[];
      container.listen(
        sortedHoldingSymbolsProvider,
        (_, next) => orders.add(next.symbols),
        fireImmediately: true,
      );

      feed.setPrice('ITC', d('430.00')); // ITC +100
      await container.pump();
      feed.setPrice('SBIN', d('800.00')); // SBIN -150
      await container.pump();
      expect(container.read(sortedHoldingSymbolsProvider).symbols, [
        'ITC',
        'TCS',
        'SBIN',
      ]);

      feed.setPrice('TCS', d('3600.00')); // TCS +300 → top
      await container.pump();
      expect(container.read(sortedHoldingSymbolsProvider).symbols, [
        'TCS',
        'ITC',
        'SBIN',
      ]);

      // Ticks that do not change the order do not notify the list.
      final notifications = orders.length;
      feed.setPrice('TCS', d('3601.00'));
      await container.pump();
      expect(orders.length, notifications);
    });

    test('symbol sort ignores price changes', () async {
      final container = await withHoldings();
      addTearDown(container.dispose);
      container
          .read(holdingsSortControllerProvider.notifier)
          .setSort(HoldingsSort.symbol);
      container.read(marketFeedProvider.notifier).setPrice('TCS', d('1.00'));
      await container.pump();
      expect(container.read(sortedHoldingSymbolsProvider).symbols, [
        'ITC',
        'SBIN',
        'TCS',
      ]);
    });

    test('summary equals the sum of the rows at the same snapshot', () async {
      final container = await withHoldings();
      addTearDown(container.dispose);
      container.read(marketFeedProvider.notifier)
        ..setPrice('TCS', d('3477.35'))
        ..setPrice('ITC', d('421.15'));
      await container.pump();

      final summary = container.read(portfolioSummaryProvider);
      final rows = [
        for (final s in ['TCS', 'ITC', 'SBIN'])
          container.read(holdingValuationProvider(s))!,
      ];
      expect(
        summary.invested,
        rows.fold(Decimal.zero, (a, r) => a + r.invested),
      );
      expect(
        summary.currentValue,
        rows.fold(Decimal.zero, (a, r) => a + r.currentValue),
      );
      expect(summary.pnl, summary.currentValue - summary.invested);
      expect(summary.cash, container.read(walletBalanceProvider));
    });
  });
}
