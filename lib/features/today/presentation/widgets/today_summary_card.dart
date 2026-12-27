import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/theme.dart';
import 'today_date_utils.dart';

class TodaySummaryCard extends StatelessWidget {
  const TodaySummaryCard({
    super.key,
    required this.selectedDate,
    required this.isToday,
    required this.completedCount,
    required this.totalCount,
    required this.overallStreak,
  });

  final DateTime selectedDate;
  final bool isToday;
  final int completedCount;
  final int totalCount;
  final int overallStreak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final progress = totalCount == 0 ? 0.0 : completedCount / totalCount;
    final percent = (progress * 100).round();

    final summaryText = totalCount == 0
        ? 'Nenhum hábito agendado'
        : totalCount == 1
        ? '$completedCount de 1 hábito concluído'
        : '$completedCount de $totalCount hábitos concluídos';

    final consistencyText = overallStreak == 0
        ? 'Conclua seus hábitos para iniciar sua constância.'
        : overallStreak == 1
        ? 'Constância mantida: 1 dia no ritmo ideal.'
        : 'Constância mantida: $overallStreak dias no ritmo ideal.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md + 4),
      decoration: BoxDecoration(
        color: colors.secondary,
        borderRadius: AppRadius.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                isToday ? 'HOJE' : weekdayShortLabel(selectedDate),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.onSecondary,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  formatFullDate(selectedDate),
                  textAlign: TextAlign.end,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontSize: 12,
                    color: colors.onSecondary.withValues(alpha: 0.85),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm + 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  summaryText,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: colors.onSecondary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                '$percent%',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: colors.onSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm + 4),
          ClipRRect(
            borderRadius: AppRadius.button,
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: colors.onSecondary.withValues(alpha: 0.2),
              valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
            ),
          ),
          const SizedBox(height: AppSpacing.sm + 4),
          Row(
            children: [
              Icon(Icons.eco, size: 16, color: colors.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  consistencyText,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontSize: 12,
                    color: colors.onSecondary.withValues(alpha: 0.85),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
