import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/market/quote_providers.dart';
import '../../../../core/money/quantity_parser.dart';
import '../../../trading/domain/order.dart';
import '../../../trading/domain/trading_engine.dart';
import '../../../trading/domain/trading_failures.dart';
import '../../../trading/presentation/providers/portfolio_controller.dart';

part 'order_ticket_controller.g.dart';

/// Ephemeral ticket input. Not persisted.
@immutable
class TicketState {
  const TicketState({
    required this.side,
    this.quantityText = '',
    this.submitting = false,
    this.attempted = false,
    this.submitError,
  });

  final OrderSide side;
  final String quantityText;
  final bool submitting;

  /// Set after a submit attempt so empty-input errors become visible.
  final bool attempted;

  /// Failure returned by the last submission (e.g. storage error).
  final AppFailure? submitError;

  TicketState copyWith({
    OrderSide? side,
    String? quantityText,
    bool? submitting,
    bool? attempted,
    AppFailure? Function()? submitError,
  }) => TicketState(
    side: side ?? this.side,
    quantityText: quantityText ?? this.quantityText,
    submitting: submitting ?? this.submitting,
    attempted: attempted ?? this.attempted,
    submitError: submitError == null ? this.submitError : submitError(),
  );

  @override
  bool operator ==(Object other) =>
      other is TicketState &&
      other.side == side &&
      other.quantityText == quantityText &&
      other.submitting == submitting &&
      other.attempted == attempted &&
      other.submitError == submitError;

  @override
  int get hashCode =>
      Object.hash(side, quantityText, submitting, attempted, submitError);
}

@riverpod
class OrderTicketController extends _$OrderTicketController {
  @override
  TicketState build(String symbol, OrderSide initialSide) =>
      TicketState(side: initialSide);

  void setSide(OrderSide side) {
    if (state.submitting || side == state.side) return;
    state = state.copyWith(side: side, submitError: () => null);
  }

  void setQuantity(String text) {
    if (state.submitting) return;
    state = state.copyWith(quantityText: text, submitError: () => null);
  }

  /// Submits the order. Returns the executed order, or null when validation
  /// or execution failed (the reason is placed in the state).
  Future<Order?> submit() async {
    if (state.submitting) return null; // duplicate tap while processing
    final parsed = QuantityParser.parse(state.quantityText);
    if (parsed is! ValidQuantity) {
      state = state.copyWith(attempted: true, submitError: () => null);
      return null;
    }

    // Keep this ticket alive while the order is processed, even if the user
    // navigates away mid-submission.
    final link = ref.keepAlive();
    state = state.copyWith(
      submitting: true,
      attempted: true,
      submitError: () => null,
    );
    try {
      final result = await ref
          .read(portfolioControllerProvider.notifier)
          .placeOrder(symbol: symbol, side: state.side, quantity: parsed.value);
      switch (result) {
        case Success(:final value):
          if (ref.mounted) state = state.copyWith(submitting: false);
          return value;
        case Failure(:final failure):
          if (ref.mounted) {
            state = state.copyWith(
              submitting: false,
              submitError: () => failure,
            );
          }
          return null;
      }
    } finally {
      link.close();
    }
  }
}

/// Live, derived view of the ticket: parse result, estimate and validation.
@immutable
class TicketView {
  const TicketView({
    required this.quantity,
    required this.estimate,
    required this.price,
    required this.quantityError,
    required this.orderError,
    required this.canSubmit,
  });

  final QuantityParseResult quantity;

  /// `LTP × quantity`, or null when either is unavailable.
  final Decimal? estimate;
  final Decimal? price;

  /// Input-format message to show under the field (or null).
  final String? quantityError;

  /// Business rule / execution message to show in the error banner.
  final AppFailure? orderError;
  final bool canSubmit;

  @override
  bool operator ==(Object other) =>
      other is TicketView &&
      other.quantity == quantity &&
      other.estimate == estimate &&
      other.price == price &&
      other.quantityError == quantityError &&
      other.orderError == orderError &&
      other.canSubmit == canSubmit;

  @override
  int get hashCode => Object.hash(
    quantity,
    estimate,
    price,
    quantityError,
    orderError,
    canSubmit,
  );
}

@riverpod
TicketView ticketView(Ref ref, String symbol, OrderSide initialSide) {
  final ticket = ref.watch(orderTicketControllerProvider(symbol, initialSide));
  final price = ref.watch(
    quoteProvider(symbol).select((quote) => quote?.lastPrice),
  );
  final portfolio = ref.watch(portfolioControllerProvider).value;

  final quantity = QuantityParser.parse(ticket.quantityText);
  final estimate = switch (quantity) {
    ValidQuantity(:final value) when price != null =>
      price * Decimal.fromInt(value),
    _ => null,
  };

  final showFormatError = ticket.attempted || ticket.quantityText.isNotEmpty;
  final String? quantityError = switch (quantity) {
    InvalidQuantity(:final error) when showFormatError => error.message,
    _ => null,
  };

  AppFailure? orderError = ticket.submitError;
  if (orderError == null && quantity is ValidQuantity && portfolio != null) {
    final failure = TradingEngine.validate(
      portfolio: portfolio,
      symbol: symbol,
      side: ticket.side,
      quantity: quantity,
      price: price,
    );
    if (failure is! InvalidQuantityFailure) orderError = failure;
  }
  if (orderError == null && price == null) {
    orderError = const QuoteUnavailableFailure();
  }

  final canSubmit =
      !ticket.submitting &&
      portfolio != null &&
      quantity is ValidQuantity &&
      price != null &&
      (orderError == null || orderError == ticket.submitError);

  return TicketView(
    quantity: quantity,
    estimate: estimate,
    price: price,
    quantityError: quantityError,
    orderError: orderError,
    canSubmit: canSubmit,
  );
}
