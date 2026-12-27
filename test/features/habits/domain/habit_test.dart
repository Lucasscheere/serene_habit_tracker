import 'package:flutter_test/flutter_test.dart';
import 'package:serene_habit_tracker/features/habits/domain/habit.dart';

void main() {
  // 07/12/2026 é uma segunda-feira.
  final habit = Habit(
    id: '1',
    name: 'Ler',
    weekdays: {DateTime.monday},
    createdAt: DateTime(2026, 12, 7, 22, 30),
    archivedAt: DateTime(2026, 12, 21),
    reminderTime: '08:00',
  );

  test('previsto no dia da criação', () {
    expect(habit.isScheduledOn(DateTime(2026, 12, 7)), isTrue);
  });

  test('não previsto antes da criação', () {
    expect(habit.isScheduledOn(DateTime(2026, 11, 30)), isFalse);
  });

  test('não previsto fora dos dias escolhidos', () {
    expect(habit.isScheduledOn(DateTime(2026, 12, 8)), isFalse);
  });

  test('não previsto a partir do arquivamento', () {
    expect(habit.isScheduledOn(DateTime(2026, 12, 21)), isFalse);
    expect(habit.isArchived, isTrue);
  });

  test('expõe reminderTime quando definido', () {
    expect(habit.reminderTime, '08:00');
  });

  test('calcula sequência ignorando hoje ainda pendente', () {
    final daily = Habit(
      id: '2',
      name: 'Caminhar',
      weekdays: {1, 2, 3, 4, 5, 6, 7},
      createdAt: DateTime(2026, 12, 20),
      completedDates: {
        DateTime(2026, 12, 20),
        DateTime(2026, 12, 21),
        DateTime(2026, 12, 22),
      },
    );

    expect(daily.streakEndingOn(DateTime(2026, 12, 23)), 3);
    expect(daily.streakEndingOn(DateTime(2026, 12, 22)), 3);
  });
}
