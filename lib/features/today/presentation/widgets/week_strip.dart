import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/theme.dart';
import '../../../habits/domain/habit.dart';
import 'today_date_utils.dart';

class WeekStrip extends StatelessWidget {
  const WeekStrip({
    super.key,
    required this.days,
    required this.selectedDate,
    required this.habits,
    required this.onSelectDate,
  });

  final List<DateTime> days;
  final DateTime selectedDate;
  final List<Habit> habits;
  final ValueChanged<DateTime> onSelectDate;

  bool _isDayComplete(DateTime day) {
    final scheduled = habits.where((h) => h.isScheduledOn(day)).toList();
    if (scheduled.isEmpty) return false;
    return scheduled.every((h) => h.isCompletedOn(day));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final selected = Habit.dayOf(selectedDate);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.sm + 4,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: AppRadius.card,
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: [
          for (final day in days)
            Expanded(
              child: _WeekDayItem(
                day: day,
                isSelected: Habit.dayOf(day) == selected,
                isCompleted: _isDayComplete(day),
                onTap: () => onSelectDate(day),
              ),
            ),
        ],
      ),
    );
  }
}

class _WeekDayItem extends StatelessWidget {
  const _WeekDayItem({
    required this.day,
    required this.isSelected,
    required this.isCompleted,
    required this.onTap,
  });

  final DateTime day;
  final bool isSelected;
  final bool isCompleted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final circleColor = isCompleted
        ? colors.primary
        : isSelected
        ? colors.primaryContainer
        : colors.secondaryContainer;

    final numberColor = isSelected ? colors.primary : colors.onSurface;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.card,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 2,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: isSelected ? colors.surface : Colors.transparent,
          borderRadius: AppRadius.card,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              weekdayShortLabel(day),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? colors.primary : colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: circleColor,
                shape: BoxShape.circle,
              ),
              child: isCompleted
                  ? Icon(Icons.check, size: 18, color: colors.onPrimary)
                  : Text(
                      '${day.day}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: numberColor,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
