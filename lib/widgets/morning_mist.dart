import 'dart:async';

import 'package:flutter/material.dart';

class MorningMist extends StatefulWidget {
  /// Called when the mist animation completes.
  final VoidCallback onComplete;
  final Duration duration;

  const MorningMist({
    Key? key,
    required this.onComplete,
    this.duration = const Duration(milliseconds: 1100),
  }) : super(key: key);

  @override
  State<MorningMist> createState() => _MorningMistState();
}

class _MorningMistState extends State<MorningMist>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration);

    _opacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, -0.08),
      end: const Offset(0, 0.12),
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));

    _start();
  }

  Future<void> _start() async {
    try {
      await _ctrl.forward().orCancel;
      await Future.delayed(const Duration(milliseconds: 220));
      if (mounted) {
        _ctrl.reverse();
      }
    } on TickerCanceled {
      // animation canceled
    } finally {
      widget.onComplete();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: true,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, child) {
          return Opacity(
            opacity: _opacity.value,
            child: FractionalTranslation(
              translation: _slide.value,
              child: child,
            ),
          );
        },
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFF6F9FF), Color(0x00F6F9FF)],
            ),
          ),
        ),
      ),
    );
  }
}
