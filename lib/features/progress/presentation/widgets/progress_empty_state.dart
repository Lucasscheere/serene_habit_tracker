import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/theme.dart';

class ProgressEmptyState extends StatelessWidget {
  const ProgressEmptyState({super.key, required this.onGoToToday});

  final VoidCallback onGoToToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: colors.secondaryContainer,
                borderRadius: AppRadius.dialog,
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Icon(
                Icons.eco_outlined,
                size: 32,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Seu progresso começa aqui',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Conclua seu primeiro hábito na aba Hoje para acompanhar sua '
              'sequência e o ritmo das últimas semanas.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.lg + 8),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: onGoToToday,
                child: const Text(
                  'Ir para Hoje',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
