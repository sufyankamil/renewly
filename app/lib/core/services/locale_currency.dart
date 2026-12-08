import 'dart:ui' show PlatformDispatcher;

import 'package:intl/intl.dart';
import 'package:renewly/core/utils/money.dart';
import 'package:renewly/features/settings/data/drift_settings_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'locale_currency.g.dart';

/// The currency a new subscription starts with: the one picked in Settings, else the one for
/// the device's region. Override in tests.
@riverpod
String defaultCurrency(Ref ref) =>
    ref.watch(appSettingsProvider).value?.currency ?? ref.watch(deviceCurrencyProvider);

/// The currency for the device's region, or USD. Override in tests.
@riverpod
String deviceCurrency(Ref ref) {
  final locale = PlatformDispatcher.instance.locale;
  if (locale.countryCode == null) return commonCurrencies.first;
  try {
    return NumberFormat.simpleCurrency(locale: locale.toString()).currencyName ??
        commonCurrencies.first;
  } on Object {
    // intl has no data for this locale.
    return commonCurrencies.first;
  }
}
