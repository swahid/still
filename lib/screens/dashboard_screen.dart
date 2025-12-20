import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:still/models/habit.dart';
import 'package:still/screens/add_habit_screen.dart';
import 'package:still/widgets/habit_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Box<Habit> habitBox;

  @override
  void initState() {
    super.initState();
    habitBox = Hive.box<Habit>('habits_box');

    // Day 1: Add a dummy habit if the box is empty so you have something to see
    if (habitBox.isEmpty) {
      habitBox.add(
        Habit(
          trigger: "pour my morning coffee",
          action: "breathe deeply for 1 minute",
          dateCreated: DateTime.now(),
          lastCompleted: DateTime.now(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.all(30.0),
              child: Text(
                "good morning.",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w300,
                  color: Color(0xFF2D2D2D),
                ),
              ),
            ),
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: habitBox.listenable(),
                builder: (context, Box<Habit> box, _) {
                  return ListView.builder(
                    itemCount: box.length,
                    itemBuilder: (context, index) {
                      final habit = box.getAt(index);
                      return HabitCard(
                        trigger: habit!.trigger,
                        action: habit.action,
                        onComplete: () {
                          // Update Hive when completed
                          habit.isCompleted = true;
                          habit.save();
                          print("Habit Completed: ${habit.action}");
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      // Inside Scaffold of DashboardScreen
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF8FBC8F),
        elevation: 2,
        shape: const CircleBorder(),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddHabitScreen()),
          );
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
