import 'package:flutter/material.dart';
import '../../tokens/colors.dart';
import '../../tokens/borders.dart';
import '../../tokens/spacings.dart';
import '../fader/ft_fader.dart';
import '../knob/ft_knob.dart';
import '../vu_meter/ft_vu_meter.dart';
import '../buttons/ft_toggle_switch.dart';

enum FtTapeSpeed {
  normal, // 4.75 cm/s
  high, // 9.5 cm/s (Tascam high-speed audiophile mode)
}

/// Master output section with Stereo L/R Meters, Master Fader, Tape Speed and Pitch Varispeed.
class FtMasterSection extends StatelessWidget {
  const FtMasterSection({
    super.key,
    required this.masterVolume,
    required this.leftVuLevel,
    required this.rightVuLevel,
    required this.tapeSpeed,
    required this.pitchVarispeed,
    required this.headphoneVolume,
    required this.onMasterVolumeChanged,
    required this.onTapeSpeedChanged,
    required this.onPitchChanged,
    required this.onHeadphoneVolumeChanged,
    this.width = 100.0,
    this.faderHeight = FtSpacing.faderHeight,
  });

  final double masterVolume;
  final double leftVuLevel;
  final double rightVuLevel;
  final FtTapeSpeed tapeSpeed;
  final double pitchVarispeed; // -1.0 to 1.0 (-15% to +15%)
  final double headphoneVolume;
  final ValueChanged<double> onMasterVolumeChanged;
  final ValueChanged<FtTapeSpeed> onTapeSpeedChanged;
  final ValueChanged<double> onPitchChanged;
  final ValueChanged<double> onHeadphoneVolumeChanged;
  final double width;
  final double faderHeight;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: const Color(0xFF1D2026),
        border: Border.all(color: FtColors.chassisBorder, width: 1.0),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 4,
        vertical: FtSpacing.sm,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Master Header Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: FtColors.masterTrack.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(FtRadius.sharp),
              border: Border.all(color: FtColors.masterTrack, width: 1.2),
            ),
            child: const Text(
              'MASTER',
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.0,
                color: FtColors.masterTrack,
              ),
            ),
          ),
          const SizedBox(height: FtSpacing.sm),

          // Tape Speed Selector Switch (NORM / HIGH)
          FtToggleSwitch<FtTapeSpeed>(
            label: 'SPEED',
            options: FtTapeSpeed.values,
            selected: tapeSpeed,
            onChanged: onTapeSpeedChanged,
            labelBuilder: (s) => s == FtTapeSpeed.high ? 'HIGH' : 'NORM',
            accentColor: FtColors.textHighlight,
          ),
          const SizedBox(height: 4),

          // Varispeed Pitch Knob
          FtKnob(
            value: pitchVarispeed,
            onChanged: onPitchChanged,
            type: FtKnobType.bipolar,
            size: FtSpacing.miniKnobSize,
            label: 'PITCH',
            accentColor: FtColors.ledYellow,
            showValueBadge: false,
          ),
          const SizedBox(height: 4),

          // Headphone / Monitor Level
          FtKnob(
            value: headphoneVolume,
            onChanged: onHeadphoneVolumeChanged,
            type: FtKnobType.continuous,
            size: FtSpacing.miniKnobSize,
            label: 'PHONES',
            accentColor: FtColors.textPrimary,
            showValueBadge: false,
          ),
          const SizedBox(height: FtSpacing.sm),

          // Stereo L/R Meters + Master Fader
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Stereo L / R VU Meters
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FtVuMeter(
                    level: leftVuLevel,
                    height: faderHeight,
                    width: 5,
                  ),
                  const SizedBox(width: 2),
                  FtVuMeter(
                    level: rightVuLevel,
                    height: faderHeight,
                    width: 5,
                  ),
                ],
              ),
              const SizedBox(width: 2),
              // Master Stereo Red Fader
              FtFader(
                value: masterVolume,
                onChanged: onMasterVolumeChanged,
                accentColor: FtColors.masterTrack,
                height: faderHeight,
                width: 44,
                showScale: false,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
