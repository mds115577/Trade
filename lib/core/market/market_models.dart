import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart';

import '../money/decimal_helpers.dart';

enum PriceDirection { up, down, unchanged }

/// Immutable snapshot of one symbol's simulated price.
///
/// A new instance is created only when that symbol ticks; untouched symbols
/// keep the same instance across feed batches, so `select`-based listeners of
/// other symbols are not notified.
@immutable
class StockQuote {
  StockQuote({
    required this.symbol,
    required this.lastPrice,
    required this.previousClose,
    required this.previousTickPrice,
    required this.updatedAt,
    required this.sequence,
  });

  final String symbol;
  final Decimal lastPrice;

  /// Stable session reference used for change / change%.
  final Decimal previousClose;

  /// Price before the most recent tick (drives the flash direction).
  final Decimal previousTickPrice;
  final DateTime updatedAt;

  /// Increments on every tick of this symbol.
  final int sequence;

  late final Decimal change = lastPrice - previousClose;

  late final Decimal changePercent = Decimals.percent(change, previousClose);

  /// Direction of the most recent tick.
  late final PriceDirection direction = switch (lastPrice.compareTo(
    previousTickPrice,
  )) {
    > 0 => PriceDirection.up,
    < 0 => PriceDirection.down,
    _ => PriceDirection.unchanged,
  };

  /// Sign of the day change: 1, -1 or 0.
  int get changeSign => change.compareTo(Decimal.zero).sign;

  StockQuote next({required Decimal price, required DateTime at}) => StockQuote(
    symbol: symbol,
    lastPrice: price,
    previousClose: previousClose,
    previousTickPrice: lastPrice,
    updatedAt: at,
    sequence: sequence + 1,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StockQuote &&
          other.symbol == symbol &&
          other.sequence == sequence &&
          other.lastPrice == lastPrice &&
          other.previousClose == previousClose &&
          other.previousTickPrice == previousTickPrice &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(symbol, sequence, lastPrice, updatedAt);

  @override
  String toString() => 'StockQuote($symbol $lastPrice #$sequence)';
}

/// Quote state keyed by stock symbol (never by list index).
typedef QuoteMap = Map<String, StockQuote>;

/// Feed speed presets. Stress mode exists to verify UI performance.
enum FeedMode {
  paused(
    label: 'Paused',
    interval: Duration.zero,
    minSymbolsPerBatch: 0,
    maxSymbolsPerBatch: 0,
    stepScalePercent: 0,
  ),

  /// 2–5 random symbols every 800 ms (~4.4 updates/sec overall).
  normal(
    label: 'Normal',
    interval: Duration(milliseconds: 800),
    minSymbolsPerBatch: 2,
    maxSymbolsPerBatch: 5,
    stepScalePercent: 100,
  ),

  /// Every symbol every 100 ms: 10 ticks/sec per stock, 100 updates/sec
  /// overall. Step size is scaled down so prices stay plausible.
  stress(
    label: 'Stress',
    interval: Duration(milliseconds: 100),
    minSymbolsPerBatch: 10,
    maxSymbolsPerBatch: 10,
    stepScalePercent: 30,
  );

  const FeedMode({
    required this.label,
    required this.interval,
    required this.minSymbolsPerBatch,
    required this.maxSymbolsPerBatch,
    required this.stepScalePercent,
  });

  final String label;
  final Duration interval;
  final int minSymbolsPerBatch;
  final int maxSymbolsPerBatch;
  final int stepScalePercent;

  bool get isRunning => this != FeedMode.paused;

  /// Expected average quote updates per second across all symbols.
  double get expectedUpdatesPerSecond => isRunning
      ? (minSymbolsPerBatch + maxSymbolsPerBatch) /
            2 *
            (1000 / interval.inMilliseconds)
      : 0;

  static FeedMode fromName(String name) => FeedMode.values.firstWhere(
    (mode) => mode.name == name,
    orElse: () => FeedMode.normal,
  );
}

/// Measured feed throughput, published about once per second.
@immutable
class FeedStats {
  const FeedStats({required this.updatesPerSecond, required this.batches});

  static const empty = FeedStats(updatesPerSecond: 0, batches: 0);

  final double updatesPerSecond;
  final int batches;

  @override
  bool operator ==(Object other) =>
      other is FeedStats &&
      other.updatesPerSecond == updatesPerSecond &&
      other.batches == batches;

  @override
  int get hashCode => Object.hash(updatesPerSecond, batches);
}
