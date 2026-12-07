import 'package:go_router/go_router.dart';
import 'package:renewly/core/router/app_routes.dart';
import 'package:renewly/features/home/presentation/views/home_view.dart';
import 'package:renewly/features/subscriptions/presentation/views/subscription_form_view.dart';
import 'package:renewly/features/subscriptions/presentation/views/subscription_pick_view.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

/// The app's route table. Public so widget tests can build a router on the same routes.
final appRoutes = <RouteBase>[
  GoRoute(path: AppRoutes.home, builder: (context, state) => const HomeView()),
  GoRoute(
    path: AppRoutes.newSubscription,
    builder: (context, state) => const SubscriptionPickView(),
    routes: [
      GoRoute(
        path: ':${AppRoutes.serviceParam}',
        builder: (context, state) {
          final service = state.pathParameters[AppRoutes.serviceParam];
          return SubscriptionFormView(
            serviceKey: service == AppRoutes.customService ? null : service,
          );
        },
      ),
    ],
  ),
];

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final router = GoRouter(routes: appRoutes);
  ref.onDispose(router.dispose);
  return router;
}
