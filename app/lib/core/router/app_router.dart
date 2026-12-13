import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/router/app_routes.dart';
import 'package:renewly/core/services/document_scanner.dart';
import 'package:renewly/features/auth/domain/auth_repository.dart';
import 'package:renewly/features/auth/presentation/views/auth_view.dart';
import 'package:renewly/features/family/presentation/views/family_invite_view.dart';
import 'package:renewly/features/family/presentation/views/family_join_view.dart';
import 'package:renewly/features/family/presentation/views/family_view.dart';
import 'package:renewly/features/home/presentation/views/home_view.dart';
import 'package:renewly/features/items/presentation/views/item_detail_view.dart';
import 'package:renewly/features/items/presentation/views/item_edit_view.dart';
import 'package:renewly/features/items/presentation/views/item_form_view.dart';
import 'package:renewly/features/items/presentation/views/scan_pages_view.dart';
import 'package:renewly/features/items/presentation/views/vault_view.dart';
import 'package:renewly/features/onboarding/data/preferences_onboarding_repository.dart';
import 'package:renewly/features/onboarding/presentation/views/onboarding_view.dart';
import 'package:renewly/features/search/presentation/views/search_view.dart';
import 'package:renewly/features/settings/presentation/views/delete_account_view.dart';
import 'package:renewly/features/settings/presentation/views/settings_view.dart';
import 'package:renewly/features/subscriptions/presentation/views/subscription_detail_view.dart';
import 'package:renewly/features/subscriptions/presentation/views/subscription_edit_view.dart';
import 'package:renewly/features/subscriptions/presentation/views/subscription_form_view.dart';
import 'package:renewly/features/subscriptions/presentation/views/subscription_pick_view.dart';
import 'package:renewly/features/subscriptions/presentation/views/subscriptions_view.dart';
import 'package:renewly/shared/widgets/app_shell.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

/// Builds the app's router. Public so widget tests run the same routes.
///
/// Home, Subscriptions, Vault and Settings are tabs; Settings stays last. Every other screen
/// opens over the tabs, full screen, on
/// the root navigator, so going straight to one (from a notification later, say) still
/// leaves a tab underneath for the back button.
GoRouter createAppRouter({String initialLocation = AppRoutes.home}) {
  final rootKey = GlobalKey<NavigatorState>();
  String id(GoRouterState state) => state.pathParameters[AppRoutes.subscriptionIdParam]!;
  String documentId(GoRouterState state) => state.pathParameters[AppRoutes.documentIdParam]!;

  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: initialLocation,
    routes: [
      GoRoute(path: AppRoutes.onboarding, builder: (context, state) => const OnboardingView()),
      GoRoute(
        path: AppRoutes.signUp,
        builder: (context, state) => const AuthView(mode: AuthMode.signUp),
      ),
      GoRoute(
        path: AppRoutes.logIn,
        builder: (context, state) => const AuthView(mode: AuthMode.logIn),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: AppRoutes.home, builder: (context, state) => const HomeView())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.subscriptions,
                builder: (context, state) => const SubscriptionsView(),
                routes: [
                  // Listed before the detail route, so `new` is never read as an id.
                  GoRoute(
                    path: 'new',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => const SubscriptionPickView(),
                    routes: [
                      GoRoute(
                        path: ':${AppRoutes.serviceParam}',
                        parentNavigatorKey: rootKey,
                        builder: (context, state) {
                          final service = state.pathParameters[AppRoutes.serviceParam];
                          return SubscriptionFormView(
                            serviceKey: service == AppRoutes.customService ? null : service,
                          );
                        },
                      ),
                    ],
                  ),
                  GoRoute(
                    path: ':${AppRoutes.subscriptionIdParam}',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => SubscriptionDetailView(id: id(state)),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        parentNavigatorKey: rootKey,
                        builder: (context, state) => SubscriptionEditView(id: id(state)),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.vault,
                builder: (context, state) => const VaultView(),
                routes: [
                  // Listed before the detail route, so `new`, `scan`, `import` and `search` are
                  // never read as ids.
                  GoRoute(
                    path: 'new',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => const ItemFormView(),
                  ),
                  GoRoute(
                    path: 'scan',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => const ItemFormView(scanSource: ScanSource.camera),
                  ),
                  GoRoute(
                    path: 'import',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => const ItemFormView(scanSource: ScanSource.photos),
                  ),
                  GoRoute(
                    path: 'search',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => const SearchView(),
                  ),
                  GoRoute(
                    path: ':${AppRoutes.documentIdParam}',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => ItemDetailView(id: documentId(state)),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        parentNavigatorKey: rootKey,
                        builder: (context, state) => ItemEditView(id: documentId(state)),
                      ),
                      GoRoute(
                        path: 'pages',
                        parentNavigatorKey: rootKey,
                        builder: (context, state) => ScanPagesView(
                          id: documentId(state),
                          initialPage: int.tryParse(state.uri.queryParameters['page'] ?? '') ?? 0,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) => const SettingsView(),
                routes: [
                  GoRoute(
                    path: 'delete-account',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => const DeleteAccountView(),
                  ),
                  GoRoute(
                    path: 'family',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => const FamilyView(),
                    routes: [
                      GoRoute(
                        path: 'invite',
                        parentNavigatorKey: rootKey,
                        builder: (context, state) => const FamilyInviteView(),
                      ),
                      GoRoute(
                        path: 'join',
                        parentNavigatorKey: rootKey,
                        builder: (context, state) => const FamilyJoinView(),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  // Decided once at launch: onboarding until "Get started", Home after that.
  final onboarded = ref.read(onboardingRepositoryProvider).isComplete;
  final router = createAppRouter(
    initialLocation: onboarded ? AppRoutes.home : AppRoutes.onboarding,
  );
  ref.onDispose(router.dispose);
  return router;
}
