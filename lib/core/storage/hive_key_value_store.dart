import 'package:hive_ce_flutter/hive_flutter.dart';

import 'key_value_store.dart';
import 'storage_keys.dart';

/// [KeyValueStore] backed by a Hive CE `Box<String>`.
///
/// Values are JSON strings, so no type adapters or code generation are
/// needed, and Decimal values are stored as exact decimal strings.
class HiveKeyValueStore implements KeyValueStore {
  HiveKeyValueStore._(this._box);

  final Box<String> _box;

  static Future<HiveKeyValueStore> open() async {
    await Hive.initFlutter();
    final box = await Hive.openBox<String>(StorageKeys.boxName);
    return HiveKeyValueStore._(box);
  }

  @override
  Future<String?> read(String key) async => _box.get(key);

  @override
  Future<void> write(String key, String value) async {
    await _box.put(key, value);
    await _box.flush();
  }

  @override
  Future<void> delete(String key) async {
    await _box.delete(key);
    await _box.flush();
  }
}
