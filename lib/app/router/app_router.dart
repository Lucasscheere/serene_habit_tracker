import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_providers.dart';
import '../../features/auth/domain/auth_state.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/habits/domain/habit.dart';
import '../../features/habits/presentation/archived_habits_screen.dart';
import '../../features/habits/presentation/habits_screen.dart';
import '../../features/habits/presentation/new_habit_screen.dart';
import '../../features/profile/presentation/pages/profile_screen.dart';
import '../../features/progress/presentation/progress_screen.dart';
import '../../features/today/presentation/today_screen.dart';
import 'app_shell.dart';
import 'auth_redirect.dart';
import 'routes.dart';

/// Roteador da aplicação, criado UMA única vez.
final routerProvider = Provider<GoRouter>((ref) {
  final authRefresh = ValueNotifier<AuthState>(ref.read(authStateProvider));
  ref.listen<AuthState>(
    authStateProvider,
    (_, next) => authRefresh.value = next,
  );
  ref.onDispose(authRefresh.dispose);

  final router = GoRouter(
    initialLocation: AppRoutes.initial,
    refreshListenable: authRefresh,
    redirect: (context, state) => authRedirect(
      // ref.read, e não watch: ler sem se inscrever evita recriar o roteador.
      authState: ref.read(authStateProvider),
      location: state.matchedLocation,
    ),
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.newHabit,
        builder: (context, state) => const NewHabitScreen(),
      ),
      GoRoute(
        path: AppRoutes.editHabit,
        builder: (context, state) =>
            NewHabitScreen(habit: state.extra as Habit?),
      ),
      GoRoute(
        path: AppRoutes.archivedHabits,
        builder: (context, state) => const ArchivedHabitsScreen(),
      ),
      // Telas com a barra inferior: um ramo para cada aba, na ordem da barra.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.today,
                builder: (context, state) => const TodayScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.habits,
                builder: (context, state) => const HabitsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.progress,
                builder: (context, state) => const ProgressScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);

  return router;
});
