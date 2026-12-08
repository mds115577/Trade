import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/errors/app_failure.dart';
import 'package:trading_app/core/storage/storage_keys.dart';
import 'package:trading_app/features/watchlist/domain/watchlist.dart';
import 'package:trading_app/features/watchlist/presentation/providers/watchlists_controller.dart';

import '../helpers/test_helpers.dart';

void main() {
  test('first launch creates and persists the default watchlist', () async {
    final store = FlakyKeyValueStore();
    final container = createContainer(store: store);
    addTearDown(container.dispose);

    final state = await container.read(watchlistsControllerProvider.future);
    expect(state.lists.single.name, WatchlistsState.defaultName);
    expect(state.selected!.symbols, WatchlistsState.defaultSymbols);
    expect(store.snapshot[StorageKeys.watchlists], isNotNull);
  });

  test('watchlists, order and selection survive a restart', () async {
    final store = FlakyKeyValueStore();
    final first = createContainer(store: store);
    await first.read(watchlistsControllerProvider.future);
    final controller = first.read(watchlistsControllerProvider.notifier);

    final created = await controller.createWatchlist('Banks');
    final banksId = created.valueOrNull!.selected!.id;
    await controller.addSymbol(banksId, 'SBIN');
    await controller.addSymbol(banksId, 'AXISBANK');
    await controller.addSymbol(banksId, 'HDFCBANK');
    await controller.reorderSymbols(banksId, 2, 0);
    await controller.renameWatchlist(banksId, 'PSU & Private Banks');
    final before = first.read(watchlistsControllerProvider).value;
    first.dispose();

    // "Restart": a brand-new container reading the same storage.
    final second = createContainer(store: store);
    addTearDown(second.dispose);
    final restored = await second.read(watchlistsControllerProvider.future);
    expect(restored, before);
    expect(restored.selected!.name, 'PSU & Private Banks');
    expect(restored.selected!.symbols, ['HDFCBANK', 'SBIN', 'AXISBANK']);
  });

  test('a failed write rolls back and reports failure', () async {
    final store = FlakyKeyValueStore();
    final container = createContainer(store: store);
    addTearDown(container.dispose);
    final initial = await container.read(watchlistsControllerProvider.future);
    final listId = initial.selected!.id;

    store.failWrites = true;
    final result = await container
        .read(watchlistsControllerProvider.notifier)
        .addSymbol(listId, 'ITC');

    expect(result.failureOrNull, isA<StorageWriteFailure>());
    expect(container.read(watchlistsControllerProvider).value, initial);
  });

  test('changes queued behind a failed write are discarded too', () async {
    final store = FlakyKeyValueStore();
    final container = createContainer(store: store);
    addTearDown(container.dispose);
    final initial = await container.read(watchlistsControllerProvider.future);
    final listId = initial.selected!.id;
    final controller = container.read(watchlistsControllerProvider.notifier);

    store.failWrites = true;
    final first = controller.addSymbol(listId, 'ITC');
    final second = controller.addSymbol(listId, 'LT');
    expect((await first).isSuccess, isFalse);
    expect((await second).isSuccess, isFalse);
    expect(container.read(watchlistsControllerProvider).value, initial);
  });

  test('corrupt stored data surfaces a CorruptDataFailure', () async {
    final store = FlakyKeyValueStore({StorageKeys.watchlists: '{oops'});
    final container = createContainer(store: store);
    addTearDown(container.dispose);

    await expectLater(
      container.read(watchlistsControllerProvider.future),
      throwsA(isA<CorruptDataFailure>()),
    );
    // Nothing was overwritten.
    expect(store.snapshot[StorageKeys.watchlists], '{oops');
  });
}
