import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/theme.dart';
import 'progress_stats.dart';

class TwoWeekRhythmCard extends StatelessWidget {
  const TwoWeekRhythmCard({
    super.key,
    required this.days,
    this.habitName,
    this.habitDays,
  });

  final List<DayProgress> days;
  final String? habitName;
  final List<HabitDayProgress>? habitDays;

  bool get _isFiltered => habitName != null && habitDays != null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final subtitle = _isFiltered
        ? 'Hábito: $habitName'
        : 'Frequência diária consolidada';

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
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ritmo das Últimas 2 Semanas',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontSize: 12,
                        color: _isFiltered
                            ? colors.primary
                            : colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.secondaryContainer,
                  borderRadius: AppRadius.card,
                  border: Border.all(color: colors.outlineVariant),
                ),
                child: Icon(
                  Icons.event_note_outlined,
                  size: 20,
                  color: colors.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (_isFiltered) ...[
            _HabitWeekRow(days: habitDays!.take(7).toList()),
            const SizedBox(height: AppSpacing.sm + 4),
            _HabitWeekRow(days: habitDays!.skip(7).take(7).toList()),
          ] else ...[
            _WeekRow(days: days.take(7).toList()),
            const SizedBox(height: AppSpacing.sm + 4),
            _WeekRow(days: days.skip(7).take(7).toList()),
          ],
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: _isFiltered
                ? [
                    _LegendDot(color: colors.primary, label: 'Feito'),
                    const SizedBox(width: AppSpacing.md),
                    _LegendDot(
                      color: colors.errorContainer,
                      borderColor: colors.error,
                      label: 'Não feito',
                    ),
                    const SizedBox(width: AppSpacing.md),
                    _LegendDot(
                      color: colors.secondaryContainer,
                      label: 'Livre',
                    ),
                  ]
                : [
                    _LegendDot(color: colors.primary, label: '100%'),
                    const SizedBox(width: AppSpacing.md),
                    _LegendDot(
                      color: colors.primaryContainer,
                      label: 'Parcial',
                    ),
                    const SizedBox(width: AppSpacing.md),
                    _LegendDot(
                      color: colors.secondaryContainer,
                      label: 'Livre/Vazio',
                    ),
                  ],
          ),
        ],
      ),
    );
  }
}

class _WeekRow extends StatelessWidget {
  const _WeekRow({required this.days});

  final List<DayProgress> days;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [for (final day in days) _DayCell(progress: day)],
    );
  }
}

class _HabitWeekRow extends StatelessWidget {
  const _HabitWeekRow({required this.days});

  final List<HabitDayProgress> days;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [for (final day in days) _HabitDayCell(progress: day)],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.progress});

  final DayProgress progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final (bg, fg) = switch (progress.status) {
      DayCompletionStatus.full => (colors.primary, colors.onPrimary),
      DayCompletionStatus.partial => (
        colors.primaryContainer,
        colors.onSurface,
      ),
      DayCompletionStatus.empty => (
        colors.secondaryContainer,
        colors.onSurface,
      ),
    };

    return _BaseDayCell(
      date: progress.date,
      backgroundColor: bg,
      foregroundColor: fg,
    );
  }
}

class _HabitDayCell extends StatelessWidget {
  const _HabitDayCell({required this.progress});

  final HabitDayProgress progress;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final (bg, fg, borderColor) = switch (progress.status) {
      HabitDayStatus.completed => (colors.primary, colors.onPrimary, null),
      HabitDayStatus.missed => (
        colors.errorContainer,
        colors.error,
        colors.error,
      ),
      HabitDayStatus.pending => (
        colors.primaryContainer,
        colors.primary,
        colors.primary,
      ),
      HabitDayStatus.free => (
        colors.secondaryContainer,
        colors.onSurfaceVariant,
        null,
      ),
    };

    return _BaseDayCell(
      date: progress.date,
      backgroundColor: bg,
      foregroundColor: fg,
      borderColor: borderColor,
    );
  }
}

class _BaseDayCell extends StatelessWidget {
  const _BaseDayCell({
    required this.date,
    required this.backgroundColor,
    required this.foregroundColor,
    this.borderColor,
  });

  final DateTime date;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          shortWeekday(date),
          style: theme.textTheme.headlineMedium?.copyWith(
            fontSize: 11,
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: AppRadius.button,
            border: borderColor == null
                ? null
                : Border.all(color: borderColor!),
          ),
          child: Text(
            '${date.day}',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: foregroundColor,
            ),
          ),
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.color,
    required this.label,
    this.borderColor,
  });

  final Color color;
  final String label;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
            border: Border.all(
              color: borderColor ?? colors.outlineVariant,
              width: borderColor == null ? 0.5 : 1,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontSize: 11,
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
