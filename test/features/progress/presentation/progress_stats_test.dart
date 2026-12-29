import 'package:flutter_test/flutter_test.dart';
import 'package:serene_habit_tracker/features/habits/domain/habit.dart';
import 'package:serene_habit_tracker/features/progress/presentation/widgets/progress_stats.dart';

void main() {
  final today = DateTime(2026, 12, 27); // domingo
  final reading = Habit(
    id: '1',
    name: 'Leitura',
    weekdays: {1, 2, 3, 4, 5, 6, 7},
    createdAt: DateTime(2026, 12, 24),
    completedDates: {
      DateTime(2026, 12, 24),
      DateTime(2026, 12, 25),
      DateTime(2026, 12, 26),
      DateTime(2026, 12, 27),
    },
  );
  final walk = Habit(
    id: '2',
    name: 'Caminhada',
    weekdays: {1, 2, 3, 4, 5, 6, 7},
    createdAt: DateTime(2026, 12, 24),
    completedDates: {DateTime(2026, 12, 24)},
  );

  test('twoWeekRhythm retorna 14 dias encerrando no domingo atual', () {
    final days = twoWeekRhythm([reading, walk], today);
    expect(days.length, 14);
    expect(days.last.date, DateTime.utc(2026, 12, 27));
    expect(days.last.status, DayCompletionStatus.partial);
    expect(days[10].status, DayCompletionStatus.full);
  });

  test('recentHistory ignora dias sem hábitos agendados', () {
    final history = recentHistory([reading, walk], today);
    expect(history.length, 4);
    expect(history.first.date, DateTime.utc(2026, 12, 27));
    expect(history.last.date, DateTime.utc(2026, 12, 24));
  });

  test('destaques identificam melhor sequência, consistência e atenção', () {
    final best = bestCurrentStreak([reading, walk], today);
    expect(best?.habit.id, '1');
    expect(best?.streak, 4);

    final consistent = mostConsistentHabit([reading, walk], today);
    expect(consistent?.habit.id, '1');
    expect(consistent?.percent, 100);

    final attention = attentionHabit([reading, walk], today);
    expect(attention?.habit.id, '2');
    expect(attention?.completed, 1);
    expect(attention?.scheduled, 4);
  });

  test('twoWeekHabitRhythm diferencia feito, não feito, pendente e livre', () {
    final monWedFri = Habit(
      id: '3',
      name: 'Correr',
      weekdays: {DateTime.monday, DateTime.wednesday, DateTime.friday},
      createdAt: DateTime(2026, 12, 21), // segunda
      completedDates: {DateTime(2026, 12, 21)}, // segunda feita
    );
    // Referência: sexta-feira, 25/12/2026
    final days = twoWeekHabitRhythm(monWedFri, DateTime(2026, 12, 25));
    expect(days.length, 14);
    expect(days[7].status, HabitDayStatus.completed); // seg 21
    expect(days[8].status, HabitDayStatus.free); // ter 22
    expect(days[9].status, HabitDayStatus.missed); // qua 23
    expect(days[11].status, HabitDayStatus.pending); // sex 25 (hoje)
    expect(days[12].status, HabitDayStatus.free); // sáb 26 (futuro)
  });
}
