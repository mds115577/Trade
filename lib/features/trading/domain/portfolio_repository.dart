import 'portfolio_state.dart';

abstract interface class PortfolioRepository {
  /// Persisted portfolio, or null on first launch.
  ///
  /// Throws [StorageReadFailure] or [CorruptDataFailure].
  Future<PortfolioState?> load();

  /// Persists wallet, holdings and orders together.
  /// Throws [StorageWriteFailure] when the write does not complete.
  Future<void> save(PortfolioState state);
}
