import 'dart:math';

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'clock.g.dart';

/// Injectable time source so tests can be deterministic.
class Clock {
  const Clock();
  DateTime now() => DateTime.now();
}

/// Generates stable, unique ids for watchlists and orders.
class IdGenerator {
  IdGenerator({this.clock = const Clock(), Random? random})
    : _random = random ?? Random.secure();

  final Clock clock;
  final Random _random;
  int _counter = 0;

  String next(String prefix) {
    _counter = (_counter + 1) % 1296;
    final time = clock.now().microsecondsSinceEpoch.toRadixString(36);
    final noise = _random.nextInt(1 << 30).toRadixString(36).padLeft(6, '0');
    final count = _counter.toRadixString(36).padLeft(2, '0');
    return '$prefix-$time$count$noise'.toUpperCase();
  }
}

@Riverpod(keepAlive: true)
Clock clock(Ref ref) => const Clock();

@Riverpod(keepAlive: true)
IdGenerator idGenerator(Ref ref) =>
    IdGenerator(clock: ref.watch(clockProvider));
