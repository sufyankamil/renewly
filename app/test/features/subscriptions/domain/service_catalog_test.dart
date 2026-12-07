import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/features/subscriptions/domain/service_catalog.dart';

void main() {
  test('keys are unique snake_case and cancel links are https', () {
    final keys = ServiceCatalog.popular.map((s) => s.key).toList();
    expect(keys.toSet(), hasLength(keys.length));
    for (final service in ServiceCatalog.popular) {
      expect(service.key, matches(RegExp(r'^[a-z0-9_]+$')));
      if (service.cancelUrl != null) expect(service.cancelUrl, startsWith('https://'));
    }
  });

  test('byKey finds a service and returns null otherwise', () {
    expect(ServiceCatalog.byKey('netflix')?.name, 'Netflix');
    expect(ServiceCatalog.byKey('nope'), isNull);
    expect(ServiceCatalog.byKey(null), isNull);
  });

  test('search ignores case and spaces; empty query lists everything', () {
    expect(ServiceCatalog.search('  ').length, ServiceCatalog.popular.length);
    expect(ServiceCatalog.search('PRIME').map((s) => s.key), ['amazon_prime']);
    expect(ServiceCatalog.search('zzz'), isEmpty);
  });
}
