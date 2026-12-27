import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../domain/habit.dart';

/// Agenda e cancela lembretes locais recorrentes para cada hábito.
class HabitNotificationService {
  HabitNotificationService({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;
  String? _lastSyncSignature;

  static const _channelId = 'habit_reminders';
  static const _channelName = 'Lembretes de hábitos';
  static const _channelDescription =
      'Avisos calmos e pontuais para lembrar dos seus hábitos diários.';

  Future<void> initialize() async {
    if (_initialized || kIsWeb) return;

    try {
      tz.initializeTimeZones();

      const settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      );

      await _plugin.initialize(settings: settings);
      _initialized = true;
    } catch (_) {
      // Falha silenciosa para não impedir a abertura do app.
    }
  }

  /// Sincroniza os lembretes de todos os hábitos, evitando reagendar quando
  /// apenas as conclusões diárias mudaram.
  Future<void> syncAll(List<Habit> habits) async {
    final active = habits
        .where((h) => !h.isArchived && h.reminderTime != null)
        .toList();
    final signature = active
        .map((h) {
          final days = (h.weekdays.toList()..sort()).join(',');
          return '${h.id}|${h.name}|${h.reminderTime}|$days';
        })
        .join(';');

    if (signature == _lastSyncSignature) return;
    _lastSyncSignature = signature;

    await cancelAll();
    for (final habit in active) {
      await scheduleForHabit(
        habitId: habit.id,
        name: habit.name,
        weekdays: habit.weekdays,
        reminderTime: habit.reminderTime!,
      );
    }
  }

  Future<void> syncHabit(Habit habit) async {
    _lastSyncSignature = null;
    if (habit.isArchived || habit.reminderTime == null) {
      await cancelForHabit(habit.id);
      return;
    }
    await scheduleForHabit(
      habitId: habit.id,
      name: habit.name,
      weekdays: habit.weekdays,
      reminderTime: habit.reminderTime!,
    );
  }

  Future<void> scheduleForHabit({
    required String habitId,
    required String name,
    required Set<int> weekdays,
    required String reminderTime,
  }) async {
    if (!_initialized) await initialize();
    if (!_initialized) return;

    await cancelForHabit(habitId);

    final parts = reminderTime.split(':');
    if (parts.length != 2) return;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return;

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: DarwinNotificationDetails(),
    );

    for (final weekday in weekdays) {
      try {
        await _plugin.zonedSchedule(
          id: _notificationId(habitId, weekday),
          title: name,
          body: 'Hora de cuidar do seu hábito.',
          scheduledDate: _nextInstanceOf(weekday, hour, minute),
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        );
      } catch (_) {
        // Ignora falhas individuais (ex.: permissão negada).
      }
    }
  }

  Future<void> cancelForHabit(String habitId) async {
    if (!_initialized) return;
    for (var weekday = DateTime.monday; weekday <= DateTime.sunday; weekday++) {
      try {
        await _plugin.cancel(id: _notificationId(habitId, weekday));
      } catch (_) {}
    }
  }

  Future<void> cancelAll() async {
    if (!_initialized) return;
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }

  static int _notificationId(String habitId, int weekday) {
    // Hash determinístico positivo dentro de 31 bits, único por hábito + dia.
    var hash = 17;
    for (final unit in habitId.codeUnits) {
      hash = (hash * 31 + unit) & 0x0FFFFFFF;
    }
    return (hash * 8 + weekday) & 0x7FFFFFFF;
  }

  static tz.TZDateTime _nextInstanceOf(int weekday, int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    while (scheduled.weekday != weekday || !scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
