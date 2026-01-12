import 'dart:math';
import 'package:flutter/material.dart';
import '../config/app_config.dart';

class CircularGauge extends StatelessWidget {
  final String title;
  final double value;
  final double maxValue;
  final String unit;
  final Color color;

  const CircularGauge({
    super.key,
    required this.title,
    required this.value,
    required this.maxValue,
    required this.unit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          title,
          style: AppTextStyles.label,
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: 150,
          height: 150,
          child: CustomPaint(
            painter: GaugePainter(
              value: value,
              maxValue: maxValue,
              color: color,
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    value.toStringAsFixed(2),
                    style: AppTextStyles.value.copyWith(
                      color: color,
                      fontSize: 24,
                    ),
                  ),
                  Text(
                    unit,
                    style: AppTextStyles.small.copyWith(
                      color: AppColors.textWhite.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class GaugePainter extends CustomPainter {
  final double value;
  final double maxValue;
  final Color color;

  GaugePainter({
    required this.value,
    required this.maxValue,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 10;
    final startAngle = (3 * pi) / 4; // 135 degrees
    final sweepAngle = (3 * pi) / 2; // 270 degrees

    // Draw background track
    final trackPaint = Paint()
      ..color = AppColors.cardBackgroundLight.withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      trackPaint,
    );

    // Draw progress arc
    final progressPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          color.withOpacity(0.5),
          color,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    final progressSweep = (value / maxValue) * sweepAngle;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      progressSweep,
      false,
      progressPaint,
    );

    // Draw min/max markers
    _drawMarker(canvas, center, radius, startAngle, '0', size);
    _drawMarker(canvas, center, radius, startAngle + sweepAngle,
        maxValue.toStringAsFixed(0), size);

    // Draw safe zone indicator (green arc for safe range)
    final safeMax = maxValue * 0.8;
    final safeSweep = (safeMax / maxValue) * sweepAngle;
    final safePaint = Paint()
      ..color = AppColors.statusNormal.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius + 8),
      startAngle,
      safeSweep,
      false,
      safePaint,
    );
  }

  void _drawMarker(Canvas canvas, Offset center, double radius, double angle,
      String text, Size size) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: AppColors.textWhite,
          fontSize: 10,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();

    final x = center.dx + (radius + 20) * cos(angle);
    final y = center.dy + (radius + 20) * sin(angle);

    textPainter.paint(
      canvas,
      Offset(x - textPainter.width / 2, y - textPainter.height / 2),
    );
  }

  @override
  bool shouldRepaint(GaugePainter oldDelegate) {
    return oldDelegate.value != value;
  }
}
