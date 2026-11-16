import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../pages/game_page.dart';
import '../pages/login_page.dart';
import '../pages/progress_page.dart';
import '../pages/settings_page.dart';
import '../pages/shell_page.dart';
import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart';

const loginPath = '/login';

const branchPaths = ['/play', '/progress', '/settings'];

const _kLastBranch = 'nav.lastBranch';

void saveLastBranch(WidgetRef ref, int index) {
  final prefs = ref.read(sharedPreferencesProvider);
  if (prefs.getInt(_kLastBranch) != index) prefs.setInt(_kLastBranch, index);
}

final routerProvider = Provider<GoRouter>((ref) {
  final prefs = ref.read(sharedPreferencesProvider);

  String lastLocation() {
    final index = prefs.getInt(_kLastBranch) ?? 0;
    return branchPaths[index.clamp(0, branchPaths.length - 1)];
  }

  // refaz o redirecionamento quando o login muda
  final authChanges = ValueNotifier<int>(0);
  ref.listen(currentUserProvider, (_, _) => authChanges.value++);
  ref.onDispose(authChanges.dispose);

  final router = GoRouter(
    initialLocation: lastLocation(),
    refreshListenable: authChanges,
    redirect: (context, state) {
      final loggedIn = ref.read(currentUserProvider) != null;
      final atLogin = state.matchedLocation == loginPath;
      if (!loggedIn) return atLogin ? null : loginPath;
      if (atLogin) return lastLocation();
      return null;
    },
    routes: [
      GoRoute(
        path: loginPath,
        builder: (context, state) => const LoginPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            ShellPage(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: branchPaths[0],
              builder: (context, state) => const GamePage(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: branchPaths[1],
              builder: (context, state) => const ProgressPage(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: branchPaths[2],
              builder: (context, state) => const SettingsPage(),
            ),
          ]),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
