import 'habit.dart';

abstract interface class HabitRepository {
  /// Inclui os arquivados, necessários para o progresso.
  Stream<List<Habit>> watchHabits();

  Future<void> create({
    required String name,
    required Set<int> weekdays,
    String? reminderTime,
  });

  Future<void> update({
    required String habitId,
    required String name,
    required Set<int> weekdays,
    String? reminderTime,
  });

  Future<void> setCompleted(String habitId, DateTime date, bool completed);

  Future<void> archive(String habitId);

  Future<void> unarchive(String habitId);

  Future<void> deletePermanently(String habitId);

  Future<void> deleteAll();
}
