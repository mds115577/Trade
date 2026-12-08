import '../../../core/errors/app_failure.dart';

class DuplicateSymbolFailure extends AppFailure {
  const DuplicateSymbolFailure({required this.symbol, required this.listName});
  final String symbol;
  final String listName;

  @override
  String get message => '$symbol is already in “$listName”.';
}

class UnsupportedSymbolFailure extends AppFailure {
  const UnsupportedSymbolFailure(this.symbol);
  final String symbol;

  @override
  String get message => '$symbol is not one of the supported stocks.';
}

class WatchlistNotFoundFailure extends AppFailure {
  const WatchlistNotFoundFailure();

  @override
  String get message => 'That watchlist no longer exists.';
}

class InvalidWatchlistNameFailure extends AppFailure {
  const InvalidWatchlistNameFailure(this.message);

  @override
  final String message;
}

class InvalidReorderFailure extends AppFailure {
  const InvalidReorderFailure();

  @override
  String get message => 'That move is not possible.';
}
