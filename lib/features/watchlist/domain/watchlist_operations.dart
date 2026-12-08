import '../../../core/constants/stock_catalogue.dart';
import '../../../core/errors/result.dart';
import 'watchlist.dart';
import 'watchlist_failures.dart';

/// Pure watchlist business rules. Every operation returns a new
/// [WatchlistsState] or an explicit failure; inputs are never mutated.
abstract final class WatchlistOperations {
  static const int maxNameLength = 30;

  /// Returns an error message, or null when [rawName] is acceptable.
  static String? validateName(
    WatchlistsState state,
    String rawName, {
    String? excludingId,
  }) {
    final name = rawName.trim();
    if (name.isEmpty) return 'Enter a name for the watchlist.';
    if (name.length > maxNameLength) {
      return 'Use $maxNameLength characters or fewer.';
    }
    final clash = state.lists.any(
      (list) =>
          list.id != excludingId &&
          list.name.toLowerCase() == name.toLowerCase(),
    );
    if (clash) return 'A watchlist named “$name” already exists.';
    return null;
  }

  static Result<WatchlistsState> create(
    WatchlistsState state, {
    required String id,
    required String name,
  }) {
    final error = validateName(state, name);
    if (error != null) return Failure(InvalidWatchlistNameFailure(error));
    return Success(
      WatchlistsState(
        lists: [
          ...state.lists,
          Watchlist(id: id, name: name.trim()),
        ],
        selectedId: id,
      ),
    );
  }

  static Result<WatchlistsState> rename(
    WatchlistsState state, {
    required String id,
    required String name,
  }) {
    if (state.byId(id) == null) {
      return const Failure(WatchlistNotFoundFailure());
    }
    final error = validateName(state, name, excludingId: id);
    if (error != null) return Failure(InvalidWatchlistNameFailure(error));
    return Success(
      _replace(state, id, (list) => list.copyWith(name: name.trim())),
    );
  }

  /// Deletes a list. If it was selected, the neighbour before it (or the new
  /// first list) becomes selected; with no lists left, nothing is selected.
  static Result<WatchlistsState> delete(WatchlistsState state, String id) {
    final index = state.lists.indexWhere((list) => list.id == id);
    if (index == -1) return const Failure(WatchlistNotFoundFailure());
    final remaining = [...state.lists]..removeAt(index);
    String? selectedId = state.selected?.id;
    if (selectedId == id) {
      selectedId = remaining.isEmpty
          ? null
          : remaining[(index - 1).clamp(0, remaining.length - 1)].id;
    }
    return Success(WatchlistsState(lists: remaining, selectedId: selectedId));
  }

  static Result<WatchlistsState> select(WatchlistsState state, String id) {
    if (state.byId(id) == null) {
      return const Failure(WatchlistNotFoundFailure());
    }
    return Success(state.copyWith(selectedId: id));
  }

  /// Adds [symbol] to the end of the list, or at [index] (used by undo).
  static Result<WatchlistsState> addSymbol(
    WatchlistsState state, {
    required String listId,
    required String symbol,
    int? index,
  }) {
    final list = state.byId(listId);
    if (list == null) return const Failure(WatchlistNotFoundFailure());
    if (!StockCatalogue.isSupported(symbol)) {
      return Failure(UnsupportedSymbolFailure(symbol));
    }
    if (list.contains(symbol)) {
      return Failure(
        DuplicateSymbolFailure(symbol: symbol, listName: list.name),
      );
    }
    final symbols = [...list.symbols];
    symbols.insert((index ?? symbols.length).clamp(0, symbols.length), symbol);
    return Success(
      _replace(state, listId, (list) => list.copyWith(symbols: symbols)),
    );
  }

  static Result<WatchlistsState> removeSymbol(
    WatchlistsState state, {
    required String listId,
    required String symbol,
  }) {
    final list = state.byId(listId);
    if (list == null) return const Failure(WatchlistNotFoundFailure());
    if (!list.contains(symbol)) return Success(state);
    return Success(
      _replace(
        state,
        listId,
        (list) => list.copyWith(
          symbols: list.symbols.where((s) => s != symbol).toList(),
        ),
      ),
    );
  }

  /// Moves the item at [oldIndex] so that it ends up at [newIndex] in the
  /// resulting list (the `onReorderItem` convention).
  static Result<WatchlistsState> reorder(
    WatchlistsState state, {
    required String listId,
    required int oldIndex,
    required int newIndex,
  }) {
    final list = state.byId(listId);
    if (list == null) return const Failure(WatchlistNotFoundFailure());
    final length = list.symbols.length;
    if (oldIndex < 0 ||
        oldIndex >= length ||
        newIndex < 0 ||
        newIndex >= length) {
      return const Failure(InvalidReorderFailure());
    }
    if (oldIndex == newIndex) return Success(state);
    final symbols = [...list.symbols];
    final moved = symbols.removeAt(oldIndex);
    symbols.insert(newIndex, moved);
    return Success(
      _replace(state, listId, (list) => list.copyWith(symbols: symbols)),
    );
  }

  static WatchlistsState _replace(
    WatchlistsState state,
    String id,
    Watchlist Function(Watchlist) update,
  ) => state.copyWith(
    lists: [
      for (final list in state.lists) list.id == id ? update(list) : list,
    ],
  );
}
