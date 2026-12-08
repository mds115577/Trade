// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'market_feed.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Random source for the simulator. Tests override with a seeded [Random].

@ProviderFor(marketRandom)
final marketRandomProvider = MarketRandomProvider._();

/// Random source for the simulator. Tests override with a seeded [Random].

final class MarketRandomProvider
    extends $FunctionalProvider<Random, Random, Random>
    with $Provider<Random> {
  /// Random source for the simulator. Tests override with a seeded [Random].
  MarketRandomProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'marketRandomProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$marketRandomHash();

  @$internal
  @override
  $ProviderElement<Random> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Random create(Ref ref) {
    return marketRandom(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Random value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Random>(value),
    );
  }
}

String _$marketRandomHash() => r'0d20f2edd005d3a7b04be7b4b06f5758d276bc6f';

/// Developer control for tick speed (Paused / Normal / Stress).

@ProviderFor(FeedModeController)
final feedModeControllerProvider = FeedModeControllerProvider._();

/// Developer control for tick speed (Paused / Normal / Stress).
final class FeedModeControllerProvider
    extends $NotifierProvider<FeedModeController, FeedMode> {
  /// Developer control for tick speed (Paused / Normal / Stress).
  FeedModeControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'feedModeControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$feedModeControllerHash();

  @$internal
  @override
  FeedModeController create() => FeedModeController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FeedMode value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FeedMode>(value),
    );
  }
}

String _$feedModeControllerHash() =>
    r'f8d068d5eb871c72b77fe54bab9a69bba153036f';

/// Developer control for tick speed (Paused / Normal / Stress).

abstract class _$FeedModeController extends $Notifier<FeedMode> {
  FeedMode build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<FeedMode, FeedMode>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<FeedMode, FeedMode>,
              FeedMode,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Measured throughput of the feed, published by [MarketFeed].

@ProviderFor(FeedStatsController)
final feedStatsControllerProvider = FeedStatsControllerProvider._();

/// Measured throughput of the feed, published by [MarketFeed].
final class FeedStatsControllerProvider
    extends $NotifierProvider<FeedStatsController, FeedStats> {
  /// Measured throughput of the feed, published by [MarketFeed].
  FeedStatsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'feedStatsControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$feedStatsControllerHash();

  @$internal
  @override
  FeedStatsController create() => FeedStatsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FeedStats value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FeedStats>(value),
    );
  }
}

String _$feedStatsControllerHash() =>
    r'aa58d778f84c6b36be45eaf7516d9ac4108b2a4b';

/// Measured throughput of the feed, published by [MarketFeed].

abstract class _$FeedStatsController extends $Notifier<FeedStats> {
  FeedStats build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<FeedStats, FeedStats>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<FeedStats, FeedStats>,
              FeedStats,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The single, app-wide source of truth for quotes.
///
/// One periodic timer drives every symbol; each batch publishes one new
/// immutable map. The provider is kept alive for the app's lifetime so prices
/// continue while navigating and are never re-seeded by a screen.

@ProviderFor(MarketFeed)
final marketFeedProvider = MarketFeedProvider._();

/// The single, app-wide source of truth for quotes.
///
/// One periodic timer drives every symbol; each batch publishes one new
/// immutable map. The provider is kept alive for the app's lifetime so prices
/// continue while navigating and are never re-seeded by a screen.
final class MarketFeedProvider extends $NotifierProvider<MarketFeed, QuoteMap> {
  /// The single, app-wide source of truth for quotes.
  ///
  /// One periodic timer drives every symbol; each batch publishes one new
  /// immutable map. The provider is kept alive for the app's lifetime so prices
  /// continue while navigating and are never re-seeded by a screen.
  MarketFeedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'marketFeedProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$marketFeedHash();

  @$internal
  @override
  MarketFeed create() => MarketFeed();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(QuoteMap value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<QuoteMap>(value),
    );
  }
}

String _$marketFeedHash() => r'50892d55040bbf633b6f5f9eec1643a46371bc14';

/// The single, app-wide source of truth for quotes.
///
/// One periodic timer drives every symbol; each batch publishes one new
/// immutable map. The provider is kept alive for the app's lifetime so prices
/// continue while navigating and are never re-seeded by a screen.

abstract class _$MarketFeed extends $Notifier<QuoteMap> {
  QuoteMap build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<QuoteMap, QuoteMap>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<QuoteMap, QuoteMap>,
              QuoteMap,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
