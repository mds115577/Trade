abstract final class StorageKeys {
  static const String boxName = 'trading_app_v1';

  /// All watchlists plus the selected watchlist id, as one JSON document.
  static const String watchlists = 'watchlists.v1';

  /// Wallet balance, holdings and order history, as one JSON document so a
  /// trade is persisted atomically.
  static const String portfolio = 'portfolio.v1';

  /// Where an unreadable value is copied before an explicit reset.
  static String backupOf(String key, DateTime at) =>
      '$key.corrupt.${at.millisecondsSinceEpoch}';
}
