import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:still/screens/dashboard_screen.dart';
import 'package:still/services/notification_service.dart';
import 'package:still/services/text_service.dart';
import 'models/habit.dart';

void main() async {
  // Ensure Flutter is initialized
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(); // Initialize Firebase
  NotificationService.init(); // Initialize Notification Service

  // Initialize Hive for Flutter
  await Hive.initFlutter();

  // Register the TypeAdapter we defined in habit.dart
  // Note: You'll need to run 'flutter pub run build_runner build' to generate habit.g.dart
  Hive.registerAdapter(HabitAdapter());

  // Open the boxes
  await Hive.openBox<Habit>('habits_box');
  await Hive.openBox('settings');
  await TextService.init();

  runApp(const StillApp());
}

class StillApp extends StatelessWidget {
  const StillApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Still',
      theme: ThemeData(
        // Our Zen Palette
        scaffoldBackgroundColor: const Color(0xFFF9F9F9),
        useMaterial3: true,
      ),
      // Texts are loaded from assets/strings.yaml via TextService
      home: const DashboardScreen(),
    );
  }
}
