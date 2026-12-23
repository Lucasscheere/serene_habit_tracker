class Habit {
  Habit({
    required this.id,
    required this.name,
    required Set<int> weekdays,
    required DateTime createdAt,
    DateTime? archivedAt,
    Set<DateTime> completedDates = const {},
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
}
