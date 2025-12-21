import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:still/l10n/gen_l10n/app_localizations.dart';

class HabitCard extends StatefulWidget {
  final String trigger;
  final String action;
  final bool isCompleted;
  final VoidCallback onComplete;
  final VoidCallback onTap;

  const HabitCard({
    super.key,
    required this.trigger,
    required this.action,
    required this.onComplete,
    required this.onTap,
    this.isCompleted = false,
  });

  @override
  State<HabitCard> createState() => _HabitCardState();
}

class _HabitCardState extends State<HabitCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isFinished = false;

  @override
  void initState() {
    super.initState();
    // 1.5 seconds hold time as we planned
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_isFinished) {
        HapticFeedback.heavyImpact(); // The "Zen" vibrate
        setState(() => _isFinished = true);
        widget.onComplete();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Opacity(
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
                      AppLocalizations.of(
                        context,
                      )!.afterITemplate(widget.trigger),
                      style: TextStyle(color: Colors.grey[500], fontSize: 14),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      AppLocalizations.of(
                        context,
                      )!.iWillTemplate(widget.action),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onLongPressStart: (_) =>
                    _isFinished ? null : _controller.forward(),
                onLongPressEnd: (_) =>
                    _isFinished ? null : _controller.reverse(),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: _controller.value,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF8FBC8F),
                      ),
                      backgroundColor: Colors.grey[200],
                    ),
                    Icon(
                      _isFinished ? Icons.check : Icons.fingerprint,
                      color: _isFinished
                          ? const Color(0xFF8FBC8F)
                          : Colors.grey[400],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
