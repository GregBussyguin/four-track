import 'package:flutter/material.dart';
import '../../tokens/colors.dart';

/// Minimalist Blueprint wireframe VU meter with continuous or segmented level bar.
class FtVuMeter extends StatelessWidget {
  const FtVuMeter({
    super.key,
    required this.level, // 0.0 to 1.0 (where 0.75 is 0dB, >0.85 is peak/clip)
    this.peakLevel,
    this.segments = 16,
    this.width = 12.0,
    this.height = 140.0,
    this.showLabels = false,
    this.isMuted = false,
  });

  final double level;
  final double? peakLevel;
  final int segments;
  final double width;
  final double height;
  final bool showLabels;
  final bool isMuted;

  @override
  Widget build(BuildContext context) {
    final activeLevel = isMuted ? 0.0 : level.clamp(0.0, 1.0);
    final activePeak = isMuted ? 0.0 : (peakLevel ?? activeLevel).clamp(0.0, 1.0);

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (showLabels) ...[
          SizedBox(
            height: height,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: const [
                Text('0', style: TextStyle(fontSize: 8, fontWeight: FontWeight.w700, color: FtColors.textPrimary)),
                Text('-6', style: TextStyle(fontSize: 8, color: FtColors.textSecondary)),
                Text('-12', style: TextStyle(fontSize: 8, color: FtColors.textSecondary)),
                Text('-24', style: TextStyle(fontSize: 8, color: FtColors.textMuted)),
              ],
            ),
          ),
          const SizedBox(width: 4),
        ],
        Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: FtColors.creamPanel,
            borderRadius: BorderRadius.circular(1),
            border: Border.all(color: FtColors.chassisBorder, width: 1.0),
          ),
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              // 0dB threshold marker line
              Positioned(
                top: height * 0.25,
                left: 0,
                right: 0,
                child: Container(
                  height: 1.0,
                  color: FtColors.chassisBorderSubtle,
                ),
              ),
              // Level Fill Bar
              FractionallySizedBox(
                heightFactor: activeLevel,
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: activeLevel > 0.85
                        ? FtColors.ledRed
                        : (activeLevel > 0.70 ? FtColors.ledYellow : FtColors.ledGreen),
                  ),
                ),
              ),
              // Peak Hold Tick
              if (activePeak > 0.05)
                Positioned(
                  bottom: (activePeak * (height - 2)).clamp(0.0, height - 2),
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 1.5,
                    color: activePeak > 0.85 ? FtColors.ledRed : FtColors.chassisBorder,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
