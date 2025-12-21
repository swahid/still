import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:still/models/habit.dart';
import 'package:still/screens/add_habit_screen.dart';
import 'package:still/widgets/habit_card.dart';
import 'package:still/l10n/gen_l10n/app_localizations.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with WidgetsBindingObserver {
  late Box<Habit> habitBox;
  bool _greetingVisible = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    habitBox = Hive.box<Habit>('habits_box');

    // Animate greeting on first frame
    _greetingVisible = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() => _greetingVisible = true);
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
    }
    super.didChangeAppLifecycleState(state);
  }

  void _animateGreeting() async {
    setState(() => _greetingVisible = false);
    await Future.delayed(const Duration(milliseconds: 180));
    if (mounted) setState(() => _greetingVisible = true);
  }

  String _greeting(BuildContext context) {
    final hour = DateTime.now().hour;
    // Dawn considered 4:00 as start of morning
    if (hour >= 4 && hour < 12)
      return AppLocalizations.of(context)!.goodMorning;
    if (hour >= 12 && hour < 17)
      return AppLocalizations.of(context)!.goodAfternoon;
    if (hour >= 17 && hour < 21)
      return AppLocalizations.of(context)!.goodEvening;
    return AppLocalizations.of(context)!.goodNight;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(30.0),
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 600),
                opacity: _greetingVisible ? 1.0 : 0.0,
                child: Text(
                  _greeting(context),
                  key: ValueKey(_greeting(context)),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w300,
                    color: Color(0xFF2D2D2D),
                  ),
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
                      if (habit == null) return const SizedBox.shrink();

                      return Dismissible(
                        key: Key('habit_$index'),
                        direction: DismissDirection.horizontal,
                        confirmDismiss: (direction) async {
                          if (direction == DismissDirection.startToEnd) {
                            // Swipe right: mark complete but do not remove
                            setState(() {
                              habit.isCompleted = true;
                              habit.save();
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  AppLocalizations.of(context)!.stackCompleted,
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                            return false; // Cancel the dismiss (keeps item)
                          }
                          // For endToStart (swipe left) allow dismissal
                          return true;
                        },
                        onDismissed: (direction) {
                          if (direction == DismissDirection.endToStart) {
                            // Swipe left: Delete
                            habit.delete();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  AppLocalizations.of(context)!.stackRemoved,
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          }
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
                          onComplete: () {
                            if (!habit.isCompleted) {
                              setState(() {
                                habit.isCompleted = true;
                                habit.save();
                              });
                            }
                          },
                          onTap: () {
                            if (!habit.isCompleted) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      AddHabitScreen(habit: habit),
                                ),
                              );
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
