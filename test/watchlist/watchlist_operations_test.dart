import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/errors/result.dart';
import 'package:trading_app/features/watchlist/data/watchlist_codec.dart';
import 'package:trading_app/features/watchlist/domain/watchlist.dart';
import 'package:trading_app/features/watchlist/domain/watchlist_failures.dart';
import 'package:trading_app/features/watchlist/domain/watchlist_operations.dart';

WatchlistsState ok(Result<WatchlistsState> result) {
  expect(
    result,
    isA<Success<WatchlistsState>>(),
    reason: '${result.failureOrNull}',
  );
  return result.valueOrNull!;
}

void main() {
  final base = WatchlistsState(
    lists: [
      Watchlist(id: 'A', name: 'Tech', symbols: ['TCS', 'INFY']),
      Watchlist(id: 'B', name: 'Banks', symbols: ['SBIN']),
    ],
    selectedId: 'A',
  );

  group('create / rename / delete', () {
    test('create adds and selects the new list', () {
      final next = ok(
        WatchlistOperations.create(base, id: 'C', name: '  Energy '),
      );
      expect(next.lists.map((l) => l.name), ['Tech', 'Banks', 'Energy']);
      expect(next.selected!.id, 'C');
      expect(next.selected!.symbols, isEmpty);
    });

    test('create rejects empty, too long and duplicate names', () {
      for (final name in ['', '   ', 'x' * 31, 'tech']) {
        final result = WatchlistOperations.create(base, id: 'C', name: name);
        expect(
          result.failureOrNull,
          isA<InvalidWatchlistNameFailure>(),
          reason: name,
        );
      }
    });

    test('rename changes only the name and may keep its own name', () {
      final next = ok(
        WatchlistOperations.rename(base, id: 'A', name: 'Software'),
      );
      expect(next.byId('A')!.name, 'Software');
      expect(next.byId('A')!.symbols, ['TCS', 'INFY']);
      ok(WatchlistOperations.rename(base, id: 'A', name: 'TECH'));
      expect(
        WatchlistOperations.rename(base, id: 'A', name: 'banks').failureOrNull,
        isA<InvalidWatchlistNameFailure>(),
      );
    });

    test('deleting the selected list selects a neighbour', () {
      final next = ok(WatchlistOperations.delete(base, 'A'));
      expect(next.lists.map((l) => l.id), ['B']);
      expect(next.selected!.id, 'B');
    });

    test('deleting an unselected list keeps the selection', () {
      final next = ok(WatchlistOperations.delete(base, 'B'));
      expect(next.selected!.id, 'A');
    });

    test('deleting the last list leaves nothing selected', () {
      final single = ok(WatchlistOperations.delete(base, 'B'));
      final none = ok(WatchlistOperations.delete(single, 'A'));
      expect(none.lists, isEmpty);
      expect(none.selected, isNull);
    });

    test('unknown ids fail explicitly', () {
      expect(
        WatchlistOperations.delete(base, 'Z').failureOrNull,
        isA<WatchlistNotFoundFailure>(),
      );
    });
  });

  group('symbols', () {
    test('adds a supported stock to the end', () {
      final next = ok(
        WatchlistOperations.addSymbol(base, listId: 'A', symbol: 'LT'),
      );
      expect(next.byId('A')!.symbols, ['TCS', 'INFY', 'LT']);
    });

    test('rejects a duplicate within the same list', () {
      final result = WatchlistOperations.addSymbol(
        base,
        listId: 'A',
        symbol: 'TCS',
      );
      expect(result.failureOrNull, isA<DuplicateSymbolFailure>());
      expect(result.failureOrNull!.message, 'TCS is already in “Tech”.');
    });

    test('permits the same symbol in different lists', () {
      final next = ok(
        WatchlistOperations.addSymbol(base, listId: 'B', symbol: 'TCS'),
      );
      expect(next.byId('A')!.contains('TCS'), isTrue);
      expect(next.byId('B')!.contains('TCS'), isTrue);
    });

    test('rejects symbols outside the catalogue', () {
      expect(
        WatchlistOperations.addSymbol(
          base,
          listId: 'A',
          symbol: 'AAPL',
        ).failureOrNull,
        isA<UnsupportedSymbolFailure>(),
      );
    });

    test('removes a symbol', () {
      final next = ok(
        WatchlistOperations.removeSymbol(base, listId: 'A', symbol: 'TCS'),
      );
      expect(next.byId('A')!.symbols, ['INFY']);
    });

    test('reorders and preserves the exact order', () {
      final four = ok(
        WatchlistOperations.addSymbol(
          ok(WatchlistOperations.addSymbol(base, listId: 'A', symbol: 'LT')),
          listId: 'A',
          symbol: 'ITC',
        ),
      );
      expect(four.byId('A')!.symbols, ['TCS', 'INFY', 'LT', 'ITC']);

      final down = ok(
        WatchlistOperations.reorder(
          four,
          listId: 'A',
          oldIndex: 0,
          newIndex: 2,
        ),
      );
      expect(down.byId('A')!.symbols, ['INFY', 'LT', 'TCS', 'ITC']);

      final up = ok(
        WatchlistOperations.reorder(
          down,
          listId: 'A',
          oldIndex: 3,
          newIndex: 0,
        ),
      );
      expect(up.byId('A')!.symbols, ['ITC', 'INFY', 'LT', 'TCS']);

      expect(
        WatchlistOperations.reorder(
          up,
          listId: 'A',
          oldIndex: 0,
          newIndex: 9,
        ).failureOrNull,
        isA<InvalidReorderFailure>(),
      );
    });

    test('inputs are never mutated', () {
      WatchlistOperations.addSymbol(base, listId: 'A', symbol: 'LT');
      WatchlistOperations.delete(base, 'A');
      expect(base.byId('A')!.symbols, ['TCS', 'INFY']);
      expect(base.lists, hasLength(2));
    });
  });

  group('WatchlistCodec', () {
    test('round-trips lists, order and selection', () {
      final decoded = WatchlistCodec.decode(WatchlistCodec.encode(base));
      expect(decoded, base);
    });

    test('tolerates missing selection and skips unsupported symbols', () {
      final decoded = WatchlistCodec.decode(
        '{"lists":[{"id":"A","name":"X","symbols":["TCS","AAPL","TCS"]}]}',
      );
      expect(decoded.selected!.id, 'A');
      expect(decoded.selected!.symbols, ['TCS']);
    });

    test('rejects structurally corrupt documents', () {
      for (final raw in [
        'not json',
        '[]',
        '{"lists":3}',
        '{"lists":[{"name":"x"}]}',
      ]) {
        expect(
          () => WatchlistCodec.decode(raw),
          throwsFormatException,
          reason: raw,
        );
      }
    });
  });
}
