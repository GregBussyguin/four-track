import 'package:flutter/material.dart';
import '../../tokens/colors.dart';
import '../../tokens/spacings.dart';
import '../knob/ft_knob.dart';
import '../fader/ft_fader.dart';
import '../vu_meter/ft_vu_meter.dart';
import 'ft_track_badge.dart';

/// Complete modular Blueprint mixer channel strip in warm beige technical aesthetic.
class FtChannelStrip extends StatelessWidget {
  const FtChannelStrip({
    super.key,
    required this.trackNumber,
    required this.accentColor,
    required this.volume,
    required this.pan,
    required this.gain,
    required this.eqHigh,
    required this.eqLow,
    required this.isMuted,
    required this.isSolo,
    required this.isArmed,
    required this.vuLevel,
    required this.onVolumeChanged,
    required this.onPanChanged,
    required this.onGainChanged,
    required this.onEqHighChanged,
    required this.onEqLowChanged,
    required this.onMuteToggle,
    required this.onSoloToggle,
    required this.onArmToggle,
    this.inputSource = 'MIC',
    this.onInputSourceChanged,
    this.trackName,
    this.width = FtSpacing.channelWidth,
  });

  final int trackNumber;
  final Color accentColor;
  final double volume; // 0.0 to 1.0 (0.75 unity)
  final double pan; // -1.0 to 1.0
  final double gain; // 0.0 to 1.0
  final double eqHigh; // -1.0 to 1.0
  final double eqLow; // -1.0 to 1.0
  final bool isMuted;
  final bool isSolo;
  final bool isArmed;
  final double vuLevel; // 0.0 to 1.0
  final ValueChanged<double> onVolumeChanged;
  final ValueChanged<double> onPanChanged;
  final ValueChanged<double> onGainChanged;
  final ValueChanged<double> onEqHighChanged;
  final ValueChanged<double> onEqLowChanged;
  final VoidCallback onMuteToggle;
  final VoidCallback onSoloToggle;
  final VoidCallback onArmToggle;
  final String inputSource;
  final ValueChanged<String>? onInputSourceChanged;
  final String? trackName;
  final double width;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        width: width,
        decoration: const BoxDecoration(
          color: FtColors.channelBackground,
          border: Border(
            right: BorderSide(color: FtColors.channelStripDivider, width: 1.0),
          ),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: 4,
          vertical: 4,
        ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 1. Top Track Header Box [ 1 ] [ IN1 ]
          FtTrackBadge(
            trackNumber: trackNumber,
            accentColor: accentColor,
            isArmed: isArmed,
            onArmToggle: onArmToggle,
            onInputToggle: onInputSourceChanged != null
                ? () => onInputSourceChanged!(inputSource == 'MIC' ? 'TAPE' : 'MIC')
                : onArmToggle,
            trackName: trackName,
            inputLabel: inputSource == 'MIC' ? 'IN' : 'TAPE',
          ),
          const SizedBox(height: 3),

          // 2. Rotary Knobs Section (2x2 Grid: PAN & TRIM, HI & LO)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              FtKnob(
                value: pan,
                onChanged: onPanChanged,
                type: FtKnobType.pan,
                size: 20,
                label: 'PAN',
                showValueBadge: false,
              ),
              FtKnob(
                value: gain,
                onChanged: onGainChanged,
                type: FtKnobType.continuous,
                size: 20,
                label: 'TRIM',
                showValueBadge: false,
              ),
            ],
          ),
          const SizedBox(height: 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              FtKnob(
                value: eqHigh,
                onChanged: onEqHighChanged,
                type: FtKnobType.bipolar,
                size: 20,
                label: 'HI',
                showValueBadge: false,
              ),
              FtKnob(
                value: eqLow,
                onChanged: onEqLowChanged,
                type: FtKnobType.bipolar,
                size: 20,
                label: 'LO',
                showValueBadge: false,
              ),
            ],
          ),
          const SizedBox(height: 4),

          // 3. Fader & Vertical VU Meter (Blueprint wireframe)
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return FtFader(
                        value: volume,
                        onChanged: onVolumeChanged,
                        height: constraints.maxHeight,
                        width: constraints.maxWidth,
                        accentColor: FtColors.chassisBorder,
                      );
                    },
                  ),
                ),
                const SizedBox(width: 3),
                LayoutBuilder(
                  builder: (context, constraints) {
                    return FtVuMeter(
                      level: isMuted ? 0.0 : vuLevel,
                      height: constraints.maxHeight,
                      width: 8,
                      isMuted: isMuted,
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),

          // 4. Bottom [ M ] [ S ] [ R ] Toggle Buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildSquareButton(
                label: 'M',
                isActive: isMuted,
                activeColor: FtColors.muteActive,
                activeTextColor: Colors.white,
                onTap: onMuteToggle,
              ),
              const SizedBox(width: 2),
              _buildSquareButton(
                label: 'S',
                isActive: isSolo,
                activeColor: FtColors.soloActive,
                activeTextColor: Colors.black,
                onTap: onSoloToggle,
              ),
              const SizedBox(width: 2),
              _buildSquareButton(
                label: 'R',
                isActive: isArmed,
                activeColor: FtColors.recActive,
                activeTextColor: Colors.white,
                onTap: onArmToggle,
              ),
            ],
          ),
          const SizedBox(height: 2),

          // 5. Track Name at the very bottom
          Text(
            (trackName ?? 'TRACK $trackNumber').toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.6,
              color: FtColors.textPrimary,
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildSquareButton({
    required String label,
    required bool isActive,
    required Color activeColor,
    required Color activeTextColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 22,
        height: 20,
        decoration: BoxDecoration(
          color: isActive ? activeColor : FtColors.creamPanel,
          borderRadius: BorderRadius.circular(1),
          border: Border.all(
            color: isActive ? activeColor : FtColors.chassisBorder,
            width: 1.0,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Courier',
            fontSize: 9.5,
            fontWeight: FontWeight.w900,
            color: isActive ? activeTextColor : FtColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
