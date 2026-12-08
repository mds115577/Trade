import '../../../core/errors/app_failure.dart';
import '../../../core/storage/key_value_store.dart';
import '../../../core/storage/storage_keys.dart';
import '../domain/portfolio_repository.dart';
import '../domain/portfolio_state.dart';
import 'portfolio_codec.dart';

/// Stores wallet, holdings and orders as a single value under one key, so a
/// trade is written all-or-nothing.
class LocalPortfolioRepository implements PortfolioRepository {
  const LocalPortfolioRepository(this._store);

  final KeyValueStore _store;

  @override
  Future<PortfolioState?> load() async {
    final String? raw;
    try {
      raw = await _store.read(StorageKeys.portfolio);
    } catch (error) {
      throw StorageReadFailure(error);
    }
    if (raw == null) return null;
    try {
      return PortfolioCodec.decode(raw);
    } on FormatException catch (error) {
      throw CorruptDataFailure(
        storageKey: StorageKeys.portfolio,
        detail: error.message,
      );
    }
  }

  @override
  Future<void> save(PortfolioState state) async {
    try {
      await _store.write(StorageKeys.portfolio, PortfolioCodec.encode(state));
    } catch (error) {
      throw StorageWriteFailure(error);
    }
  }
}
