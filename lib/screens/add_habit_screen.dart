import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:still/services/notification_service.dart';
import 'package:still/services/text_service.dart';
import '../models/habit.dart';

class AddHabitScreen extends StatefulWidget {
  final Habit? habit;

  const AddHabitScreen({super.key, this.habit});

  @override
  State<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends State<AddHabitScreen> {
  late TextEditingController _triggerController;
  late TextEditingController _actionController;

  @override
  void initState() {
    super.initState();
    _triggerController = TextEditingController(
      text: widget.habit?.trigger ?? "",
    );
    _actionController = TextEditingController(text: widget.habit?.action ?? "");
  }

  @override
  void dispose() {
    _triggerController.dispose();
    _actionController.dispose();
    super.dispose();
  }

  Future<void> _saveHabit() async {
    if (_triggerController.text.isNotEmpty &&
        _actionController.text.isNotEmpty) {
      if (widget.habit != null) {
        // EDIT MODE
        widget.habit!.trigger = _triggerController.text.trim();
        widget.habit!.action = _actionController.text.trim();
        widget.habit!.save();
      } else {
        // ADD MODE
        final newHabit = Habit(
          trigger: _triggerController.text.trim(),
          action: _actionController.text.trim(),
          dateCreated: DateTime.now(),
          lastCompleted: DateTime.now(),
        );

        final habitBox = Hive.box<Habit>('habits_box');
        habitBox.add(newHabit);

        // Reschedule for tomorrow morning automatically
        // await NotificationService.showInstantTestNotification();
        NotificationService.scheduleDailyNudge(newHabit);
      }

      Navigator.pop(context);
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
            Text(
              widget.habit != null
                  ? TextService.get('editStack')
                  : TextService.get('newStack'),
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w300),
            ),
            const SizedBox(height: 40),

            // Trigger Input
            Text(
              TextService.get('afterI'),
              style: TextStyle(color: Colors.grey[500]),
            ),
            TextField(
              controller: _triggerController,
              autofocus: true,
              decoration: InputDecoration(
                hintText: TextService.get('triggerHint'),
                border: InputBorder.none,
                hintStyle: const TextStyle(color: Color(0xFFD1D1D1)),
              ),
              style: const TextStyle(fontSize: 20),
            ),

            const SizedBox(height: 30),

            // Action Input
            Text(
              TextService.get('iWill'),
              style: TextStyle(color: Colors.grey[500]),
            ),
            TextField(
              controller: _actionController,
              decoration: InputDecoration(
                hintText: TextService.get('actionHint'),
                border: InputBorder.none,
                hintStyle: const TextStyle(color: Color(0xFFD1D1D1)),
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
                  child: Text(
                    widget.habit != null
                        ? TextService.get('updateStack')
                        : TextService.get('saveStack'),
                    style: const TextStyle(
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
