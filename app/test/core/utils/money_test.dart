import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/core/utils/money.dart';

void main() {
  test('minor digits follow ISO 4217', () {
    expect(minorDigits('AED'), 2);
    expect(minorDigits('usd'), 2);
    expect(minorDigits('JPY'), 0);
    expect(minorDigits('KWD'), 3);
  });

  group('parseAmountMinor', () {
    test('parses whole and decimal amounts without floating point', () {
      expect(parseAmountMinor('56', 'AED'), 5600);
      expect(parseAmountMinor('56.5', 'AED'), 5650);
      expect(parseAmountMinor(' 1,299.99 ', 'USD'), 129999);
      expect(parseAmountMinor('0.10', 'USD'), 10);
      expect(parseAmountMinor('12.', 'USD'), 1200);
      expect(parseAmountMinor('0', 'USD'), 0);
    });

    test('respects the currency minor unit', () {
      expect(parseAmountMinor('1500', 'JPY'), 1500);
      expect(parseAmountMinor('1500.5', 'JPY'), isNull);
      expect(parseAmountMinor('3.125', 'KWD'), 3125);
      expect(parseAmountMinor('3.125', 'USD'), isNull);
    });

    test('rejects empty, negative and non-numeric input', () {
      for (final text in ['', '  ', '-5', 'abc', '5.5.5', '1e3', '.5']) {
        expect(parseAmountMinor(text, 'USD'), isNull, reason: text);
      }
    });
  });

  test('formatAmountMinor is the inverse for input fields', () {
    expect(formatAmountMinor(5600, 'AED'), '56.00');
    expect(formatAmountMinor(5, 'USD'), '0.05');
    expect(formatAmountMinor(1500, 'JPY'), '1500');
    expect(formatAmountMinor(3125, 'KWD'), '3.125');
  });

  test('formatMoney adds the currency symbol and thousands separators', () {
    expect(formatMoney(180000, 'INR'), '₹1,800.00');
    expect(formatMoney(5600, 'AED'), '\u2068د.إ\u2069 56.00');
    expect(formatMoney(0, 'USD'), r'$0.00');
    expect(formatMoney(123456789, 'USD'), r'$1,234,567.89');
    expect(formatMoney(1500000, 'JPY'), '¥1,500,000');
    expect(formatMoney(1234567, 'KWD'), '\u2068د.ك\u2069 1,234.567');
    expect(formatMoney(2500, 'CHF'), 'CHF 25.00');
    expect(formatMoney(-250000, 'EUR'), '-€2,500.00');
    expect(currencyLabel('KWD'), '\u2068د.ك\u2069 KWD');
    expect(currencyLabel('INR'), '₹ INR');
    expect(currencyLabel('CHF'), 'CHF');
    // No well-known symbol: the code, with a space.
    expect(formatMoney(5000, 'XYZ'), 'XYZ 50.00');
  });
}
