import 'dart:math';
import 'package:flutter/material.dart';

class AnimatedGradientBackground extends StatefulWidget {
  final Widget child;
  const AnimatedGradientBackground({required this.child, super.key});

  @override
  State<AnimatedGradientBackground> createState() => _AnimatedGradientBackgroundState();
}

class _AnimatedGradientBackgroundState extends State<AnimatedGradientBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 10))..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        final t = _ctrl.value;
        final primary = Theme.of(context).colorScheme.primary;
        final secondary = Theme.of(context).colorScheme.secondary;

        return Stack(
          fit: StackFit.expand,
          children: [
            // Base animated gradient
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(-0.8 + 1.6 * t, -1.0),
                  end: Alignment(0.8 - 1.6 * t, 1.0),
                  colors: [Color.lerp(primary, secondary, (sin(2 * pi * t) + 1) / 2)!, Color.lerp(secondary, primary, (cos(2 * pi * t) + 1) / 2)!],
                ),
              ),
            ),
            // Soft animated blobs
            Positioned.fill(
              child: CustomPaint(
                painter: _BlobPainter(t, primary.withAlpha(30), secondary.withAlpha(30)),
              ),
            ),
            widget.child,
          ],
        );
      },
    );
  }
}

class _BlobPainter extends CustomPainter {
  final double t;
  final Color a;
  final Color b;
  _BlobPainter(this.t, this.a, this.b);

  @override
  void paint(Canvas canvas, Size size) {
    final paintA = Paint()..color = a;
    final paintB = Paint()..color = b;
    final w = size.width;
    final h = size.height;

    final r1 = w * 0.35 * (0.9 + 0.2 * sin(2 * pi * t));
    final r2 = w * 0.2 * (0.9 + 0.2 * cos(2 * pi * t));

    final center1 = Offset(w * (0.2 + 0.3 * sin(2 * pi * t)), h * 0.15);
    final center2 = Offset(w * (0.8 - 0.3 * sin(2 * pi * t)), h * 0.85);

    canvas.drawCircle(center1, r1, paintA);
    canvas.drawCircle(center2, r2, paintB);
  }

  @override
  bool shouldRepaint(covariant _BlobPainter oldDelegate) => oldDelegate.t != t;
}

