import 'dart:async';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:sensors_plus/sensors_plus.dart'; // Add this
import '../models/habit.dart';

class ForestViewScreen extends StatefulWidget {
  const ForestViewScreen({super.key});

  @override
  State<ForestViewScreen> createState() => _ForestViewScreenState();
}

class _ForestViewScreenState extends State<ForestViewScreen> {
  double _x = 0, _y = 0; // Sensor coordinates
  StreamSubscription<AccelerometerEvent>? _subscription;

  @override
  void initState() {
    super.initState();
    // Listen to the phone's tilt
    _subscription = accelerometerEventStream().listen((AccelerometerEvent event) {
      setState(() {
        // We limit the movement so it's a "gentle" sway, not dizzying
        _x = event.x; 
        _y = event.y;
      });
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final habitBox = Hive.box<Habit>('habits_box');

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9F8),
      appBar: AppBar(
        title: const Text("Your Garden", 
          style: TextStyle(fontWeight: FontWeight.w200, letterSpacing: 2)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ValueListenableBuilder(
        valueListenable: habitBox.listenable(),
        builder: (context, Box<Habit> box, _) {
          final habits = box.values.toList();
          return GridView.builder(
            padding: const EdgeInsets.all(24),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 40,
              crossAxisSpacing: 20,
            ),
            itemCount: habits.length,
            itemBuilder: (context, index) {
              final habit = habits[index];
              
              // PARALLAX CALCULATION
              // Trees further down the list (or random) can move differently to create depth
              double offsetMultiplier = (index % 3 + 1) * 1.5;

              return AnimatedContainer(
                duration: const Duration(milliseconds: 100), // Smooth out the sensor jitter
                transform: Matrix4.translationValues(
                  _x * offsetMultiplier, 
                  _y * offsetMultiplier, 
                  0,
                ),
                child: Column(
                  children: [
                    Expanded(child: _buildTreeIcon(habit.totalCompletions)),
                    const SizedBox(height: 8),
                    Text(
                      habit.action.toLowerCase(),
                      style: const TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildTreeIcon(int completions) {
    String icon = completions < 7 ? "🌱" : completions < 30 ? "🌿" : "🌳";
    double size = completions < 7 ? 24.0 : completions < 30 ? 44.0 : 64.0;
    return Center(child: Text(icon, style: TextStyle(fontSize: size)));
  }
}