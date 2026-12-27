import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'features/habits/data/habit_notification_service.dart';
import 'features/habits/habits_providers.dart';
import 'firebase_options.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final notificationService = HabitNotificationService();
  await notificationService.initialize();

  runApp(
    ProviderScope(
      overrides: [
        habitNotificationServiceProvider.overrideWithValue(notificationService),
      ],
      child: const SereneApp(),
    ),
  );
}
