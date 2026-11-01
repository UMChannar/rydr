import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:rydr/core/router/routes.dart';
import 'package:rydr/core/theme/preview/theme_preview_page.dart';

typedef RouteGuard = String? Function(String location);

String? resolveRedirect(String location, List<RouteGuard> guards) {
  for (final guard in guards) {
    final target = guard(location);
    if (target != null && target != location) return target;
  }
  return null;
}

GoRouter createAppRouter({
  Listenable? refreshListenable,
  List<RouteGuard> guards = const [],
}) {
  return GoRouter(
    initialLocation: Routes.themePreview,
    refreshListenable: refreshListenable,
    redirect: (context, state) =>
        resolveRedirect(state.matchedLocation, guards),
    routes: [
      GoRoute(
        path: Routes.themePreview,
        name: Routes.themePreviewName,
        builder: (context, state) => const ThemePreviewPage(),
      ),
    ],
  );
}
