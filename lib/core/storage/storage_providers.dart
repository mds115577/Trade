import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../errors/app_failure.dart';
import '../utils/clock.dart';
import 'hive_key_value_store.dart';
import 'key_value_store.dart';
import 'storage_keys.dart';

part 'storage_providers.g.dart';

/// Opens local storage once for the app's lifetime. Tests override this with
/// an [InMemoryKeyValueStore].
@Riverpod(keepAlive: true)
Future<KeyValueStore> keyValueStore(Ref ref) async {
  try {
    return await HiveKeyValueStore.open();
  } catch (error) {
    throw StorageReadFailure(error);
  }
}

/// Recovery for [CorruptDataFailure]: copies the unreadable value to a backup
/// key, then deletes it so the owning feature can start from defaults.
Future<void> backupAndResetKey(
  KeyValueStore store,
  Clock clock,
  String key,
) async {
  final raw = await store.read(key);
  if (raw != null) {
    await store.write(StorageKeys.backupOf(key, clock.now()), raw);
  }
  await store.delete(key);
}
