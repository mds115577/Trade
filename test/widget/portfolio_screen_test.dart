import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trading_app/core/market/market_feed.dart';
import 'package:trading_app/features/trading/domain/order.dart';
import 'package:trading_app/features/trading/presentation/providers/portfolio_controller.dart';

import '../helpers/pump_app.dart';
import '../helpers/test_helpers.dart';

/// Text of the widget with [key], or of the first Text inside it.
String textOf(WidgetTester tester, String key) => tester
    .widget<Text>(
      find
          .descendant(
            of: find.byKey(ValueKey(key)),
            matching: find.byType(Text),
            matchRoot: true,
          )
          .first,
    )
    .data!;

Future<void> buy(
  ProviderContainer container,
  String symbol,
  String price,
  int qty,
) async {
  container.read(marketFeedProvider.notifier).setPrice(symbol, d(price));
  final result = await container
      .read(portfolioControllerProvider.notifier)
      .placeOrder(symbol: symbol, side: OrderSide.buy, quantity: qty);
  expect(result.isSuccess, isTrue);
}

/// Held symbols in on-screen order, top to bottom.
List<String> holdingOrder(WidgetTester tester) {
  final finder = find.byWidgetPredicate(
    (w) =>
        w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith('holding-qty-'),
  );
  final entries = [
    for (final element in finder.evaluate())
      (
        (element.widget.key! as ValueKey<String>).value.substring(
          'holding-qty-'.length,
        ),
        tester.getTopLeft(find.byWidget(element.widget)).dy,
      ),
  ]..sort((a, b) => a.$2.compareTo(b.$2));
  return [for (final entry in entries) entry.$1];
}

void main() {
  testWidgets('empty portfolio explains and links to the market', (
    tester,
  ) async {
    await pumpApp(tester);
    await openTab(tester, 'Portfolio');

    expect(find.text('No holdings yet'), findsOneWidget);
    expect(textOf(tester, 'summary-cash'), '₹10,00,000.00');
    expect(textOf(tester, 'summary-current'), '₹0.00');

    await tester.tap(find.text('Explore market'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('RELIANCE')), findsOneWidget);
  });

  testWidgets('holding rows show every required field and live P&L', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    await buy(container, 'TCS', '3400.00', 10);
    await openTab(tester, 'Portfolio');

    expect(textOf(tester, 'holding-qty-TCS'), '10 shares · Avg ₹3,400.00');
    expect(textOf(tester, 'holding-ltp-TCS'), '₹3,400.00');
    expect(textOf(tester, 'holding-value-TCS'), '₹34,000.00');
    expect(textOf(tester, 'holding-pnl-TCS'), '₹0.00 (0.00%)');

    container.read(marketFeedProvider.notifier).setPrice('TCS', d('3450.50'));
    await tester.pumpAndSettle();
    expect(textOf(tester, 'holding-ltp-TCS'), '₹3,450.50');
    expect(textOf(tester, 'holding-value-TCS'), '₹34,505.00');
    expect(textOf(tester, 'holding-pnl-TCS'), '+₹505.00 (+1.49%)');
    expect(textOf(tester, 'summary-current'), '₹34,505.00');
    expect(textOf(tester, 'summary-invested'), '₹34,000.00');
    expect(textOf(tester, 'summary-pnl'), '+₹505.00 (+1.49%) total P&L');
  });

  testWidgets('sort menu changes the order of rows', (tester) async {
    final container = await pumpApp(tester);
    await buy(container, 'TCS', '100.00', 1);
    await buy(container, 'AXISBANK', '100.00', 10);
    await buy(container, 'ITC', '100.00', 2);
    container.read(marketFeedProvider.notifier)
      ..setPrice('TCS', d('150.00')) // +50, value 150
      ..setPrice('AXISBANK', d('90.00')) // -100, value 900
      ..setPrice('ITC', d('110.00')); // +20, value 220
    await openTab(tester, 'Portfolio');

    expect(holdingOrder(tester), ['TCS', 'ITC', 'AXISBANK']);

    await tester.tap(find.byTooltip('Sort holdings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Symbol (A → Z)'));
    await tester.pumpAndSettle();
    expect(holdingOrder(tester), ['AXISBANK', 'ITC', 'TCS']);

    await tester.tap(find.byTooltip('Sort holdings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Current value (high → low)'));
    await tester.pumpAndSettle();
    expect(holdingOrder(tester), ['AXISBANK', 'ITC', 'TCS']);
    expect(find.text('Holdings (3) · sorted by current value'), findsOneWidget);
  });

  testWidgets('partial then full sell from a holding row', (tester) async {
    final container = await pumpApp(tester);
    await buy(container, 'ITC', '425.00', 10);
    await openTab(tester, 'Portfolio');

    Future<void> sell(String qty) async {
      await tester.tap(find.byKey(const ValueKey('holding-qty-ITC')));
      await tester.pumpAndSettle();
      expect(find.text('Sell ITC'), findsOneWidget); // opens on the Sell side
      expect(textOf(tester, 'ticket-available'), isNotEmpty);
      await tester.enterText(find.byKey(const ValueKey('quantity-field')), qty);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('submit-order')));
      await tester.pumpAndSettle();
      expect(textOf(tester, 'confirmation-title'), 'Sell order executed');
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
    }

    container.read(marketFeedProvider.notifier).setPrice('ITC', d('430.00'));
    await sell('4');
    expect(textOf(tester, 'holding-qty-ITC'), '6 shares · Avg ₹425.00');
    expect(textOf(tester, 'summary-cash'), '₹9,97,470.00');

    await sell('6');
    expect(find.byKey(const ValueKey('holding-qty-ITC')), findsNothing);
    expect(find.text('No holdings yet'), findsOneWidget);
    expect(textOf(tester, 'summary-cash'), '₹10,00,050.00');
  });
}
