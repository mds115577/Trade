import 'package:flutter/foundation.dart';

import 'money_formatter.dart';

/// Why a quantity input was rejected.
enum QuantityError {
  empty,
  notWholeNumber,
  zero,
  tooLarge;

  String get message => switch (this) {
    QuantityError.tooLarge =>
      'Maximum quantity per order is '
          '${MoneyFormatter.quantity(QuantityParser.maxQuantity)} shares.',
    _ => 'Enter a whole-number quantity greater than zero.',
  };
}

@immutable
sealed class QuantityParseResult {
  const QuantityParseResult();
}

final class ValidQuantity extends QuantityParseResult {
  const ValidQuantity(this.value);
  final int value;

  @override
  bool operator ==(Object other) =>
      other is ValidQuantity && other.value == value;

  @override
  int get hashCode => value.hashCode;
}

final class InvalidQuantity extends QuantityParseResult {
  const InvalidQuantity(this.error);
  final QuantityError error;

  @override
  bool operator ==(Object other) =>
      other is InvalidQuantity && other.error == error;

  @override
  int get hashCode => error.hashCode;
}

/// Strict parser for order quantities: digits only, positive, bounded.
///
/// Fractional input is rejected rather than rounded, and the length is checked
/// before parsing so oversized input can never overflow an `int`.
abstract final class QuantityParser {
  static const int maxQuantity = 1000000;
  static final RegExp _digitsOnly = RegExp(r'^[0-9]+$');

  static QuantityParseResult parse(String raw) {
    final input = raw.trim();
    if (input.isEmpty) return const InvalidQuantity(QuantityError.empty);
    if (!_digitsOnly.hasMatch(input)) {
      return const InvalidQuantity(QuantityError.notWholeNumber);
    }
    final significant = input.replaceFirst(RegExp(r'^0+'), '');
    if (significant.isEmpty) return const InvalidQuantity(QuantityError.zero);
    if (significant.length > maxQuantity.toString().length) {
      return const InvalidQuantity(QuantityError.tooLarge);
    }
    final value = int.parse(significant);
    if (value > maxQuantity) {
      return const InvalidQuantity(QuantityError.tooLarge);
    }
    return ValidQuantity(value);
  }
}
