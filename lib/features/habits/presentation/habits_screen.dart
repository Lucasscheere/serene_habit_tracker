import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/theme.dart';
import '../../../shared/widgets/serene_app_bar.dart';
import '../domain/habit.dart';
import '../habits_providers.dart';
import 'widgets/habit_card.dart';
import 'widgets/habit_formatters.dart';
import 'widgets/habits_empty_state.dart';

class HabitsScreen extends ConsumerWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitsAsync = ref.watch(habitsStreamProvider);

    return Scaffold(
      appBar: const SereneAppBar(title: 'Hábitos'),
      body: habitsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Não foi possível carregar seus hábitos.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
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
          final activeHabits = habits.where((h) => !h.isArchived).toList();
          final hasArchived = habits.any((h) => h.isArchived);
          if (activeHabits.isEmpty) {
            return Column(
              children: [
                Expanded(
                  child: HabitsEmptyState(
                    onCreate: () => context.push(AppRoutes.newHabit),
                  ),
                ),
                if (hasArchived)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                    child: TextButton(
                      onPressed: () => context.push(AppRoutes.archivedHabits),
                      child: Text(
                        'Ver itens arquivados',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                      ),
                    ),
                  ),
              ],
            );
          }

          return _HabitsListView(
            habits: activeHabits,
            onCreate: () => context.push(AppRoutes.newHabit),
            onViewArchived: () => context.push(AppRoutes.archivedHabits),
            onEdit: (habit) => context.push(AppRoutes.editHabit, extra: habit),
            onArchive: (habit) => _archiveHabit(context, ref, habit),
            onDelete: (habit) => _confirmDelete(context, ref, habit),
          );
        },
      ),
    );
  }

  Future<void> _archiveHabit(
    BuildContext context,
    WidgetRef ref,
    Habit habit,
  ) async {
    final repository = ref.read(habitRepositoryProvider);
    if (repository == null) return;

    try {
      await repository.archive(habit.id);
      await ref.read(habitNotificationServiceProvider).cancelForHabit(habit.id);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível arquivar o hábito.')),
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

class _HabitsListView extends StatelessWidget {
  const _HabitsListView({
    required this.habits,
    required this.onCreate,
    required this.onViewArchived,
    required this.onEdit,
    required this.onArchive,
    required this.onDelete,
  });

  final List<Habit> habits;
  final VoidCallback onCreate;
  final VoidCallback onViewArchived;
  final ValueChanged<Habit> onEdit;
  final ValueChanged<Habit> onArchive;
  final ValueChanged<Habit> onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenMargin,
        AppSpacing.md + 4,
        AppSpacing.screenMargin,
        AppSpacing.lg,
      ),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Text(
                'Hábitos em Andamento',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: colors.onSurface,
                ),
              ),
            ),
            Text(
              formatHabitCount(habits.length),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontSize: 12,
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        for (final habit in habits) ...[
          HabitCard(
            habit: habit,
            onEdit: () => onEdit(habit),
            onArchive: () => onArchive(habit),
            onDelete: () => onDelete(habit),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton.icon(
            onPressed: onCreate,
            icon: const Icon(Icons.add),
            label: const Text(
              'Criar Novo Hábito',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Center(
          child: TextButton(
            onPressed: onViewArchived,
            child: Text(
              'Ver itens arquivados',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: colors.onSurface,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
