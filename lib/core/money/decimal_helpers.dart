import 'package:decimal/decimal.dart';

/// Shared Decimal constants and helpers. All money maths goes through
/// [Decimal]; binary doubles are never used for financial values.
abstract final class Decimals {
  static final Decimal zero = Decimal.zero;
  static final Decimal hundred = Decimal.fromInt(100);

  /// Scale used for intermediate results of non-terminating divisions.
  static const int divisionScale = 12;

  /// Scale at which average cost is stored (₹ to 1/100th of a paisa).
  static const int averageCostScale = 4;

  /// Scale for money values (paise).
  static const int moneyScale = 2;

  static Decimal fromInt(int value) => Decimal.fromInt(value);

  /// Divides [numerator] by [denominator], truncating non-terminating results
  /// to [scale] digits. Throws [ArgumentError] when [denominator] is zero.
  static Decimal divide(
    Decimal numerator,
    Decimal denominator, {
    int scale = divisionScale,
  }) {
    if (denominator == Decimal.zero) {
      throw ArgumentError.value(denominator, 'denominator', 'Must not be zero');
    }
    return (numerator / denominator).toDecimal(scaleOnInfinitePrecision: scale);
  }

  /// `part / whole × 100`, or zero when [whole] is zero.
  static Decimal percent(Decimal part, Decimal whole) {
    if (whole == Decimal.zero) return Decimal.zero;
    return divide(part * hundred, whole);
  }

  /// Rounds half-up to paise.
  static Decimal roundMoney(Decimal value) => value.round(scale: moneyScale);
}
