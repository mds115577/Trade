import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/constants/stock_catalogue.dart';
import 'package:trading_app/core/market/market_feed.dart';
import 'package:trading_app/features/watchlist/presentation/providers/watchlists_controller.dart';
import 'package:trading_app/features/watchlist/presentation/widgets/stock_picker_sheet.dart';

import '../helpers/pump_app.dart';
import '../helpers/test_helpers.dart';

void main() {
  Future<void> createList(WidgetTester tester, String name) async {
    await tester.tap(find.byTooltip('Create watchlist'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('watchlist-name-field')),
      name,
    );
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the default list with live rows', (tester) async {
    await pumpApp(tester);
    await openTab(tester, 'Watchlists');

    expect(find.text('My Watchlist · 4'), findsOneWidget);
    expect(visibleRowSymbols(tester), ['RELIANCE', 'TCS', 'INFY', 'HDFCBANK']);
    expect(find.byKey(const ValueKey('ltp-TCS')), findsOneWidget);
  });

  testWidgets('create → empty state → add via picker → duplicate message', (
    tester,
  ) async {
    await pumpApp(tester);
    await openTab(tester, 'Watchlists');

    await createList(tester, 'Banks');
    expect(find.text('Banks · 0'), findsOneWidget);
    expect(find.text('“Banks” is empty'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Add stock'));
    await tester.pumpAndSettle();

    // Picker lists exactly the ten supported stocks (scrolling through it).
    final pickerScroll = find
        .descendant(
          of: find.byType(StockPickerSheet),
          matching: find.byType(Scrollable),
        )
        .last;
    final seen = <String>{};
    for (final symbol in StockCatalogue.symbols) {
      await tester.scrollUntilVisible(
        find.byKey(ValueKey('pick-$symbol')),
        60,
        scrollable: pickerScroll,
      );
      seen.addAll(
        tester
            .widgetList<ListTile>(find.byType(ListTile))
            .map((tile) => (tile.key! as ValueKey<String>).value),
      );
    }
    expect(seen, StockCatalogue.symbols.map((s) => 'pick-$s').toSet());
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('pick-SBIN')),
      -60,
      scrollable: pickerScroll,
    );

    await tester.tap(find.byKey(const ValueKey('pick-SBIN')));
    await tester.pumpAndSettle();
    expect(find.text('Added SBIN to “Banks”.'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('pick-SBIN')));
    await tester.pumpAndSettle();
    expect(find.text('SBIN is already in “Banks”.'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('stock-search')), 'axis');
    await tester.pumpAndSettle();
    expect(find.byType(ListTile), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('pick-AXISBANK')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(visibleRowSymbols(tester), ['SBIN', 'AXISBANK']);
  });

  testWidgets('rename and delete the selected list', (tester) async {
    final container = await pumpApp(tester);
    await openTab(tester, 'Watchlists');
    await createList(tester, 'Temp');

    await tester.tap(find.byTooltip('Watchlist options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rename “Temp”'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('watchlist-name-field')),
      '',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a name for the watchlist.'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('watchlist-name-field')),
      'Swing',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Swing · 0'), findsOneWidget);

    await tester.tap(find.byTooltip('Watchlist options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete “Swing”'));
    await tester.pumpAndSettle();
    expect(find.text('Delete “Swing”?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Swing · 0'), findsNothing);
    // The previous list becomes selected.
    expect(visibleRowSymbols(tester), ['RELIANCE', 'TCS', 'INFY', 'HDFCBANK']);
    expect(
      container.read(watchlistsControllerProvider).value!.lists,
      hasLength(1),
    );
  });

  testWidgets('deleting the only list shows the create prompt', (tester) async {
    await pumpApp(tester);
    await openTab(tester, 'Watchlists');
    await tester.tap(find.byTooltip('Watchlist options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete “My Watchlist”'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('No watchlists yet'), findsOneWidget);
    expect(
      find.widgetWithText(FilledButton, 'Create watchlist'),
      findsOneWidget,
    );
  });

  testWidgets('drag reorder updates order; prices follow their symbols', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    await openTab(tester, 'Watchlists');
    container
        .read(marketFeedProvider.notifier)
        .setPrice('RELIANCE', d('1430.50'));
    await tester.pumpAndSettle();

    final handle = find.byKey(const ValueKey('drag-RELIANCE'));
    final rowHeight = tester
        .getSize(find.byKey(const ValueKey('RELIANCE')))
        .height;
    final gesture = await tester.startGesture(tester.getCenter(handle));
    await tester.pump(const Duration(milliseconds: 50));
    // Exactly two rows down in total, in small steps (the first step also
    // clears the drag slop).
    await gesture.moveBy(const Offset(0, 20));
    await tester.pump(const Duration(milliseconds: 16));
    for (var i = 0; i < 20; i++) {
      await gesture.moveBy(Offset(0, (rowHeight * 2 - 20) / 20));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await tester.pumpAndSettle();

    final order = visibleRowSymbols(tester);
    expect(order, ['TCS', 'INFY', 'RELIANCE', 'HDFCBANK']);
    expect(
      container.read(watchlistsControllerProvider).value!.selected!.symbols,
      order,
    );
    final relianceLtp = find.descendant(
      of: find.byKey(const ValueKey('RELIANCE')),
      matching: find.byKey(const ValueKey('ltp-RELIANCE')),
    );
    expect(tester.widget<Text>(relianceLtp).data, '1,430.50');
  });

  testWidgets('swipe removes a row with undo', (tester) async {
    await pumpApp(tester);
    await openTab(tester, 'Watchlists');

    await tester.drag(find.byKey(const ValueKey('TCS')), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(visibleRowSymbols(tester), ['RELIANCE', 'INFY', 'HDFCBANK']);
    expect(find.text('Removed TCS from “My Watchlist”.'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(visibleRowSymbols(tester), ['RELIANCE', 'TCS', 'INFY', 'HDFCBANK']);
  });
}
