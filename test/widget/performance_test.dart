import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/constants/stock_catalogue.dart';
import 'package:trading_app/core/market/market_feed.dart';
import 'package:trading_app/core/market/market_models.dart';
import 'package:trading_app/features/holdings/presentation/widgets/holding_row.dart';
import 'package:trading_app/features/market/presentation/widgets/market_row.dart';
import 'package:trading_app/features/trading/domain/order.dart';
import 'package:trading_app/features/trading/presentation/providers/portfolio_controller.dart';
import 'package:trading_app/shared/widgets/price_chart.dart';
import 'package:trading_app/shared/widgets/price_text.dart';

import '../helpers/pump_app.dart';
import '../helpers/test_helpers.dart';

/// Counts rebuilds of widgets of type [T] during [body], keyed by [label].
Future<Map<String, int>> countRebuilds<T extends Widget>(
  String Function(T widget) label,
  Future<void> Function() body,
) async {
  final counts = <String, int>{};
  debugOnRebuildDirtyWidget = (element, _) {
    final widget = element.widget;
    if (widget is T) {
      counts.update(label(widget), (n) => n + 1, ifAbsent: () => 1);
    }
  };
  try {
    await body();
  } finally {
    debugOnRebuildDirtyWidget = null;
  }
  return counts;
}

void main() {
  testWidgets('one tick rebuilds only that symbol\'s quote cell', (
    tester,
  ) async {
    final container = await pumpApp(tester);

    final rebuilds = await countRebuilds<LiveQuoteCell>(
      (w) => w.symbol,
      () async {
        container.read(marketFeedProvider.notifier).tick(['INFY']);
        // Riverpod delivers the change on its scheduler, then Flutter builds.
        await tester.pump();
        await tester.pump();
      },
    );
    expect(rebuilds, {'INFY': 1});

    final chartRebuilds = await countRebuilds<PriceSparkline>(
      (w) => w.symbol,
      () async {
        container.read(marketFeedProvider.notifier).tick(['SBIN']);
        await tester.pump();
        await tester.pump();
      },
    );
    expect(chartRebuilds, {'SBIN': 1}, reason: 'other sparklines stay idle');

    final rowRebuilds = await countRebuilds<MarketRow>(
      (w) => w.stock.symbol,
      () async {
        container.read(marketFeedProvider.notifier).tick(['TCS', 'ITC']);
        await tester.pump();
        await tester.pump();
      },
    );
    expect(rowRebuilds, isEmpty, reason: 'static row parts never rebuild');
  });

  testWidgets('stress mode: 50+ updates/s with all ten rows and holdings', (
    tester,
  ) async {
    // A clock that follows the test's fake time, so throughput is measured.
    final container = await pumpApp(
      tester,
      clock: TestClock(() => tester.binding.clock.now()),
    );
    // Hold all ten stocks so the portfolio is busy too.
    for (final symbol in StockCatalogue.symbols) {
      final result = await container
          .read(portfolioControllerProvider.notifier)
          .placeOrder(symbol: symbol, side: OrderSide.buy, quantity: 1);
      expect(result.isSuccess, isTrue);
    }
    final before = container.read(marketFeedProvider);

    container
        .read(feedModeControllerProvider.notifier)
        .setMode(FeedMode.stress);
    await tester.pump();
    expect(find.textContaining('STRESS MODE'), findsOneWidget);

    // Two simulated seconds, frame by frame, on the market screen…
    for (var i = 0; i < 120; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    // …then on the portfolio with all ten holdings live.
    await openTabWithoutSettle(tester, 'Portfolio');
    for (var i = 0; i < 120; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }

    final after = container.read(marketFeedProvider);
    final totalTicks = StockCatalogue.symbols.fold<int>(
      0,
      (sum, s) => sum + after[s]!.sequence - before[s]!.sequence,
    );
    expect(totalTicks, greaterThanOrEqualTo(150)); // ≥ 50/s over ~3.8 s
    expect(
      container.read(feedStatsControllerProvider).updatesPerSecond,
      greaterThanOrEqualTo(50),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(HoldingRow), findsWidgets);

    container
        .read(feedModeControllerProvider.notifier)
        .setMode(FeedMode.paused);
    await tester.pump(const Duration(seconds: 1));
  });
}

/// Like [openTab] but without pumpAndSettle (which never settles while the
/// stress feed is ticking).
Future<void> openTabWithoutSettle(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}
