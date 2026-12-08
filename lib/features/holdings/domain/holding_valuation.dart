import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart';

import '../../../core/money/decimal_helpers.dart';
import '../../trading/domain/portfolio_state.dart';

/// Live valuation of one holding at a given quote snapshot.
///
/// Rounding policy: invested value (quantity × average cost) is rounded
/// half-up to the paisa, because average cost carries 4 decimals. Current
/// value is exact (LTP has 2 decimals). P&L = current − invested. Portfolio
/// totals are sums of these row values, so the summary always equals the sum
/// of the visible rows.
@immutable
class HoldingValuation {
  const HoldingValuation._({
    required this.holding,
    required this.lastPrice,
    required this.invested,
    required this.currentValue,
    required this.pnl,
    required this.pnlPercent,
  });

  factory HoldingValuation.compute(Holding holding, Decimal? lastPrice) {
    final quantity = Decimal.fromInt(holding.quantity);
    final invested = Decimals.roundMoney(quantity * holding.averageCost);
    // Without a quote, value the position at cost (P&L 0) rather than guess.
    final current = lastPrice == null ? invested : quantity * lastPrice;
    final pnl = current - invested;
    return HoldingValuation._(
      holding: holding,
      lastPrice: lastPrice,
      invested: invested,
      currentValue: current,
      pnl: pnl,
      pnlPercent: Decimals.percent(pnl, invested),
    );
  }

  final Holding holding;

  /// Null when no quote is available for the symbol.
  final Decimal? lastPrice;
  final Decimal invested;
  final Decimal currentValue;
  final Decimal pnl;

  /// P&L ÷ invested × 100; zero when invested is zero.
  final Decimal pnlPercent;

  String get symbol => holding.symbol;
  bool get hasQuote => lastPrice != null;
  int get pnlSign => pnl.compareTo(Decimal.zero).sign;

  @override
  bool operator ==(Object other) =>
      other is HoldingValuation &&
      other.holding == holding &&
      other.lastPrice == lastPrice;

  @override
  int get hashCode => Object.hash(holding, lastPrice);
}

@immutable
class PortfolioSummary {
  const PortfolioSummary({
    required this.cash,
    required this.invested,
    required this.currentValue,
    required this.pnl,
    required this.pnlPercent,
    required this.holdingCount,
  });

  factory PortfolioSummary.fromValuations(
    Iterable<HoldingValuation> rows, {
    required Decimal cash,
  }) {
    var invested = Decimal.zero;
    var current = Decimal.zero;
    var count = 0;
    for (final row in rows) {
      invested += row.invested;
      current += row.currentValue;
      count++;
    }
    final pnl = current - invested;
    return PortfolioSummary(
      cash: cash,
      invested: invested,
      currentValue: current,
      pnl: pnl,
      pnlPercent: Decimals.percent(pnl, invested),
      holdingCount: count,
    );
  }

  final Decimal cash;
  final Decimal invested;
  final Decimal currentValue;
  final Decimal pnl;
  final Decimal pnlPercent;
  final int holdingCount;

  int get pnlSign => pnl.compareTo(Decimal.zero).sign;

  @override
  bool operator ==(Object other) =>
      other is PortfolioSummary &&
      other.cash == cash &&
      other.invested == invested &&
      other.currentValue == currentValue &&
      other.holdingCount == holdingCount;

  @override
  int get hashCode => Object.hash(cash, invested, currentValue, holdingCount);
}

enum HoldingsSort {
  pnlDesc('P&L (high → low)', 'P&L'),
  symbol('Symbol (A → Z)', 'symbol'),
  currentValueDesc('Current value (high → low)', 'current value');

  const HoldingsSort(this.label, this.shortLabel);

  final String label;
  final String shortLabel;

  /// Orders symbols for display. Ties fall back to symbol so the order is
  /// stable and deterministic.
  List<String> apply(Iterable<HoldingValuation> rows) {
    final list = rows.toList();
    int bySymbol(HoldingValuation a, HoldingValuation b) =>
        a.symbol.compareTo(b.symbol);
    list.sort(switch (this) {
      HoldingsSort.pnlDesc => (a, b) {
        final c = b.pnl.compareTo(a.pnl);
        return c != 0 ? c : bySymbol(a, b);
      },
      HoldingsSort.symbol => bySymbol,
      HoldingsSort.currentValueDesc => (a, b) {
        final c = b.currentValue.compareTo(a.currentValue);
        return c != 0 ? c : bySymbol(a, b);
      },
    });
    return [for (final row in list) row.symbol];
  }
}

/// Value-equal list of symbols, so a provider exposing an ordering notifies
/// only when the order actually changes.
@immutable
class SymbolOrder {
  SymbolOrder(List<String> symbols) : symbols = List.unmodifiable(symbols);

  final List<String> symbols;

  @override
  bool operator ==(Object other) =>
      other is SymbolOrder && listEquals(other.symbols, symbols);

  @override
  int get hashCode => Object.hashAll(symbols);
}
