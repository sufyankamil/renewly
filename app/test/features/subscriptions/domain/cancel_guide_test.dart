import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/features/subscriptions/domain/cancel_guide.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';

void main() {
  Subscription netflix({
    SubscribedVia via = SubscribedVia.website,
    String? cancelUrl = 'https://www.netflix.com/cancelplan',
    String? cancelSteps,
  }) => Subscription(
    id: 'n',
    name: 'Netflix',
    amountMinor: 5600,
    currency: 'AED',
    nextRenewalOn: DateTime(2027, 1, 7),
    subscribedVia: via,
    cancelUrl: cancelUrl,
    cancelSteps: cancelSteps,
  );

  test('a store purchase is cancelled in that store, not on the service website', () {
    final apple = CancelGuide.of(netflix(via: SubscribedVia.appStore));
    expect(apple.route, CancelRoute.appStore);
    expect(apple.url, CancelGuide.appStoreUrl);

    final google = CancelGuide.of(netflix(via: SubscribedVia.playStore));
    expect(google.route, CancelRoute.playStore);
    expect(google.url, CancelGuide.playStoreUrl);
  });

  test('a website purchase uses the service cancel page', () {
    final guide = CancelGuide.of(netflix());

    expect(guide.route, CancelRoute.website);
    expect(guide.url, Uri.parse('https://www.netflix.com/cancelplan'));
  });

  test('no page when the service has none, or it is not https', () {
    expect(CancelGuide.of(netflix(cancelUrl: null)).url, isNull);
    expect(CancelGuide.of(netflix(cancelUrl: 'http://netflix.com')).url, isNull);
    expect(CancelGuide.of(netflix(cancelUrl: 'not a link')).url, isNull);
    expect(CancelGuide.of(netflix(via: SubscribedVia.other)).route, CancelRoute.other);
  });

  test('the user notes are kept, trimmed, and blank notes are dropped', () {
    expect(CancelGuide.of(netflix(cancelSteps: '  Call the gym  ')).notes, 'Call the gym');
    expect(CancelGuide.of(netflix(cancelSteps: '   ')).notes, isNull);
  });
}
