import '../../../core/errors/app_failure.dart';
import '../../../core/storage/key_value_store.dart';
import '../../../core/storage/storage_keys.dart';
import '../domain/watchlist.dart';
import '../domain/watchlist_repository.dart';
import 'watchlist_codec.dart';

class LocalWatchlistRepository implements WatchlistRepository {
  const LocalWatchlistRepository(this._store);

  final KeyValueStore _store;

  @override
  Future<WatchlistsState?> load() async {
    final String? raw;
    try {
      raw = await _store.read(StorageKeys.watchlists);
    } catch (error) {
      throw StorageReadFailure(error);
    }
    if (raw == null) return null;
    try {
      return WatchlistCodec.decode(raw);
    } on FormatException catch (error) {
      throw CorruptDataFailure(
        storageKey: StorageKeys.watchlists,
        detail: error.message,
      );
    }
  }

  @override
  Future<void> save(WatchlistsState state) async {
    try {
      await _store.write(StorageKeys.watchlists, WatchlistCodec.encode(state));
    } catch (error) {
      throw StorageWriteFailure(error);
    }
  }
}
