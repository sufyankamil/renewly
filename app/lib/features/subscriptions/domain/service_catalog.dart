import 'package:renewly/features/subscriptions/domain/subscription.dart';

/// A well-known service offered on the picker (`s-sub-pick`).
class Service {
  const new({required this.key, required this.name, this.cancelUrl, this.usualVia});

  /// Stable id stored as `service_key`. Never rename: synced rows refer to it.
  final String key;

  /// Brand name. Not translated.
  final String name;

  /// Where the user manages or cancels the plan, when there is one stable page for it.
  final String? cancelUrl;

  /// Where this service is usually bought, used as the form's starting choice.
  final SubscribedVia? usualVia;
}

/// Bundled with the app, so the picker works offline.
///
/// Prices are not pre-filled: they differ by country, plan and currency, and a wrong default
/// is worse than an empty field.
abstract final class ServiceCatalog {
  static const popular = [
    Service(key: 'netflix', name: 'Netflix', cancelUrl: 'https://www.netflix.com/cancelplan'),
    Service(
      key: 'spotify',
      name: 'Spotify',
      cancelUrl: 'https://www.spotify.com/account/subscription/',
    ),
    Service(
      key: 'youtube_premium',
      name: 'YouTube Premium',
      cancelUrl: 'https://www.youtube.com/paid_memberships',
    ),
    Service(
      key: 'icloud_plus',
      name: 'iCloud+',
      cancelUrl: 'https://apps.apple.com/account/subscriptions',
      usualVia: SubscribedVia.appStore,
    ),
    Service(
      key: 'amazon_prime',
      name: 'Amazon Prime',
      cancelUrl: 'https://www.amazon.com/gp/primecentral',
    ),
    Service(key: 'chatgpt', name: 'ChatGPT'),
    Service(key: 'disney_plus', name: 'Disney+', cancelUrl: 'https://www.disneyplus.com/account'),
    Service(key: 'google_one', name: 'Google One'),
    Service(key: 'gym', name: 'Gym'),
  ];

  static Service? byKey(String? key) {
    if (key == null) return null;
    for (final service in popular) {
      if (service.key == key) return service;
    }
    return null;
  }

  /// Services whose name contains [query], ignoring case and surrounding spaces.
  static List<Service> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return popular;
    return [
      for (final service in popular)
        if (service.name.toLowerCase().contains(q)) service,
    ];
  }
}
