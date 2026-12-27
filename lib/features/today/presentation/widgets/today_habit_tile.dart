import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/theme.dart';
import '../../../habits/domain/habit.dart';

class TodayHabitTile extends StatelessWidget {
  const TodayHabitTile({
    super.key,
    required this.habit,
    required this.selectedDate,
    required this.onToggle,
  });

  final Habit habit;
  final DateTime selectedDate;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final completed = habit.isCompletedOn(selectedDate);
    final streak = habit.streakEndingOn(selectedDate);
    final reminderTime = habit.reminderTime;
    final hasMetadata =
        (reminderTime != null && reminderTime.isNotEmpty) || streak > 0;

    return Material(
      color: colors.surfaceContainerLowest,
      borderRadius: AppRadius.card,
      child: InkWell(
        onTap: onToggle,
        borderRadius: AppRadius.card,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: AppRadius.card,
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: completed ? colors.primary : colors.secondaryContainer,
                  borderRadius: AppRadius.button,
                ),
                child: completed
                    ? Icon(Icons.check, size: 20, color: colors.onPrimary)
                    : null,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: completed
                            ? colors.onSurfaceVariant
                            : colors.onSurface,
                        decoration: completed
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                    if (hasMetadata) ...[
                      const SizedBox(height: AppSpacing.xs + 2),
                      Row(
                        children: [
                          if (reminderTime != null &&
                              reminderTime.isNotEmpty) ...[
                            Icon(
                              Icons.schedule,
                              size: 14,
                              color: colors.onSurfaceVariant,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Text(
                              '${reminderTime}h',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontSize: 12,
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                          if (reminderTime != null &&
                              reminderTime.isNotEmpty &&
                              streak > 0)
                            const SizedBox(width: AppSpacing.sm + 4),
                          if (streak > 0) ...[
                            Icon(
                              Icons.local_fire_department_outlined,
                              size: 14,
                              color: colors.primary,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              '${streak}d',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: colors.primary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
