class Habit {
  Habit({
    required this.id,
    required this.name,
    required Set<int> weekdays,
    required DateTime createdAt,
    DateTime? archivedAt,
    Set<DateTime> completedDates = const {},
    this.reminderTime,
  }) : weekdays = Set.unmodifiable(weekdays),
       createdAt = dayOf(createdAt),
       archivedAt = archivedAt == null ? null : dayOf(archivedAt),
       completedDates = Set.unmodifiable(completedDates.map(dayOf));

  final String id;
  final String name;

  /// De DateTime.monday (1) a DateTime.sunday (7).
  final Set<int> weekdays;

  final DateTime createdAt;
  final DateTime? archivedAt;
  final Set<DateTime> completedDates;

  /// Horário opcional de lembrete no formato `HH:mm` (ex.: `08:00`).
  final String? reminderTime;

  bool get isArchived => archivedAt != null;

  /// Descarta o horário. O uso de UTC evita erros com horário de verão.
  static DateTime dayOf(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day);

  bool isScheduledOn(DateTime date) {
    final day = dayOf(date);
    final end = archivedAt;
    return !day.isBefore(createdAt) &&
        (end == null || day.isBefore(end)) &&
        weekdays.contains(day.weekday);
  }

  bool isCompletedOn(DateTime date) => completedDates.contains(dayOf(date));

  /// Quantidade de dias agendados concluídos em sequência até [referenceDate].
  ///
  /// Se hoje está agendado mas ainda não foi concluído, a contagem começa em
  /// ontem para não zerar a sequência no meio do dia.
  int streakEndingOn(DateTime referenceDate) {
    var day = dayOf(referenceDate);
    if (isScheduledOn(day) && !isCompletedOn(day)) {
      day = day.subtract(const Duration(days: 1));
    }

    var streak = 0;
    while (!day.isBefore(createdAt)) {
      if (isScheduledOn(day)) {
        if (!isCompletedOn(day)) break;
        streak++;
      }
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }
}
