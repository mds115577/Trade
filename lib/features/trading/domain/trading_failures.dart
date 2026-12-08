import 'package:decimal/decimal.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/money/money_formatter.dart';
import '../../../core/money/quantity_parser.dart';

class InvalidQuantityFailure extends AppFailure {
  const InvalidQuantityFailure(this.error);
  final QuantityError error;

  @override
  String get message => error.message;
}

class UnknownStockFailure extends AppFailure {
  const UnknownStockFailure(this.symbol);
  final String symbol;

  @override
  String get message => '$symbol is not a supported stock.';
}

class QuoteUnavailableFailure extends AppFailure {
  const QuoteUnavailableFailure();

  @override
  String get message =>
      'Latest price is temporarily unavailable. Please try again.';
}

class InsufficientFundsFailure extends AppFailure {
  const InsufficientFundsFailure({
    required this.available,
    required this.required,
  });
  final Decimal available;
  final Decimal required;

  @override
  String get message =>
      'Insufficient balance. Available: ${MoneyFormatter.inr(available)}';
}

class InsufficientHoldingsFailure extends AppFailure {
  const InsufficientHoldingsFailure({required this.symbol, required this.held});
  final String symbol;
  final int held;

  @override
  String get message =>
      'You hold only ${MoneyFormatter.quantity(held)} '
      '${held == 1 ? 'share' : 'shares'} of $symbol.';
}

class OrderInProgressFailure extends AppFailure {
  const OrderInProgressFailure();

  @override
  String get message => 'An order is already being processed.';
}

class OrderNotSavedFailure extends AppFailure {
  const OrderNotSavedFailure([this.cause]);
  final Object? cause;

  @override
  String get message =>
      'Order could not be saved. No order was confirmed; please retry.';
}
