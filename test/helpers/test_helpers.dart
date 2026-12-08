import 'dart:math';

import 'package:decimal/decimal.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trading_app/core/market/market_feed.dart';
import 'package:trading_app/core/market/market_models.dart';
import 'package:trading_app/core/storage/key_value_store.dart';
import 'package:trading_app/core/storage/storage_providers.dart';
import 'package:trading_app/core/utils/clock.dart';

Decimal d(String value) => Decimal.parse(value);

/// Clock whose time is supplied by the test (e.g. from fake_async).
class TestClock implements Clock {
  TestClock([DateTime Function()? now])
    : _now = now ?? (() => DateTime.utc(2026, 12, 8, 10));

  DateTime Function() _now;

  void set(DateTime value) => _now = () => value;

  @override
  DateTime now() => _now();
}

/// In-memory store whose reads/writes can be made to fail on demand.
class FlakyKeyValueStore extends InMemoryKeyValueStore {
  FlakyKeyValueStore([super.initial]);

  bool failWrites = false;
  bool failReads = false;
  int writeCount = 0;

  @override
  Future<String?> read(String key) {
    if (failReads) throw StateError('simulated read failure');
    return super.read(key);
  }

  @override
  Future<void> write(String key, String value) async {
    if (failWrites) throw StateError('simulated disk full');
    writeCount++;
    await super.write(key, value);
  }
}

/// Overrides giving deterministic, timer-free behaviour by default.
List<Override> testOverrides({
  KeyValueStore? store,
  Clock? clock,
  int seed = 42,
  FeedMode feedMode = FeedMode.paused,
}) => [
  keyValueStoreProvider.overrideWith(
    (ref) async => store ?? InMemoryKeyValueStore(),
  ),
  clockProvider.overrideWithValue(clock ?? TestClock()),
  idGeneratorProvider.overrideWithValue(
    IdGenerator(clock: clock ?? TestClock(), random: Random(seed)),
  ),
  marketRandomProvider.overrideWithValue(Random(seed)),
  feedModeControllerProvider.overrideWith(() => _FixedFeedMode(feedMode)),
];

class _FixedFeedMode extends FeedModeController {
  _FixedFeedMode(this.initial);
  final FeedMode initial;

  @override
  FeedMode build() => initial;
}

ProviderContainer createContainer({
  KeyValueStore? store,
  Clock? clock,
  int seed = 42,
  FeedMode feedMode = FeedMode.paused,
}) {
  return ProviderContainer(
    overrides: testOverrides(
      store: store,
      clock: clock,
      seed: seed,
      feedMode: feedMode,
    ),
    retry: (_, _) => null,
  );
}
