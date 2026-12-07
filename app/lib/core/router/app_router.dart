import 'package:go_router/go_router.dart';
import 'package:renewly/core/router/app_routes.dart';
import 'package:renewly/features/home/presentation/views/home_view.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final router = GoRouter(
    routes: [GoRoute(path: AppRoutes.home, builder: (context, state) => const HomeView())],
  );
  ref.onDispose(router.dispose);
  return router;
}
