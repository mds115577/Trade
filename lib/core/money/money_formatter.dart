import 'package:decimal/decimal.dart';

/// Formats Decimal money values with Indian digit grouping
/// (e.g. `₹10,00,000.00`) without converting to binary floating point.
abstract final class MoneyFormatter {
  static const String rupee = '₹';

  /// `₹1,23,456.78`, or `-₹1,23,456.78` for negative values.
  static String inr(Decimal value) {
    final negative = value < Decimal.zero;
    return '${negative ? '-' : ''}$rupee${_grouped(value.abs(), 2)}';
  }

  /// `+₹1,234.50` / `-₹1,234.50` / `₹0.00`.
  static String signedInr(Decimal value) {
    if (value > Decimal.zero) return '+${inr(value)}';
    return inr(value);
  }

  /// Price without currency symbol: `1,425.05`.
  static String price(Decimal value) {
    final negative = value < Decimal.zero;
    return '${negative ? '-' : ''}${_grouped(value.abs(), 2)}';
  }

  /// Signed price change: `+12.35`, `-4.10`, `0.00`.
  static String signedChange(Decimal value) {
    final text = price(value);
    return value > Decimal.zero ? '+$text' : text;
  }

  /// Signed percentage with two decimals: `+1.23%`, `-0.40%`, `0.00%`.
  static String signedPercent(Decimal value) {
    final rounded = value.round(scale: 2);
    final text = '${_grouped(rounded.abs(), 2)}%';
    if (rounded > Decimal.zero) return '+$text';
    if (rounded < Decimal.zero) return '-$text';
    return text;
  }

  /// Whole-number quantity with Indian grouping: `10,00,000`.
  static String quantity(int value) {
    final negative = value < 0;
    return '${negative ? '-' : ''}${_groupIndian(value.abs().toString())}';
  }

  static String _grouped(Decimal nonNegative, int fractionDigits) {
    final fixed = nonNegative.toStringAsFixed(fractionDigits);
    final dot = fixed.indexOf('.');
    final integerPart = dot == -1 ? fixed : fixed.substring(0, dot);
    final fraction = dot == -1 ? '' : fixed.substring(dot);
    return '${_groupIndian(integerPart)}$fraction';
  }

  /// Indian grouping: last three digits, then groups of two.
  static String _groupIndian(String digits) {
    if (digits.length <= 3) return digits;
    final lastThree = digits.substring(digits.length - 3);
    var rest = digits.substring(0, digits.length - 3);
    final groups = <String>[];
    while (rest.length > 2) {
      groups.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) groups.insert(0, rest);
    return '${groups.join(',')},$lastThree';
  }
}
