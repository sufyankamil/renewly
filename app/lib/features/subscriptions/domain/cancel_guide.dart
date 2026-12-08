import 'package:renewly/features/subscriptions/domain/subscription.dart';

/// Where a subscription is cancelled, which decides the steps shown on `s-sub-detail`.
enum CancelRoute {
  /// iPhone Settings → your name → Subscriptions.
  appStore,

  /// Play Store → Profile → Payments & subscriptions → Subscriptions.
  playStore,

  /// The service's own account page.
  website,

  /// Unknown: only the user's own notes, if any.
  other,
}

/// How to cancel one subscription. Pure Dart.
class CancelGuide {
  const new({required this.route, this.url, this.notes});

  /// A subscription bought through a store is cancelled in that store, even when the
  /// service also has its own cancel page (Netflix bought on an iPhone is cancelled with
  /// Apple, not on netflix.com).
  factory of(Subscription subscription) {
    final notes = subscription.cancelSteps?.trim();
    final own = _https(subscription.cancelUrl);
    final (route, url) = switch (subscription.subscribedVia) {
      SubscribedVia.appStore => (CancelRoute.appStore, appStoreUrl),
      SubscribedVia.playStore => (CancelRoute.playStore, playStoreUrl),
      SubscribedVia.website => (CancelRoute.website, own),
      SubscribedVia.other => (CancelRoute.other, own),
    };
    return CancelGuide(
      route: route,
      url: url,
      notes: notes == null || notes.isEmpty ? null : notes,
    );
  }

  /// Where the subscription was bought, so where it is cancelled.
  final CancelRoute route;

  /// The page that manages or cancels it, when there is one. Always https.
  final Uri? url;

  /// The user's own cancel steps, if they wrote any.
  final String? notes;

  static final Uri appStoreUrl = Uri.parse('https://apps.apple.com/account/subscriptions');
  static final Uri playStoreUrl = Uri.parse('https://play.google.com/store/account/subscriptions');

  static Uri? _https(String? url) {
    if (url == null) return null;
    final uri = Uri.tryParse(url);
    return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty ? uri : null;
  }
}
