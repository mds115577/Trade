import 'dart:math';

import 'package:decimal/decimal.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/constants/stock_catalogue.dart';
import 'package:trading_app/core/market/market_feed.dart';
import 'package:trading_app/core/market/market_models.dart';
import 'package:trading_app/core/market/market_simulator.dart';
import 'package:trading_app/core/market/quote_providers.dart';

import '../helpers/test_helpers.dart';

void main() {
  final t0 = DateTime.utc(2026, 12, 8, 10);

  group('StockQuote', () {
    StockQuote quote(
      String last, {
      String close = '100',
      String prev = '100',
    }) => StockQuote(
      symbol: 'TCS',
      lastPrice: d(last),
      previousClose: d(close),
      previousTickPrice: d(prev),
      updatedAt: t0,
      sequence: 1,
    );

    test('change and change% are computed against the reference price', () {
      final q = quote('102.50');
      expect(q.change, d('2.50'));
      expect(q.changePercent, d('2.5'));
      expect(quote('97').changePercent, d('-3'));
    });

    test('change% is guarded against a zero reference', () {
      expect(quote('5', close: '0').changePercent, Decimal.zero);
    });

    test('direction compares with the previous tick', () {
      expect(quote('101', prev: '100').direction, PriceDirection.up);
      expect(quote('99', prev: '100').direction, PriceDirection.down);
      expect(quote('100', prev: '100').direction, PriceDirection.unchanged);
    });
  });

  group('MarketSimulator', () {
    test('initial quotes exist for exactly the ten supported symbols', () {
      final quotes = MarketSimulator(random: Random(1)).initialQuotes(t0);
      expect(quotes.keys.toSet(), StockCatalogue.symbols.toSet());
      for (final stock in StockCatalogue.all) {
        expect(quotes[stock.symbol]!.lastPrice, stock.seed);
        expect(quotes[stock.symbol]!.change, Decimal.zero);
      }
    });

    test('prices stay positive, on the ₹0.05 grid and within the band', () {
      final sim = MarketSimulator(random: Random(3));
      var quotes = sim.initialQuotes(t0);
      final twenty = Decimal.fromInt(20);
      for (var i = 0; i < 3000; i++) {
        quotes = sim.tick(quotes, StockCatalogue.symbols, t0);
      }
      for (final q in quotes.values) {
        expect(q.lastPrice > Decimal.zero, isTrue);
        expect((q.lastPrice * twenty).scale, 0, reason: '${q.lastPrice}');
        final band = q.previousClose * MarketSimulator.bandFraction;
        expect(q.lastPrice >= q.previousClose - band, isTrue);
        expect(q.lastPrice <= q.previousClose + band, isTrue);
        expect(q.sequence, 3000);
      }
    });

    test('ticking one symbol leaves every other quote untouched', () {
      final sim = MarketSimulator(random: Random(5));
      final before = sim.initialQuotes(t0);
      final after = sim.tick(before, [
        'INFY',
      ], t0.add(const Duration(seconds: 1)));
      expect(after['INFY']!.sequence, 1);
      for (final symbol in StockCatalogue.symbols.where((s) => s != 'INFY')) {
        expect(
          identical(after[symbol], before[symbol]),
          isTrue,
          reason: symbol,
        );
      }
    });

    test('a seeded random source is deterministic', () {
      List<String> run(int seed) {
        final sim = MarketSimulator(random: Random(seed));
        var quotes = sim.initialQuotes(t0);
        for (var i = 0; i < 50; i++) {
          quotes = sim.tick(quotes, sim.pickSymbols(FeedMode.normal), t0);
        }
        return [
          for (final s in StockCatalogue.symbols) '${quotes[s]!.lastPrice}',
        ];
      }

      expect(run(11), run(11));
      expect(run(11), isNot(run(12)));
    });

    test('normal batches pick 2–5 distinct symbols, stress picks all', () {
      final sim = MarketSimulator(random: Random(9));
      for (var i = 0; i < 200; i++) {
        final picked = sim.pickSymbols(FeedMode.normal);
        expect(picked.length, inInclusiveRange(2, 5));
        expect(picked.toSet().length, picked.length);
      }
      expect(
        sim.pickSymbols(FeedMode.stress).toSet(),
        StockCatalogue.symbols.toSet(),
      );
      expect(sim.pickSymbols(FeedMode.paused), isEmpty);
    });
  });

  group('MarketFeed provider', () {
    test(
      'a tick notifies only listeners of the symbols that changed',
      () async {
        final container = createContainer();
        addTearDown(container.dispose);
        var tcsNotifications = 0;
        var relianceNotifications = 0;
        container.listen(quoteProvider('TCS'), (_, _) => tcsNotifications++);
        container.listen(
          quoteProvider('RELIANCE'),
          (_, _) => relianceNotifications++,
        );

        // Riverpod 3 flushes dependent-provider notifications on its scheduler.
        container.read(marketFeedProvider.notifier).tick(['RELIANCE']);
        await container.pump();
        container.read(marketFeedProvider.notifier).tick(['RELIANCE']);
        await container.pump();

        expect(relianceNotifications, 2);
        expect(tcsNotifications, 0);
      },
    );

    test('stress mode delivers at least 5 ticks/sec per stock (50+/sec)', () {
      fakeAsync((async) {
        final start = DateTime.utc(2026, 12, 8, 10);
        final clock = TestClock(() => start.add(async.elapsed));
        final container = createContainer(
          clock: clock,
          feedMode: FeedMode.stress,
        );
        final initial = container.read(marketFeedProvider);

        async.elapse(const Duration(seconds: 1));

        final quotes = container.read(marketFeedProvider);
        var total = 0;
        for (final symbol in StockCatalogue.symbols) {
          final ticks = quotes[symbol]!.sequence - initial[symbol]!.sequence;
          expect(ticks, greaterThanOrEqualTo(5), reason: symbol);
          total += ticks;
        }
        expect(total, greaterThanOrEqualTo(50));

        // The throughput window opens at the first tick; let it complete.
        async.elapse(const Duration(milliseconds: 300));
        expect(
          container.read(feedStatsControllerProvider).updatesPerSecond,
          greaterThanOrEqualTo(50),
        );
        container.dispose();
      });
    });

    test('feed keeps running without listeners and stops when disposed', () {
      fakeAsync((async) {
        final container = createContainer(feedMode: FeedMode.normal);
        final sub = container.listen(marketFeedProvider, (_, _) {});
        final first = sub.read();
        sub.close(); // e.g. the market screen is navigated away from

        async.elapse(const Duration(seconds: 5));
        final later = container.read(marketFeedProvider);
        final advanced = StockCatalogue.symbols.any(
          (s) => later[s]!.sequence > first[s]!.sequence,
        );
        expect(advanced, isTrue, reason: 'feed must not restart or freeze');
        expect(container.read(marketFeedProvider.notifier).isScheduled, isTrue);

        container.dispose();
        expect(async.periodicTimerCount, 0);
      });
    });

    test('switching mode keeps prices and reschedules the timer', () {
      fakeAsync((async) {
        final container = createContainer(feedMode: FeedMode.normal);
        container.read(marketFeedProvider);
        async.elapse(const Duration(seconds: 3));
        final before = container.read(marketFeedProvider);

        container
            .read(feedModeControllerProvider.notifier)
            .setMode(FeedMode.paused);
        expect(async.periodicTimerCount, 0);
        async.elapse(const Duration(seconds: 3));
        expect(container.read(marketFeedProvider), same(before));

        container.dispose();
      });
    });
  });
}
