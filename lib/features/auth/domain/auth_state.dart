import "auth_user.dart";

sealed class AuthState {
  const AuthState();
}

/// Sessão está sendo restaurada (splash)
final class AuthUnknown extends AuthState {
  const AuthUnknown();
}

/// Não há sessão ativa
final class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

/// Há sessão ativa para [user].
final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.user);

  final AuthUser user;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthAuthenticated && other.user == user;

  @override
  int get hashCode => user.hashCode;
}
