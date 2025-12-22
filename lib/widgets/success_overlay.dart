import 'package:flutter/material.dart';

class SuccessGardenOverlay extends StatefulWidget {
  final int totalCompletions;
  const SuccessGardenOverlay({super.key, required this.totalCompletions});

  @override
  State<SuccessGardenOverlay> createState() => _SuccessGardenOverlayState();
}

class _SuccessGardenOverlayState extends State<SuccessGardenOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _growth;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500), // Slow, calm growth
    );
    _growth = CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white.withOpacity(0.95), // Soft breath-like white
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // The Drawing of the Tree
            SizedBox(
              height: 200,
              width: 200,
              child: AnimatedBuilder(
                animation: _growth,
                builder: (context, child) {
                  return CustomPaint(
                    painter: TreePainter(
                      progress: _growth.value,
                      stage: widget.totalCompletions,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 40),
            const Text(
              "still.",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w200,
                letterSpacing: 4,
                color: Color(0xFF5F6F52), // Sage Green
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TreePainter extends CustomPainter {
  final double progress;
  final int stage;

  TreePainter({required this.progress, required this.stage});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF8DA399)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final path = Path();
    final bottom = size.height;
    final center = size.width / 2;

    // Drawing a simple "Y" shape that grows
    path.moveTo(center, bottom);
    path.lineTo(center, bottom - (60 * progress)); // Trunk

    if (progress > 0.5) {
      double branchProgress = (progress - 0.5) * 2;
      path.moveTo(center, bottom - 60);
      path.lineTo(
        center - (30 * branchProgress),
        bottom - 60 - (30 * branchProgress),
      ); // Left
      path.moveTo(center, bottom - 60);
      path.lineTo(
        center + (30 * branchProgress),
        bottom - 60 - (30 * branchProgress),
      ); // Right
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(TreePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
