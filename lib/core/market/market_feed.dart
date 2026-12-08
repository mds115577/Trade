import 'dart:async';
import 'dart:math';

import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../utils/clock.dart';
import 'market_models.dart';
import 'market_simulator.dart';
import 'price_history.dart';

part 'market_feed.g.dart';

/// Initial feed mode. Override at build time with
/// `--dart-define=FEED_MODE=stress` (or `paused` / `normal`).
const String _initialFeedMode = String.fromEnvironment(
  'FEED_MODE',
  defaultValue: 'normal',
);

/// Random source for the simulator. Tests override with a seeded [Random].
@Riverpod(keepAlive: true)
Random marketRandom(Ref ref) => Random();

/// Developer control for tick speed (Paused / Normal / Stress).
@Riverpod(keepAlive: true)
class FeedModeController extends _$FeedModeController {
  @override
  FeedMode build() => FeedMode.fromName(_initialFeedMode);

  void setMode(FeedMode mode) => state = mode;
}

/// Measured throughput of the feed, published by [MarketFeed].
@Riverpod(keepAlive: true)
class FeedStatsController extends _$FeedStatsController {
  @override
  FeedStats build() => FeedStats.empty;

  void publish(FeedStats stats) => state = stats;
}

/// The single, app-wide source of truth for quotes.
///
/// One periodic timer drives every symbol; each batch publishes one new
/// immutable map. The provider is kept alive for the app's lifetime so prices
/// continue while navigating and are never re-seeded by a screen.
@Riverpod(keepAlive: true)
class MarketFeed extends _$MarketFeed {
  Timer? _timer;
  late MarketSimulator _simulator;
  late Clock _clock;
  late PriceHistory _history;

  int _windowUpdates = 0;
  int _windowBatches = 0;
  DateTime? _windowStart;

  @override
  QuoteMap build() {
    _clock = ref.watch(clockProvider);
    _simulator = MarketSimulator(random: ref.watch(marketRandomProvider));
    _history = PriceHistory();

    // Changing speed reschedules the timer but keeps current prices.
    ref.listen(feedModeControllerProvider, (_, mode) => _schedule(mode));
    ref.onDispose(_cancel);

    // Stats are not published here: providers may not modify other providers
    // while they are being built.
    _schedule(ref.read(feedModeControllerProvider), publishStats: false);
    final initial = _simulator.initialQuotes(_clock.now());
    for (final quote in initial.values) {
      _history.record(quote.symbol, quote.lastPrice);
    }
    return initial;
  }

  /// Whether the periodic timer is currently scheduled.
  bool get isScheduled => _timer?.isActive ?? false;

  /// Latest quote for [symbol] at this instant, read synchronously. Order
  /// execution uses this at submit time rather than any value held by the UI.
  StockQuote? latestQuote(String symbol) => state[symbol];

  /// This session's prices for [symbol], oldest first (at most the latest
  /// [last]). History is recorded here, in the same step that publishes a
  /// new quote, so charts never miss a tick. Widgets watch
  /// `quoteProvider(symbol)` to know when to read it again.
  List<Decimal> historyOf(String symbol, {int? last}) =>
      _history.of(symbol, last: last);

  /// Applies one batch of ticks. Public so tests and the developer sheet can
  /// step the feed manually while it is paused.
  void tick([Iterable<String>? symbols, FeedMode? mode]) {
    final FeedMode current = mode ?? ref.read(feedModeControllerProvider);
    // A manual step while paused behaves like one normal-speed batch.
    final effective = current.isRunning ? current : FeedMode.normal;
    final chosen = symbols?.toList() ?? _simulator.pickSymbols(effective);
    if (chosen.isEmpty) return;
    final now = _clock.now();
    final next = _simulator.tick(
      state,
      chosen,
      now,
      stepScalePercent: effective.stepScalePercent,
    );
    for (final symbol in chosen) {
      final quote = next[symbol];
      if (quote != null) _history.record(symbol, quote.lastPrice);
    }
    state = next;
    _recordThroughput(chosen.length, now);
  }

  /// Sets an exact price for [symbol]. Used by tests to create deterministic
  /// scenarios (e.g. a tick arriving while the order ticket is open).
  @visibleForTesting
  void setPrice(String symbol, Decimal price) {
    final quote = state[symbol];
    if (quote == null) return;
    _history.record(symbol, price);
    state = Map.unmodifiable({
      ...state,
      symbol: quote.next(price: price, at: _clock.now()),
    });
  }

  /// Removes a symbol's quote, to exercise the "no quote available" path.
  @visibleForTesting
  void removeQuote(String symbol) {
    state = Map.unmodifiable({...state}..remove(symbol));
  }

  void _schedule(FeedMode mode, {bool publishStats = true}) {
    _cancel();
    _windowStart = null;
    _windowUpdates = 0;
    _windowBatches = 0;
    if (!mode.isRunning) {
      if (publishStats) {
        ref.read(feedStatsControllerProvider.notifier).publish(FeedStats.empty);
      }
      return;
    }
    _timer = Timer.periodic(mode.interval, (_) => tick(null, mode));
  }

  void _cancel() {
    _timer?.cancel();
    _timer = null;
  }

  void _recordThroughput(int updates, DateTime now) {
    final start = _windowStart ??= now;
    _windowUpdates += updates;
    _windowBatches += 1;
    final elapsed = now.difference(start);
    if (elapsed >= const Duration(seconds: 1)) {
      ref
          .read(feedStatsControllerProvider.notifier)
          .publish(
            FeedStats(
              updatesPerSecond: _windowUpdates * 1000 / elapsed.inMilliseconds,
              batches: _windowBatches,
            ),
          );
      _windowStart = now;
      _windowUpdates = 0;
      _windowBatches = 0;
    }
  }
}
