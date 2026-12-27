import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/theme.dart';
import 'progress_stats.dart';

class RecentHistoryCard extends StatelessWidget {
  const RecentHistoryCard({super.key, required this.entries});

  final List<DayProgress> entries;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (entries.isEmpty) return const SizedBox.shrink();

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
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  'Histórico Recente',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: colors.onSurface,
                  ),
                ),
              ),
              Text(
                'Últimos registros',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontSize: 11,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < entries.length; i++) ...[
            _HistoryRow(progress: entries[i]),
            if (i < entries.length - 1) const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.progress});

  final DayProgress progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final status = progress.status;

    final (boxColor, iconData, iconColor) = switch (status) {
      DayCompletionStatus.full => (
        colors.primary,
        Icons.check,
        colors.onPrimary,
      ),
      DayCompletionStatus.partial => (
        colors.primaryContainer,
        Icons.remove,
        colors.onSurface,
      ),
      DayCompletionStatus.empty => (
        colors.secondaryContainer,
        Icons.remove,
        colors.onSurfaceVariant,
      ),
    };

    final subtitle = progress.total == 1
        ? '${progress.completed} de 1 hábito concluído'
        : '${progress.completed} de ${progress.total} hábitos concluídos';

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 4,
        vertical: AppSpacing.sm + 4,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.button,
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: boxColor,
              borderRadius: AppRadius.button,
            ),
            child: Icon(iconData, size: 18, color: iconColor),
          ),
          const SizedBox(width: AppSpacing.sm + 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formatHistoryDate(progress.date),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontSize: 12,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            '${progress.percent}%',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: status == DayCompletionStatus.full
                  ? colors.primary
                  : colors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
