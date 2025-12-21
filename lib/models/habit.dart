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

  Habit({
    required this.trigger,
    required this.action,
    this.isCompleted = false,
    required this.lastCompleted,
    DateTime? dateCreated,
  }) {
    this.dateCreated = dateCreated ?? DateTime.now();
  }
}
