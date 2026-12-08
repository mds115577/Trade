// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holdings_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(HoldingsSortController)
final holdingsSortControllerProvider = HoldingsSortControllerProvider._();

final class HoldingsSortControllerProvider
    extends $NotifierProvider<HoldingsSortController, HoldingsSort> {
  HoldingsSortControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'holdingsSortControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$holdingsSortControllerHash();

  @$internal
  @override
  HoldingsSortController create() => HoldingsSortController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HoldingsSort value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HoldingsSort>(value),
    );
  }
}

String _$holdingsSortControllerHash() =>
    r'c55e7e5b2155eaa11ecbb4a1baefc5c74117bf44';

abstract class _$HoldingsSortController extends $Notifier<HoldingsSort> {
  HoldingsSort build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<HoldingsSort, HoldingsSort>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<HoldingsSort, HoldingsSort>,
              HoldingsSort,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Holdings map; changes only when a trade is persisted (not on ticks).

@ProviderFor(holdingsMap)
final holdingsMapProvider = HoldingsMapProvider._();

/// Holdings map; changes only when a trade is persisted (not on ticks).

final class HoldingsMapProvider
    extends
        $FunctionalProvider<
          Map<String, Holding>,
          Map<String, Holding>,
          Map<String, Holding>
        >
    with $Provider<Map<String, Holding>> {
  /// Holdings map; changes only when a trade is persisted (not on ticks).
  HoldingsMapProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'holdingsMapProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$holdingsMapHash();

  @$internal
  @override
  $ProviderElement<Map<String, Holding>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Map<String, Holding> create(Ref ref) {
    return holdingsMap(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, Holding> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, Holding>>(value),
    );
  }
}

String _$holdingsMapHash() => r'74b0bcf7e3586b52fe277df4edffb09beec0c3b5';

/// Live valuation of one holding. Depends only on that holding and that
/// symbol's price, so other symbols' ticks never recompute it.

@ProviderFor(holdingValuation)
final holdingValuationProvider = HoldingValuationFamily._();

/// Live valuation of one holding. Depends only on that holding and that
/// symbol's price, so other symbols' ticks never recompute it.

final class HoldingValuationProvider
    extends
        $FunctionalProvider<
          HoldingValuation?,
          HoldingValuation?,
          HoldingValuation?
        >
    with $Provider<HoldingValuation?> {
  /// Live valuation of one holding. Depends only on that holding and that
  /// symbol's price, so other symbols' ticks never recompute it.
  HoldingValuationProvider._({
    required HoldingValuationFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'holdingValuationProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$holdingValuationHash();

  @override
  String toString() {
    return r'holdingValuationProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<HoldingValuation?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  HoldingValuation? create(Ref ref) {
    final argument = this.argument as String;
    return holdingValuation(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HoldingValuation? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HoldingValuation?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is HoldingValuationProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$holdingValuationHash() => r'7cbd1bb3a73bd220d7d65e21257e63eab9e990ae';

/// Live valuation of one holding. Depends only on that holding and that
/// symbol's price, so other symbols' ticks never recompute it.

final class HoldingValuationFamily extends $Family
    with $FunctionalFamilyOverride<HoldingValuation?, String> {
  HoldingValuationFamily._()
    : super(
        retry: null,
        name: r'holdingValuationProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Live valuation of one holding. Depends only on that holding and that
  /// symbol's price, so other symbols' ticks never recompute it.

  HoldingValuationProvider call(String symbol) =>
      HoldingValuationProvider._(argument: symbol, from: this);

  @override
  String toString() => r'holdingValuationProvider';
}

/// Display order of held symbols. Sorting by P&L or value legitimately
/// depends on held symbols' prices; the result notifies the list only when
/// the order actually changes ([SymbolOrder] is value-equal).

@ProviderFor(sortedHoldingSymbols)
final sortedHoldingSymbolsProvider = SortedHoldingSymbolsProvider._();

/// Display order of held symbols. Sorting by P&L or value legitimately
/// depends on held symbols' prices; the result notifies the list only when
/// the order actually changes ([SymbolOrder] is value-equal).

final class SortedHoldingSymbolsProvider
    extends $FunctionalProvider<SymbolOrder, SymbolOrder, SymbolOrder>
    with $Provider<SymbolOrder> {
  /// Display order of held symbols. Sorting by P&L or value legitimately
  /// depends on held symbols' prices; the result notifies the list only when
  /// the order actually changes ([SymbolOrder] is value-equal).
  SortedHoldingSymbolsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sortedHoldingSymbolsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sortedHoldingSymbolsHash();

  @$internal
  @override
  $ProviderElement<SymbolOrder> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SymbolOrder create(Ref ref) {
    return sortedHoldingSymbols(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SymbolOrder value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SymbolOrder>(value),
    );
  }
}

String _$sortedHoldingSymbolsHash() =>
    r'281ee8a0dc9194464706ef02383591f806c882ef';

/// Aggregates computed from the same row valuations the list displays.

@ProviderFor(portfolioSummary)
final portfolioSummaryProvider = PortfolioSummaryProvider._();

/// Aggregates computed from the same row valuations the list displays.

final class PortfolioSummaryProvider
    extends
        $FunctionalProvider<
          PortfolioSummary,
          PortfolioSummary,
          PortfolioSummary
        >
    with $Provider<PortfolioSummary> {
  /// Aggregates computed from the same row valuations the list displays.
  PortfolioSummaryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'portfolioSummaryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$portfolioSummaryHash();

  @$internal
  @override
  $ProviderElement<PortfolioSummary> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PortfolioSummary create(Ref ref) {
    return portfolioSummary(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PortfolioSummary value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PortfolioSummary>(value),
    );
  }
}

String _$portfolioSummaryHash() => r'2b789ad5cc5cdb36c2b866f448675a0f362effa0';
