import 'package:flutter/foundation.dart';

/// A named, user-ordered list of stock symbols. Only symbols are stored,
/// never prices: rows read live quotes from the central feed.
@immutable
class Watchlist {
  Watchlist({required this.id, required this.name, List<String>? symbols})
    : symbols = List.unmodifiable(symbols ?? const <String>[]);

  final String id;
  final String name;

  /// Symbols in the user's chosen order.
  final List<String> symbols;

  bool contains(String symbol) => symbols.contains(symbol);

  Watchlist copyWith({String? name, List<String>? symbols}) => Watchlist(
    id: id,
    name: name ?? this.name,
    symbols: symbols ?? this.symbols,
  );

  @override
  bool operator ==(Object other) =>
      other is Watchlist &&
      other.id == id &&
      other.name == name &&
      listEquals(other.symbols, symbols);

  @override
  int get hashCode => Object.hash(id, name, Object.hashAll(symbols));

  @override
  String toString() => 'Watchlist($id, $name, $symbols)';
}

/// Every watchlist plus which one is selected, persisted as one document.
@immutable
class WatchlistsState {
  WatchlistsState({required List<Watchlist> lists, required this.selectedId})
    : lists = List.unmodifiable(lists);

  static const String defaultName = 'My Watchlist';

  /// Documented first-launch content.
  static const List<String> defaultSymbols = [
    'RELIANCE',
    'TCS',
    'INFY',
    'HDFCBANK',
  ];

  factory WatchlistsState.initial(String id) => WatchlistsState(
    lists: [Watchlist(id: id, name: defaultName, symbols: defaultSymbols)],
    selectedId: id,
  );

  final List<Watchlist> lists;
  final String? selectedId;

  Watchlist? byId(String id) {
    for (final list in lists) {
      if (list.id == id) return list;
    }
    return null;
  }

  /// The selected list, falling back to the first list if the id is stale.
  Watchlist? get selected {
    final id = selectedId;
    return (id == null ? null : byId(id)) ??
        (lists.isEmpty ? null : lists.first);
  }

  WatchlistsState copyWith({List<Watchlist>? lists, String? selectedId}) =>
      WatchlistsState(
        lists: lists ?? this.lists,
        selectedId: selectedId ?? this.selectedId,
      );

  @override
  bool operator ==(Object other) =>
      other is WatchlistsState &&
      other.selectedId == selectedId &&
      listEquals(other.lists, lists);

  @override
  int get hashCode => Object.hash(selectedId, Object.hashAll(lists));
}
