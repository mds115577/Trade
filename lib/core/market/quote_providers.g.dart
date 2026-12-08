// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quote_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Symbol-scoped view of the central feed.
///
/// `select` compares the selected quote with `==`; symbols that did not tick
/// keep the same [StockQuote] instance, so their listeners are not notified
/// when another symbol's price changes.

@ProviderFor(quote)
final quoteProvider = QuoteFamily._();

/// Symbol-scoped view of the central feed.
///
/// `select` compares the selected quote with `==`; symbols that did not tick
/// keep the same [StockQuote] instance, so their listeners are not notified
/// when another symbol's price changes.

final class QuoteProvider
    extends $FunctionalProvider<StockQuote?, StockQuote?, StockQuote?>
    with $Provider<StockQuote?> {
  /// Symbol-scoped view of the central feed.
  ///
  /// `select` compares the selected quote with `==`; symbols that did not tick
  /// keep the same [StockQuote] instance, so their listeners are not notified
  /// when another symbol's price changes.
  QuoteProvider._({
    required QuoteFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'quoteProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$quoteHash();

  @override
  String toString() {
    return r'quoteProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<StockQuote?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  StockQuote? create(Ref ref) {
    final argument = this.argument as String;
    return quote(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StockQuote? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StockQuote?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is QuoteProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$quoteHash() => r'c827572941c10075623aca0d2873867c69fb2efe';

/// Symbol-scoped view of the central feed.
///
/// `select` compares the selected quote with `==`; symbols that did not tick
/// keep the same [StockQuote] instance, so their listeners are not notified
/// when another symbol's price changes.

final class QuoteFamily extends $Family
    with $FunctionalFamilyOverride<StockQuote?, String> {
  QuoteFamily._()
    : super(
        retry: null,
        name: r'quoteProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Symbol-scoped view of the central feed.
  ///
  /// `select` compares the selected quote with `==`; symbols that did not tick
  /// keep the same [StockQuote] instance, so their listeners are not notified
  /// when another symbol's price changes.

  QuoteProvider call(String symbol) =>
      QuoteProvider._(argument: symbol, from: this);

  @override
  String toString() => r'quoteProvider';
}

/// Counts of advancing / declining / flat symbols versus reference price.

@ProviderFor(marketBreadth)
final marketBreadthProvider = MarketBreadthProvider._();

/// Counts of advancing / declining / flat symbols versus reference price.

final class MarketBreadthProvider
    extends $FunctionalProvider<MarketBreadth, MarketBreadth, MarketBreadth>
    with $Provider<MarketBreadth> {
  /// Counts of advancing / declining / flat symbols versus reference price.
  MarketBreadthProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'marketBreadthProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$marketBreadthHash();

  @$internal
  @override
  $ProviderElement<MarketBreadth> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  MarketBreadth create(Ref ref) {
    return marketBreadth(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MarketBreadth value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MarketBreadth>(value),
    );
  }
}

String _$marketBreadthHash() => r'e91af6e6e54bfefb4756fec045b7957d5e612469';
