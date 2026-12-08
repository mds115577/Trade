import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/app/router.dart';
import 'package:trading_app/core/market/market_feed.dart';
import 'package:trading_app/core/storage/storage_keys.dart';
import 'package:trading_app/features/trading/presentation/providers/portfolio_controller.dart';

import '../helpers/pump_app.dart';
import '../helpers/test_helpers.dart';

String textOf(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(ValueKey(key))).data!;

Future<void> enterQuantity(WidgetTester tester, String value) async {
  await tester.enterText(find.byKey(const ValueKey('quantity-field')), value);
  await tester.pumpAndSettle();
}

Future<void> openTicketFromMarket(WidgetTester tester, String symbol) async {
  await tester.tap(find.byKey(ValueKey(symbol)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('ticket opens prefilled from a market row', (tester) async {
    await pumpApp(tester);
    await openTicketFromMarket(tester, 'INFY');

    expect(textOf(tester, 'ticket-symbol'), 'INFY');
    expect(find.text('Infosys'), findsOneWidget);
    expect(find.text('Buy INFY'), findsOneWidget);
    expect(textOf(tester, 'ticket-available'), '₹10,00,000.00');
    expect(
      find.textContaining('Executes at current simulated market price'),
      findsOneWidget,
    );
  });

  testWidgets('live LTP and estimate update while the ticket is open', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    container.read(marketFeedProvider.notifier).setPrice('TCS', d('3450.00'));
    await openTicketFromMarket(tester, 'TCS');

    await enterQuantity(tester, '3');
    expect(textOf(tester, 'ticket-estimate'), '₹10,350.00');

    container.read(marketFeedProvider.notifier).setPrice('TCS', d('3460.50'));
    await tester.pumpAndSettle();
    expect(textOf(tester, 'ltp-TCS'), '3,460.50');
    expect(textOf(tester, 'ticket-estimate'), '₹10,381.50');
  });

  testWidgets('invalid quantities show inline errors and disable submit', (
    tester,
  ) async {
    await pumpApp(tester);
    await openTicketFromMarket(tester, 'TCS');

    FilledButton submit() =>
        tester.widget<FilledButton>(find.byKey(const ValueKey('submit-order')));
    expect(submit().onPressed, isNull);

    for (final bad in ['0', '1.5', '-2', 'abc']) {
      await enterQuantity(tester, bad);
      expect(
        find.text('Enter a whole-number quantity greater than zero.'),
        findsOneWidget,
        reason: bad,
      );
      expect(submit().onPressed, isNull, reason: bad);
    }

    await enterQuantity(tester, '1000');
    expect(
      find.text('Insufficient balance. Available: ₹10,00,000.00'),
      findsOneWidget,
    );
    expect(submit().onPressed, isNull);

    await tester.tap(find.text('Sell'));
    await tester.pumpAndSettle();
    expect(find.text('You hold only 0 shares of TCS.'), findsOneWidget);
    expect(find.text('Sell TCS'), findsOneWidget);
  });

  testWidgets('buy → confirmation → orders history', (tester) async {
    final container = await pumpApp(tester);
    container.read(marketFeedProvider.notifier).setPrice('SBIN', d('815.00'));
    await openTicketFromMarket(tester, 'SBIN');
    await enterQuantity(tester, '10');

    // A tick lands between the estimate and the submission.
    container.read(marketFeedProvider.notifier).setPrice('SBIN', d('815.40'));
    await tester.tap(find.byKey(const ValueKey('submit-order')));
    await tester.pumpAndSettle();

    expect(textOf(tester, 'confirmation-title'), 'Buy order executed');
    expect(textOf(tester, 'confirm-quantity'), '10');
    expect(textOf(tester, 'confirm-price'), '₹815.40');
    expect(textOf(tester, 'confirm-total'), '₹8,154.00');
    expect(textOf(tester, 'confirm-wallet'), '₹9,91,846.00');

    await tester.scrollUntilVisible(
      find.text('Done'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    await openTab(tester, 'Orders');
    expect(find.text('SBIN'), findsOneWidget);
    expect(find.text('BUY'), findsOneWidget);
    expect(find.text('10 × ₹815.40'), findsOneWidget);

    final portfolio = container.read(portfolioControllerProvider).value!;
    expect(portfolio.holdings['SBIN']!.quantity, 10);
  });

  testWidgets('a failed save shows the error and no confirmation', (
    tester,
  ) async {
    final store = FlakyKeyValueStore();
    await pumpApp(tester, store: store);
    await openTicketFromMarket(tester, 'ITC');
    await enterQuantity(tester, '2');

    store.failWrites = true;
    await tester.tap(find.byKey(const ValueKey('submit-order')));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Order could not be saved. No order was confirmed; please retry.',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('confirmation-title')), findsNothing);
    expect(store.snapshot[StorageKeys.portfolio], contains('"orders":[]'));

    // Retry succeeds once storage recovers.
    store.failWrites = false;
    await tester.tap(find.byKey(const ValueKey('submit-order')));
    await tester.pumpAndSettle();
    expect(textOf(tester, 'confirmation-title'), 'Buy order executed');
  });

  testWidgets('ticket opens from a watchlist row', (tester) async {
    await pumpApp(tester);
    await openTab(tester, 'Watchlists');
    await tester.tap(find.byKey(const ValueKey('HDFCBANK')));
    await tester.pumpAndSettle();
    expect(textOf(tester, 'ticket-symbol'), 'HDFCBANK');
  });

  testWidgets('unknown symbols show a safe fallback', (tester) async {
    final container = await pumpApp(tester);
    final router = container.read(routerProvider);
    unawaited(router.push<void>('/ticket/AAPL'));
    await tester.pumpAndSettle();
    expect(find.text('Unknown stock'), findsOneWidget);
  });

  testWidgets('missing quote shows a safe fallback and blocks the order', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    await openTicketFromMarket(tester, 'HDFCBANK');
    await enterQuantity(tester, '1');
    container.read(marketFeedProvider.notifier).removeQuote('HDFCBANK');
    await tester.pumpAndSettle();

    expect(textOf(tester, 'ltp-HDFCBANK'), '—');
    expect(
      find.text('Latest price is temporarily unavailable. Please try again.'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<FilledButton>(find.byKey(const ValueKey('submit-order')))
          .onPressed,
      isNull,
    );
  });
}
