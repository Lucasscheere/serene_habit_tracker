import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../domain/auth_repository.dart';
import '../domain/auth_state.dart';
import '../domain/auth_user.dart';

/// Implementação de [AuthRepository] sobre Firebase Auth e Google Sign-In.
///
/// É a única classe que conhece esses dois pacotes.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({
    FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
  }) : _auth = firebaseAuth ?? FirebaseAuth.instance,
       _google = googleSignIn ?? GoogleSignIn.instance;

  final FirebaseAuth _auth;
  final GoogleSignIn _google;

  Future<void>? _googleInitialization;

  /// O Google Sign-In 7.x exige uma única chamada a `initialize`.
  /// A inicialização é feita de forma preguiçosa e memorizada.
  Future<void> _ensureGoogleInitialized() async {
    final future = _googleInitialization ??= _google.initialize();
    try {
      await future;
    } catch (_) {
      _googleInitialization = null; // permite nova tentativa após falha
      rethrow;
    }
  }

  @override
  Stream<AuthState> authStateChanges() {
    return _auth.authStateChanges().map<AuthState>(
      (user) => user == null
          ? const AuthUnauthenticated()
          : AuthAuthenticated(_toAuthUser(user)),
    );
  }

  @override
  Future<void> signInWithGoogle() async {
    try {
      final credential = await _authenticateWithGoogle();
      if (credential == null) return;
      await _auth.signInWithCredential(credential);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return;
      throw const AuthFailure(
        'Não foi possível entrar com o Google. Tente novamente.',
      );
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_messageFor(e));
    }
  }

  Future<OAuthCredential?> _authenticateWithGoogle() async {
    await _ensureGoogleInitialized();

    if (!_google.supportsAuthenticate()) {
      throw const AuthFailure(
        'O login com Google não é suportado nesta plataforma.',
      );
    }

    final account = await _google.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null) {
      throw const AuthFailure(
        'Não foi possível obter as credenciais do Google. Tente novamente.',
      );
    }

    return GoogleAuthProvider.credential(idToken: idToken);
  }

  @override
  Future<void> signOut() async {
    // Firebase primeiro: o estado muda imediatamente e o roteador reage.
    await _auth.signOut();
    // Limpar a conta em cache do Google é melhor esforço; sua falha
    // não deve impedir o encerramento da sessão.
    try {
      await _ensureGoogleInitialized();
      await _google.signOut();
    } catch (_) {}
  }

  @override
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await user.delete();
    } on FirebaseAuthException catch (e) {
      if (e.code != 'requires-recent-login') {
        throw AuthFailure(_messageFor(e));
      }

      try {
        final credential = await _authenticateWithGoogle();
        if (credential == null) return;
        await user.reauthenticateWithCredential(credential);
        await user.delete();
      } on GoogleSignInException catch (signInError) {
        if (signInError.code == GoogleSignInExceptionCode.canceled) {
          throw const AuthFailure(
            'Reautenticação cancelada. A conta não foi excluída.',
          );
        }
        throw const AuthFailure(
          'Não foi possível confirmar sua identidade. Tente novamente.',
        );
      } on FirebaseAuthException catch (reauthError) {
        throw AuthFailure(_messageFor(reauthError));
      }
    }

    try {
      await _ensureGoogleInitialized();
      await _google.signOut();
    } catch (_) {}
  }

  AuthUser _toAuthUser(User user) => AuthUser(
    id: user.uid,
    displayName: user.displayName,
    email: user.email,
    photoUrl: user.photoURL,
  );

  String _messageFor(FirebaseAuthException e) {
    switch (e.code) {
      case 'network-request-failed':
        return 'Sem conexão com a internet. Verifique a rede e tente novamente.';
      case 'user-disabled':
        return 'Esta conta foi desativada.';
      case 'account-exists-with-different-credential':
        return 'Já existe uma conta com este e-mail usando outro método de acesso.';
      case 'invalid-credential':
        return 'As credenciais são inválidas ou expiraram. Tente novamente.';
      default:
        return 'Não foi possível entrar. Tente novamente.';
    }
  }
}
