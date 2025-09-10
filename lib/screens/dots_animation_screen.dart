import 'dart:math';

import 'package:flutter/material.dart';
import 'dart:math' as math;

class DotsAnimationScreen extends StatefulWidget {
  const DotsAnimationScreen({super.key, required this.title});
  final String title;

  @override
  State<DotsAnimationScreen> createState() => _DotsAnimationScreenState();
}

class _DotsAnimationScreenState extends State<DotsAnimationScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController animationController;
  late Animation animation;

  @override
  void initState() {
    super.initState();
    animationController =
        AnimationController(vsync: this, duration: const Duration(seconds: 1));
    animation = Tween<double>(begin: 0, end: pi + 9).animate(CurvedAnimation(
        parent: animationController, curve: Curves.easeInOutSine));

    animationController
        .forward()
        .whenComplete(() => animationController.repeat());
  }

  @override
  void dispose() {
    animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('🔴 ${widget.title}'),
        backgroundColor: Colors.red[800],
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
        ),
        child: Stack(
          children: [
            AnimatedBuilder(
              animation: animationController,
              builder: (_, __) {
                return CustomPaint(
                  painter: DotsPainter(offset: animation.value),
                  child: const SizedBox.expand(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class DotsPainter extends CustomPainter {
  DotsPainter({required this.offset})
      : _paint = Paint()
          ..color = Colors.red
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.fill;
  final Paint _paint;
  final double offset;

  @override
  void paint(Canvas canvas, Size size) {
    // Punto izquierdo
    double left = (offset > pi) ? pi : offset;
    final leftOffset =
        Offset(size.width / 4, size.height / 2 - 40 * math.sin(left));
    canvas.drawCircle(leftOffset, 20, _paint);

    // Punto central
    double center = (offset - 1 > pi) ? pi : offset - 1;
    if (center < 0) {
      center = 0;
    }
    final centerOffset =
        Offset(size.width / 2, size.height / 2 - 40 * math.sin(center));
    canvas.drawCircle(centerOffset, 20, _paint);

    // Punto derecho
    double right = offset - 2 < 0 ? 0 : offset - 2;
    if (right > pi) {
      right = pi;
    }
    final rightOffset =
        Offset(size.width * 3 / 4, size.height / 2 - 40 * math.sin(right));
    canvas.drawCircle(rightOffset, 20, _paint);

    // Dibujar líneas de conexión sutiles
    final linePaint = Paint()
      ..color = Colors.red.withOpacity(0.3)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    
    canvas.drawLine(leftOffset, centerOffset, linePaint);
    canvas.drawLine(centerOffset, rightOffset, linePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
