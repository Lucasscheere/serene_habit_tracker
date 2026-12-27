import 'package:flutter_test/flutter_test.dart';
import 'package:serene_habit_tracker/features/habits/domain/habit.dart';
import 'package:serene_habit_tracker/features/today/presentation/widgets/today_date_utils.dart';

void main() {
  test('formatFullDate formata corretamente em português', () {
    // 27/12/2026 é domingo.
    expect(formatFullDate(DateTime(2026, 12, 27)), 'Domingo, 27 de Dezembro');
  });

  test('currentWeekDays retorna de segunda a domingo', () {
    final days = currentWeekDays(DateTime(2026, 12, 27));
    expect(days.length, 7);
    expect(days.first, DateTime.utc(2026, 12, 21));
    expect(days.last, DateTime.utc(2026, 12, 27));
  });

  test('overallStreakEndingOn conta dias consecutivos 100% concluídos', () {
    final h1 = Habit(
      id: '1',
      name: 'Ler',
      weekdays: {1, 2, 3, 4, 5, 6, 7},
      createdAt: DateTime(2026, 12, 24),
      completedDates: {
        DateTime(2026, 12, 24),
        DateTime(2026, 12, 25),
        DateTime(2026, 12, 26),
      },
    );
    final h2 = Habit(
      id: '2',
      name: 'Meditar',
      weekdays: {1, 2, 3, 4, 5, 6, 7},
      createdAt: DateTime(2026, 12, 25),
      completedDates: {DateTime(2026, 12, 25), DateTime(2026, 12, 26)},
    );

    expect(overallStreakEndingOn([h1, h2], DateTime(2026, 12, 27)), 3);
  });
}
