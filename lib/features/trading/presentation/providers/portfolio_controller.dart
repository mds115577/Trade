import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/market/market_feed.dart';
import '../../../../core/storage/storage_providers.dart';
import '../../../../core/utils/clock.dart';
import '../../data/local_portfolio_repository.dart';
import '../../domain/order.dart';
import '../../domain/portfolio_repository.dart';
import '../../domain/portfolio_state.dart';
import '../../domain/trading_engine.dart';
import '../../domain/trading_failures.dart';

part 'portfolio_controller.g.dart';

@Riverpod(keepAlive: true)
Future<PortfolioRepository> portfolioRepository(Ref ref) async =>
    LocalPortfolioRepository(await ref.watch(keyValueStoreProvider.future));

/// Owns wallet, holdings and order execution.
///
/// Orders are processed one at a time. The in-memory state is replaced only
/// after the complete new portfolio has been persisted, so a failed write
/// never shows a success and never leaves partial changes behind.
@Riverpod(keepAlive: true)
class PortfolioController extends _$PortfolioController {
  late PortfolioRepository _repository;
  bool _busy = false;

  @override
  Future<PortfolioState> build() async {
    _repository = await ref.watch(portfolioRepositoryProvider.future);
    final loaded = await _repository.load();
    if (loaded != null) return loaded;
    final initial = PortfolioState.initial();
    await _repository.save(initial);
    return initial;
  }

  /// True while an order is being processed.
  bool get isBusy => _busy;

  Future<Result<Order>> placeOrder({
    required String symbol,
    required OrderSide side,
    required int quantity,
  }) async {
    if (_busy) return const Failure(OrderInProgressFailure());
    final current = state.value;
    if (current == null) return const Failure(StorageReadFailure());
    _busy = true;
    try {
      // The execution price is read from the central feed now, at the moment
      // the submission is processed, never from a value the ticket displayed.
      final quote = ref.read(marketFeedProvider.notifier).latestQuote(symbol);
      final result = TradingEngine.execute(
        portfolio: current,
        symbol: symbol,
        side: side,
        quantity: quantity,
        executionPrice: quote?.lastPrice,
        orderId: ref.read(idGeneratorProvider).next('ORD'),
        now: ref.read(clockProvider).now(),
      );
      final TradeExecution execution;
      switch (result) {
        case Failure(:final failure):
          return Failure(failure);
        case Success(:final value):
          execution = value;
      }
      try {
        await _repository.save(execution.portfolio);
      } catch (error) {
        return Failure(OrderNotSavedFailure(error));
      }
      if (ref.mounted) state = AsyncData(execution.portfolio);
      return Success(execution.order);
    } finally {
      _busy = false;
    }
  }

  /// Demo helper: restores the starting wallet and clears holdings and
  /// orders. Watchlists are not affected.
  Future<Result<PortfolioState>> resetSimulation() async {
    if (_busy) return const Failure(OrderInProgressFailure());
    _busy = true;
    try {
      final initial = PortfolioState.initial();
      try {
        await _repository.save(initial);
      } catch (error) {
        return Failure(
          error is AppFailure ? error : StorageWriteFailure(error),
        );
      }
      if (ref.mounted) state = AsyncData(initial);
      return Success(initial);
    } finally {
      _busy = false;
    }
  }
}

/// A single holding, or null when the symbol is not held.
@riverpod
Holding? holding(Ref ref, String symbol) => ref.watch(
  portfolioControllerProvider.select((async) => async.value?.holdings[symbol]),
);

@riverpod
Decimal? walletBalance(Ref ref) => ref.watch(
  portfolioControllerProvider.select((async) => async.value?.walletBalance),
);

@riverpod
Order? orderById(Ref ref, String id) => ref.watch(
  portfolioControllerProvider.select((async) => async.value?.orderById(id)),
);
