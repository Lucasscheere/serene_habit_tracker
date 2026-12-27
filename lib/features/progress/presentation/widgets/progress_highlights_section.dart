import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/theme.dart';
import '../../../habits/domain/habit.dart';
import 'progress_stats.dart';

class ProgressHighlightsSection extends StatelessWidget {
  const ProgressHighlightsSection({
    super.key,
    required this.activeHabits,
    required this.today,
  });

  final List<Habit> activeHabits;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final bestStreak = bestCurrentStreak(activeHabits, today);
    final consistent = mostConsistentHabit(activeHabits, today);
    final attention = attentionHabit(activeHabits, today);

    if (bestStreak == null && consistent == null && attention == null) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Destaques Objetivos',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: colors.onSurface,
          ),
        ),
        const SizedBox(height: AppSpacing.sm + 4),
        if (bestStreak != null) ...[
          _HighlightCard(
            icon: Icons.local_fire_department_outlined,
            iconBackground: colors.secondaryContainer,
            iconColor: colors.onSurface,
            eyebrow: 'MELHOR SEQUÊNCIA ATUAL',
            eyebrowColor: colors.onSurfaceVariant,
            title: bestStreak.habit.name,
            value: '${bestStreak.streak}',
            valueColor: colors.primary,
            unit: bestStreak.streak == 1 ? 'dia' : 'dias',
          ),
          const SizedBox(height: AppSpacing.sm + 4),
        ],
        if (consistent != null) ...[
          _HighlightCard(
            icon: Icons.verified_outlined,
            iconBackground: colors.secondaryContainer,
            iconColor: colors.onSurface,
            eyebrow: 'MAIS CONSISTENTE',
            eyebrowColor: colors.onSurfaceVariant,
            title: consistent.habit.name,
            value: '${consistent.percent}%',
            valueColor: colors.primary,
            unit: 'conclusão',
          ),
          const SizedBox(height: AppSpacing.sm + 4),
        ],
        if (attention != null)
          _HighlightCard(
            icon: Icons.warning_amber_rounded,
            iconBackground: colors.errorContainer,
            iconColor: colors.error,
            eyebrow: 'ATENÇÃO',
            eyebrowColor: colors.error,
            title: attention.habit.name,
            value: '${attention.completed} / ${attention.scheduled}',
            valueColor: colors.onSurface,
            unit: 'esta semana',
          ),
      ],
    );
  }
}

class _HighlightCard extends StatelessWidget {
  const _HighlightCard({
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
    required this.eyebrow,
    required this.eyebrowColor,
    required this.title,
    required this.value,
    required this.valueColor,
    required this.unit,
  });

  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final String eyebrow;
  final Color eyebrowColor;
  final String title;
  final String value;
  final Color valueColor;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: AppRadius.card,
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: AppRadius.button,
            ),
            child: Icon(icon, size: 22, color: iconColor),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  eyebrow,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                    color: eyebrowColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: colors.onSurface,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: valueColor,
                ),
              ),
              Text(
                unit,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontSize: 11,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
