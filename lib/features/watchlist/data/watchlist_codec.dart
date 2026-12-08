import 'dart:convert';

import '../../../core/constants/stock_catalogue.dart';
import '../domain/watchlist.dart';

/// JSON (de)serialisation for [WatchlistsState].
///
/// Format (version 1):
/// `{"version":1,"selectedId":"WL-…","lists":[{"id":"WL-…","name":"…","symbols":["TCS",…]}]}`
///
/// Structural problems throw [FormatException]. Symbols that are not in the
/// supported catalogue (or repeated) are skipped, as a tolerated older/foreign
/// value rather than a reason to refuse the whole document.
abstract final class WatchlistCodec {
  static const int version = 1;

  static String encode(WatchlistsState state) => jsonEncode({
    'version': version,
    'selectedId': state.selectedId,
    'lists': [
      for (final list in state.lists)
        {'id': list.id, 'name': list.name, 'symbols': list.symbols},
    ],
  });

  static WatchlistsState decode(String raw) {
    final Object? json = jsonDecode(raw);
    if (json is! Map<String, Object?>) {
      throw const FormatException('Watchlists document is not an object');
    }
    final rawLists = json['lists'];
    if (rawLists is! List<Object?>) {
      throw const FormatException('"lists" is missing or not a list');
    }
    final lists = <Watchlist>[];
    final seenIds = <String>{};
    for (final entry in rawLists) {
      if (entry is! Map<String, Object?>) {
        throw const FormatException('Watchlist entry is not an object');
      }
      final id = entry['id'];
      final name = entry['name'];
      if (id is! String || id.isEmpty || name is! String) {
        throw const FormatException('Watchlist entry lacks id or name');
      }
      if (!seenIds.add(id)) {
        throw FormatException('Duplicate watchlist id $id');
      }
      final rawSymbols = entry['symbols'] ?? const <Object?>[];
      if (rawSymbols is! List<Object?>) {
        throw const FormatException('"symbols" is not a list');
      }
      final symbols = <String>[];
      for (final symbol in rawSymbols) {
        if (symbol is String &&
            StockCatalogue.isSupported(symbol) &&
            !symbols.contains(symbol)) {
          symbols.add(symbol);
        }
      }
      lists.add(Watchlist(id: id, name: name, symbols: symbols));
    }
    final selectedId = json['selectedId'];
    return WatchlistsState(
      lists: lists,
      selectedId: selectedId is String ? selectedId : null,
    );
  }
}
