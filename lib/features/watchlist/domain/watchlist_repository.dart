import 'watchlist.dart';

abstract interface class WatchlistRepository {
  /// Persisted watchlists, or null if nothing has been saved yet.
  ///
  /// Throws [StorageReadFailure] or [CorruptDataFailure].
  Future<WatchlistsState?> load();

  /// Throws [StorageWriteFailure] when the write does not complete.
  Future<void> save(WatchlistsState state);
}
