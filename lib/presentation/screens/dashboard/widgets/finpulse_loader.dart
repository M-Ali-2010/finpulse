import 'package:flutter/material.dart';
import 'package:finpulse/core/theme/app_theme.dart';

class FinPulseLoader extends StatefulWidget {
  final double size;
  final Color? color;

  const FinPulseLoader({
    super.key,
    this.size = 24.0,
    this.color,
  });

  @override
  State<FinPulseLoader> createState() => _FinPulseLoaderState();
}

class _FinPulseLoaderState extends State<FinPulseLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? AppTheme.primaryGreen;

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            painter: _FinPulseLoaderPainter(
              animationValue: _controller.value,
              color: color,
            ),
          );
        },
      ),
    );
  }
}

class _FinPulseLoaderPainter extends CustomPainter {
  final double animationValue;
  final Color color;

  _FinPulseLoaderPainter({
    required this.animationValue,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 2;

    // Draw arc with gradient effect
    final sweepAngle = 4.5;
    final startAngle = animationValue * 6.283185307179586; // 2 * PI

    final gradient = SweepGradient(
      colors: [
        color.withOpacity(0.1),
        color,
        color,
        color.withOpacity(0.1),
      ],
      stops: const [0.0, 0.5, 0.8, 1.0],
      transform: GradientRotation(startAngle),
    );

    paint.shader = gradient.createShader(
      Rect.fromCircle(center: center, radius: radius),
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _FinPulseLoaderPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}