import 'package:flutter/material.dart';
import 'dart:math' as math;

class Turntable extends StatefulWidget {
  final double size;
  final Widget? child; // rotating record (logo)
  const Turntable({this.size = 260, this.child, super.key});

  @override
  State<Turntable> createState() => _TurntableState();
}

class _TurntableState extends State<Turntable> with TickerProviderStateMixin {
  late final AnimationController _armCtrl;
  late final Animation<double> _armAngle;
  late final AnimationController _platterCtrl;

  @override
  void initState() {
    super.initState();
    _armCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat(reverse: true);
    _armAngle = Tween<double>(begin: -0.45, end: -0.2).animate(CurvedAnimation(parent: _armCtrl, curve: Curves.easeInOut));

    // platter rotation (smooth, linear)
    _platterCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 12))..repeat();
  }

  @override
  void dispose() {
    _armCtrl.dispose();
    _platterCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    return SizedBox(
      height: size,
      width: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // rotating platter with grooves
          AnimatedBuilder(
            animation: _platterCtrl,
            builder: (context, child) {
              return Transform.rotate(
                angle: _platterCtrl.value * 2 * math.pi,
                child: child,
              );
            },
            child: Container(
              height: size * 0.9,
              width: size * 0.9,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [Colors.black87, Colors.black54, Colors.black87], center: Alignment.topLeft, radius: 0.9),
                boxShadow: [BoxShadow(color: const Color.fromRGBO(0, 0, 0, 0.6), blurRadius: 12, offset: const Offset(0, 8))],
              ),
              child: CustomPaint(
                painter: _GroovePainter(),
                child: const SizedBox.expand(),
              ),
            ),
          ),

          // rotating child (record/logo) aligned on top of platter
          if (widget.child != null)
            AnimatedBuilder(
              animation: _platterCtrl,
              builder: (context, child) => Transform.rotate(angle: _platterCtrl.value * 2 * math.pi, child: child),
              child: SizedBox(width: size * 0.48, height: size * 0.48, child: widget.child),
            ),

          // spindle
          Container(
            height: size * 0.06,
            width: size * 0.06,
            decoration: BoxDecoration(color: Theme.of(context).colorScheme.secondary, shape: BoxShape.circle),
          ),

          // tonearm animated
          Positioned(
            right: size * 0.15,
            top: size * 0.08,
            child: AnimatedBuilder(
              animation: _armCtrl,
              builder: (context, child) {
                return Transform.rotate(
                  angle: _armAngle.value,
                  alignment: Alignment.topLeft,
                  child: child,
                );
              },
              child: Container(
                width: size * 0.56,
                height: 6,
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(224, 224, 224, 0.18),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    margin: const EdgeInsets.only(right: 6),
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(color: Theme.of(context).colorScheme.tertiary, shape: BoxShape.circle),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GroovePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.stroke;
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = size.width / 2;
    for (double r = maxR * 0.86; r > maxR * 0.12; r -= 6) {
      paint.color = Color.fromRGBO(255, 255, 255, r / maxR * 0.01);
      paint.strokeWidth = 0.6;
      canvas.drawCircle(center, r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
