import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/theme.dart';
import '../../../habits/domain/habit.dart';

class ProgressHabitFilter extends StatelessWidget {
  const ProgressHabitFilter({
    super.key,
    required this.habits,
    required this.selectedHabitId,
    required this.onSelect,
  });

  final List<Habit> habits;
  final String? selectedHabitId;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    if (habits.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        _FilterChip(
          label: 'Todos',
          selected: selectedHabitId == null,
          onTap: () => onSelect(null),
        ),
        for (final habit in habits)
          _FilterChip(
            label: habit.name,
            selected: selectedHabitId == habit.id,
            onTap: () =>
                onSelect(selectedHabitId == habit.id ? null : habit.id),
          ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      color: selected ? colors.primary : colors.surfaceContainerLowest,
      borderRadius: AppRadius.button,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.button,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm + 4,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            borderRadius: AppRadius.button,
            border: Border.all(
              color: selected ? colors.primary : colors.outlineVariant,
            ),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: selected ? colors.onPrimary : colors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
