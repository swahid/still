import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/habit.dart';

class AddHabitScreen extends StatefulWidget {
  const AddHabitScreen({super.key});

  @override
  State<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends State<AddHabitScreen> {
  final TextEditingController _triggerController = TextEditingController();
  final TextEditingController _actionController = TextEditingController();

  void _saveHabit() {
    if (_triggerController.text.isNotEmpty &&
        _actionController.text.isNotEmpty) {
      final newHabit = Habit(
        trigger: _triggerController.text.trim(),
        action: _actionController.text.trim(),
        dateCreated: DateTime.now(),
        lastCompleted: DateTime.now(),
      );

      // Save to Hive
      final habitBox = Hive.box<Habit>('habits_box');
      habitBox.add(newHabit);

      Navigator.pop(context); // Go back to Dashboard
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "new stack.",
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w300),
            ),
            const SizedBox(height: 40),

            // Trigger Input
            Text("After I...", style: TextStyle(color: Colors.grey[500])),
            TextField(
              controller: _triggerController,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: "pour my tea",
                border: InputBorder.none,
                hintStyle: TextStyle(color: Color(0xFFD1D1D1)),
              ),
              style: const TextStyle(fontSize: 20),
            ),

            const SizedBox(height: 30),

            // Action Input
            Text("I will...", style: TextStyle(color: Colors.grey[500])),
            TextField(
              controller: _actionController,
              decoration: const InputDecoration(
                hintText: "meditate for 2 minutes",
                border: InputBorder.none,
                hintStyle: TextStyle(color: Color(0xFFD1D1D1)),
              ),
              style: const TextStyle(fontSize: 20),
            ),

            const Spacer(),

            // Save Button
            Center(
              child: GestureDetector(
                onTap: _saveHabit,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 50,
                    vertical: 15,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF8FBC8F),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Text(
                    "Save Stack",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }
}
