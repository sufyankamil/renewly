/// Money helpers. Amounts are integer minor units plus an ISO 4217 code (AGENTS.md §5).
/// Pure Dart: no Flutter imports.
library;

/// Currencies offered first in the currency picker. Any valid ISO code can still be stored.
const commonCurrencies = [
  'USD',
  'EUR',
  'GBP',
  'AED',
  'SAR',
  'QAR',
  'KWD',
  'BHD',
  'OMR',
  'INR',
  'PKR',
  'EGP',
  'CAD',
  'AUD',
  'SGD',
  'JPY',
  'CHF',
];

// ISO 4217 currencies whose minor unit is not 2 digits.
const _zeroDecimal = {
  'BIF', 'CLP', 'DJF', 'GNF', 'ISK', 'JPY', 'KMF', 'KRW', 'PYG', //
  'RWF', 'UGX', 'UYI', 'VND', 'VUV', 'XAF', 'XOF', 'XPF',
};
const _threeDecimal = {'BHD', 'IQD', 'JOD', 'KWD', 'LYD', 'OMR', 'TND'};

/// How many digits follow the decimal point in [currency] (2 for most, 0 for JPY, 3 for KWD).
int minorDigits(String currency) {
  final code = currency.toUpperCase();
  if (_zeroDecimal.contains(code)) return 0;
  if (_threeDecimal.contains(code)) return 3;
  return 2;
}

/// Parses user input such as `56`, `56.5` or `1,299.00` into minor units of [currency].
///
/// Returns null when the text is empty, negative, not a number, or has more decimal places
/// than the currency allows. Never goes through `double`, so there are no rounding errors.
int? parseAmountMinor(String text, String currency) {
  final cleaned = text.trim().replaceAll(',', '').replaceAll(' ', '');
  final match = RegExp(r'^(\d{1,9})(?:\.(\d*))?$').firstMatch(cleaned);
  if (match == null) return null;

  final digits = minorDigits(currency);
  final fraction = match.group(2) ?? '';
  if (fraction.length > digits) return null;

  final major = int.parse(match.group(1)!);
  final minor = fraction.isEmpty ? 0 : int.parse(fraction.padRight(digits, '0'));
  return major * _pow10(digits) + minor;
}

/// Formats minor units as a plain decimal string for an input field, e.g. `5600` → `56.00`.
String formatAmountMinor(int amountMinor, String currency) {
  final digits = minorDigits(currency);
  if (digits == 0) return '$amountMinor';
  final factor = _pow10(digits);
  final major = amountMinor ~/ factor;
  final minor = (amountMinor % factor).toString().padLeft(digits, '0');
  return '$major.$minor';
}

// Display symbols that can't be mistaken for another currency: dollars carry their country,
// and Gulf currencies use the Latin abbreviations seen on local prices and receipts.
const _symbols = {
  'USD': r'US$',
  'CAD': r'CA$',
  'AUD': r'A$',
  'NZD': r'NZ$',
  'SGD': r'S$',
  'HKD': r'HK$',
  'EUR': '€',
  'GBP': '£',
  'JPY': '¥',
  'CNY': 'CN¥',
  'INR': '₹',
  'PKR': 'Rs',
  'LKR': 'Rs',
  'NPR': 'Rs',
  'BDT': '৳',
  'PHP': '₱',
  'KRW': '₩',
  'NGN': '₦',
  'TRY': '₺',
  'ILS': '₪',
  'VND': '₫',
  'THB': '฿',
  'UAH': '₴',
  'RUB': '₽',
  'EGP': 'E£',
  'AED': 'AED',
  'SAR': 'SR',
  'QAR': 'QR',
  'KWD': 'KD',
  'BHD': 'BD',
  'OMR': 'RO',
  'JOD': 'JD',
  'CHF': 'CHF',
  'ZAR': 'R',
  'BRL': r'R$',
  'MXN': r'MX$',
};

/// The symbol shown before amounts in [currency]: `₹` for INR, `KD` for KWD. Currencies
/// without a well-known symbol show their code.
String currencySymbol(String currency) {
  final code = currency.toUpperCase();
  return _symbols[code] ?? code;
}

/// Formats minor units for display, with the currency's symbol and thousands separators:
/// `180000, 'INR'` → `₹1,800.00`, `1234567, 'KWD'` → `KD 1,234.567`. A symbol that ends in a
/// letter gets a space. Input fields use [formatAmountMinor], and exports the plain amount
/// with the ISO code.
String formatMoney(int amountMinor, String currency) {
  final sign = amountMinor < 0 ? '-' : '';
  final plain = formatAmountMinor(amountMinor.abs(), currency);
  final dot = plain.indexOf('.');
  final whole = dot < 0 ? plain : plain.substring(0, dot);
  final fraction = dot < 0 ? '' : plain.substring(dot);
  final grouped = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) grouped.write(',');
    grouped.write(whole[i]);
  }
  final symbol = currencySymbol(currency);
  final gap = RegExp(r'[A-Za-z]$').hasMatch(symbol) ? ' ' : '';
  return '$sign$symbol$gap$grouped$fraction';
}

int _pow10(int exponent) {
  var result = 1;
  for (var i = 0; i < exponent; i++) {
    result *= 10;
  }
  return result;
}
