import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../tokens/colors.dart';
import '../../tokens/borders.dart';

/// Analog VU needle meter with warm backlit dial and ballistic needle physics.
class FtNeedleMeter extends StatelessWidget {
  const FtNeedleMeter({
    super.key,
    required this.level, // 0.0 to 1.0 (where 0.75 is 0 VU)
    this.width = 110.0,
    this.height = 70.0,
    this.label = 'VU',
    this.peakLed = false,
  });

  final double level;
  final double width;
  final double height;
  final String label;
  final bool peakLed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFF191815),
        borderRadius: BorderRadius.circular(FtRadius.sm),
        border: Border.all(color: FtColors.chassisBorder, width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(FtRadius.sm - 1),
        child: Stack(
          children: [
            // Warm backlight gradient dial face
            Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, 0.4),
                  radius: 1.0,
                  colors: [
                    Color(0xFFEDE4C8), // Warm incandescent cream
                    Color(0xFFD3C5A3),
                    Color(0xFFB5A57E),
                  ],
                ),
              ),
            ),
            // Dial graphics & scale painter
            CustomPaint(
              size: Size(width, height),
              painter: _FtNeedleDialPainter(),
            ),
            // Dynamic Needle Painter
            TweenAnimationBuilder<double>(
              tween: Tween<double>(
                begin: 0.0,
                end: level.clamp(0.0, 1.15),
              ),
              duration: const Duration(milliseconds: 60),
              curve: Curves.easeOutQuad,
              builder: (context, animatedLevel, _) {
                return CustomPaint(
                  size: Size(width, height),
                  painter: _FtNeedlePainter(level: animatedLevel),
                );
              },
            ),
            // Header label (e.g. "L", "R", "MASTER")
            Positioned(
              top: 6,
              left: 10,
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF2C2416),
                  letterSpacing: 1.0,
                ),
              ),
            ),
            // Peak LED light on top right
            Positioned(
              top: 6,
              right: 8,
              child: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: (level > 0.85 || peakLed)
                      ? FtColors.ledRed
                      : const Color(0xFF4A1010),
                  boxShadow: (level > 0.85 || peakLed)
                      ? [
                          const BoxShadow(
                            color: FtColors.ledRed,
                            blurRadius: 4,
                            spreadRadius: 1,
                          ),
                        ]
                      : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FtNeedleDialPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final pivot = Offset(size.width / 2, size.height * 1.25);
    final arcRadius = size.height * 0.95;

    // Draw the arc scale line
    const startAngle = -math.pi * 0.72;
    const endAngle = -math.pi * 0.28;
    const sweep = endAngle - startAngle;

    final scalePaint = Paint()
      ..color = const Color(0xFF2C2416)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    // Black arc (-20 to 0 VU)
    canvas.drawArc(
      Rect.fromCircle(center: pivot, radius: arcRadius),
      startAngle,
      sweep * 0.72,
      false,
      scalePaint,
    );

    // Red arc (0 to +3 VU in the red zone)
    final redArcPaint = Paint()
      ..color = const Color(0xFFB5231E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawArc(
      Rect.fromCircle(center: pivot, radius: arcRadius),
      startAngle + (sweep * 0.72),
      sweep * 0.28,
      false,
      redArcPaint,
    );

    // Draw scale tick markings
    const tickValues = ['-20', '-10', '-5', '-1', '0', '+1', '+3'];
    const tickRatios = [0.0, 0.25, 0.48, 0.65, 0.72, 0.82, 1.0];

    for (var i = 0; i < tickValues.length; i++) {
      final ratio = tickRatios[i];
      final currentAngle = startAngle + (sweep * ratio);
      final isRed = ratio >= 0.72;

      final p1 = Offset(
        pivot.dx + math.cos(currentAngle) * (arcRadius - 3),
        pivot.dy + math.sin(currentAngle) * (arcRadius - 3),
      );
      final p2 = Offset(
        pivot.dx + math.cos(currentAngle) * (arcRadius + 3),
        pivot.dy + math.sin(currentAngle) * (arcRadius + 3),
      );

      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = isRed ? const Color(0xFFB5231E) : const Color(0xFF2C2416)
          ..strokeWidth = (i == 4 || i == 6) ? 1.6 : 1.0,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _FtNeedlePainter extends CustomPainter {
  _FtNeedlePainter({required this.level});

  final double level; // 0.0 to 1.0

  @override
  void paint(Canvas canvas, Size size) {
    final pivot = Offset(size.width / 2, size.height * 1.25);
    final needleLength = size.height * 1.05;

    const minAngle = -math.pi * 0.72;
    const maxAngle = -math.pi * 0.28;
    final angle = minAngle + level * (maxAngle - minAngle);

    final needleTip = Offset(
      pivot.dx + math.cos(angle) * needleLength,
      pivot.dy + math.sin(angle) * needleLength,
    );

    final needlePaint = Paint()
      ..color = const Color(0xFF1A1712)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    // Draw needle
    canvas.drawLine(pivot, needleTip, needlePaint);

    // Pivot cap at the base
    canvas.drawCircle(
      pivot,
      12.0,
      Paint()..color = const Color(0xFF1A1712),
    );
  }

  @override
  bool shouldRepaint(covariant _FtNeedlePainter oldDelegate) {
    return oldDelegate.level != level;
  }
}
