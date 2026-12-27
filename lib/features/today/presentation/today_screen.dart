import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/theme.dart';
import '../../../shared/widgets/serene_app_bar.dart';
import '../../habits/domain/habit.dart';
import '../../habits/habits_providers.dart';
import 'widgets/today_date_utils.dart';
import 'widgets/today_habit_tile.dart';
import 'widgets/today_summary_card.dart';
import 'widgets/week_strip.dart';

class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  late DateTime _selectedDate = Habit.dayOf(DateTime.now());

  Future<void> _toggleHabit(Habit habit) async {
    final repository = ref.read(habitRepositoryProvider);
    if (repository == null) return;

    final nextCompleted = !habit.isCompletedOn(_selectedDate);
    try {
      await repository.setCompleted(habit.id, _selectedDate, nextCompleted);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Não foi possível atualizar o hábito. Tente novamente.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final habitsAsync = ref.watch(habitsStreamProvider);
    final today = Habit.dayOf(DateTime.now());
    final weekDays = currentWeekDays(today);

    return Scaffold(
      appBar: const SereneAppBar(title: 'Hoje'),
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
          final scheduled = habits
              .where((h) => h.isScheduledOn(_selectedDate))
              .toList();
          final completedCount = scheduled
              .where((h) => h.isCompletedOn(_selectedDate))
              .length;
          final overallStreak = overallStreakEndingOn(habits, today);

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenMargin,
              AppSpacing.md,
              AppSpacing.screenMargin,
              AppSpacing.lg,
            ),
            children: [
              TodaySummaryCard(
                selectedDate: _selectedDate,
                isToday: _selectedDate == today,
                completedCount: completedCount,
                totalCount: scheduled.length,
                overallStreak: overallStreak,
              ),
              const SizedBox(height: AppSpacing.md),
              WeekStrip(
                days: weekDays,
                selectedDate: _selectedDate,
                habits: habits,
                onSelectDate: (day) =>
                    setState(() => _selectedDate = Habit.dayOf(day)),
              ),
              const SizedBox(height: AppSpacing.md),
              if (scheduled.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerLowest,
                    borderRadius: AppRadius.card,
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
                  child: Text(
                    'Nenhum hábito agendado para este dia.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              else
                for (final habit in scheduled) ...[
                  TodayHabitTile(
                    habit: habit,
                    selectedDate: _selectedDate,
                    onToggle: () => _toggleHabit(habit),
                  ),
                  const SizedBox(height: AppSpacing.sm + 4),
                ],
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.icon(
                  onPressed: () => context.push(AppRoutes.newHabit),
                  icon: const Icon(Icons.add),
                  label: const Text(
                    'Novo Hábito',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
