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

// Each currency's own symbol, as people see it on prices: `$` for every dollar, `د.ك` for
// the Kuwaiti dinar. The ISO code still tells same-symbol currencies apart where it matters
// (pickers, Spend by currency, exports).
const _symbols = {
  'USD': r'$',
  'CAD': r'$',
  'AUD': r'$',
  'NZD': r'$',
  'SGD': r'$',
  'HKD': r'$',
  'MXN': r'$',
  'BRL': r'R$',
  'EUR': '€',
  'GBP': '£',
  'JPY': '¥',
  'CNY': '¥',
  'INR': '₹',
  'PKR': '₨',
  'LKR': '₨',
  'NPR': '₨',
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
  'ZAR': 'R',
  'CHF': 'CHF',
  'AED': 'د.إ',
  'SAR': 'ر.س',
  'QAR': 'ر.ق',
  'KWD': 'د.ك',
  'BHD': 'د.ب',
  'OMR': 'ر.ع.',
  'JOD': 'د.ا',
  'IQD': 'ع.د',
  'EGP': 'ج.م',
};

// Arabic letters: a symbol written in them is kept apart from the digits around it.
final _rtl = RegExp('[\u0600-\u06FF]');
final _letter = RegExp(r'\p{L}', unicode: true);

/// The symbol shown before amounts in [currency]: `₹` for INR, `د.ك` for KWD. Currencies
/// without a well-known symbol show their code.
String currencySymbol(String currency) {
  final code = currency.toUpperCase();
  return _symbols[code] ?? code;
}

/// [currency] for a picker: its symbol, then its code (`₹ INR`, `د.ك KWD`), or the code
/// alone when it has no other symbol (`CHF`).
String currencyLabel(String currency) {
  final code = currency.toUpperCase();
  final symbol = currencySymbol(code);
  if (symbol == code) return code;
  return _rtl.hasMatch(symbol) ? '\u2068$symbol\u2069 $code' : '$symbol $code';
}

/// Formats minor units for display, with the currency's symbol and thousands separators:
/// `180000, 'INR'` → `₹1,800.00`, `1234567, 'KWD'` → `د.ك 1,234.567`. A symbol made of
/// letters gets a space; one in Arabic script is wrapped in Unicode isolates (FSI…PDI) so it
/// stays before the amount in left-to-right text. Input fields use [formatAmountMinor], and
/// exports the plain amount with the ISO code.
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
  var symbol = currencySymbol(currency);
  final gap = _letter.hasMatch(symbol) ? ' ' : '';
  if (_rtl.hasMatch(symbol)) symbol = '\u2068$symbol\u2069';
  return '$sign$symbol$gap$grouped$fraction';
}

int _pow10(int exponent) {
  var result = 1;
  for (var i = 0; i < exponent; i++) {
    result *= 10;
  }
  return result;
}
