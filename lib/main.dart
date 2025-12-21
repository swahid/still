import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:still/screens/dashboard_screen.dart';
import 'package:still/l10n/gen_l10n/app_localizations.dart';
import 'models/habit.dart';

void main() async {
  // Ensure Flutter is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive for Flutter
  await Hive.initFlutter();

  // Register the TypeAdapter we defined in habit.dart
  // Note: You'll need to run 'flutter pub run build_runner build' to generate habit.g.dart
  Hive.registerAdapter(HabitAdapter());

  // Open the boxes
  await Hive.openBox<Habit>('habits_box');
  await Hive.openBox('settings');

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
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('es'), Locale('fr')],
      home: const DashboardScreen(),
    );
  }
}
