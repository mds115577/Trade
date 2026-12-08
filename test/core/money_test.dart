import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/constants/stock_catalogue.dart';
import 'package:trading_app/core/money/decimal_helpers.dart';
import 'package:trading_app/core/money/money_formatter.dart';
import 'package:trading_app/core/money/quantity_parser.dart';

Decimal d(String value) => Decimal.parse(value);

void main() {
  group('MoneyFormatter', () {
    test('uses Indian digit grouping and two decimals', () {
      expect(MoneyFormatter.inr(d('1000000')), '₹10,00,000.00');
      expect(MoneyFormatter.inr(d('123456789.5')), '₹12,34,56,789.50');
      expect(MoneyFormatter.inr(d('999.999')), '₹1,000.00');
      expect(MoneyFormatter.inr(d('0')), '₹0.00');
      expect(MoneyFormatter.inr(d('-1234.5')), '-₹1,234.50');
    });

    test('signed values and percentages', () {
      expect(MoneyFormatter.signedInr(d('12.3')), '+₹12.30');
      expect(MoneyFormatter.signedInr(d('-12.3')), '-₹12.30');
      expect(MoneyFormatter.signedChange(d('4.1')), '+4.10');
      expect(MoneyFormatter.signedChange(d('0')), '0.00');
      expect(MoneyFormatter.signedPercent(d('1.234')), '+1.23%');
      expect(MoneyFormatter.signedPercent(d('-0.405')), '-0.41%');
      expect(MoneyFormatter.signedPercent(d('0.001')), '0.00%');
    });

    test('quantity grouping', () {
      expect(MoneyFormatter.quantity(1000000), '10,00,000');
      expect(MoneyFormatter.quantity(42), '42');
    });
  });

  group('Decimals', () {
    test('percent is guarded against a zero base', () {
      expect(Decimals.percent(d('5'), Decimal.zero), Decimal.zero);
      expect(Decimals.percent(d('5'), d('200')), d('2.5'));
    });

    test('decimal arithmetic has no binary float drift', () {
      expect(d('0.1') + d('0.2'), d('0.3'));
      expect(d('1425.05') * Decimal.fromInt(3), d('4275.15'));
    });
  });

  group('QuantityParser', () {
    test('accepts positive whole numbers', () {
      expect(QuantityParser.parse('1'), const ValidQuantity(1));
      expect(QuantityParser.parse(' 25 '), const ValidQuantity(25));
      expect(QuantityParser.parse('007'), const ValidQuantity(7));
      expect(
        QuantityParser.parse('1000000'),
        const ValidQuantity(QuantityParser.maxQuantity),
      );
    });

    test('rejects empty, zero, negative, fractional and malformed input', () {
      expect(
        QuantityParser.parse(''),
        const InvalidQuantity(QuantityError.empty),
      );
      expect(
        QuantityParser.parse('0'),
        const InvalidQuantity(QuantityError.zero),
      );
      expect(
        QuantityParser.parse('000'),
        const InvalidQuantity(QuantityError.zero),
      );
      for (final input in ['-5', '1.5', '2.0', '1e3', 'abc', '1,000', '+3']) {
        expect(
          QuantityParser.parse(input),
          const InvalidQuantity(QuantityError.notWholeNumber),
          reason: input,
        );
      }
    });

    test('rejects oversized input without overflowing', () {
      expect(
        QuantityParser.parse('1000001'),
        const InvalidQuantity(QuantityError.tooLarge),
      );
      expect(
        QuantityParser.parse('99999999999999999999999999'),
        const InvalidQuantity(QuantityError.tooLarge),
      );
    });
  });

  test('catalogue holds exactly the ten assignment symbols', () {
    expect(StockCatalogue.symbols, [
      'RELIANCE',
      'TCS',
      'INFY',
      'HDFCBANK',
      'ICICIBANK',
      'SBIN',
      'ITC',
      'LT',
      'BHARTIARTL',
      'AXISBANK',
    ]);
    for (final stock in StockCatalogue.all) {
      expect(stock.seed > Decimal.zero, isTrue);
    }
  });
}
