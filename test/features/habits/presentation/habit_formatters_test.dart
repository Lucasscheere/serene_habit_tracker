import 'package:flutter_test/flutter_test.dart';
import 'package:serene_habit_tracker/features/habits/presentation/widgets/habit_formatters.dart';

void main() {
  test('formatWeekdays cobre todos os formatos principais', () {
    expect(formatWeekdays({}), 'Nenhum dia selecionado');
    expect(formatWeekdays({1, 2, 3, 4, 5, 6, 7}), 'Todos os dias');
    expect(formatWeekdays({1, 2, 3, 4, 5}), 'Seg a Sex');
    expect(formatWeekdays({6, 7}), 'Finais de semana');
    expect(formatWeekdays({1}), 'Seg');
    expect(formatWeekdays({1, 3, 5}), 'Seg, Qua e Sex');
  });

  test('formatStreak trata singular e plural', () {
    expect(formatStreak(0), '0 dias seguidos');
    expect(formatStreak(1), '1 dia seguido');
    expect(formatStreak(14), '14 dias seguidos');
  });

  test('formatHabitCount trata singular e plural', () {
    expect(formatHabitCount(1), '1 hábito listado');
    expect(formatHabitCount(5), '5 hábitos listados');
  });
}
