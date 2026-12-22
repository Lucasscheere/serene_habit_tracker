import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:serene_habit_tracker/app/theme/app_theme.dart';

import 'router/app_router.dart';

/// Raiz visual do aplicativo.
class SereneApp extends ConsumerWidget {
  const SereneApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // O roteador é uma instância única e estável; observá-lo aqui não
    // provoca recriações.
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Serene',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      theme: AppTheme.light,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}
