import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:still/services/text_service.dart';
import 'package:still/models/habit.dart';

class HabitCard extends StatefulWidget {
  final String trigger;
  final String action;
  final bool isCompleted;
  final VoidCallback onComplete;
  final Habit? habit;

  const HabitCard({
    super.key,
    required this.trigger,
    required this.action,
    required this.onComplete,
    this.isCompleted = false,
    this.habit,
  });

  @override
  State<HabitCard> createState() => _HabitCardState();
}

class _HabitCardState extends State<HabitCard> with TickerProviderStateMixin {
  late AnimationController _controller;
  late AnimationController _scaleController;
  bool _isFinished = false;

  @override
  void initState() {
    super.initState();
    // 1.5 seconds hold time as we planned
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_isFinished) {
        HapticFeedback.heavyImpact(); // The "Zen" vibrate
        setState(() => _isFinished = true);
        widget.onComplete();
      }
    });
    // If the habit is already completed, reflect that in local state
    _isFinished = widget.isCompleted;
    if (_isFinished) {
      // show full progress visually
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(covariant HabitCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Sync local finished state if parent updates completion
    if (widget.isCompleted && !_isFinished) {
      setState(() {
        _isFinished = true;
        _controller.value = 1.0;
      });
    } else if (!widget.isCompleted && _isFinished) {
      setState(() {
        _isFinished = false;
        _controller.value = 0.0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Build the visual card content
    final cardContent = Opacity(
      opacity: widget.isCompleted ? 0.5 : 1.0,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    TextService.get('afterITemplate', {
                      'trigger': widget.trigger,
                    }),
                    style: TextStyle(color: Colors.grey[500], fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    TextService.get('iWillTemplate', {'action': widget.action}),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (widget.habit != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        '${widget.habit!.getStreak()} day${widget.habit!.getStreak() != 1 ? 's' : ''} 🌿',
                        style: TextStyle(
                          fontSize: 12,
                          color: const Color(0xFF8FBC8F),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            // Right-side control: either a static check for completed
            // or the interactive progress indicator for completing
            widget.isCompleted || _isFinished
                ? Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.green[50],
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Color(0xFF8FBC8F),
                      size: 28,
                    ),
                  )
                : AnimatedBuilder(
                    animation: Listenable.merge([
                      _controller,
                      _scaleController,
                    ]),
                    builder: (context, child) {
                      final scale = 1.0 + (_scaleController.value * 0.3);
                      return Transform.scale(
                        scale: scale,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color.lerp(
                                  Colors.grey[100],
                                  const Color(0xFF8FBC8F),
                                  _controller.value,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 48,
                              height: 48,
                              child: CircularProgressIndicator(
                                value: _controller.value,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  Color(0xFF8FBC8F),
                                ),
                                backgroundColor: Colors.transparent,
                              ),
                            ),
                            Icon(
                              Icons.fingerprint,
                              color: _controller.value > 0.5
                                  ? Colors.white
                                  : Colors.grey[400],
                              size: 20,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );

    // If the card is active, allow long-press on the whole card to trigger
    // the same completion animation as the icon. This won't interfere with
    // Dismissible swipe gestures since it's an inner gesture.
    if (!widget.isCompleted && !_isFinished) {
      return GestureDetector(
        onLongPressStart: (_) {
          _scaleController.forward();
          _controller.forward();
        },
        onLongPressEnd: (_) {
          _scaleController.reverse();
          _controller.reverse();
        },
        child: cardContent,
      );
    }

    return cardContent;
  }

  Widget _getGrowthIcon(int completions) {
    if (completions < 7) {
      return const Text("🌱", style: TextStyle(fontSize: 20)); // Seedling
    } else if (completions < 30) {
      return const Text("🌿", style: TextStyle(fontSize: 20)); // Plant
    } else {
      return const Text("🌳", style: TextStyle(fontSize: 20)); // Tree
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scaleController.dispose();
    super.dispose();
  }
}
