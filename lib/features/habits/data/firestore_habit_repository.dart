import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/habit.dart';
import '../domain/habit_repository.dart';

/// Implementação de [HabitRepository] sobre Cloud Firestore.
///
/// É a única classe que conhece o pacote `cloud_firestore`.
class FirestoreHabitRepository implements HabitRepository {
  FirestoreHabitRepository({
    required String userId,
    FirebaseFirestore? firestore,
  }) : _habits = (firestore ?? FirebaseFirestore.instance)
           .collection('users')
           .doc(userId)
           .collection('habits');

  final CollectionReference<Map<String, dynamic>> _habits;

  @override
  Stream<List<Habit>> watchHabits() {
    return _habits
        .orderBy('createdAt')
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_fromDoc).toList());
  }

  @override
  Future<void> create({
    required String name,
    required Set<int> weekdays,
    String? reminderTime,
  }) {
    final today = Habit.dayOf(DateTime.now());
    return _habits.add({
      'name': name,
      'weekdays': weekdays.toList()..sort(),
      'createdAt': _formatDate(today),
      'archivedAt': null,
      'completedDates': const <String>[],
      'reminderTime': reminderTime,
    });
  }

  @override
  Future<void> update({
    required String habitId,
    required String name,
    required Set<int> weekdays,
    String? reminderTime,
  }) {
    return _habits.doc(habitId).update({
      'name': name,
      'weekdays': weekdays.toList()..sort(),
      'reminderTime': reminderTime,
    });
  }

  @override
  Future<void> setCompleted(String habitId, DateTime date, bool completed) {
    final key = _formatDate(Habit.dayOf(date));
    return _habits.doc(habitId).update({
      'completedDates': completed
          ? FieldValue.arrayUnion([key])
          : FieldValue.arrayRemove([key]),
    });
  }

  @override
  Future<void> archive(String habitId) {
    final today = Habit.dayOf(DateTime.now());
    return _habits.doc(habitId).update({'archivedAt': _formatDate(today)});
  }

  @override
  Future<void> unarchive(String habitId) {
    return _habits.doc(habitId).update({'archivedAt': null});
  }

  @override
  Future<void> deletePermanently(String habitId) {
    return _habits.doc(habitId).delete();
  }

  @override
  Future<void> deleteAll() async {
    final snapshot = await _habits.get();
    if (snapshot.docs.isEmpty) return;

    final batch = _habits.firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  Habit _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final archivedRaw = data['archivedAt'] as String?;
    final completedRaw = data['completedDates'] as List<dynamic>? ?? const [];

    return Habit(
      id: doc.id,
      name: data['name'] as String,
      weekdays: (data['weekdays'] as List<dynamic>).cast<int>().toSet(),
      createdAt: _parseDate(data['createdAt'] as String),
      archivedAt: archivedRaw == null ? null : _parseDate(archivedRaw),
      completedDates: completedRaw.cast<String>().map(_parseDate).toSet(),
      reminderTime: data['reminderTime'] as String?,
    );
  }

  static String _formatDate(DateTime date) {
    final d = Habit.dayOf(date);
    final month = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$month-$day';
  }

  static DateTime _parseDate(String value) {
    final parts = value.split('-');
    return DateTime.utc(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }
}
