import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/storage/storage_providers.dart';
import '../../../../core/utils/clock.dart';
import '../../data/local_watchlist_repository.dart';
import '../../domain/watchlist.dart';
import '../../domain/watchlist_operations.dart';
import '../../domain/watchlist_repository.dart';

part 'watchlists_controller.g.dart';

@Riverpod(keepAlive: true)
Future<WatchlistRepository> watchlistRepository(Ref ref) async =>
    LocalWatchlistRepository(await ref.watch(keyValueStoreProvider.future));

/// Owns watchlist names, membership and order.
///
/// Changes are applied optimistically (a drag-reorder must render on the
/// next frame) and written through a serialized queue. If a write fails, the
/// UI rolls back to the last successfully persisted state, writes queued
/// before the failure are discarded, and the caller receives a failure.
@Riverpod(keepAlive: true)
class WatchlistsController extends _$WatchlistsController {
  late WatchlistRepository _repository;
  WatchlistsState? _persisted;
  Future<void> _writeQueue = Future.value();
  int _rollbackEpoch = 0;

  @override
  Future<WatchlistsState> build() async {
    _repository = await ref.watch(watchlistRepositoryProvider.future);
    final loaded = await _repository.load();
    if (loaded != null) {
      _persisted = loaded;
      return loaded;
    }
    final initial = WatchlistsState.initial(
      ref.read(idGeneratorProvider).next('WL'),
    );
    await _repository.save(initial);
    _persisted = initial;
    return initial;
  }

  Future<Result<WatchlistsState>> createWatchlist(String name) => _apply(
    (state) => WatchlistOperations.create(
      state,
      id: ref.read(idGeneratorProvider).next('WL'),
      name: name,
    ),
  );

  Future<Result<WatchlistsState>> renameWatchlist(String id, String name) =>
      _apply((state) => WatchlistOperations.rename(state, id: id, name: name));

  Future<Result<WatchlistsState>> deleteWatchlist(String id) =>
      _apply((state) => WatchlistOperations.delete(state, id));

  Future<Result<WatchlistsState>> selectWatchlist(String id) =>
      _apply((state) => WatchlistOperations.select(state, id));

  Future<Result<WatchlistsState>> addSymbol(
    String listId,
    String symbol, {
    int? index,
  }) => _apply(
    (state) => WatchlistOperations.addSymbol(
      state,
      listId: listId,
      symbol: symbol,
      index: index,
    ),
  );

  Future<Result<WatchlistsState>> removeSymbol(String listId, String symbol) =>
      _apply(
        (state) => WatchlistOperations.removeSymbol(
          state,
          listId: listId,
          symbol: symbol,
        ),
      );

  Future<Result<WatchlistsState>> reorderSymbols(
    String listId,
    int oldIndex,
    int newIndex,
  ) => _apply(
    (state) => WatchlistOperations.reorder(
      state,
      listId: listId,
      oldIndex: oldIndex,
      newIndex: newIndex,
    ),
  );

  Future<Result<WatchlistsState>> _apply(
    Result<WatchlistsState> Function(WatchlistsState state) operation,
  ) {
    final current = state.value;
    if (current == null) {
      return Future.value(const Failure(StorageReadFailure()));
    }
    final result = operation(current);
    if (result is! Success<WatchlistsState>) return Future.value(result);
    final next = result.value;
    if (next == current) return Future.value(result);

    state = AsyncData(next);
    final epoch = _rollbackEpoch;
    final completer = Completer<Result<WatchlistsState>>();
    _writeQueue = _writeQueue.then((_) async {
      if (epoch != _rollbackEpoch) {
        // An earlier write failed and the UI was rolled back past this change.
        completer.complete(const Failure(StorageWriteFailure()));
        return;
      }
      try {
        await _repository.save(next);
        _persisted = next;
        completer.complete(Success(next));
      } catch (error) {
        _rollbackEpoch++;
        final persisted = _persisted;
        if (persisted != null && ref.mounted) state = AsyncData(persisted);
        completer.complete(
          Failure(error is AppFailure ? error : StorageWriteFailure(error)),
        );
      }
    });
    return completer.future;
  }
}
