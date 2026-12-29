import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/theme.dart';
import '../../../shared/widgets/serene_app_bar.dart';
import '../../habits/domain/habit.dart';
import '../../habits/habits_providers.dart';
import 'widgets/progress_empty_state.dart';
import 'widgets/progress_habit_filter.dart';
import 'widgets/progress_highlights_section.dart';
import 'widgets/progress_stats.dart';
import 'widgets/recent_history_card.dart';
import 'widgets/two_week_rhythm_card.dart';

class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});

  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen> {
  String? _selectedHabitId;

  @override
  Widget build(BuildContext context) {
    final habitsAsync = ref.watch(habitsStreamProvider);
    final today = Habit.dayOf(DateTime.now());

    return Scaffold(
      appBar: const SereneAppBar(title: 'Progresso'),
      body: habitsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Não foi possível carregar seu progresso.',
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
          final hasAnyCompletion = habits.any(
            (h) => h.completedDates.isNotEmpty,
          );
          if (!hasAnyCompletion) {
            return ProgressEmptyState(
              onGoToToday: () => context.go(AppRoutes.today),
            );
          }

          final activeHabits = habits.where((h) => !h.isArchived).toList();
          final selectedHabit = activeHabits
              .where((h) => h.id == _selectedHabitId)
              .firstOrNull;
          final rhythm = twoWeekRhythm(habits, today);
          final selectedHabitRhythm = selectedHabit == null
              ? null
              : twoWeekHabitRhythm(selectedHabit, today);
          final history = recentHistory(habits, today);

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenMargin,
              AppSpacing.md,
              AppSpacing.screenMargin,
              AppSpacing.lg,
            ),
            children: [
              TwoWeekRhythmCard(
                days: rhythm,
                habitName: selectedHabit?.name,
                habitDays: selectedHabitRhythm,
              ),
              if (activeHabits.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                ProgressHabitFilter(
                  habits: activeHabits,
                  selectedHabitId: selectedHabit?.id,
                  onSelect: (id) => setState(() => _selectedHabitId = id),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              ProgressHighlightsSection(
                activeHabits: activeHabits,
                today: today,
              ),
              const SizedBox(height: AppSpacing.lg),
              RecentHistoryCard(entries: history),
            ],
          );
        },
      ),
    );
  }
}
