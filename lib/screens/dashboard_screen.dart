import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:still/models/habit.dart';
import 'package:still/screens/add_habit_screen.dart';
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
    _initApp();
    habitBox = Hive.box<Habit>('habits_box');

    // Animate greeting on first frame
    _greetingVisible = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() => _greetingVisible = true);
      // After initial greeting animation, check for dawn reset
      _maybeRunDawnReset();
    });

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

  void _initApp() async {
    // 1. Request the popup
    await NotificationService.requestPermissions();

    // 2. Refresh our daily nudges for existing habits
    // This ensures the hardware alarm is actually set
    final box = Hive.box<Habit>('habits_box');
    for (var habit in box.values) {
      if (!habit.isCompleted) {
        NotificationService.scheduleDailyNudge(habit);
      }
    }
    // Listen for notification taps
    NotificationService.onNotifications.stream.listen((payload) {
      print("User tapped notification for habit ID: $payload");
      // You can navigate or trigger a specific animation here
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
      // brief reset to re-run greeting animation
      _animateGreeting();
      // When app resumes, check for possible dawn reset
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

      // Wait for mist animation to signal completion (or timeout)
      await _mistCompleter!.future.timeout(
        const Duration(seconds: 3),
        onTimeout: () {},
      );

      // Apply resets: set isCompleted=false and save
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
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Streak updated')));
      }
    } catch (e) {
      // ignore errors here — we don't want to crash on dawn checks
    }
  }

  Future<void> _showStreakGuardDialog() async {
    final cost = 100;
    final points = HabitService.getPoints();

    final restore = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Streak Guard'),
          content: Text(
            points >= cost
                ? 'Looks like your streak may have been broken. Spend $cost 🍃 to restore it?'
                : 'Your streak may have been broken. Restore for $cost 🍃 (not enough leaves).',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Keep it'),
            ),
            TextButton(
              onPressed: points >= cost
                  ? () => Navigator.of(context).pop(true)
                  : null,
              child: Text('Restore ($cost 🍃)'),
            ),
          ],
        );
      },
    );

    if (restore == true) {
      final ok = HabitService.consumePoints(cost);
      if (ok) {
        HabitService.restoreStreakForHabits(_pendingResets);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Streak restored')));
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Not enough leaves')));
      }
    }
  }

  void _animateGreeting() async {
    setState(() => _greetingVisible = false);
    await Future.delayed(const Duration(milliseconds: 180));
    if (mounted) setState(() => _greetingVisible = true);
  }

  String _greeting(BuildContext context) {
    final hour = DateTime.now().hour;
    // Dawn considered 4:00 as start of morning
    if (hour >= 4 && hour < 12) {
      return TextService.get('goodMorning');
    } else if (hour >= 12 && hour < 17) {
      return TextService.get('goodAfternoon');
    } else if (hour >= 17 && hour < 21) {
      return TextService.get('goodEvening');
    }
    return TextService.get('goodNight');
  }

  Widget _greetingWidget(BuildContext context) {
    final hour = DateTime.now().hour;
    String title;
    String subtitle;

    if (hour >= 4 && hour < 12) {
      title = TextService.get('goodMorning');
      subtitle = TextService.get('stillMorning');
    } else if (hour >= 12 && hour < 17) {
      title = TextService.get('goodAfternoon');
      subtitle = TextService.get('stillAfternoon');
    } else if (hour >= 17 && hour < 21) {
      title = TextService.get('goodEvening');
      subtitle = TextService.get('stillEvening');
    } else {
      title = TextService.get('goodNight');
      subtitle = TextService.get('stillNight');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          key: ValueKey('greeting_$hour'),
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

  bool _isSuccessShowing = false;

  void _checkDailySuccess() {
    final habits = habitBox.values.toList();
    final allDone = habits.isNotEmpty && habits.every((h) => h.isCompleted);

    if (allDone) {
      // Navigate to Success Screen with a Fade
      Navigator.of(context).push(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              SuccessGardenOverlay(
                totalCompletions: habits.first.totalCompletions,
              ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 800),
        ),
      );

      // Auto-return to dashboard after 5 seconds of calm
      Future.delayed(const Duration(seconds: 5), () {
        if (mounted) Navigator.pop(context);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(30.0),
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
                              fontWeight: FontWeight.w400,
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
                      final habits = box.values.cast<Habit>().toList();
                      // Put active (not completed) habits first, then completed ones
                      habits.sort((a, b) {
                        if (a.isCompleted == b.isCompleted) return 0;
                        return a.isCompleted ? 1 : -1;
                      });

                      return ListView.builder(
                        itemCount: habits.length,
                        itemBuilder: (context, index) {
                          final habit = habits[index];

                          return Dismissible(
                            key: Key('habit_${habit.key}'),
                            direction: DismissDirection.horizontal,
                            confirmDismiss: (direction) async {
                              if (direction == DismissDirection.startToEnd) {
                                // Swipe right: mark complete but do not remove
                                if (!habit.isCompleted) {
                                  habit.isCompleted = true;
                                  habit.lastCompleted = DateTime.now();
                                  habit.save();
                                  HabitService.addPoints(10);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        TextService.get('stackCompleted'),
                                      ),
                                      duration: const Duration(seconds: 2),
                                    ),
                                  );
                                }
                                return false; // Cancel the dismiss (keeps item)
                              }

                              // For endToStart (swipe left): delete and allow dismissal
                              if (direction == DismissDirection.endToStart) {
                                await habit.delete();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      TextService.get('stackRemoved'),
                                    ),
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                                return true;
                              }

                              return false;
                            },
                            background: Container(
                              alignment: Alignment.centerLeft,
                              padding: const EdgeInsets.only(left: 30),
                              color: Colors.green[50],
                              child: const Icon(
                                Icons.check_circle_outline,
                                color: Colors.green,
                              ),
                            ),
                            secondaryBackground: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 30),
                              color: Colors.red[50],
                              child: const Icon(
                                Icons.delete_outline,
                                color: Colors.redAccent,
                              ),
                            ),
                            child: HabitCard(
                              trigger: habit.trigger,
                              action: habit.action,
                              isCompleted: habit.isCompleted,
                              habit: habit,
                              onComplete: () {
                                if (!habit.isCompleted) {
                                  habit.isCompleted = true;
                                  habit.lastCompleted = DateTime.now();
                                  habit.save();
                                  HabitService.addPoints(10);

                                  _checkDailySuccess();

                                  // OFFLINE SYNC: Cancel today's reminder since it's already done
                                  NotificationService.cancelNotification(
                                    habit.key as int,
                                  );

                                  // Reschedule for tomorrow morning automatically
                                  NotificationService.scheduleDailyNudge(habit);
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
                  onComplete: () {
                    if (!(_mistCompleter?.isCompleted ?? true))
                      _mistCompleter?.complete();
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
