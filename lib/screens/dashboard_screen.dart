import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Added for System UI control
import 'package:hive_flutter/hive_flutter.dart';
import 'package:still/models/habit.dart';
import 'package:still/screens/add_habit_screen.dart';
import 'package:still/screens/forest_view_screen.dart'; // Added Forest View
import 'package:still/services/notification_service.dart';
import 'package:still/widgets/habit_card.dart';
import 'package:still/services/text_service.dart';
import 'package:still/services/habit_service.dart';
import 'package:still/widgets/morning_mist.dart';
import 'package:still/widgets/success_overlay.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with WidgetsBindingObserver {
  late Box<Habit> habitBox;
  bool _greetingVisible = false;
  bool _showMist = false;
  List<Habit> _pendingResets = [];
  Completer<void>? _mistCompleter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    habitBox = Hive.box<Habit>('habits_box');
    _initApp();

    _greetingVisible = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _greetingVisible = true);
      _maybeRunDawnReset();
    });

    if (habitBox.isEmpty) {
      habitBox.add(
        Habit(
          trigger: "pour my morning coffee",
          action: "breathe deeply for 1 minute",
          dateCreated: DateTime.now(),
          lastCompleted: DateTime.now().subtract(const Duration(days: 1)),
        ),
      );
    }
  }

  void _initApp() async {
    await NotificationService.requestPermissions();

    // Refresh offline daily nudges
    for (var habit in habitBox.values) {
      if (!habit.isCompleted) {
        NotificationService.scheduleDailyNudge(habit);
      }
    }

    NotificationService.onNotifications.stream.listen((payload) {
      debugPrint("User tapped notification for habit ID: $payload");
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _animateGreeting();
      _maybeRunDawnReset();
    }
    super.didChangeAppLifecycleState(state);
  }

  Future<void> _maybeRunDawnReset() async {
    try {
      final result = HabitService.checkDawnReset(habitBox);
      if (result.toReset.isEmpty) return;

      _pendingResets = result.toReset;
      _mistCompleter = Completer<void>();
      setState(() => _showMist = true);

      await _mistCompleter!.future.timeout(
        const Duration(seconds: 3),
        onTimeout: () {},
      );

      for (var h in _pendingResets) {
        h.isCompleted = false;
        h.save();
      }

      HabitService.recordDawnReset();
      setState(() {
        _pendingResets = [];
        _showMist = false;
        _mistCompleter = null;
      });

      if (result.streakBroken) {
        _showStreakGuardDialog();
      }
    } catch (e) {
      debugPrint("Dawn reset error: $e");
    }
  }

  Future<void> _showStreakGuardDialog() async {
    final cost = 100;
    final points = HabitService.getPoints();

    final restore = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Streak Guard',
          style: TextStyle(fontWeight: FontWeight.w300),
        ),
        content: Text(
          points >= cost
              ? 'Your streak may have been broken. Spend $cost 🍃 to restore it?'
              : 'Your streak was broken. You need $cost 🍃 to restore it.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep it', style: TextStyle(color: Colors.grey)),
          ),
          if (points >= cost)
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text(
                'Restore',
                style: TextStyle(color: Color(0xFF8FBC8F)),
              ),
            ),
        ],
      ),
    );

    if (restore == true) {
      final ok = HabitService.consumePoints(cost);
      if (ok) {
        HabitService.restoreStreakForHabits(_pendingResets);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Streak restored')));
      }
    }
  }

  void _animateGreeting() async {
    if (!mounted) return;
    setState(() => _greetingVisible = false);
    await Future.delayed(const Duration(milliseconds: 180));
    if (mounted) setState(() => _greetingVisible = true);
  }

  void _checkDailySuccess() {
    final habits = habitBox.values.toList();
    final allDone = habits.isNotEmpty && habits.every((h) => h.isCompleted);

    if (allDone) {
      HapticFeedback.mediumImpact(); // Subtle vibration for accomplishment

      Navigator.of(context).push(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              SuccessGardenOverlay(
                totalCompletions: habits.fold(
                  0,
                  (sum, h) => sum + h.totalCompletions,
                ),
              ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 1000),
        ),
      );

      Future.delayed(const Duration(seconds: 5), () {
        if (mounted && Navigator.of(context).canPop()) {
          Navigator.pop(context);
        }
      });
    }
  }

  Widget _greetingWidget(BuildContext context) {
    final hour = DateTime.now().hour;
    String title = TextService.get('goodMorning');
    String subtitle = TextService.get('stillMorning');

    if (hour >= 12 && hour < 17) {
      title = TextService.get('goodAfternoon');
      subtitle = TextService.get('stillAfternoon');
    } else if (hour >= 17 && hour < 21) {
      title = TextService.get('goodEvening');
      subtitle = TextService.get('stillEvening');
    } else if (hour >= 21 || hour < 4) {
      title = TextService.get('goodNight');
      subtitle = TextService.get('stillNight');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w300,
            color: Color(0xFF2D2D2D),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w300,
            color: Color(0xFF6E6E6E),
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 30.0,
                    vertical: 20,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 600),
                          opacity: _greetingVisible ? 1.0 : 0.0,
                          child: _greetingWidget(context),
                        ),
                      ),
                      // Forest View Entry Point
                      IconButton(
                        icon: const Icon(
                          Icons.filter_vintage_outlined,
                          color: Color(0xFF8DA399),
                          size: 28,
                        ),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ForestViewScreen(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      ValueListenableBuilder(
                        valueListenable: Hive.box('settings').listenable(),
                        builder: (context, Box settings, _) {
                          final points =
                              settings.get('leafPoints', defaultValue: 0)
                                  as int;
                          return Text(
                            '$points 🍃',
                            style: const TextStyle(
                              fontSize: 16,
                              color: Color(0xFF6E6E6E),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ValueListenableBuilder(
                    valueListenable: habitBox.listenable(),
                    builder: (context, Box<Habit> box, _) {
                      final habits = box.values.toList();
                      habits.sort(
                        (a, b) => a.isCompleted == b.isCompleted
                            ? 0
                            : (a.isCompleted ? 1 : -1),
                      );

                      return ListView.builder(
                        padding: const EdgeInsets.only(bottom: 100),
                        itemCount: habits.length,
                        itemBuilder: (context, index) {
                          final habit = habits[index];
                          return Dismissible(
                            key: Key('habit_${habit.key}'),
                            direction: DismissDirection.endToStart,
                            onDismissed: (_) => habit.delete(),
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 30),
                              color: Colors.red[50],
                              child: const Icon(
                                Icons.delete_outline,
                                color: Colors.redAccent,
                              ),
                            ),
                            child: HabitCard(
                              habit: habit,
                              trigger: habit.trigger,
                              action: habit.action,
                              isCompleted: habit.isCompleted,
                              onComplete: () {
                                if (!habit.isCompleted) {
                                  setState(() {
                                    habit.isCompleted = true;
                                    habit.totalCompletions += 1;
                                    habit.lastCompleted = DateTime.now();
                                    habit.save();
                                  });

                                  HabitService.addPoints(20);
                                  NotificationService.cancelNotification(
                                    habit.key as int,
                                  );
                                  NotificationService.scheduleDailyNudge(habit);

                                  _checkDailySuccess();
                                }
                              },
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
            if (_showMist)
              Positioned.fill(
                child: MorningMist(
                  onComplete: () => _mistCompleter?.complete(),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF8FBC8F),
        elevation: 2,
        shape: const CircleBorder(),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AddHabitScreen()),
        ),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
