import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/market/quote_providers.dart';
import '../../trading/domain/portfolio_state.dart';
import '../../trading/presentation/providers/portfolio_controller.dart';
import '../domain/holding_valuation.dart';

part 'holdings_providers.g.dart';

@Riverpod(keepAlive: true)
class HoldingsSortController extends _$HoldingsSortController {
  @override
  HoldingsSort build() => HoldingsSort.pnlDesc;

  void setSort(HoldingsSort sort) => state = sort;
}

/// Holdings map; changes only when a trade is persisted (not on ticks).
@riverpod
Map<String, Holding> holdingsMap(Ref ref) => ref.watch(
  portfolioControllerProvider.select(
    (async) => async.value?.holdings ?? const <String, Holding>{},
  ),
);

/// Live valuation of one holding. Depends only on that holding and that
/// symbol's price, so other symbols' ticks never recompute it.
@riverpod
HoldingValuation? holdingValuation(Ref ref, String symbol) {
  final holding = ref.watch(holdingProvider(symbol));
  if (holding == null) return null;
  final price = ref.watch(
    quoteProvider(symbol).select((quote) => quote?.lastPrice),
  );
  return HoldingValuation.compute(holding, price);
}

List<HoldingValuation> _valuations(Ref ref, Iterable<String> symbols) => [
  for (final symbol in symbols) ?ref.watch(holdingValuationProvider(symbol)),
];

/// Display order of held symbols. Sorting by P&L or value legitimately
/// depends on held symbols' prices; the result notifies the list only when
/// the order actually changes ([SymbolOrder] is value-equal).
@riverpod
SymbolOrder sortedHoldingSymbols(Ref ref) {
  final sort = ref.watch(holdingsSortControllerProvider);
  final symbols = ref.watch(holdingsMapProvider).keys;
  if (sort == HoldingsSort.symbol) {
    return SymbolOrder(symbols.toList()..sort());
  }
  return SymbolOrder(sort.apply(_valuations(ref, symbols)));
}

/// Aggregates computed from the same row valuations the list displays.
@riverpod
PortfolioSummary portfolioSummary(Ref ref) {
  final cash = ref.watch(walletBalanceProvider);
  final symbols = ref.watch(holdingsMapProvider).keys;
  return PortfolioSummary.fromValuations(
    _valuations(ref, symbols),
    cash: cash ?? PortfolioState.initialWalletBalance,
  );
}
