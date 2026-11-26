import 'package:flutter/material.dart';
import '../../tokens/colors.dart';

/// Minimalist audio waveform preview strip with playhead indicator in Blueprint style.
class FtWaveformPreview extends StatelessWidget {
  const FtWaveformPreview({
    super.key,
    required this.samples,
    this.playheadPosition = 0.0, // 0.0 to 1.0
    this.accentColor = FtColors.track1,
    this.height = 36.0,
    this.isArmed = false,
  });

  final List<double> samples; // 0.0 to 1.0
  final double playheadPosition;
  final Color accentColor;
  final double height;
  final bool isArmed;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: FtColors.creamPanel,
        borderRadius: BorderRadius.circular(1),
        border: Border.all(
          color: isArmed ? FtColors.recActive : FtColors.chassisBorder,
          width: 1.0,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(1),
        child: Stack(
          alignment: Alignment.centerLeft,
          children: [
            // Waveform bars
            CustomPaint(
              size: Size(double.infinity, height),
              painter: _FtBlueprintWaveformPainter(
                samples: samples,
                color: isArmed ? FtColors.recActive : FtColors.textPrimary,
              ),
            ),
            // Playhead cursor line
            FractionallySizedBox(
              widthFactor: playheadPosition.clamp(0.0, 1.0),
              child: Align(
                alignment: Alignment.centerRight,
                child: Container(
                  width: 1.5,
                  height: height,
                  color: isArmed ? FtColors.recActive : FtColors.chassisBorder,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FtBlueprintWaveformPainter extends CustomPainter {
  _FtBlueprintWaveformPainter({
    required this.samples,
    required this.color,
  });

  final List<double> samples;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (samples.isEmpty) {
      canvas.drawLine(
        Offset(0, size.height / 2),
        Offset(size.width, size.height / 2),
        Paint()
          ..color = FtColors.chassisBorderSubtle
          ..strokeWidth = 0.8,
      );
      return;
    }

    final barWidth = size.width / samples.length;
    final center = size.height / 2;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    for (var i = 0; i < samples.length; i++) {
      final amp = samples[i].clamp(0.05, 1.0) * (size.height * 0.45);
      final x = i * barWidth;

      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(x + (barWidth / 2), center),
          width: (barWidth - 1).clamp(1.0, 4.0),
          height: amp * 2,
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FtBlueprintWaveformPainter oldDelegate) {
    return oldDelegate.samples != samples || oldDelegate.color != color;
  }
}
