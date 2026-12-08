import 'dart:math';

import 'package:decimal/decimal.dart';

import '../constants/stock_catalogue.dart';
import 'market_models.dart';

/// Pure price generator. Holds no timers or state other than its random
/// source, so it is fully deterministic with a seeded [Random].
///
/// Prices move in whole exchange ticks of ₹0.05: each update picks an integer
/// number of steps, so all arithmetic stays exact in [Decimal].
class MarketSimulator {
  MarketSimulator({required this.random, List<Stock>? stocks})
    : _stocks = stocks ?? StockCatalogue.all;

  final Random random;
  final List<Stock> _stocks;

  static final Decimal tickSize = Decimal.parse('0.05');
  static final Decimal _ticksPerRupee = Decimal.fromInt(20);
  static final Decimal minimumPrice = Decimal.one;
  static final Decimal _stepDivisor = Decimal.fromInt(50000);

  /// Prices are kept within ±10 % of the reference price (a circuit band).
  static final Decimal bandFraction = Decimal.parse('0.10');

  /// Mean reversion strength: one step of pull back per this many steps away
  /// from the reference price.
  static const int reversionDivisor = 60;

  QuoteMap initialQuotes(DateTime now) => Map.unmodifiable({
    for (final stock in _stocks)
      stock.symbol: StockQuote(
        symbol: stock.symbol,
        lastPrice: stock.seed,
        previousClose: stock.seed,
        previousTickPrice: stock.seed,
        updatedAt: now,
        sequence: 0,
      ),
  });

  /// Randomly chooses which symbols tick in the next batch for [mode].
  List<String> pickSymbols(FeedMode mode) {
    if (!mode.isRunning) return const [];
    final symbols = _stocks.map((stock) => stock.symbol).toList();
    final span = mode.maxSymbolsPerBatch - mode.minSymbolsPerBatch;
    final count =
        (mode.minSymbolsPerBatch + (span > 0 ? random.nextInt(span + 1) : 0))
            .clamp(0, symbols.length);
    if (count >= symbols.length) return symbols;
    symbols.shuffle(random);
    return symbols.sublist(0, count);
  }

  /// Returns a new map in which only [symbols] have new quotes; all other
  /// entries keep their existing instances.
  QuoteMap tick(
    QuoteMap current,
    Iterable<String> symbols,
    DateTime now, {
    int stepScalePercent = 100,
  }) {
    final next = Map<String, StockQuote>.of(current);
    var changed = false;
    for (final symbol in symbols) {
      final quote = current[symbol];
      final stock = StockCatalogue.find(symbol);
      if (quote == null || stock == null) continue;
      next[symbol] = quote.next(
        price: nextPrice(quote, stock, stepScalePercent),
        at: now,
      );
      changed = true;
    }
    return changed ? Map.unmodifiable(next) : current;
  }

  /// Bounded random walk with mild mean reversion towards the reference.
  Decimal nextPrice(StockQuote quote, Stock stock, int stepScalePercent) {
    final last = quote.lastPrice;
    // Max steps = price × (bps / 10 000) × (scale / 100) / 0.05
    //           = price × bps × scale / 50 000.
    final maxSteps = max(
      1,
      ((last * Decimal.fromInt(stock.volatilityBps * stepScalePercent)) /
              _stepDivisor)
          .floor()
          .toInt(),
    );
    final randomSteps = random.nextInt(2 * maxSteps + 1) - maxSteps;
    final stepsFromReference = ((last - quote.previousClose) * _ticksPerRupee)
        .toBigInt()
        .toInt();
    final reversion = -(stepsFromReference / reversionDivisor).round();
    final steps = randomSteps + reversion;

    var price = last + tickSize * Decimal.fromInt(steps);
    final band = quote.previousClose * bandFraction;
    final lower = _alignUp(quote.previousClose - band);
    final upper = _alignDown(quote.previousClose + band);
    if (price < lower) price = lower;
    if (price > upper) price = upper;
    if (price < minimumPrice) price = minimumPrice;
    return price;
  }

  static Decimal _alignUp(Decimal value) =>
      ((value * _ticksPerRupee).ceil() / _ticksPerRupee).toDecimal();

  static Decimal _alignDown(Decimal value) =>
      ((value * _ticksPerRupee).floor() / _ticksPerRupee).toDecimal();
}
