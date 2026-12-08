import 'dart:collection';

import 'package:decimal/decimal.dart';

/// In-memory, per-symbol price history for charts.
///
/// Each symbol keeps at most [capacity] prices, oldest first; the oldest is
/// dropped when a new one arrives. History is session-only: it is never
/// persisted, matching quotes, which restart from the seeds on every launch.
class PriceHistory {
  PriceHistory({this.capacity = defaultCapacity})
    : assert(capacity >= 2, 'a chart needs at least two points');

  /// 300 points ≈ 30 s of Stress mode or ≈ 11 min of Normal mode per stock.
  static const int defaultCapacity = 300;

  final int capacity;
  final Map<String, ListQueue<Decimal>> _series = {};

  /// Appends [price] to [symbol]'s series, evicting the oldest if full.
  void record(String symbol, Decimal price) {
    final series = _series.putIfAbsent(symbol, ListQueue<Decimal>.new);
    if (series.length == capacity) series.removeFirst();
    series.addLast(price);
  }

  /// Number of stored prices for [symbol].
  int lengthOf(String symbol) => _series[symbol]?.length ?? 0;

  /// An unmodifiable snapshot of [symbol]'s prices, oldest first, limited to
  /// the most recent [last] entries when given.
  List<Decimal> of(String symbol, {int? last}) {
    final series = _series[symbol];
    if (series == null) return const [];
    final skip = last == null || last >= series.length
        ? 0
        : series.length - last;
    return List.unmodifiable(series.skip(skip));
  }
}
