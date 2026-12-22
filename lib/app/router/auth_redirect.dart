import '../../features/auth/domain/auth_state.dart';
import 'routes.dart';

String? authRedirect({required AuthState authState, required String location}) {
  return switch (authState) {
    AuthUnknown() => location == AppRoutes.splash ? null : AppRoutes.splash,
    AuthUnauthenticated() =>
      location == AppRoutes.login ? null : AppRoutes.login,
    AuthAuthenticated() => _isEntryScreen(location) ? AppRoutes.today : null,
  };
}

bool _isEntryScreen(String location) =>
    location == AppRoutes.splash || location == AppRoutes.login;
