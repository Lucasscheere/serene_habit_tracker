import '../../../habits/domain/habit.dart';

const _weekdayNames = <int, String>{
  DateTime.monday: 'Segunda-feira',
  DateTime.tuesday: 'Terça-feira',
  DateTime.wednesday: 'Quarta-feira',
  DateTime.thursday: 'Quinta-feira',
  DateTime.friday: 'Sexta-feira',
  DateTime.saturday: 'Sábado',
  DateTime.sunday: 'Domingo',
};

const _weekdayShort = <int, String>{
  DateTime.monday: 'SEG',
  DateTime.tuesday: 'TER',
  DateTime.wednesday: 'QUA',
  DateTime.thursday: 'QUI',
  DateTime.friday: 'SEX',
  DateTime.saturday: 'SÁB',
  DateTime.sunday: 'DOM',
};

const _monthNames = <int, String>{
  1: 'Janeiro',
  2: 'Fevereiro',
  3: 'Março',
  4: 'Abril',
  5: 'Maio',
  6: 'Junho',
  7: 'Julho',
  8: 'Agosto',
  9: 'Setembro',
  10: 'Outubro',
  11: 'Novembro',
  12: 'Dezembro',
};

String formatFullDate(DateTime date) {
  final day = Habit.dayOf(date);
  return '${_weekdayNames[day.weekday]}, ${day.day} de ${_monthNames[day.month]}';
}

String weekdayShortLabel(DateTime date) => _weekdayShort[date.weekday]!;

/// Retorna os 7 dias da semana (segunda a domingo) que contém [reference].
List<DateTime> currentWeekDays(DateTime reference) {
  final day = Habit.dayOf(reference);
  final monday = day.subtract(Duration(days: day.weekday - DateTime.monday));
  return List.generate(7, (i) => monday.add(Duration(days: i)));
}

/// Calcula quantos dias consecutivos até [reference] tiveram todos os hábitos
/// agendados concluídos. Se o dia atual ainda está em aberto, inicia em ontem.
int overallStreakEndingOn(List<Habit> habits, DateTime reference) {
  if (habits.isEmpty) return 0;

  var earliest = habits.first.createdAt;
  for (final habit in habits) {
    if (habit.createdAt.isBefore(earliest)) {
      earliest = habit.createdAt;
    }
  }

  bool isDayComplete(DateTime day) {
    final scheduled = habits.where((h) => h.isScheduledOn(day)).toList();
    if (scheduled.isEmpty) return false;
    return scheduled.every((h) => h.isCompletedOn(day));
  }

  var day = Habit.dayOf(reference);
  final todayScheduled = habits.where((h) => h.isScheduledOn(day)).toList();
  if (todayScheduled.isNotEmpty &&
      !todayScheduled.every((h) => h.isCompletedOn(day))) {
    day = day.subtract(const Duration(days: 1));
  }

  var streak = 0;
  while (!day.isBefore(earliest)) {
    final scheduled = habits.where((h) => h.isScheduledOn(day)).toList();
    if (scheduled.isEmpty) {
      day = day.subtract(const Duration(days: 1));
      continue;
    }
    if (!isDayComplete(day)) break;
    streak++;
    day = day.subtract(const Duration(days: 1));
  }
  return streak;
}
