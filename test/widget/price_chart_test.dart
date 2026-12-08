import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/constants/stock_catalogue.dart';
import 'package:trading_app/core/market/market_feed.dart';
import 'package:trading_app/shared/widgets/price_chart.dart';

import '../helpers/pump_app.dart';
import '../helpers/test_helpers.dart';

/// The painter drawing inside the widget found by [key].
PriceChartPainter painterIn(WidgetTester tester, String key) {
  final paint = tester.widget<CustomPaint>(
    find.descendant(
      of: find.byKey(ValueKey(key)),
      matching: find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is PriceChartPainter,
      ),
    ),
  );
  return paint.painter! as PriceChartPainter;
}

void main() {
  testWidgets('every market row has a live sparkline', (tester) async {
    final container = await pumpApp(tester);
    for (final symbol in StockCatalogue.symbols.take(6)) {
      expect(find.byKey(ValueKey('sparkline-$symbol')), findsOneWidget);
    }
    expect(painterIn(tester, 'sparkline-TCS').points, hasLength(1));

    final feed = container.read(marketFeedProvider.notifier);
    for (var i = 0; i < 5; i++) {
      feed.tick(['TCS']);
    }
    await tester.pump();
    await tester.pump();

    final painter = painterIn(tester, 'sparkline-TCS');
    expect(painter.points, hasLength(6));
    expect(
      painter.points.last,
      container.read(marketFeedProvider)['TCS']!.lastPrice.toDouble(),
    );
    expect(painterIn(tester, 'sparkline-RELIANCE').points, hasLength(1));
  });

  testWidgets('order ticket chart follows the price and its high/low', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    await tester.tap(find.byKey(const ValueKey('INFY')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('price-chart-INFY')), findsOneWidget);
    expect(find.text('Prev. close ₹1,580.00'), findsOneWidget);
    expect(find.text('H ₹1,580.00'), findsOneWidget);

    final feed = container.read(marketFeedProvider.notifier)
      ..setPrice('INFY', d('1600.00'))
      ..setPrice('INFY', d('1560.50'));
    await tester.pump();
    await tester.pump();

    expect(find.text('H ₹1,600.00'), findsOneWidget);
    expect(find.text('L ₹1,560.50'), findsOneWidget);
    expect(painterIn(tester, 'price-chart-INFY').points, [
      1580.0,
      1600.0,
      1560.5,
    ]);
    expect(feed.historyOf('INFY'), hasLength(3));
  });
}
