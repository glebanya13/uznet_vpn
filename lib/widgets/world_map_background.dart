import 'package:flutter/material.dart';

class WorldMapBackground extends StatelessWidget {
  final Widget child;
  const WorldMapBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF050810),
                Color(0xFF0C1524),
                Color(0xFF0A1220),
                Color(0xFF060914),
              ],
              stops: [0.0, 0.35, 0.65, 1.0],
            ),
          ),
        ),
        CustomPaint(
          painter: _MapGridPainter(),
          child: const SizedBox.expand(),
        ),
        Container(color: const Color(0xCC0A0A0A)),
        child,
      ],
    );
  }
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xFF1E3A5F).withValues(alpha: 0.12)
      ..strokeWidth = 1;
    const step = 48.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
