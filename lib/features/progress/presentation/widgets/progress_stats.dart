import '../../../habits/domain/habit.dart';

enum DayCompletionStatus { full, partial, empty }

class DayProgress {
  const DayProgress({
    required this.date,
    required this.completed,
    required this.total,
  });

  final DateTime date;
  final int completed;
  final int total;

  double get ratio => total == 0 ? 0 : completed / total;
  int get percent => (ratio * 100).round();

  DayCompletionStatus get status {
    if (total == 0 || completed == 0) return DayCompletionStatus.empty;
    if (completed >= total) return DayCompletionStatus.full;
    return DayCompletionStatus.partial;
  }
}

class HabitRate {
  const HabitRate({
    required this.habit,
    required this.completed,
    required this.scheduled,
  });

  final Habit habit;
  final int completed;
  final int scheduled;

  double get ratio => scheduled == 0 ? 0 : completed / scheduled;
  int get percent => (ratio * 100).round();
}

const _weekdayShort = <int, String>{
  DateTime.monday: 'Seg',
  DateTime.tuesday: 'Ter',
  DateTime.wednesday: 'Qua',
  DateTime.thursday: 'Qui',
  DateTime.friday: 'Sex',
  DateTime.saturday: 'Sáb',
  DateTime.sunday: 'Dom',
};

const _weekdayFull = <int, String>{
  DateTime.monday: 'Segunda',
  DateTime.tuesday: 'Terça',
  DateTime.wednesday: 'Quarta',
  DateTime.thursday: 'Quinta',
  DateTime.friday: 'Sexta',
  DateTime.saturday: 'Sábado',
  DateTime.sunday: 'Domingo',
};

const _monthShort = <int, String>{
  1: 'Jan',
  2: 'Fev',
  3: 'Mar',
  4: 'Abr',
  5: 'Mai',
  6: 'Jun',
  7: 'Jul',
  8: 'Ago',
  9: 'Set',
  10: 'Out',
  11: 'Nov',
  12: 'Dez',
};

String shortWeekday(DateTime date) => _weekdayShort[date.weekday]!;

String formatHistoryDate(DateTime date) {
  final day = Habit.dayOf(date);
  return '${_weekdayFull[day.weekday]}, ${day.day} de ${_monthShort[day.month]}';
}

DayProgress progressForDay(List<Habit> habits, DateTime date) {
  final day = Habit.dayOf(date);
  final scheduled = habits.where((h) => h.isScheduledOn(day)).toList();
  final completed = scheduled.where((h) => h.isCompletedOn(day)).length;
  return DayProgress(date: day, completed: completed, total: scheduled.length);
}

/// Retorna 14 dias (semana passada + semana atual, de segunda a domingo).
List<DayProgress> twoWeekRhythm(List<Habit> habits, DateTime today) {
  final day = Habit.dayOf(today);
  final currentMonday = day.subtract(
    Duration(days: day.weekday - DateTime.monday),
  );
  final start = currentMonday.subtract(const Duration(days: 7));
  return List.generate(
    14,
    (i) => progressForDay(habits, start.add(Duration(days: i))),
  );
}

enum HabitDayStatus { completed, missed, pending, free }

class HabitDayProgress {
  const HabitDayProgress({required this.date, required this.status});

  final DateTime date;
  final HabitDayStatus status;
}

/// Retorna 14 dias para um único hábito, diferenciando dias feitos,
/// previstos não feitos (passados), pendente (hoje) e livres/futuros.
List<HabitDayProgress> twoWeekHabitRhythm(Habit habit, DateTime today) {
  final reference = Habit.dayOf(today);
  final currentMonday = reference.subtract(
    Duration(days: reference.weekday - DateTime.monday),
  );
  final start = currentMonday.subtract(const Duration(days: 7));

  return List.generate(14, (i) {
    final day = start.add(Duration(days: i));
    if (habit.isCompletedOn(day)) {
      return HabitDayProgress(date: day, status: HabitDayStatus.completed);
    }
    if (!habit.isScheduledOn(day) || day.isAfter(reference)) {
      return HabitDayProgress(date: day, status: HabitDayStatus.free);
    }
    if (day == reference) {
      return HabitDayProgress(date: day, status: HabitDayStatus.pending);
    }
    return HabitDayProgress(date: day, status: HabitDayStatus.missed);
  });
}

/// Retorna até [limit] dias mais recentes com hábitos agendados.
List<DayProgress> recentHistory(
  List<Habit> habits,
  DateTime today, {
  int limit = 7,
}) {
  if (habits.isEmpty) return const [];

  var earliest = habits.first.createdAt;
  for (final habit in habits) {
    if (habit.createdAt.isBefore(earliest)) earliest = habit.createdAt;
  }

  final results = <DayProgress>[];
  var day = Habit.dayOf(today);
  while (!day.isBefore(earliest) && results.length < limit) {
    final progress = progressForDay(habits, day);
    if (progress.total > 0) results.add(progress);
    day = day.subtract(const Duration(days: 1));
  }
  return results;
}

({Habit habit, int streak})? bestCurrentStreak(
  List<Habit> activeHabits,
  DateTime today,
) {
  if (activeHabits.isEmpty) return null;

  Habit? bestHabit;
  var best = 0;
  for (final habit in activeHabits) {
    final streak = habit.streakEndingOn(today);
    if (streak > best) {
      best = streak;
      bestHabit = habit;
    }
  }
  if (bestHabit == null || best == 0) return null;
  return (habit: bestHabit, streak: best);
}

HabitRate? rateForRange(Habit habit, DateTime start, DateTime end) {
  var day = Habit.dayOf(start);
  final last = Habit.dayOf(end);
  var scheduled = 0;
  var completed = 0;

  while (!day.isAfter(last)) {
    if (habit.isScheduledOn(day)) {
      scheduled++;
      if (habit.isCompletedOn(day)) completed++;
    }
    day = day.add(const Duration(days: 1));
  }

  if (scheduled == 0) return null;
  return HabitRate(habit: habit, completed: completed, scheduled: scheduled);
}

HabitRate? mostConsistentHabit(List<Habit> activeHabits, DateTime today) {
  final end = Habit.dayOf(today);
  final start = end.subtract(const Duration(days: 29));

  HabitRate? best;
  for (final habit in activeHabits) {
    final rate = rateForRange(habit, start, end);
    if (rate == null || rate.completed == 0) continue;
    if (best == null || rate.ratio > best.ratio) {
      best = rate;
    }
  }
  return best;
}

HabitRate? attentionHabit(List<Habit> activeHabits, DateTime today) {
  final end = Habit.dayOf(today);
  final monday = end.subtract(Duration(days: end.weekday - DateTime.monday));

  HabitRate? worst;
  for (final habit in activeHabits) {
    final rate = rateForRange(habit, monday, end);
    if (rate == null || rate.completed >= rate.scheduled) continue;
    if (worst == null || rate.ratio < worst.ratio) {
      worst = rate;
    }
  }
  return worst;
}
