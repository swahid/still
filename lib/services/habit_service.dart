import 'package:hive/hive.dart';
import 'package:still/models/habit.dart';

class DawnResetResult {
  final List<Habit> toReset;
  final bool streakBroken;

  DawnResetResult({required this.toReset, required this.streakBroken});
}

class HabitService {
  /// Checks whether a dawn reset should run and returns the habits to reset
  /// without mutating them. Caller is responsible for applying the reset
  /// after any visual animation.
  static DawnResetResult checkDawnReset(
    Box<Habit> habitBox, {
    int dawnHour = 4,
  }) {
    final now = DateTime.now();

    // If current time is before dawn threshold, do nothing
    if (now.hour < dawnHour)
      return DawnResetResult(toReset: [], streakBroken: false);

    // Use a simple settings box to record last reset date
    final Box settings = Hive.box('settings');
    final DateTime? lastReset = settings.get('lastDawnReset') as DateTime?;
    if (lastReset != null) {
      if (lastReset.year == now.year &&
          lastReset.month == now.month &&
          lastReset.day == now.day) {
        // Already reset today
        return DawnResetResult(toReset: [], streakBroken: false);
      }
    }

    final List<Habit> toReset = [];
    bool streakBroken = false;

    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    for (var habit in habitBox.values) {
      final DateTime? last = habit.lastCompleted;
      if (last == null) continue;

      final lastDate = DateTime(last.year, last.month, last.day);
      if (lastDate.isBefore(today)) {
        // Needs reset
        toReset.add(habit);

        // If lastCompleted was before yesterday, streak broken
        if (lastDate.isBefore(yesterday)) {
          streakBroken = true;
        }
      }
    }

    return DawnResetResult(toReset: toReset, streakBroken: streakBroken);
  }

  /// Record that a dawn reset has occurred today
  static void recordDawnReset() {
    final Box settings = Hive.box('settings');
    final now = DateTime.now();
    settings.put('lastDawnReset', DateTime(now.year, now.month, now.day));
  }

  /// Restore streak by setting lastCompleted to yesterday for given habits
  static void restoreStreakForHabits(List<Habit> habits) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final DateTime day = DateTime(
      yesterday.year,
      yesterday.month,
      yesterday.day,
    );
    for (var h in habits) {
      h.lastCompleted = day;
      h.save();
    }
  }

  /// Points (leaf) helpers stored in a simple 'settings' box.
  static int getPoints() {
    final Box settings = Hive.box('settings');
    return settings.get('leafPoints', defaultValue: 0) as int;
  }

  static void addPoints(int amount) {
    final Box settings = Hive.box('settings');
    final int current = settings.get('leafPoints', defaultValue: 0) as int;
    settings.put('leafPoints', current + amount);
  }

  /// Attempts to consume points. Returns true if successful.
  static bool consumePoints(int amount) {
    final Box settings = Hive.box('settings');
    final int current = settings.get('leafPoints', defaultValue: 0) as int;
    if (current >= amount) {
      settings.put('leafPoints', current - amount);
      return true;
    }
    return false;
  }
}
