/// Abreviações dos dias da semana indexadas por `DateTime.weekday` (1..7).
const _weekdayLabels = <int, String>{
  DateTime.monday: 'Seg',
  DateTime.tuesday: 'Ter',
  DateTime.wednesday: 'Qua',
  DateTime.thursday: 'Qui',
  DateTime.friday: 'Sex',
  DateTime.saturday: 'Sáb',
  DateTime.sunday: 'Dom',
};

/// Ordem visual exibida no seletor de dias: domingo a sábado.
const orderedWeekdays = <({int weekday, String initial})>[
  (weekday: DateTime.sunday, initial: 'D'),
  (weekday: DateTime.monday, initial: 'S'),
  (weekday: DateTime.tuesday, initial: 'T'),
  (weekday: DateTime.wednesday, initial: 'Q'),
  (weekday: DateTime.thursday, initial: 'Q'),
  (weekday: DateTime.friday, initial: 'S'),
  (weekday: DateTime.saturday, initial: 'S'),
];

String formatWeekdays(Set<int> weekdays) {
  if (weekdays.isEmpty) return 'Nenhum dia selecionado';
  if (weekdays.length == 7) return 'Todos os dias';

  const businessDays = {
    DateTime.monday,
    DateTime.tuesday,
    DateTime.wednesday,
    DateTime.thursday,
    DateTime.friday,
  };
  if (weekdays.length == 5 && weekdays.containsAll(businessDays)) {
    return 'Seg a Sex';
  }

  const weekend = {DateTime.saturday, DateTime.sunday};
  if (weekdays.length == 2 && weekdays.containsAll(weekend)) {
    return 'Finais de semana';
  }

  final sorted = weekdays.toList()..sort();
  final names = sorted.map((d) => _weekdayLabels[d]!).toList();
  if (names.length == 1) return names.first;
  return '${names.sublist(0, names.length - 1).join(', ')} e ${names.last}';
}

String formatStreak(int days) {
  if (days == 1) return '1 dia seguido';
  return '$days dias seguidos';
}

String formatHabitCount(int count) {
  if (count == 1) return '1 hábito listado';
  return '$count hábitos listados';
}
