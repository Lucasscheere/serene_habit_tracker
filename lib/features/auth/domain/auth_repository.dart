import 'auth_state.dart';

/// Falha ao autenticar, com mensagem apropriada para exibição.
///
/// O cancelamento pelo usuário NÃO é uma falha

class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => 'AuthFailure: $message';
}

abstract interface class AuthRepository {
  Stream<AuthState> authStateChanges();

  Future<void> signInWithGoogle();

  Future<void> signOut();

  Future<void> deleteAccount();
}
