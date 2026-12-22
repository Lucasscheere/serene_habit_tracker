import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth_providers.dart';
import '../domain/auth_repository.dart';

final loginViewModelProvider = AsyncNotifierProvider<LoginViewModel, void>(
  LoginViewModel.new,
);

class LoginViewModel extends AsyncNotifier<void> {
  @override
  Future<void> build() async {
    // Estado inicial: ocioso. Nada a carregar.
  }

  Future<void> signInWithGoogle() async {
    // Ignora toques repetidos enquanto um login já está em andamento.
    if (state.isLoading) return;

    state = const AsyncLoading();
    try {
      await ref.read(authRepositoryProvider).signInWithGoogle();
      // Sucesso ou cancelamento: volta ao estado ocioso. Em caso de sucesso,
      // quem tira o usuário desta tela é o roteador, e não este método.
      state = const AsyncData(null);
    } on AuthFailure catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
    } catch (error, stackTrace) {
      // Falha inesperada: nunca expõe detalhes técnicos à interface.
      state = AsyncError(
        const AuthFailure('Ocorreu um erro inesperado. Tente novamente.'),
        stackTrace,
      );
    }
  }
}
