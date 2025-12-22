import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/habit.dart';

class ForestViewScreen extends StatelessWidget {
  const ForestViewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final habitBox = Hive.box<Habit>('habits_box');

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9F8), // Very light sage tint
      appBar: AppBar(
        title: const Text(
          "your garden",
          style: TextStyle(fontWeight: FontWeight.w200, letterSpacing: 2),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: ValueListenableBuilder(
        valueListenable: habitBox.listenable(),
        builder: (context, Box<Habit> box, _) {
          final habits = box.values.toList();

          if (habits.isEmpty) {
            return const Center(child: Text("no seeds planted yet."));
          }

          return GridView.builder(
            padding: const EdgeInsets.all(24),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3, // 3 trees per row
              crossAxisSpacing: 20,
              mainAxisSpacing: 40,
            ),
            itemCount: habits.length,
            itemBuilder: (context, index) {
              final habit = habits[index];
              return Column(
                children: [
                  Expanded(child: _buildTreeIcon(habit.totalCompletions)),
                  const SizedBox(height: 8),
                  Text(
                    habit.action.toLowerCase(),
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildTreeIcon(int completions) {
    // Evolution logic: Seed -> Sapling -> Mature Tree
    double size;
    Color color;
    String icon;

    if (completions < 7) {
      size = 20.0;
      color = Colors.brown[300]!;
      icon = "🌱";
    } else if (completions < 30) {
      size = 40.0;
      color = Colors.green[300]!;
      icon = "🌿";
    } else {
      size = 60.0;
      color = const Color(0xFF5F6F52);
      icon = "🌳";
    }

    return AnimatedContainer(
      duration: const Duration(seconds: 1),
      child: Center(
        child: Text(icon, style: TextStyle(fontSize: size)),
      ),
    );
  }
}
