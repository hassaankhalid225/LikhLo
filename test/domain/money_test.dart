import 'package:flutter_test/flutter_test.dart';
import 'package:likhlo/domain/money.dart';

void main() {
  group('parseAmount accepts', () {
    const cases = {
      '1': 100,
      '1500': 150000,
      '1500.5': 150050,
      '1500.50': 150050,
      '0.01': 1,
      '.5': 50,
      '5.': 500,
      ' 1 500 ': 150000,
      '0007': 700,
      '1,234': 123400,
      '1,234,567.89': 123456789,
      '12,34,567': 123456700,
      '1,00,000': 10000000,
      '۱۵۰۰': 150000,
      '١٥٠٠٫٥٠': 150050,
      '۱٬۵۰۰': 150000,
      '999999999999.99': maxEntryPaisa,
      // Would be wrong with doubles: 1.15 * 100 == 114.99999999999999.
      '1.15': 115,
      '4.35': 435,
    };
    cases.forEach((text, paisa) {
      test('"$text"', () {
        final r = parseAmount(text);
        expect(r.error, isNull);
        expect(r.paisa, paisa);
      });
    });
  });

  group('parseAmount rejects', () {
    const cases = {
      '': AmountError.empty,
      '   ': AmountError.empty,
      '.': AmountError.invalid,
      '-5': AmountError.invalid,
      '+5': AmountError.invalid,
      'abc': AmountError.invalid,
      '1e5': AmountError.invalid,
      '1.2.3': AmountError.invalid,
      '12,50': AmountError.invalid,
      '1,2345': AmountError.invalid,
      ',500': AmountError.invalid,
      '0': AmountError.zero,
      '0.00': AmountError.zero,
      '1.234': AmountError.tooManyDecimals,
      '1000000000000': AmountError.tooLarge,
      '99999999999999999999999': AmountError.tooLarge,
    };
    cases.forEach((text, error) {
      test('"$text"', () => expect(parseAmount(text).error, error));
    });
  });

  test('formatPaisa', () {
    expect(formatPaisa(0), '0');
    expect(formatPaisa(5), '0.05');
    expect(formatPaisa(100), '1');
    expect(formatPaisa(150050), '1,500.50');
    expect(formatPaisa(-123456789), '1,234,567.89');
    expect(formatPaisa(99900), '999');
    expect(formatPaisa(123456700, grouping: false), '1234567');
  });

  test('formatted amounts parse back to the same value', () {
    for (final p in [1, 99, 100, 101, 123456, 100000000, maxEntryPaisa]) {
      expect(parseAmount(formatPaisa(p)).paisa, p);
      expect(parseAmount(formatPaisa(p, grouping: false)).paisa, p);
    }
  });

  test('formatMoney isolates direction', () {
    expect(formatMoney(150000, 'Rs'), '\u2066Rs\u00A01,500\u2069');
  });
}
