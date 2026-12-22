import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth/auth_providers.dart';
import '../../auth/domain/auth_state.dart';
import '../../../shared/widgets/serene_app_bar.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    final label = switch (authState) {
      AuthAuthenticated(:final user) =>
        user.displayName ?? user.email ?? user.id,
      _ => '',
    };

    return Scaffold(
      appBar: const SereneAppBar(title: 'Hoje'),
      body: Center(
        child: Text(
          label.isEmpty ? 'Hoje' : 'Olá, $label',
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    );
  }
}
