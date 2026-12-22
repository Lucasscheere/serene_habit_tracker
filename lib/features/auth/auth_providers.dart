import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/firebase_auth_repository.dart';
import 'domain/auth_repository.dart';
import 'domain/auth_state.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => FirebaseAuthRepository(),
);

final _authStreamProvider = StreamProvider<AuthState>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges(),
);

final authStateProvider = Provider<AuthState>((ref) {
  return ref
      .watch(_authStreamProvider)
      .when(
        data: (state) => state,
        loading: () => const AuthUnknown(),
        error: (_, _) => const AuthUnauthenticated(),
      );
});
