// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'portfolio_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(portfolioRepository)
final portfolioRepositoryProvider = PortfolioRepositoryProvider._();

final class PortfolioRepositoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<PortfolioRepository>,
          PortfolioRepository,
          FutureOr<PortfolioRepository>
        >
    with
        $FutureModifier<PortfolioRepository>,
        $FutureProvider<PortfolioRepository> {
  PortfolioRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'portfolioRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$portfolioRepositoryHash();

  @$internal
  @override
  $FutureProviderElement<PortfolioRepository> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PortfolioRepository> create(Ref ref) {
    return portfolioRepository(ref);
  }
}

String _$portfolioRepositoryHash() =>
    r'2ef3594472347ebb212c8e4104a4185f5bfff208';

/// Owns wallet, holdings and order execution.
///
/// Orders are processed one at a time. The in-memory state is replaced only
/// after the complete new portfolio has been persisted, so a failed write
/// never shows a success and never leaves partial changes behind.

@ProviderFor(PortfolioController)
final portfolioControllerProvider = PortfolioControllerProvider._();

/// Owns wallet, holdings and order execution.
///
/// Orders are processed one at a time. The in-memory state is replaced only
/// after the complete new portfolio has been persisted, so a failed write
/// never shows a success and never leaves partial changes behind.
final class PortfolioControllerProvider
    extends $AsyncNotifierProvider<PortfolioController, PortfolioState> {
  /// Owns wallet, holdings and order execution.
  ///
  /// Orders are processed one at a time. The in-memory state is replaced only
  /// after the complete new portfolio has been persisted, so a failed write
  /// never shows a success and never leaves partial changes behind.
  PortfolioControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'portfolioControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$portfolioControllerHash();

  @$internal
  @override
  PortfolioController create() => PortfolioController();
}

String _$portfolioControllerHash() =>
    r'2e6139cbcb303b8bddb32b0dffa8b79f0f071f36';

/// Owns wallet, holdings and order execution.
///
/// Orders are processed one at a time. The in-memory state is replaced only
/// after the complete new portfolio has been persisted, so a failed write
/// never shows a success and never leaves partial changes behind.

abstract class _$PortfolioController extends $AsyncNotifier<PortfolioState> {
  FutureOr<PortfolioState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<PortfolioState>, PortfolioState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<PortfolioState>, PortfolioState>,
              AsyncValue<PortfolioState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// A single holding, or null when the symbol is not held.

@ProviderFor(holding)
final holdingProvider = HoldingFamily._();

/// A single holding, or null when the symbol is not held.

final class HoldingProvider
    extends $FunctionalProvider<Holding?, Holding?, Holding?>
    with $Provider<Holding?> {
  /// A single holding, or null when the symbol is not held.
  HoldingProvider._({
    required HoldingFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'holdingProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$holdingHash();

  @override
  String toString() {
    return r'holdingProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<Holding?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Holding? create(Ref ref) {
    final argument = this.argument as String;
    return holding(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Holding? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Holding?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is HoldingProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$holdingHash() => r'8654d2b74eb2b3605188360f74e68b439967b884';

/// A single holding, or null when the symbol is not held.

final class HoldingFamily extends $Family
    with $FunctionalFamilyOverride<Holding?, String> {
  HoldingFamily._()
    : super(
        retry: null,
        name: r'holdingProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// A single holding, or null when the symbol is not held.

  HoldingProvider call(String symbol) =>
      HoldingProvider._(argument: symbol, from: this);

  @override
  String toString() => r'holdingProvider';
}

@ProviderFor(walletBalance)
final walletBalanceProvider = WalletBalanceProvider._();

final class WalletBalanceProvider
    extends $FunctionalProvider<Decimal?, Decimal?, Decimal?>
    with $Provider<Decimal?> {
  WalletBalanceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'walletBalanceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$walletBalanceHash();

  @$internal
  @override
  $ProviderElement<Decimal?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Decimal? create(Ref ref) {
    return walletBalance(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Decimal? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Decimal?>(value),
    );
  }
}

String _$walletBalanceHash() => r'44e7e8208c773ce1a58d9c02d0fdf638a1fc5ebb';

@ProviderFor(orderById)
final orderByIdProvider = OrderByIdFamily._();

final class OrderByIdProvider
    extends $FunctionalProvider<Order?, Order?, Order?>
    with $Provider<Order?> {
  OrderByIdProvider._({
    required OrderByIdFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'orderByIdProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$orderByIdHash();

  @override
  String toString() {
    return r'orderByIdProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<Order?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Order? create(Ref ref) {
    final argument = this.argument as String;
    return orderById(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Order? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Order?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is OrderByIdProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$orderByIdHash() => r'3de439fcfce44dcf4c61190b34ac42754e205f33';

final class OrderByIdFamily extends $Family
    with $FunctionalFamilyOverride<Order?, String> {
  OrderByIdFamily._()
    : super(
        retry: null,
        name: r'orderByIdProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  OrderByIdProvider call(String id) =>
      OrderByIdProvider._(argument: id, from: this);

  @override
  String toString() => r'orderByIdProvider';
}
