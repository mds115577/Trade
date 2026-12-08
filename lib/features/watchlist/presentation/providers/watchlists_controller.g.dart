// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'watchlists_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(watchlistRepository)
final watchlistRepositoryProvider = WatchlistRepositoryProvider._();

final class WatchlistRepositoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<WatchlistRepository>,
          WatchlistRepository,
          FutureOr<WatchlistRepository>
        >
    with
        $FutureModifier<WatchlistRepository>,
        $FutureProvider<WatchlistRepository> {
  WatchlistRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'watchlistRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$watchlistRepositoryHash();

  @$internal
  @override
  $FutureProviderElement<WatchlistRepository> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<WatchlistRepository> create(Ref ref) {
    return watchlistRepository(ref);
  }
}

String _$watchlistRepositoryHash() =>
    r'6533d07aade83f5a7f676c46ec8f69c55751b06f';

/// Owns watchlist names, membership and order.
///
/// Changes are applied optimistically (a drag-reorder must render on the
/// next frame) and written through a serialized queue. If a write fails, the
/// UI rolls back to the last successfully persisted state, writes queued
/// before the failure are discarded, and the caller receives a failure.

@ProviderFor(WatchlistsController)
final watchlistsControllerProvider = WatchlistsControllerProvider._();

/// Owns watchlist names, membership and order.
///
/// Changes are applied optimistically (a drag-reorder must render on the
/// next frame) and written through a serialized queue. If a write fails, the
/// UI rolls back to the last successfully persisted state, writes queued
/// before the failure are discarded, and the caller receives a failure.
final class WatchlistsControllerProvider
    extends $AsyncNotifierProvider<WatchlistsController, WatchlistsState> {
  /// Owns watchlist names, membership and order.
  ///
  /// Changes are applied optimistically (a drag-reorder must render on the
  /// next frame) and written through a serialized queue. If a write fails, the
  /// UI rolls back to the last successfully persisted state, writes queued
  /// before the failure are discarded, and the caller receives a failure.
  WatchlistsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'watchlistsControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$watchlistsControllerHash();

  @$internal
  @override
  WatchlistsController create() => WatchlistsController();
}

String _$watchlistsControllerHash() =>
    r'b97dd8f07f00596bb4310d74331ae1773b6c356e';

/// Owns watchlist names, membership and order.
///
/// Changes are applied optimistically (a drag-reorder must render on the
/// next frame) and written through a serialized queue. If a write fails, the
/// UI rolls back to the last successfully persisted state, writes queued
/// before the failure are discarded, and the caller receives a failure.

abstract class _$WatchlistsController extends $AsyncNotifier<WatchlistsState> {
  FutureOr<WatchlistsState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<WatchlistsState>, WatchlistsState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<WatchlistsState>, WatchlistsState>,
              AsyncValue<WatchlistsState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
