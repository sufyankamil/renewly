/// Every route path in one place. Screen IDs refer to `docs/wireframes/`.
abstract final class AppRoutes {
  /// Home timeline (`s-home`).
  static const home = '/';

  /// Onboarding (`s-onboard`), shown on first launch only, outside the tabs.
  static const onboarding = '/welcome';

  /// Create an account (`s-auth`), outside the tabs.
  static const signUp = '/account';

  /// Log in (`s-auth` with the title switched), outside the tabs.
  static const logIn = '/account/login';

  /// Subscriptions tab (`s-subs`).
  static const subscriptions = '/subscriptions';

  /// Settings tab (`s-settings`), the last tab.
  static const settings = '/settings';

  /// Delete account (`s-delete-account`, #105), opened over Settings.
  static const deleteAccount = '$settings/delete-account';

  /// Family sharing (`s-family`), opened over Settings.
  static const family = '$settings/family';

  /// Invite someone to the family (`s-family-invite`).
  static const familyInvite = '$family/invite';

  /// Join a family with a code (`s-family-join`).
  static const familyJoin = '$family/join';

  /// Service picker for a new subscription (`s-sub-pick`), opened over the tabs.
  static const newSubscription = '$subscriptions/new';

  /// Path parameter of [subscriptionForm]: a catalogue service key, or [customService].
  static const serviceParam = 'service';

  /// [serviceParam] value for a subscription that isn't in the catalogue.
  static const customService = 'custom';

  /// New subscription form (`s-sub-form`), pre-filled from the catalogue when [serviceKey]
  /// names a known service.
  static String subscriptionForm(String? serviceKey) =>
      '$newSubscription/${serviceKey ?? customService}';

  /// Path parameter of [subscriptionDetail]: the subscription's id.
  static const subscriptionIdParam = 'id';

  /// One subscription (`s-sub-detail`), opened over the tabs.
  static String subscriptionDetail(String id) => '$subscriptions/$id';

  /// Edit one subscription (`s-sub-form` in edit mode), opened over its detail screen.
  static String editSubscription(String id) => '${subscriptionDetail(id)}/edit';

  /// Vault tab (`s-vault`): documents by category.
  static const vault = '/vault';

  /// Search over documents and subscriptions (`s-search`), opened over the tabs.
  static const search = '$vault/search';

  /// New document, filled in by hand (`s-review`), opened over the tabs.
  static const newDocument = '$vault/new';

  /// New document from the document scanner (`s-scan`, then `s-review`), opened over the
  /// tabs.
  static const scanDocument = '$vault/scan';

  /// New document from existing photos, cropped like a scan (`s-add` "Import"), then
  /// `s-review`.
  static const importDocument = '$vault/import';

  /// Path parameter of [documentDetail]: the document's id.
  static const documentIdParam = 'id';

  /// One document (`s-doc-detail`), opened over the tabs.
  static String documentDetail(String id) => '$vault/$id';

  /// One document's scanned pages, full screen, opened over its detail screen.
  static String documentPages(String id) => '${documentDetail(id)}/pages';

  /// Edit one document, opened over its detail screen.
  static String editDocument(String id) => '${documentDetail(id)}/edit';
}
