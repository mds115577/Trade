import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/constants/stock_catalogue.dart';
import 'package:trading_app/core/market/market_feed.dart';
import 'package:trading_app/core/market/market_models.dart';
import 'package:trading_app/core/market/price_history.dart';

import '../helpers/test_helpers.dart';

void main() {
  group('PriceHistory', () {
    test('keeps prices oldest first and evicts beyond capacity', () {
      final history = PriceHistory(capacity: 3);
      for (final p in ['1', '2', '3', '4', '5']) {
        history.record('TCS', d(p));
      }
      expect(history.of('TCS'), [d('3'), d('4'), d('5')]);
      expect(history.lengthOf('TCS'), 3);
    });

    test('last limits to the most recent entries', () {
      final history = PriceHistory(capacity: 10);
      for (final p in ['1', '2', '3', '4']) {
        history.record('TCS', d(p));
      }
      expect(history.of('TCS', last: 2), [d('3'), d('4')]);
      expect(history.of('TCS', last: 99), hasLength(4));
    });

    test('unknown symbols are empty and snapshots are read-only', () {
      final history = PriceHistory()..record('TCS', d('1'));
      expect(history.of('NOPE'), isEmpty);
      expect(() => history.of('TCS').add(d('2')), throwsUnsupportedError);
    });
  });

  group('MarketFeed history', () {
    test('starts with each seed and records exactly the symbols that tick', () {
      final container = createContainer();
      addTearDown(container.dispose);
      final feed = container.read(marketFeedProvider.notifier);

      for (final stock in StockCatalogue.all) {
        expect(feed.historyOf(stock.symbol), [stock.seed]);
      }

      feed
        ..tick(['INFY'])
        ..tick(['INFY', 'TCS']);
      final quotes = container.read(marketFeedProvider);
      expect(feed.historyOf('INFY'), hasLength(3));
      expect(feed.historyOf('INFY').last, quotes['INFY']!.lastPrice);
      expect(feed.historyOf('TCS'), hasLength(2));
      expect(feed.historyOf('RELIANCE'), hasLength(1));
    });

    test('a test-set price is recorded too', () {
      final container = createContainer();
      addTearDown(container.dispose);
      final feed = container.read(marketFeedProvider.notifier)
        ..setPrice('SBIN', d('900.00'));
      expect(feed.historyOf('SBIN').last, d('900.00'));
    });

    test('memory stays capped under a long stress run', () {
      fakeAsync((async) {
        final container = createContainer(feedMode: FeedMode.stress);
        container.read(marketFeedProvider);
        // 60 s × 10 ticks/s = 600 ticks per stock, twice the capacity.
        async.elapse(const Duration(seconds: 60));
        final feed = container.read(marketFeedProvider.notifier);
        for (final symbol in StockCatalogue.symbols) {
          expect(
            feed.historyOf(symbol),
            hasLength(PriceHistory.defaultCapacity),
          );
          expect(
            feed.historyOf(symbol).last,
            container.read(marketFeedProvider)[symbol]!.lastPrice,
          );
        }
        container.dispose();
      });
    });
  });
}
