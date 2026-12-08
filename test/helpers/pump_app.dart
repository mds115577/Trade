import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/app/app.dart';
import 'package:trading_app/core/storage/key_value_store.dart';

import 'test_helpers.dart';

/// Pumps the full app (router, startup gate, theme) on a tall phone-sized
/// surface with deterministic, timer-free overrides.
Future<ProviderContainer> pumpApp(
  WidgetTester tester, {
  KeyValueStore? store,
  TestClock? clock,
}) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: testOverrides(store: store, clock: clock),
      retry: (_, _) => null,
      child: const TradingApp(),
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(TradingApp)));
}

Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

/// Symbols of the visible watchlist rows, top to bottom.
List<String> visibleRowSymbols(WidgetTester tester) {
  final keys = tester
      .widgetList<Dismissible>(find.byType(Dismissible))
      .map((d) => d.key)
      .whereType<ValueKey<String>>() // skips the SnackBar's own Dismissible
      .map((key) => key.value)
      .toList();
  final positions = {
    for (final symbol in keys)
      symbol: tester.getTopLeft(find.byKey(ValueKey(symbol))).dy,
  };
  return keys..sort((a, b) => positions[a]!.compareTo(positions[b]!));
}
