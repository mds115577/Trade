import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/app/app.dart';
import 'package:trading_app/core/market/market_feed.dart';
import 'package:trading_app/core/storage/storage_keys.dart';
import 'package:trading_app/features/trading/domain/order.dart';
import 'package:trading_app/features/trading/presentation/providers/portfolio_controller.dart';
import 'package:trading_app/features/watchlist/presentation/providers/watchlists_controller.dart';

import '../helpers/pump_app.dart';
import '../helpers/test_helpers.dart';

String ltp(WidgetTester tester, String symbol, {Finder? within}) {
  final finder = find.byKey(ValueKey('ltp-$symbol'));
  return tester
      .widget<Text>(
        within == null ? finder : find.descendant(of: within, matching: finder),
      )
      .data!;
}

void main() {
  testWidgets('same symbol in two watchlists shows the same live LTP', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    final controller = container.read(watchlistsControllerProvider.notifier);
    final firstId = container
        .read(watchlistsControllerProvider)
        .value!
        .selected!
        .id;
    final created = await controller.createWatchlist('IT');
    final secondId = created.valueOrNull!.selected!.id;
    await controller.addSymbol(secondId, 'TCS');
    container.read(marketFeedProvider.notifier).setPrice('TCS', d('3501.25'));
    await openTab(tester, 'Watchlists');

    expect(ltp(tester, 'TCS'), '3,501.25');
    await tester.tap(find.byKey(ValueKey('watchlist-chip-$firstId')));
    await tester.pumpAndSettle();
    expect(ltp(tester, 'TCS'), '3,501.25');

    container.read(marketFeedProvider.notifier).setPrice('TCS', d('3499.00'));
    await tester.pumpAndSettle();
    expect(ltp(tester, 'TCS'), '3,499.00');
    await tester.tap(find.byKey(ValueKey('watchlist-chip-$secondId')));
    await tester.pumpAndSettle();
    expect(ltp(tester, 'TCS'), '3,499.00');
  });

  testWidgets('navigating away and back shows the latest quotes', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    await openTab(tester, 'Orders');
    container.read(marketFeedProvider.notifier)
      ..tick()
      ..tick()
      ..setPrice('LT', d('3633.35'));
    await openTab(tester, 'Market');
    expect(ltp(tester, 'LT'), '3,633.35');
  });

  testWidgets('orders screen shows an empty state before the first order', (
    tester,
  ) async {
    await pumpApp(tester);
    await openTab(tester, 'Orders');
    expect(find.text('No orders yet'), findsOneWidget);
  });

  testWidgets('everything persists across a full app restart', (tester) async {
    final store = FlakyKeyValueStore();
    final container = await pumpApp(tester, store: store);

    final wl = container.read(watchlistsControllerProvider.notifier);
    final listId = (await wl.createWatchlist('Restart check'))
        .valueOrNull!
        .selected!
        .id;
    await wl.addSymbol(listId, 'ITC');
    await wl.addSymbol(listId, 'SBIN');
    await wl.reorderSymbols(listId, 1, 0);
    container.read(marketFeedProvider.notifier).setPrice('ITC', d('426.00'));
    await container
        .read(portfolioControllerProvider.notifier)
        .placeOrder(symbol: 'ITC', side: OrderSide.buy, quantity: 50);

    // Tear the whole app down, then start a new one on the same storage.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(store: store),
        retry: (_, _) => null,
        child: const TradingApp(),
      ),
    );
    await tester.pumpAndSettle();
    final restarted = ProviderScope.containerOf(
      tester.element(find.byType(TradingApp)),
    );

    await openTab(tester, 'Watchlists');
    expect(find.text('Restart check · 2'), findsOneWidget);
    expect(visibleRowSymbols(tester), ['SBIN', 'ITC']);

    await openTab(tester, 'Portfolio');
    expect(find.byKey(const ValueKey('holding-qty-ITC')), findsOneWidget);
    expect(
      restarted.read(portfolioControllerProvider).value!.walletBalance,
      d('978700.00'),
    );
    await openTab(tester, 'Orders');
    expect(find.text('50 × ₹426.00'), findsOneWidget);
    // Quotes restart from seeds rather than a persisted snapshot.
    expect(restarted.read(marketFeedProvider)['ITC']!.lastPrice, d('425.00'));
  });

  testWidgets('corrupt saved data shows recovery that keeps a backup', (
    tester,
  ) async {
    final store = FlakyKeyValueStore({StorageKeys.portfolio: 'garbage'});
    await pumpApp(tester, store: store);

    expect(find.textContaining('is unreadable'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    await tester.tap(find.text('Reset this data (keep backup)'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('RELIANCE')), findsOneWidget);
    final backups = store.snapshot.entries.where(
      (e) => e.key.startsWith('${StorageKeys.portfolio}.corrupt.'),
    );
    expect(backups.single.value, 'garbage');
  });

  testWidgets('a storage read failure offers retry', (tester) async {
    final store = FlakyKeyValueStore()..failReads = true;
    await pumpApp(tester, store: store);
    expect(
      find.text('Saved data could not be loaded. Please retry.'),
      findsOneWidget,
    );

    store.failReads = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('RELIANCE')), findsOneWidget);
  });
}
