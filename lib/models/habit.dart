import 'package:hive/hive.dart';
part 'habit.g.dart';

@HiveType(typeId: 0)
class Habit extends HiveObject {
  @HiveField(0)
  String trigger;

  @HiveField(1)
  String action;

  @HiveField(2)
  bool isCompleted;

  @HiveField(3)
  DateTime lastCompleted;

  @HiveField(4)
  late DateTime dateCreated;

  @HiveField(5)
  late int totalCompletions;

  Habit({
    required this.trigger,
    required this.action,
    this.isCompleted = false,
    required this.lastCompleted,
    DateTime? dateCreated,
    totalCompletions,
  }) {
    this.dateCreated = dateCreated ?? DateTime.now();
    this.totalCompletions = totalCompletions ?? 0;
  }

  /// Calculate the current streak in days
  int getStreak() {
    final today = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    );
    final lastDate = DateTime(
      lastCompleted.year,
      lastCompleted.month,
      lastCompleted.day,
    );

    // If last completed is today or yesterday, continue counting back
    int streak = 0;
    DateTime current = today;

    while (current == lastDate ||
        current.difference(lastDate).inDays == streak) {
      streak++;
      current = current.subtract(Duration(days: 1));
      if (current.isBefore(dateCreated)) break;
    }

    return streak;
  }
}
