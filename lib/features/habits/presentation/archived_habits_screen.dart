import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';
import '../domain/habit.dart';
import '../habits_providers.dart';
import 'widgets/habit_formatters.dart';

const _monthShort = <int, String>{
  1: 'jan',
  2: 'fev',
  3: 'mar',
  4: 'abr',
  5: 'mai',
  6: 'jun',
  7: 'jul',
  8: 'ago',
  9: 'set',
  10: 'out',
  11: 'nov',
  12: 'dez',
};

String _formatArchivedDate(DateTime date) {
  final day = Habit.dayOf(date);
  return 'Arquivado em ${day.day.toString().padLeft(2, '0')} ${_monthShort[day.month]}';
}

class ArchivedHabitsScreen extends ConsumerWidget {
  const ArchivedHabitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final habitsAsync = ref.watch(habitsStreamProvider);

    return Scaffold(
      appBar: AppBar(),
      body: habitsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Não foi possível carregar os hábitos arquivados.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: AppSpacing.md),
                OutlinedButton(
                  onPressed: () => ref.invalidate(habitsStreamProvider),
                  child: const Text('Tentar novamente'),
                ),
              ],
            ),
          ),
        ),
        data: (habits) {
          final archived = habits.where((h) => h.isArchived).toList();
          if (archived.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.archive_outlined,
                      size: 40,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Nenhum hábito arquivado',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Hábitos que você pausar ou concluir aparecerão aqui '
                      'para você restaurar quando quiser.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontSize: 13,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    OutlinedButton(
                      onPressed: () => context.pop(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.md,
                        ),
                        side: BorderSide(color: colors.outlineVariant),
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppRadius.button,
                        ),
                      ),
                      child: Text(
                        'Voltar para Meus Hábitos',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: colors.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenMargin,
              AppSpacing.sm,
              AppSpacing.screenMargin,
              AppSpacing.lg,
            ),
            children: [
              Text(
                'Hábitos pausados ou concluídos ficam guardados aqui. Você '
                'pode restaurá-los quando quiser.',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontSize: 14,
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              for (final habit in archived) ...[
                _ArchivedHabitCard(
                  habit: habit,
                  onRestore: () => _restore(context, ref, habit),
                  onDelete: () => _confirmDelete(context, ref, habit),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
            ],
          );
        },
      ),
    );
  }

  Future<void> _restore(
    BuildContext context,
    WidgetRef ref,
    Habit habit,
  ) async {
    final repository = ref.read(habitRepositoryProvider);
    if (repository == null) return;

    try {
      await repository.unarchive(habit.id);
      await ref
          .read(habitNotificationServiceProvider)
          .syncHabit(
            Habit(
              id: habit.id,
              name: habit.name,
              weekdays: habit.weekdays,
              createdAt: habit.createdAt,
              completedDates: habit.completedDates,
              reminderTime: habit.reminderTime,
            ),
          );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível restaurar o hábito.')),
      );
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Habit habit,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir hábito?'),
        content: Text(
          'Deseja excluir "${habit.name}" permanentemente? '
          'Essa ação não pode ser desfeita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final repository = ref.read(habitRepositoryProvider);
    if (repository == null) return;

    try {
      await repository.deletePermanently(habit.id);
      await ref.read(habitNotificationServiceProvider).cancelForHabit(habit.id);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível excluir o hábito.')),
      );
    }
  }
}

class _ArchivedHabitCard extends StatelessWidget {
  const _ArchivedHabitCard({
    required this.habit,
    required this.onRestore,
    required this.onDelete,
  });

  final Habit habit;
  final VoidCallback onRestore;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final reminderTime = habit.reminderTime;
    final scheduleLabel = (reminderTime != null && reminderTime.isNotEmpty)
        ? '${formatWeekdays(habit.weekdays)} · ${reminderTime}h'
        : formatWeekdays(habit.weekdays);
    final archivedAt = habit.archivedAt;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: AppRadius.card,
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            habit.name,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            scheduleLabel,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontSize: 13,
              color: colors.onSurface,
            ),
          ),
          if (archivedAt != null) ...[
            const SizedBox(height: AppSpacing.xs + 2),
            Text(
              _formatArchivedDate(archivedAt),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontSize: 12,
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton(
                onPressed: onRestore,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.sm + 4,
                  ),
                  side: BorderSide(color: colors.primary),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.button,
                  ),
                ),
                child: Text(
                  'Restaurar',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: colors.primary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              IconButton(
                onPressed: onDelete,
                tooltip: 'Excluir permanentemente',
                icon: Icon(Icons.delete_outline, color: colors.error),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
