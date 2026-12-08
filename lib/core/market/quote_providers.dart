import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'market_feed.dart';
import 'market_models.dart';

part 'quote_providers.g.dart';

/// Symbol-scoped view of the central feed.
///
/// `select` compares the selected quote with `==`; symbols that did not tick
/// keep the same [StockQuote] instance, so their listeners are not notified
/// when another symbol's price changes.
@riverpod
StockQuote? quote(Ref ref, String symbol) =>
    ref.watch(marketFeedProvider.select((quotes) => quotes[symbol]));

/// Counts of advancing / declining / flat symbols versus reference price.
@riverpod
MarketBreadth marketBreadth(Ref ref) {
  final quotes = ref.watch(marketFeedProvider).values;
  var up = 0;
  var down = 0;
  for (final quote in quotes) {
    switch (quote.changeSign) {
      case > 0:
        up++;
      case < 0:
        down++;
    }
  }
  return MarketBreadth(
    advancing: up,
    declining: down,
    unchanged: quotes.length - up - down,
  );
}

class MarketBreadth {
  const MarketBreadth({
    required this.advancing,
    required this.declining,
    required this.unchanged,
  });

  final int advancing;
  final int declining;
  final int unchanged;

  @override
  bool operator ==(Object other) =>
      other is MarketBreadth &&
      other.advancing == advancing &&
      other.declining == declining &&
      other.unchanged == unchanged;

  @override
  int get hashCode => Object.hash(advancing, declining, unchanged);
}
