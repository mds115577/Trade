import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/app/app.dart';
import 'package:trading_app/core/constants/stock_catalogue.dart';
import 'package:trading_app/core/market/market_feed.dart';

import '../helpers/test_helpers.dart';

void main() {
  Future<ProviderContainer> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(),
        retry: (_, _) => null,
        child: const TradingApp(),
      ),
    );
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byType(TradingApp)));
  }

  testWidgets('market screen shows all ten symbols with live prices', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('SIMULATED DATA'), findsOneWidget);
    for (final stock in StockCatalogue.all) {
      final row = find.byKey(ValueKey(stock.symbol));
      expect(row, findsOneWidget, reason: stock.symbol);
      expect(
        find.descendant(of: row, matching: find.text(stock.symbol)),
        findsWidgets,
      );
      expect(find.byKey(ValueKey('ltp-${stock.symbol}')), findsOneWidget);
    }
  });

  testWidgets('a price tick updates only that row\'s LTP text', (tester) async {
    final container = await pumpApp(tester);
    container.read(marketFeedProvider.notifier).setPrice('ITC', d('431.25'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const ValueKey('ltp-ITC'))).data,
      '431.25',
    );
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('ltp-TCS'))).data,
      '3,450.00',
    );
    expect(find.text('▲ +6.25 (+1.47%)'), findsOneWidget);
  });
}
