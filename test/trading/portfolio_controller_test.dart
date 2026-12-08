import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/market/market_feed.dart';
import 'package:trading_app/core/storage/storage_keys.dart';
import 'package:trading_app/features/trading/domain/order.dart';
import 'package:trading_app/features/trading/domain/trading_failures.dart';
import 'package:trading_app/features/trading/presentation/providers/portfolio_controller.dart';

import '../helpers/test_helpers.dart';

void main() {
  test('first launch starts with ₹10,00,000.00 and no holdings', () async {
    final container = createContainer();
    addTearDown(container.dispose);
    final portfolio = await container.read(portfolioControllerProvider.future);
    expect(portfolio.walletBalance, d('1000000.00'));
    expect(portfolio.holdings, isEmpty);
    expect(portfolio.orders, isEmpty);
  });

  test('execution uses the latest quote at submit time', () async {
    final container = createContainer();
    addTearDown(container.dispose);
    await container.read(portfolioControllerProvider.future);
    final feed = container.read(marketFeedProvider.notifier);

    feed.setPrice('INFY', d('1580.00')); // what the ticket displayed
    feed.setPrice('INFY', d('1582.35')); // tick arrives before processing
    final result = await container
        .read(portfolioControllerProvider.notifier)
        .placeOrder(symbol: 'INFY', side: OrderSide.buy, quantity: 4);

    final order = result.valueOrNull!;
    expect(order.executionPrice, d('1582.35'));
    expect(order.totalValue, d('6329.40'));
    final portfolio = container.read(portfolioControllerProvider).value!;
    expect(portfolio.walletBalance, d('993670.60'));
    expect(portfolio.orders.single, order);
  });

  test(
    'a persistence failure reports no success and changes nothing',
    () async {
      final store = FlakyKeyValueStore();
      final container = createContainer(store: store);
      addTearDown(container.dispose);
      final before = await container.read(portfolioControllerProvider.future);
      final savedBefore = store.snapshot[StorageKeys.portfolio];

      store.failWrites = true;
      final result = await container
          .read(portfolioControllerProvider.notifier)
          .placeOrder(symbol: 'TCS', side: OrderSide.buy, quantity: 1);

      expect(result.failureOrNull, isA<OrderNotSavedFailure>());
      expect(
        result.failureOrNull!.message,
        'Order could not be saved. No order was confirmed; please retry.',
      );
      expect(container.read(portfolioControllerProvider).value, before);
      expect(store.snapshot[StorageKeys.portfolio], savedBefore);
    },
  );

  test('a second submit while one is processing is refused', () async {
    final container = createContainer();
    addTearDown(container.dispose);
    await container.read(portfolioControllerProvider.future);
    final controller = container.read(portfolioControllerProvider.notifier);

    final first = controller.placeOrder(
      symbol: 'TCS',
      side: OrderSide.buy,
      quantity: 1,
    );
    final second = await controller.placeOrder(
      symbol: 'TCS',
      side: OrderSide.buy,
      quantity: 1,
    );
    expect(second.failureOrNull, isA<OrderInProgressFailure>());
    expect((await first).isSuccess, isTrue);
    expect(
      container.read(portfolioControllerProvider).value!.orders,
      hasLength(1),
    );
  });

  test('a missing quote prevents execution', () async {
    final container = createContainer();
    addTearDown(container.dispose);
    await container.read(portfolioControllerProvider.future);
    container.read(marketFeedProvider.notifier).removeQuote('SBIN');

    final result = await container
        .read(portfolioControllerProvider.notifier)
        .placeOrder(symbol: 'SBIN', side: OrderSide.buy, quantity: 1);
    expect(result.failureOrNull, isA<QuoteUnavailableFailure>());
  });

  test('wallet, holdings and orders survive a restart', () async {
    final store = FlakyKeyValueStore();
    final first = createContainer(store: store);
    await first.read(portfolioControllerProvider.future);
    final controller = first.read(portfolioControllerProvider.notifier);
    first.read(marketFeedProvider.notifier).setPrice('LT', d('3600.00'));
    await controller.placeOrder(symbol: 'LT', side: OrderSide.buy, quantity: 5);
    first.read(marketFeedProvider.notifier).setPrice('LT', d('3610.00'));
    await controller.placeOrder(
      symbol: 'LT',
      side: OrderSide.sell,
      quantity: 2,
    );
    final before = first.read(portfolioControllerProvider).value!;
    first.dispose();

    final second = createContainer(store: store);
    addTearDown(second.dispose);
    final restored = await second.read(portfolioControllerProvider.future);
    expect(restored, before);
    expect(restored.holdings['LT']!.quantity, 3);
    expect(restored.holdings['LT']!.averageCost, d('3600.00'));
    expect(restored.walletBalance, d('989220.00'));
    expect(restored.orders.map((o) => o.side), [OrderSide.sell, OrderSide.buy]);
    // Quotes are not persisted: a fresh session starts from the seeds.
    expect(second.read(marketFeedProvider)['LT']!.lastPrice, d('3620.00'));
  });

  test('reset restores the starting wallet', () async {
    final container = createContainer();
    addTearDown(container.dispose);
    await container.read(portfolioControllerProvider.future);
    final controller = container.read(portfolioControllerProvider.notifier);
    await controller.placeOrder(
      symbol: 'ITC',
      side: OrderSide.buy,
      quantity: 10,
    );
    await controller.resetSimulation();
    final portfolio = container.read(portfolioControllerProvider).value!;
    expect(portfolio.walletBalance, d('1000000.00'));
    expect(portfolio.holdings, isEmpty);
    expect(portfolio.orders, isEmpty);
  });
}
