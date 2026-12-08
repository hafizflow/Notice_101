import 'package:go_router/go_router.dart';
import 'package:notice_101/features/notices/presentation/notices_screen.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

abstract final class AppRoutes {
  static const String notices = '/';
}

/// One route today. The notice opens in place (no detail route, per the
/// brief), but go_router gives deep links and future screens a home.
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.notices,
    routes: [
      GoRoute(
        path: AppRoutes.notices,
        builder: (context, state) => const NoticesScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
}
