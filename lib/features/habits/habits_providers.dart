import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_providers.dart';
import 'data/firestore_habit_repository.dart';
import 'domain/habit.dart';
import 'domain/habit_repository.dart';

final habitRepositoryProvider = Provider<HabitRepository?>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;
  return FirestoreHabitRepository(userId: user.id);
});

final habitsStreamProvider = StreamProvider<List<Habit>>((ref) {
  final repository = ref.watch(habitRepositoryProvider);
  if (repository == null) return Stream.value(const []);
  return repository.watchHabits();
});
